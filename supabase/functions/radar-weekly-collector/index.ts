import { createClient } from "npm:@supabase/supabase-js@2";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Content-Type": "application/json",
};

const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const admin = createClient(supabaseUrl, serviceRoleKey, { auth: { persistSession: false } });

function classify(tags: Record<string, string>) {
  const amenity = tags.amenity ?? "";
  const shop = tags.shop ?? "";
  const leisure = tags.leisure ?? "";
  const sport = tags.sport ?? "";
  if (["school","college","university"].includes(amenity)) return ["education", amenity];
  if (["hospital","clinic","doctors","pharmacy"].includes(amenity)) return ["health", amenity === "doctors" ? "clinic" : amenity];
  if (["supermarket","convenience"].includes(shop)) return ["food", shop === "supermarket" ? "supermarket" : "grocery"];
  if (["bank"].includes(amenity)) return ["finance","bank"];
  if (["police"].includes(amenity)) return ["safety","police"];
  if (["place_of_worship"].includes(amenity)) return ["religion","place_of_worship"];
  if (["bus_station"].includes(amenity)) return ["transport","bus_station"];
  if (["fuel"].includes(amenity)) return ["transport","fuel"];
  if (["restaurant","fast_food","cafe","marketplace","cinema","theatre","library"].includes(amenity)) return [amenity === "restaurant" || amenity === "fast_food" || amenity === "cafe" ? "leisure" : "shopping", amenity === "fast_food" || amenity === "cafe" ? "restaurant" : amenity === "marketplace" ? "convenience" : amenity];
  if (leisure === "park") return ["leisure","park"];
  if (leisure === "fitness_centre" || sport === "fitness") return ["fitness","gym"];
  return null;
}

Deno.serve(async (req: Request) => {
  if (req.method !== "POST") return new Response(JSON.stringify({ ok: false, error: "Method not allowed" }), { status: 405, headers: cors });
  const started = new Date().toISOString();
  let runId: string | null = null;
  try {
    const { data: source, error: sourceError } = await admin
      .from("data_sources").select("id").eq("name","OpenStreetMap Overpass API").single();
    if (sourceError || !source) throw new Error("Fonte OpenStreetMap não cadastrada.");
    const { data: lastRun } = await admin.from("data_sources").select("last_success_at,last_attempt_at").eq("id", source.id).single();
    if (lastRun?.last_success_at && Date.now() - new Date(lastRun.last_success_at).getTime() < 6 * 24 * 60 * 60 * 1000) {
      return new Response(JSON.stringify({ ok: true, skipped: true, reason: "Weekly refresh already completed in the last six days." }), { status: 200, headers: cors });
    }
    if (lastRun?.last_attempt_at && Date.now() - new Date(lastRun.last_attempt_at).getTime() < 24 * 60 * 60 * 1000) {
      return new Response(JSON.stringify({ ok: true, skipped: true, reason: "A collection attempt was already made in the last 24 hours." }), { status: 200, headers: cors });
    }
    await admin.from("data_sources").update({ last_attempt_at: started }).eq("id", source.id);
    const { data: municipality, error: municipalityError } = await admin
      .from("municipalities").select("id").eq("name","Campina Grande").eq("state_code","PB").single();
    if (municipalityError || !municipality) throw new Error("Município Campina Grande não cadastrado.");

    const { data: run, error: runError } = await admin.from("collection_runs")
      .insert({ source_id: source.id, status: "running", started_at: started })
      .select("id").single();
    if (runError) throw runError;
    runId = run.id;

    const query = `[out:json][timeout:120];
rel(301462)->.cgrel;\n.cgrel map_to_area->.cg;
(
  nwr["amenity"~"school|college|university|hospital|clinic|doctors|pharmacy|bank|police|place_of_worship|bus_station|fuel|restaurant|fast_food|cafe|marketplace|library|cinema|theatre"](area.cg);
  nwr["shop"~"supermarket|convenience"](area.cg);
  nwr["leisure"~"park|fitness_centre"](area.cg);
  nwr["sport"="fitness"](area.cg);
);
out center tags;`;
    const response = await fetch("https://overpass-api.de/api/interpreter", {
      method: "POST",
      headers: { "Content-Type": "application/x-www-form-urlencoded", "User-Agent": "RadarImobiliarioPB/1.0 (data research)" },
      body: new URLSearchParams({ data: query }),
      signal: AbortSignal.timeout(135000),
    });
    if (!response.ok) throw new Error(`Overpass respondeu HTTP ${response.status}`);
    const payload = await response.json();
    const elements = Array.isArray(payload.elements) ? payload.elements : [];
    if (elements.length === 0) throw new Error("Overpass retornou zero elementos para o limite municipal; coleta não será marcada como concluída.");
    const { data: categories, error: categoryError } = await admin.from("poi_categories").select("id,category,subcategory");
    if (categoryError) throw categoryError;
    const categoryMap = new Map((categories ?? []).map((c: any) => [`${c.category}|${c.subcategory}`, c.id]));

    const records = [];
    for (const el of elements) {
      const tags = el.tags ?? {};
      const name = tags.name ?? tags["name:pt"] ?? tags.brand;
      const point = el.type === "node" ? { lat: el.lat, lon: el.lon } : el.center;
      if (!name || !point || typeof point.lat !== "number" || typeof point.lon !== "number") continue;
      const classification = classify(tags);
      if (!classification) continue;
      const categoryId = categoryMap.get(`${classification[0]}|${classification[1]}`);
      if (!categoryId) continue;
      records.push({
        municipality_id: municipality.id,
        category_id: categoryId,
        name,
        address: [tags["addr:street"], tags["addr:housenumber"], tags["addr:suburb"]].filter(Boolean).join(", ") || null,
        latitude: point.lat,
        longitude: point.lon,
        phone: tags.phone ?? tags["contact:phone"] ?? null,
        website_url: tags.website ?? tags["contact:website"] ?? null,
        opening_hours: tags.opening_hours ? { raw: tags.opening_hours } : null,
        external_source: "openstreetmap",
        external_id: `${el.type}/${el.id}`,
        attributes: tags,
        last_verified_at: new Date().toISOString(),
        updated_at: new Date().toISOString(),
      });
    }

    let upserted = 0;
    for (let i = 0; i < records.length; i += 250) {
      const batch = records.slice(i, i + 250);
      const { error } = await admin.from("points_of_interest").upsert(batch, { onConflict: "external_source,external_id" });
      if (error) throw error;
      upserted += batch.length;
    }

    await admin.from("collection_runs").update({
      status: "success", finished_at: new Date().toISOString(),
      records_seen: elements.length, records_inserted: upserted, records_updated: 0,
      records_unchanged: 0, metrics: { municipality: "Campina Grande", poi_upserted: upserted, source: "OpenStreetMap" },
    }).eq("id", runId);
    await admin.from("data_sources").update({ last_attempt_at: new Date().toISOString(), last_success_at: new Date().toISOString() }).eq("id", source.id);
    return new Response(JSON.stringify({ ok: true, municipality: "Campina Grande", osm_elements: elements.length, poi_upserted: upserted, run_id: runId }), { status: 200, headers: cors });
  } catch (error) {
    await admin.from("data_sources").update({ last_attempt_at: new Date().toISOString() }).eq("name", "OpenStreetMap Overpass API");
    if (runId) await admin.from("collection_runs").update({ status: "failed", finished_at: new Date().toISOString(), error_summary: String(error) }).eq("id", runId);
    return new Response(JSON.stringify({ ok: false, error: String(error) }), { status: 500, headers: cors });
  }
});
