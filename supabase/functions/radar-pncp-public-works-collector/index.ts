import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const headers = { "content-type": "application/json", "connection": "keep-alive" };
const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers });
const terms = /(execu[cç][aã]o de obra|obra de constru[cç][aã]o|constru[cç][aã]o de (pr[eé]dio|edif[ií]cio|unidade habitacional|residencial|habita[cç][aã]o|condom[ií]nio|escola|creche|unidade de sa[uú]de)|empreendimento imobili[aá]rio|loteamento|condom[ií]nio residencial|urbaniza[cç][aã]o de|pavimenta[cç][aã]o de|infraestrutura urbana)/i;
const modalities = [8];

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

  const requestedIbge = new URL(req.url).searchParams.get("municipality_ibge") ?? "";
  if (requestedIbge.length !== 7 || !requestedIbge.startsWith("25")) return json({ error: "municipality_ibge_required" }, 400);

  const { data: endpoints, error } = await admin.from("source_endpoints")
    .select("id,source_id,code,endpoint_url,access_notes,sources!inner(code,permission_status,is_active)")
    .eq("is_enabled", true).eq("format", "json")
    .eq("sources.permission_status", "public_allowed").eq("sources.is_active", true)
    .like("code", "pncp_publicacao_%").eq("code", "pncp_publicacao_" + requestedIbge);
  if (error) return json({ error: "endpoint_lookup_failed", detail: error.message }, 500);

  const start = new Date();
  const end = new Date(start.getTime() - 7 * 86400000);
  const fmt = (d: Date) => d.toISOString().slice(0, 10).replaceAll("-", "");
  const dataInicial = fmt(end), dataFinal = fmt(start);
  const outcomes: unknown[] = [];

  for (const ep of endpoints ?? []) {
    const ibge = ep.code.replace("pncp_publicacao_", "");
    const { data: municipality } = await admin.from("municipalities").select("id,name").eq("ibge_code", ibge).single();
    const { data: run, error: runErr } = await admin.from("collection_runs").insert({
      source_id: ep.source_id, endpoint_id: ep.id, trigger_type: "scheduled",
      status: "running", started_at: new Date().toISOString(),
      metadata: { collector: "radar-pncp-public-works", municipality_ibge: ibge, dataInicial, dataFinal, modalities }
    }).select("id").single();
    if (runErr || !run) { outcomes.push({ municipality: ibge, status: "failed_to_start", error: runErr?.message }); continue; }

    let seen = 0, relevant = 0, inserted = 0, changed = 0, rejected = 0, pages = 0;
    const failures: string[] = [];
    try {
      for (const modality of modalities) {
        for (let page = 1; page <= 3; page++) {
          const qs = new URLSearchParams({
            dataInicial, dataFinal, codigoModalidadeContratacao: String(modality),
            uf: "PB", codigoMunicipioIbge: ibge, pagina: String(page), tamanhoPagina: "10"
          });
          const response = await fetch(`https://pncp.gov.br/api/consulta/v1/contratacoes/publicacao?${qs}`, {
            headers: { accept: "application/json", "user-agent": "RadarImobiliarioPB/1.0" },
            signal: AbortSignal.timeout(18000)
          });
          if (response.status === 204) break;
          if (!response.ok) throw new Error(`pncp_http_${response.status}_municipality_${ibge}_modality_${modality}_page_${page}`);
          const body = await response.json();
          const rows = Array.isArray(body.data) ? body.data : [];
          pages++; seen += rows.length;
          for (const item of rows) {
            const objectText = String(item.objetoCompra ?? "");
            if (!terms.test(objectText)) continue;
            relevant++;
            const externalId = String(item.numeroControlePNCP ?? "");
            if (!externalId) { rejected++; continue; }
            const serialized = JSON.stringify(item);
            const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(serialized));
            const hash = Array.from(new Uint8Array(digest)).map(b => b.toString(16).padStart(2, "0")).join("");
            const { data: raw, error: rawErr } = await admin.from("raw_records").upsert({
              source_id: ep.source_id, endpoint_id: ep.id, collection_run_id: run.id,
              external_id: externalId, record_type: "pncp_public_contracting_notice",
              source_url: `https://pncp.gov.br/app/editais/${externalId}`,
              payload: item, payload_hash: hash, captured_at: new Date().toISOString(),
              processing_status: "processed", processed_at: new Date().toISOString()
            }, { onConflict: "endpoint_id,external_id" }).select("id").single();
            if (rawErr || !raw) throw new Error(`raw_upsert_failed:${rawErr?.message}`);
            const { data: prior } = await admin.from("discovery_candidates").select("id,raw_record_id")
              .eq("source_id", ep.source_id).eq("external_id", externalId).maybeSingle();
            const candidate = {
              candidate_type: "other", source_id: ep.source_id, raw_record_id: raw.id,
              external_id: externalId, candidate_name: objectText.slice(0, 240),
              municipality_id: municipality?.id ?? null,
              candidate_payload: {
                origin: "PNCP", municipality_ibge: ibge, municipality: item.unidadeOrgao?.municipioNome ?? municipality?.name,
                object: objectText, cnpj_organ: item.orgaoEntidade?.cnpj ?? null,
                organ: item.orgaoEntidade?.razaoSocial ?? null, modality: item.modalidadeNome ?? null,
                publication_date: item.dataPublicacaoPncp ?? null, estimated_value: item.valorTotalEstimado ?? item.valorTotal ?? null,
                pncp_control_number: externalId, pncp_url: `https://pncp.gov.br/app/editais/${externalId}`,
                evidentiary_limit: "Public procurement notice or contracting record; contextual public-works lead only, not proof of private development launch, permit, construction status or unit availability."
              },
              review_status: "needs_review", match_score: 35,
              review_notes: "Lead detected by public PNCP API keyword filter. Human/secondary evidence required before treating as a development."
            };
            const { error: candErr } = await admin.from("discovery_candidates").upsert(candidate, { onConflict: "source_id,external_id" });
            if (candErr) throw new Error(`candidate_upsert_failed:${candErr.message}`);
            if (prior) changed++; else inserted++;
          }
          if (rows.length < 10) break;
        }
      }
      const status = failures.length || rejected ? "partial" : "success";
      await admin.from("collection_runs").update({
        status, finished_at: new Date().toISOString(), records_seen: seen,
        records_new: inserted, records_changed: changed, records_rejected: rejected,
        metadata: { collector: "radar-pncp-public-works", municipality_ibge: ibge, dataInicial, dataFinal, modalities, pages, relevant, failures }
      }).eq("id", run.id);
      await admin.from("source_endpoints").update({ last_checked_at: new Date().toISOString() }).eq("id", ep.id);
      outcomes.push({ municipality: municipality?.name ?? ibge, status, seen, relevant, inserted, changed, rejected, pages });
    } catch (e) {
      const message = e instanceof Error ? e.message : "unknown_error";
      await admin.from("collection_runs").update({ status: "failed", finished_at: new Date().toISOString(), error_message: message }).eq("id", run.id);
      outcomes.push({ municipality: ibge, status: "failed", error: message, seen, relevant });
    }
  }
  return json({ ok: outcomes.every((x: any) => x.status === "success" || x.status === "partial"), municipalities_processed: outcomes.length, outcomes, window: { dataInicial, dataFinal } });
});