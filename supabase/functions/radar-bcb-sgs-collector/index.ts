import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const cors = { "content-type": "application/json", "connection": "keep-alive" };
const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers: cors });

Deno.serve(async (req: Request) => {
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);
  const token = req.headers.get("x-radar-cron-token") ?? "";
  if (!token) return json({ error: "unauthorized" }, 401);

  const url = Deno.env.get("SUPABASE_URL");
  const secretKeys = JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS") ?? "{}");
  const serviceKey = secretKeys.default;
  if (!url || !serviceKey) return json({ error: "server_configuration_missing" }, 500);

  const admin = createClient(url, serviceKey, { auth: { persistSession: false } });
  const { data: authorized, error: authError } = await admin.rpc("verify_radar_cron_token", { p_token: token });
  if (authError || authorized !== true) return json({ error: "unauthorized" }, 401);

  const { data: endpoints, error: endpointError } = await admin
    .from("source_endpoints")
    .select("id,source_id,code,endpoint_url,format,sources!inner(code,permission_status,is_active)")
    .eq("is_enabled", true)
    .eq("format", "json")
    .eq("sources.permission_status", "public_allowed")
    .eq("sources.is_active", true)
    .in("code", ["sgs_selic_meta_432", "sgs_ipca_mensal_433"]);
  if (endpointError) return json({ error: "endpoint_lookup_failed", detail: endpointError.message }, 500);

  const outcomes = [];
  for (const ep of endpoints ?? []) {
    const started = new Date().toISOString();
    const { data: run, error: runError } = await admin.from("collection_runs").insert({
      source_id: ep.source_id, endpoint_id: ep.id, trigger_type: "scheduled",
      status: "running", started_at: started, metadata: { collector: "radar-bcb-sgs-edge", endpoint_code: ep.code }
    }).select("id").single();
    if (runError) { outcomes.push({ endpoint: ep.code, status: "failed_to_start", error: runError.message }); continue; }

    try {
      const response = await fetch(ep.endpoint_url, { headers: { "accept": "application/json", "user-agent": "RadarImobiliarioPB/1.0" }, signal: AbortSignal.timeout(20000) });
      if (!response.ok) throw new Error(`upstream_http_${response.status}`);
      const payload = await response.json();
      if (!Array.isArray(payload)) throw new Error("unexpected_payload_shape");
      const indicatorCode = ep.code === "sgs_selic_meta_432" ? "SELIC_META" : "IPCA_BCB_SGS";
      const { data: indicator, error: indicatorError } = await admin.from("market_indicators").select("id").eq("code", indicatorCode).single();
      if (indicatorError || !indicator) throw new Error("indicator_not_found");

      let inserted = 0, changed = 0, rejected = 0;
      for (const item of payload) {
        if (typeof item.data !== "string" || typeof item.valor !== "string") continue;
        const [day, month, year] = item.data.split("/");
        const observedDate = `${year}-${month.padStart(2,"0")}-${day.padStart(2,"0")}`;
        const numericValue = Number(item.valor.replace(",", "."));
        if (!/^\d{4}-\d{2}-\d{2}$/.test(observedDate) || !Number.isFinite(numericValue)) { rejected++; continue; }
        if (observedDate > new Date().toISOString().slice(0, 10)) { rejected++; continue; }
        const externalId = `${indicatorCode}:${observedDate}`;
        const serialized = JSON.stringify(item);
        const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(serialized));
        const hash = Array.from(new Uint8Array(digest)).map(b => b.toString(16).padStart(2,"0")).join("");

        const { data: existingRaw } = await admin.from("raw_records").select("id,payload_hash")
          .eq("endpoint_id", ep.id).eq("external_id", externalId).maybeSingle();
        if (!existingRaw) {
          const { error: rawError } = await admin.from("raw_records").insert({
            source_id: ep.source_id, endpoint_id: ep.id, collection_run_id: run.id,
            external_id: externalId, record_type: "market_indicator_observation",
            source_url: ep.endpoint_url, payload: item, payload_hash: hash,
            processing_status: "processed", processed_at: new Date().toISOString()
          });
          if (rawError) throw new Error(`raw_record_insert_failed:${rawError.message}`);
          inserted++;
        } else if (existingRaw.payload_hash !== hash) {
          const { error: rawUpdateError } = await admin.from("raw_records").update({
            collection_run_id: run.id, payload: item, payload_hash: hash,
            captured_at: new Date().toISOString(), processing_status: "processed", processed_at: new Date().toISOString()
          }).eq("id", existingRaw.id);
          if (rawUpdateError) throw new Error(`raw_record_update_failed:${rawUpdateError.message}`);
          changed++;
        }

        const { data: existingObs, error: obsLookupError } = await admin.from("market_indicator_observations")
          .select("id,value").eq("indicator_id", indicator.id).eq("observed_date", observedDate).maybeSingle();
        if (obsLookupError) throw new Error(`observation_lookup_failed:${obsLookupError.message}`);
        const obs = {
          indicator_id: indicator.id, observed_date: observedDate, reference_period: `${month}/${year}`,
          value: numericValue, source_id: ep.source_id, source_url: ep.endpoint_url,
          confidence: "official", metadata: { series: ep.code, external_id: externalId, raw_payload_hash: hash }
        };
        if (existingObs) {
          if (Number(existingObs.value) !== numericValue) {
            const { error } = await admin.from("market_indicator_observations").update(obs).eq("id", existingObs.id);
            if (error) throw new Error(`observation_update_failed:${error.message}`);
          }
        } else {
          const { error } = await admin.from("market_indicator_observations").insert(obs);
          if (error) throw new Error(`observation_insert_failed:${error.message}`);
        }
      }
      await admin.from("collection_runs").update({
        status: rejected > 0 ? "partial" : "success", finished_at: new Date().toISOString(), records_seen: payload.length,
        records_new: inserted, records_changed: changed, records_rejected: rejected,
        metadata: { collector: "radar-bcb-sgs-edge", endpoint_code: ep.code, http_status: response.status }
      }).eq("id", run.id);
      await admin.from("source_endpoints").update({ last_checked_at: new Date().toISOString() }).eq("id", ep.id);
      outcomes.push({ endpoint: ep.code, status: rejected > 0 ? "partial" : "success", seen: payload.length, new: inserted, changed, rejected });
    } catch (e) {
      const message = e instanceof Error ? e.message : "unknown_error";
      await admin.from("collection_runs").update({
        status: "failed", finished_at: new Date().toISOString(), error_message: message,
        metadata: { collector: "radar-bcb-sgs-edge", endpoint_code: ep.code }
      }).eq("id", run.id);
      outcomes.push({ endpoint: ep.code, status: "failed", error: message });
    }
  }
  return json({ ok: outcomes.every(x => x.status === "success" || x.status === "partial"), endpoints_processed: outcomes.length, outcomes });
});