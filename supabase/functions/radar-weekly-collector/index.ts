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
const IBGE_MUNICIPAL_MESH = "https://servicodados.ibge.gov.br/api/v3/malhas/municipios/2504009";

function decodeXml(value:string):string {
  return value.replace(/&amp;/g,"&").replace(/&quot;/g,'"').replace(/&apos;|&#39;/g,"'").replace(/&lt;/g,"<").replace(/&gt;/g,">").replace(/&#0*38;|&#x26;/gi,"&");
}
function parseOverpassXml(xml:string):any[] {
  const out:any[]=[];
  const re=/<(node|way|relation)\b([^>]*)>([\s\S]*?)<\/\1>|<(node|way|relation)\b([^>]*)\/>/gi;
  for(const m of xml.matchAll(re)){
    const type=m[1]??m[4], attrs=m[2]??m[5]??"", inner=m[3]??"";
    const attrMap:any={};
    for(const a of attrs.matchAll(/([\w:]+)="([^"]*)"/g)) attrMap[a[1]]=decodeXml(a[2]);
    const tags:any={};
    for(const t of inner.matchAll(/<tag\b([^>]*)\/?>/gi)){
      const ta:any={}; for(const a of t[1].matchAll(/([\w:]+)="([^"]*)"/g)) ta[a[1]]=decodeXml(a[2]);
      if(ta.k) tags[ta.k]=ta.v??"";
    }
    const centerMatch=inner.match(/<center\b([^>]*)\/?>/i);
    let center:any=undefined;
    if(centerMatch){const ca:any={};for(const a of centerMatch[1].matchAll(/([\w:]+)="([^"]*)"/g))ca[a[1]]=a[2];if(ca.lat&&ca.lon)center={lat:Number(ca.lat),lon:Number(ca.lon)};}
    const el:any={type,id:Number(attrMap.id),tags};
    if(type==="node"){el.lat=Number(attrMap.lat);el.lon=Number(attrMap.lon);}
    else if(center)el.center=center;
    if(el.id&&Object.keys(tags).length)out.push(el);
  }
  return out;
}
function classify(t: Record<string,string>): [string,string] | null {
  const a=t.amenity??"", s=t.shop??"", l=t.leisure??"", sp=t.sport??"", p=t.public_transport??"", tourism=t.tourism??"", office=t.office??"";
  if (["kindergarten","childcare"].includes(a)) return ["education","daycare"];
  if (["school","college","university"].includes(a)) return ["education",a==="school"?"school":"university"];
  if (a==="library") return ["education","library"];
  if (["hospital","clinic","doctors","dentist","pharmacy","veterinary"].includes(a)) return ["health",a==="doctors"?"clinic":a];
  if (s==="chemist") return ["health","pharmacy"];
  if (s==="optician") return ["health","clinic"];
  if (["supermarket","convenience","greengrocer","butcher","bakery"].includes(s)) return ["food",s==="supermarket"?"supermarket":"grocery"];
  if (a==="bank" || a==="atm") return ["finance","bank"];
  if (a==="police") return ["safety","police"];
  if (a==="fire_station") return ["safety","fire_station"];
  if (a==="place_of_worship") return ["religion","place_of_worship"];
  if (a==="bus_station" || p==="station") return ["transport","bus_station"];
  if (p==="platform" || p==="stop_position" || t.highway==="bus_stop") return ["transport","bus_stop"];
  if (a==="fuel") return ["transport","fuel"];
  if (a==="parking") return ["transport","parking"];
  if (a==="charging_station") return ["transport","ev_charging"];
  if (a==="taxi") return ["transport","taxi"];
  if (a==="bicycle_rental") return ["transport","bicycle_rental"];
  if (t.railway==="station") return ["transport","train_station"];
  if (a==="post_office") return ["services","post_office"];
  if (["community_centre","social_facility","townhall","courthouse","public_building"].includes(a) || office==="government") return ["services","public_service"];
  if (office==="estate_agent") return ["services","real_estate_agent"];
  if (office==="coworking") return ["services","coworking"];
  if (["lawyer","accountant","architect","insurance","financial"].includes(office)) return ["services","professional_service"];
  if (["hairdresser","beauty","laundry","dry_cleaning","tailor"].includes(s)) return ["services","personal_care"];
  if (["restaurant","fast_food","food_court"].includes(a)) return ["leisure","restaurant"];
  if (["cafe","bar","pub"].includes(a)) return ["leisure","cafe"];
  if (["cinema","theatre","museum","arts_centre"].includes(a) || ["museum","attraction","gallery","viewpoint"].includes(tourism)) return ["leisure","attraction"];
  if (a==="marketplace" || s==="mall") return ["shopping",s==="mall"?"mall":"retail"];
  if (["clothes","electronics","furniture","hardware","department_store","books","shoes","sports","mobile_phone","computer","florist","pet","pet_grooming","stationery","cosmetics","gift","toys","jewelry","bicycle","car","car_repair","kiosk","newsagent"].includes(s)) return ["shopping","retail"];
  if (l==="swimming_pool" || l==="water_park") return ["leisure","pool"];
  if (["park","playground","garden","recreation_ground","dog_park"].includes(l)) return ["leisure","park"];
  if (l==="fitness_centre" || sp==="fitness" || a==="gym") return ["fitness","gym"];
  if (["sports_centre","stadium","pitch"].includes(l) || ["soccer","tennis","swimming","basketball","volleyball","skateboard"].includes(sp)) return ["sports","sports_centre"];
  if (["hotel","guest_house","hostel"].includes(tourism)) return ["lodging","hotel"];
  return null;
}
function polygonsFromGeoJSON(g: any): number[][][][] {
  if (!g) throw new Error("IBGE não retornou geometria municipal.");
  if (g.type==="Polygon") return [g.coordinates];
  if (g.type==="MultiPolygon") return g.coordinates;
  throw new Error("Geometria municipal IBGE não é Polygon/MultiPolygon.");
}
function pointInRing(lon:number,lat:number,ring:number[][]):boolean {
  let inside=false;
  for(let i=0,j=ring.length-1;i<ring.length;j=i++){
    const xi=ring[i][0], yi=ring[i][1], xj=ring[j][0], yj=ring[j][1];
    const intersects=((yi>lat)!==(yj>lat)) && (lon < (xj-xi)*(lat-yi)/(yj-yi+Number.EPSILON)+xi);
    if(intersects) inside=!inside;
  }
  return inside;
}
function pointInMunicipality(lon:number,lat:number,polygons:number[][][][]):boolean {
  return polygons.some(poly=>pointInRing(lon,lat,poly[0]) && !poly.slice(1).some(hole=>pointInRing(lon,lat,hole)));
}
function boundsFromPolygons(polygons:number[][][][]) {
  const coords=polygons.flat(2);
  return {south:Math.min(...coords.map(c=>c[1])),west:Math.min(...coords.map(c=>c[0])),north:Math.max(...coords.map(c=>c[1])),east:Math.max(...coords.map(c=>c[0]))};
}
function makeOverpassQuery(b:any) {
  const filters = [
    'nwr["amenity"~"school|kindergarten|childcare|college|university|hospital|clinic|doctors|dentist|pharmacy|veterinary|bank|atm|police|fire_station|place_of_worship|bus_station|fuel|restaurant|fast_food|cafe|bar|pub|food_court|cinema|theatre|library|museum|arts_centre|marketplace|gym|post_office|parking|charging_station|taxi|bicycle_rental|community_centre|social_facility|townhall|courthouse"]',
    'nwr["shop"~"supermarket|convenience|greengrocer|butcher|bakery|mall|department_store|clothes|electronics|furniture|hardware|chemist|books|shoes|sports|optician|mobile_phone|computer|florist|pet|pet_grooming|stationery|cosmetics|gift|toys|jewelry|laundry|hairdresser|beauty|dry_cleaning|tailor|bicycle|car|car_repair|kiosk|newsagent"]',
    'nwr["leisure"~"park|playground|fitness_centre|sports_centre|stadium|pitch|swimming_pool|garden|recreation_ground|dog_park|water_park"]',
    'nwr["sport"~"fitness|soccer|tennis|swimming|basketball|volleyball|skateboard"]',
    'nwr["public_transport"~"station|platform|stop_position"]',
    'nwr["office"~"government|estate_agent|coworking|lawyer|accountant|architect|insurance|financial"]',
    'nwr["tourism"~"hotel|guest_house|hostel|museum|attraction|gallery|viewpoint"]',
    'nwr["highway"="bus_stop"]',
    'nwr["railway"="station"]'
  ];
  const clauses=filters.map(filter=>filter+"("+b.south+","+b.west+","+b.north+","+b.east+");").join("\n");
  return "[out:json][timeout:90];\n(\n"+clauses+"\n);\nout center tags;";
}
Deno.serve(async (req: Request) => {
  if (req.method==="OPTIONS") return new Response("ok",{headers:cors});
  if (req.method!=="POST") return new Response(JSON.stringify({ok:false,error:"Method not allowed"}),{status:405,headers:cors});
  const started=new Date().toISOString(); let runId:string|null=null; let sourceId:string|null=null;
  try {
    const {data:source,error:sourceError}=await admin.from("data_sources").select("id,enabled,last_success_at,last_attempt_at").eq("name","OpenStreetMap Overpass API").single();
    if(sourceError||!source) throw new Error("Fonte OpenStreetMap não cadastrada.");
    sourceId=source.id;
    if(source.enabled===false) return new Response(JSON.stringify({ok:false,skipped:true,reason:"Coleta suspensa por bloqueio permanente do provedor Overpass; não serão feitas novas chamadas."}),{status:410,headers:cors});
    if(source.last_success_at && Date.now()-new Date(source.last_success_at).getTime()<24*3600000)
      return new Response(JSON.stringify({ok:true,skipped:true,reason:"Coleta semanal já concluída."}),{status:200,headers:cors});
    if(source.last_attempt_at && Date.now()-new Date(source.last_attempt_at).getTime()<24*3600000)
      return new Response(JSON.stringify({ok:true,skipped:true,reason:"Tentativa realizada nas últimas 24 horas."}),{status:200,headers:cors});
    await admin.from("data_sources").update({last_attempt_at:started}).eq("id",source.id);
    const {data:municipality,error:munError}=await admin.from("municipalities").select("id").eq("ibge_code",MUNICIPAL_CODE).single();
    if(munError||!municipality) throw new Error("Município IBGE 2504009 não cadastrado.");
    const {data:run,error:runError}=await admin.from("collection_runs").insert({source_id:source.id,status:"running",started_at:started}).select("id").single();
    if(runError) throw runError; runId=run.id;

    const {data:boundarySource,error:boundarySourceError}=await admin.from("data_sources").select("id").eq("name","IBGE - Malha Municipal Digital API").single();
    if(boundarySourceError||!boundarySource) throw new Error("Fonte oficial IBGE não cadastrada.");
    const boundaryUrl=new URL(IBGE_MUNICIPAL_MESH);
    boundaryUrl.search=new URLSearchParams({formato:"application/vnd.geo+json",qualidade:"minima"}).toString();
    const boundaryResponse=await fetch(boundaryUrl,{headers:{"Accept":"application/vnd.geo+json","User-Agent":"RadarImobiliarioPB/1.0"},signal:AbortSignal.timeout(20000)});
    if(!boundaryResponse.ok) throw new Error(`IBGE malhas HTTP ${boundaryResponse.status}`);
    const boundary=await boundaryResponse.json();
    const feature=boundary.features?.find((x:any)=>String(x.properties?.codarea??x.properties?.CD_MUN??"")===MUNICIPAL_CODE) ?? boundary.features?.[0];
    if(!feature) throw new Error("IBGE não retornou a geometria do município 2504009.");
    const polygons=polygonsFromGeoJSON(feature.geometry);
    const bounds=boundsFromPolygons(polygons);
    if(!Number.isFinite(bounds.south)||!Number.isFinite(bounds.west)) throw new Error("Limite municipal IBGE inválido.");
    const boundaryRecord={municipality_id:municipality.id,source_id:boundarySource.id,boundary_geojson:feature.geometry,bbox:bounds,source_url:boundaryUrl.toString(),observed_at:new Date().toISOString(),updated_at:new Date().toISOString()};
    const {error:boundarySaveError}=await admin.from("municipality_boundaries").upsert(boundaryRecord,{onConflict:"municipality_id"});
    if(boundarySaveError) throw boundarySaveError;
    const query=makeOverpassQuery(bounds);
    let payload:any=null; const endpointDiagnostics:string[]=[];
    const overpassEndpoints=[
      {url:"https://overpass-api.de/api/interpreter",form:true},
      {url:"https://overpass.kumi.systems/api/interpreter",form:false},
      {url:"https://overpass.private.coffee/api/interpreter",form:false}
    ];
    for(const endpoint of overpassEndpoints){
      try{
        const response=await fetch(endpoint.url,{method:"POST",headers:{"Content-Type":endpoint.form?"application/x-www-form-urlencoded":"text/plain;charset=UTF-8","User-Agent":"RadarImobiliarioPB/1.0 (municipal POI enrichment)"},body:endpoint.form?new URLSearchParams({data:query}):query,signal:AbortSignal.timeout(35000)});
        if(!response.ok){endpointDiagnostics.push(endpoint.url + ": HTTP " + response.status);continue;}
        const body=await response.text(); let candidate:any;
        try{candidate=JSON.parse(body);}catch{candidate={elements:parseOverpassXml(body),remark:body.match(/<remark>([\s\S]*?)<\/remark>/i)?.[1]??null};}
        const found=Array.isArray(candidate.elements)?candidate.elements:[];
        if(found.length){payload=candidate;break;}
        endpointDiagnostics.push(endpoint.url + ": zero elements " + (candidate.remark??body.slice(0,120)));
      }catch(err){endpointDiagnostics.push(endpoint.url + ": " + String(err));}
    }
    if(!payload) throw new Error("Nenhum servidor Overpass retornou elementos. " + endpointDiagnostics.join(" | "));
    const elements=Array.isArray(payload.elements)?payload.elements:[];
    const {data:categories,error:catError}=await admin.from("poi_categories").select("id,category,subcategory");
    if(catError) throw catError;
    const categoryMap=new Map((categories??[]).map((c:any)=>[`${c.category}|${c.subcategory}`,c.id]));
    const records:any[]=[]; const seen=new Set<string>();
    for(const el of elements){
      const tags=el.tags??{}; const name=tags.name??tags["name:pt"]??tags.brand;
      const point=el.type==="node"?{lat:el.lat,lon:el.lon}:el.center;
      if(!name||!point||typeof point.lat!=="number"||typeof point.lon!=="number") continue;
      if(!pointInMunicipality(point.lon,point.lat,polygons)) continue;
      const cls=classify(tags); if(!cls) continue;
      const categoryId=categoryMap.get(`${cls[0]}|${cls[1]}`); if(!categoryId) continue;
      const externalId=`${el.type}/${el.id}`; if(seen.has(externalId)) continue; seen.add(externalId);
      records.push({municipality_id:municipality.id,category_id:categoryId,name,address:[tags["addr:street"],tags["addr:housenumber"],tags["addr:suburb"]].filter(Boolean).join(", ")||null,latitude:point.lat,longitude:point.lon,phone:tags.phone??tags["contact:phone"]??null,website_url:tags.website??tags["contact:website"]??null,opening_hours:tags.opening_hours?{raw:tags.opening_hours}:null,external_source:"openstreetmap",external_id:externalId,attributes:tags,last_verified_at:new Date().toISOString(),updated_at:new Date().toISOString()});
    }
    if(!records.length) throw new Error(`Overpass retornou ${elements.length} elementos; após filtro exato do polígono IBGE e categorias cadastradas restaram zero. Detalhe: ${payload.remark??"sem observação"}`);
    let upserted=0;
    for(let i=0;i<records.length;i+=200){
      const batch=records.slice(i,i+200);
      const {error}=await admin.from("points_of_interest").upsert(batch,{onConflict:"external_source,external_id"});
      if(error) throw error; upserted+=batch.length;
    }
    await admin.from("collection_runs").update({status:"success",finished_at:new Date().toISOString(),records_seen:elements.length,records_inserted:upserted,records_updated:0,records_unchanged:0,metrics:{municipality:"Campina Grande",ibge_code:MUNICIPAL_CODE,osm_elements:elements.length,poi_upserted:upserted,boundary_source:"IBGE Malha Municipal Digital",municipal_bbox:bounds,pois_inside_municipality:records.length}}).eq("id",runId);
    await admin.from("data_sources").update({last_success_at:new Date().toISOString(),last_attempt_at:new Date().toISOString()}).eq("id",source.id);
    return new Response(JSON.stringify({ok:true,municipality:"Campina Grande",boundary:"IBGE",osm_elements:elements.length,poi_upserted:upserted,run_id:runId}),{status:200,headers:cors});
  } catch(error) {
    if(sourceId) await admin.from("data_sources").update({last_attempt_at:new Date().toISOString()}).eq("id",sourceId);
    if(runId) await admin.from("collection_runs").update({status:"failed",finished_at:new Date().toISOString(),error_summary:String(error)}).eq("id",runId);
    return new Response(JSON.stringify({ok:false,error:String(error)}),{status:500,headers:cors});
  }
});
