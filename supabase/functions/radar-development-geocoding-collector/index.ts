import { createClient } from "npm:@supabase/supabase-js@2";
const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Content-Type":"application/json"};
const admin=createClient(Deno.env.get("SUPABASE_URL")!,Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,{auth:{persistSession:false}});
const sleep=(ms:number)=>new Promise(resolve=>setTimeout(resolve,ms));
function normalize(v:string){return v.normalize("NFD").replace(/[\u0300-\u036f]/g,"").toLowerCase();}
Deno.serve(async(req:Request)=>{
 if(req.method==="OPTIONS")return new Response("ok",{headers:cors});
 if(req.method!=="POST")return new Response(JSON.stringify({ok:false,error:"Method not allowed"}),{status:405,headers:cors});
 const body=await req.json().catch(()=>({}));
 const force=body?.force===true;
 const limit=Math.max(1,Math.min(10,Number(body?.limit)||10));
 const now=new Date();
 let runId:string|null=null,sourceId:string|null=null;
 try{
  const {data:source,error:sourceError}=await admin.from("data_sources").select("id,name,last_success_at,last_attempt_at,enabled")
   .eq("name","Nominatim - OpenStreetMap Geocoding").single();
  if(sourceError||!source)throw sourceError??new Error("Nominatim source missing");
  sourceId=source.id;
  if(!source.enabled)throw new Error("Nominatim source is disabled");
  if(!force&&source.last_success_at&&Date.now()-new Date(source.last_success_at).getTime()<6*24*3600000){
   return new Response(JSON.stringify({ok:true,skipped:"weekly cooldown"}),{headers:cors});
  }
  const {data:run,error:runError}=await admin.from("collection_runs").insert({source_id:source.id,status:"running",started_at:now.toISOString()}).select("id").single();
  if(runError)throw runError;runId=run.id;
  const {data:municipality,error:munError}=await admin.from("municipalities").select("id").eq("ibge_code","2504009").single();
  if(munError||!municipality)throw munError??new Error("Campina Grande municipality missing");
  const {data:developments,error:devError}=await admin.from("developments").select("id,name,address,neighborhood,extra_attributes")
   .eq("municipality_id",municipality.id).is("latitude",null).is("longitude",null).not("address","is",null)
   .order("updated_at",{ascending:true}).limit(100);
  if(devError)throw devError;
  const eligible=(developments??[]).filter((d:any)=>{
   const address=String(d.address??"");
   const hasStreet=/\b(rua|avenida|av\.|travessa|alameda|rodovia|estrada)\b/i.test(address);
   const hasNumber=/(?:,|\s)\d{1,5}(?:\s|,|$)/.test(address);
   const lastAttempt=d.extra_attributes?.geocoding?.attempted_at;
   const recentAttempt=lastAttempt&&Date.now()-new Date(lastAttempt).getTime()<30*24*3600000;
   return hasStreet&&hasNumber&&!recentAttempt;
  }).slice(0,limit);
  const results:any[]=[];
  for(let i=0;i<eligible.length;i++){
   const d=eligible[i];
   if(i>0)await sleep(1100);
   const query=[d.address,d.neighborhood,"Campina Grande","Paraíba","Brazil"].filter(Boolean).join(", ");
   const url=new URL("https://nominatim.openstreetmap.org/search");
   url.searchParams.set("format","jsonv2");url.searchParams.set("addressdetails","1");
   url.searchParams.set("limit","1");url.searchParams.set("countrycodes","br");url.searchParams.set("q",query);
   try{
    const response=await fetch(url.toString(),{headers:{
     "User-Agent":"RadarImobiliarioPB/1.0 (+https://github.com/radarimobdados/radar-imobiliario-pb)",
     "Accept":"application/json","Accept-Language":"pt-BR,pt;q=0.9,en;q=0.5"
    },signal:AbortSignal.timeout(15000)});
    if(!response.ok)throw new Error("Nominatim HTTP "+response.status);
    const rows=await response.json();
    const result=Array.isArray(rows)?rows[0]:null;
    if(!result){
     const attrs={...(d.extra_attributes??{}),geocoding:{attempted_at:now.toISOString(),status:"no_match",query,provider:"Nominatim"}};
     await admin.from("developments").update({extra_attributes:attrs,updated_at:new Date().toISOString()}).eq("id",d.id);
     results.push({development:d.name,status:"no_match"});continue;
    }
    const lat=Number(result.lat),lon=Number(result.lon);
    const display=String(result.display_name??"");
    const addr=result.address??{};
    const city=normalize(String(addr.city??addr.town??addr.municipality??addr.village??""));
    const state=normalize(String(addr.state??""));
    const displayNorm=normalize(display);
    const inCampina=(city.includes("campina grande")&&state.includes("paraiba"))||
     (displayNorm.includes("campina grande")&&displayNorm.includes("paraiba"));
    if(!Number.isFinite(lat)||!Number.isFinite(lon)||!inCampina||lat> -7.10||lat< -7.45||lon> -35.65||lon< -36.20){
     const attrs={...(d.extra_attributes??{}),geocoding:{attempted_at:now.toISOString(),status:"rejected_outside_municipality",query,display_name:display,provider:"Nominatim"}};
     await admin.from("developments").update({extra_attributes:attrs,updated_at:new Date().toISOString()}).eq("id",d.id);
     results.push({development:d.name,status:"rejected_outside_municipality",display_name:display});continue;
    }
    const addressType=String(result.addresstype??result.type??"unknown");
    const exact=["house","building","entrance"].includes(addressType);
    const accuracy=exact?"house_or_building":"street_level";
    const confidence=exact?92:78;
    const {data:updated,error:updateError}=await admin.rpc("radar_set_development_geocode",{
     p_development_id:d.id,p_latitude:lat,p_longitude:lon,p_accuracy:accuracy,p_confidence:confidence,
     p_display_name:display,p_source_id:source.id,p_source_url:url.toString(),p_osm_type:result.osm_type??null,
     p_osm_id:result.osm_id??null,p_observed_at:now.toISOString()
    });
    if(updateError)throw updateError;
    results.push({development:d.name,status:updated?"geocoded":"not_updated",latitude:lat,longitude:lon,accuracy,confidence,display_name:display});
   }catch(error){
    results.push({development:d.name,status:"failed",error:error instanceof Error?error.message:String(error)});
   }
  }
  const successes=results.filter(x=>x.status==="geocoded").length;
  const failures=results.filter(x=>x.status==="failed").length;
  const status=failures===0?"success":"failed";
  const finished=new Date().toISOString();
  await admin.from("collection_runs").update({status,finished_at:finished,records_seen:eligible.length,
   records_inserted:successes,records_rejected:results.filter(x=>x.status==="no_match"||x.status==="rejected_outside_municipality").length,
   error_summary:failures?JSON.stringify(results.filter(x=>x.status==="failed")):null,
   metrics:{municipality:"Campina Grande",provider:"Nominatim",rate_limit_ms:1100,results}}).eq("id",runId);
  await admin.from("data_sources").update({last_success_at:failures?source.last_success_at:finished,last_attempt_at:finished}).eq("id",source.id);
  return new Response(JSON.stringify({ok:failures===0,processed:results.length,geocoded:successes,failures,results}),{status:failures?207:200,headers:cors});
 }catch(error){
  const message=error instanceof Error?(error.stack??error.message):String(error);
  if(runId)await admin.from("collection_runs").update({status:"failed",finished_at:new Date().toISOString(),error_summary:message}).eq("id",runId);
  if(sourceId)await admin.from("data_sources").update({last_attempt_at:new Date().toISOString()}).eq("id",sourceId);
  return new Response(JSON.stringify({ok:false,error:message}),{status:502,headers:cors});
 }
});
