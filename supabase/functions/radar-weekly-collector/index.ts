import { createClient } from "npm:@supabase/supabase-js@2";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Content-Type": "application/json",
};
const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const admin = createClient(supabaseUrl, serviceRoleKey, { auth: { persistSession: false } });
const MUNICIPAL_CODE = "2504009";
const PB_GEO_QUERY = "https://server.pbgeo.pb.gov.br/server/rest/services/Dados/Dados_Paraiba/MapServer/0/query";

function classify(t: Record<string,string>): [string,string] | null {
  const a=t.amenity??"", s=t.shop??"", l=t.leisure??"", sp=t.sport??"", p=t.public_transport??"";
  if (["school","kindergarten","college","university"].includes(a)) return ["education", a==="kindergarten"?"school":a==="college"?"university":a];
  if (["hospital","clinic","doctors","dentist","pharmacy"].includes(a)) return ["health", ["doctors","dentist"].includes(a)?"clinic":a];
  if (["supermarket","convenience","greengrocer","butcher","bakery"].includes(s)) return ["food", s==="supermarket"?"supermarket":"grocery"];
  if (a==="bank" || a==="atm") return ["finance","bank"];
  if (a==="police" || a==="fire_station") return ["safety","police"];
  if (a==="place_of_worship") return ["religion","place_of_worship"];
  if (a==="bus_station" || p==="station" || p==="platform") return ["transport","bus_station"];
  if (a==="fuel") return ["transport","fuel"];
  if (["restaurant","fast_food","cafe","bar","pub","food_court"].includes(a)) return ["leisure","restaurant"];
  if (["cinema","theatre","marketplace"].includes(a) || s==="mall") return ["shopping", s==="mall"?"mall":"convenience"];
  if (l==="park" || l==="playground") return ["leisure","park"];
  if (l==="fitness_centre" || sp==="fitness" || a==="gym") return ["fitness","gym"];
  if (["sports_centre","stadium","pitch"].includes(leisureValue(t))) return ["sports","sports_centre"];
  return null;
}
function leisureValue(t: Record<string,string>) { return t.leisure ?? t.sport ?? ""; }
function ringsFromGeoJSON(g: any): number[][][] {
  if (!g) throw new Error("PBGeo não retornou geometria municipal.");
  if (g.type==="Polygon") return g.coordinates;
  if (g.type==="MultiPolygon") return g.coordinates.flat();
  throw new Error("Geometria municipal PBGeo não é Polygon/MultiPolygon.");
}
function makeOverpassQuery(polys: string[]) {
  const filters = [
    'nwr["amenity"~"school|kindergarten|college|university|hospital|clinic|doctors|dentist|pharmacy|bank|atm|police|fire_station|place_of_worship|bus_station|fuel|restaurant|fast_food|cafe|bar|pub|food_court|cinema|theatre|marketplace|gym"]',
    'nwr["shop"~"supermarket|convenience|greengrocer|butcher|bakery|mall"]',
    'nwr["leisure"~"park|playground|fitness_centre|sports_centre|stadium|pitch"]',
    'nwr["sport"~"fitness|soccer|tennis|swimming"]',
    'nwr["public_transport"~"station|platform"]'
  ];
  const clauses = polys.map(poly => filters.map(filter => `${filter}(poly:"${poly}");`).join("\\n")).join("\\n");
  return `[out:json][timeout:90];\\n(\\n${clauses}\\n);\\nout center tags;`;
}
Deno.serve(async (req: Request) => {
  if (req.method==="OPTIONS") return new Response("ok",{headers:cors});
  if (req.method!=="POST") return new Response(JSON.stringify({ok:false,error:"Method not allowed"}),{status:405,headers:cors});
  const started=new Date().toISOString(); let runId:string|null=null; let sourceId:string|null=null;
  try {
    const {data:source,error:sourceError}=await admin.from("data_sources").select("id,last_success_at,last_attempt_at").eq("name","OpenStreetMap Overpass API").single();
    if(sourceError||!source) throw new Error("Fonte OpenStreetMap não cadastrada.");
    sourceId=source.id;
    if(source.last_success_at && Date.now()-new Date(source.last_success_at).getTime()<6*86400000)
      return new Response(JSON.stringify({ok:true,skipped:true,reason:"Coleta semanal já concluída."}),{status:200,headers:cors});
    if(source.last_attempt_at && Date.now()-new Date(source.last_attempt_at).getTime()<24*3600000)
      return new Response(JSON.stringify({ok:true,skipped:true,reason:"Tentativa realizada nas últimas 24 horas."}),{status:200,headers:cors});
    await admin.from("data_sources").update({last_attempt_at:started}).eq("id",source.id);
    const {data:municipality,error:munError}=await admin.from("municipalities").select("id").eq("ibge_code",MUNICIPAL_CODE).single();
    if(munError||!municipality) throw new Error("Município IBGE 2504009 não cadastrado.");
    const {data:run,error:runError}=await admin.from("collection_runs").insert({source_id:source.id,status:"running",started_at:started}).select("id").single();
    if(runError) throw runError; runId=run.id;

    const boundaryUrl=new URL(PB_GEO_QUERY);
    boundaryUrl.search=new URLSearchParams({where:`cod_municipio='${MUNICIPAL_CODE}'`,outFields:"cod_municipio,nm_municipio,sigla_uf",returnGeometry:"true",outSR:"4326",geometryPrecision:"5",maxAllowableOffset:"0.001",f:"geojson"}).toString();
    const boundaryResponse=await fetch(boundaryUrl,{headers:{"User-Agent":"RadarImobiliarioPB/1.0"} ,signal:AbortSignal.timeout(75000)});
    if(!boundaryResponse.ok) throw new Error(`PBGeo HTTP ${boundaryResponse.status}`);
    const boundary=await boundaryResponse.json();
    const feature=boundary.features?.find((x:any)=>x.properties?.cod_municipio===MUNICIPAL_CODE);
    if(!feature) throw new Error("PBGeo não localizou o polígono do código IBGE 2504009.");
    const rings=ringsFromGeoJSON(feature.geometry);
    const polys=rings.filter((ring:any)=>Array.isArray(ring)&&ring.length>=4).map((ring:any)=>ring.map((c:number[])=>`${c[1]} ${c[0]}`).join(" "));
    if(!polys.length) throw new Error("Polígono municipal sem anel externo utilizável.");
    const query=makeOverpassQuery(polys);
    const overpass=await fetch("https://overpass-api.de/api/interpreter",{method:"POST",headers:{"Content-Type":"application/x-www-form-urlencoded","User-Agent":"RadarImobiliarioPB/1.0 (municipal POI enrichment)"},body:new URLSearchParams({data:query}),signal:AbortSignal.timeout(120000)});
    if(!overpass.ok) throw new Error(`Overpass HTTP ${overpass.status}`);
    const payload=await overpass.json(); const elements=Array.isArray(payload.elements)?payload.elements:[];
    if(!elements.length) throw new Error("Overpass retornou zero elementos; execução não será marcada como sucesso.");
    const {data:categories,error:catError}=await admin.from("poi_categories").select("id,category,subcategory");
    if(catError) throw catError;
    const categoryMap=new Map((categories??[]).map((c:any)=>[`${c.category}|${c.subcategory}`,c.id]));
    const records:any[]=[]; const seen=new Set<string>();
    for(const el of elements){
      const tags=el.tags??{}; const name=tags.name??tags["name:pt"]??tags.brand;
      const point=el.type==="node"?{lat:el.lat,lon:el.lon}:el.center;
      if(!name||!point||typeof point.lat!=="number"||typeof point.lon!=="number") continue;
      const cls=classify(tags); if(!cls) continue;
      const categoryId=categoryMap.get(`${cls[0]}|${cls[1]}`); if(!categoryId) continue;
      const externalId=`${el.type}/${el.id}`; if(seen.has(externalId)) continue; seen.add(externalId);
      records.push({municipality_id:municipality.id,category_id:categoryId,name,address:[tags["addr:street"],tags["addr:housenumber"],tags["addr:suburb"]].filter(Boolean).join(", ")||null,latitude:point.lat,longitude:point.lon,phone:tags.phone??tags["contact:phone"]??null,website_url:tags.website??tags["contact:website"]??null,opening_hours:tags.opening_hours?{raw:tags.opening_hours}:null,external_source:"openstreetmap",external_id:externalId,attributes:tags,last_verified_at:new Date().toISOString(),updated_at:new Date().toISOString()});
    }
    if(!records.length) throw new Error(`Foram encontrados ${elements.length} elementos OSM, mas nenhum corresponde às categorias cadastradas; nenhum sucesso foi registrado.`);
    let upserted=0;
    for(let i=0;i<records.length;i+=200){
      const batch=records.slice(i,i+200);
      const {error}=await admin.from("points_of_interest").upsert(batch,{onConflict:"external_source,external_id"});
      if(error) throw error; upserted+=batch.length;
    }
    await admin.from("collection_runs").update({status:"success",finished_at:new Date().toISOString(),records_seen:elements.length,records_inserted:upserted,records_updated:0,records_unchanged:0,metrics:{municipality:"Campina Grande",ibge_code:MUNICIPAL_CODE,osm_elements:elements.length,poi_upserted:upserted,boundary_source:"PBGeo Paraíba"}}).eq("id",runId);
    await admin.from("data_sources").update({last_success_at:new Date().toISOString(),last_attempt_at:new Date().toISOString()}).eq("id",source.id);
    return new Response(JSON.stringify({ok:true,municipality:"Campina Grande",boundary:"PBGeo",osm_elements:elements.length,poi_upserted:upserted,run_id:runId}),{status:200,headers:cors});
  } catch(error) {
    if(sourceId) await admin.from("data_sources").update({last_attempt_at:new Date().toISOString()}).eq("id",sourceId);
    if(runId) await admin.from("collection_runs").update({status:"failed",finished_at:new Date().toISOString(),error_summary:String(error)}).eq("id",runId);
    return new Response(JSON.stringify({ok:false,error:String(error)}),{status:500,headers:cors});
  }
});
