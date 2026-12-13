import { createClient } from "npm:@supabase/supabase-js@2";
const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Content-Type":"application/json"};
const admin=createClient(Deno.env.get("SUPABASE_URL")!,Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,{auth:{persistSession:false}});
const sleep=(ms:number)=>new Promise(resolve=>setTimeout(resolve,ms));
function extractCoordinates(html:string):{lat:number;lon:number}|null{
 const patterns=[
  /!3d(-?\d{1,2}\.\d+)!4d(-?\d{1,3}\.\d+)/i,
  /!2d(-?\d{1,3}\.\d+)!3d(-?\d{1,2}\.\d+)/i,
  /@(-?\d{1,2}\.\d+),\s*(-?\d{1,3}\.\d+)/i,
  /(?:og:latitude|latitude|data-latitude|data-lat|\blat)\s*["']?\s*[:=]\s*["']?(-?\d{1,2}\.\d+)[\s\S]{0,180}?(?:og:longitude|longitude|data-longitude|data-lng|\blng|\blon)\s*["']?\s*[:=]\s*["']?(-?\d{1,3}\.\d+)/i,
  /(?:q|query|center|ll)=(-?\d{1,2}\.\d+)[,%20]+(-?\d{1,3}\.\d+)/i,
  /geo:(-?\d{1,2}\.\d+),(-?\d{1,3}\.\d+)/i,
  /"latitude"\s*:\s*(-?\d{1,2}\.\d+)[\s\S]{0,180}?"longitude"\s*:\s*(-?\d{1,3}\.\d+)/i,
  /"lat"\s*:\s*(-?\d{1,2}\.\d+)[\s\S]{0,180}?"lng"\s*:\s*(-?\d{1,3}\.\d+)/i
 ];
 for(const pattern of patterns){
  const m=html.match(pattern);
  if(m){
   const reversed=pattern.source.startsWith("!2d");
   const lat=Number(reversed?m[2]:m[1]),lon=Number(reversed?m[1]:m[2]);
   if(Number.isFinite(lat)&&Number.isFinite(lon)&&lat>=-7.45&&lat<=-7.10&&lon>=-36.20&&lon<=-35.65)return{lat,lon};
  }
 }
 return null;
}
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
   .eq("name","Official Map Embed Geocoding - Campina Grande").single();
  if(sourceError||!source)throw sourceError??new Error("Official map geocoding source missing");
  sourceId=source.id;
  if(!source.enabled)throw new Error("Official map geocoding source disabled");
  if(!force&&source.last_success_at&&Date.now()-new Date(source.last_success_at).getTime()<6*24*3600000){
   return new Response(JSON.stringify({ok:true,skipped:"weekly cooldown"}),{headers:cors});
  }
  const {data:run,error:runError}=await admin.from("collection_runs").insert({source_id:source.id,status:"running",started_at:now.toISOString()}).select("id").single();
  if(runError)throw runError;runId=run.id;
  const {data:municipality,error:munError}=await admin.from("municipalities").select("id").eq("ibge_code","2504009").single();
  if(munError||!municipality)throw munError??new Error("Campina Grande municipality missing");
  const {data:developments,error:devError}=await admin.from("developments").select("id,name,address,neighborhood,extra_attributes,primary_source_id")
   .eq("municipality_id",municipality.id).is("latitude",null).is("longitude",null).not("primary_source_id","is",null)
   .order("updated_at",{ascending:true}).limit(100);
  if(devError)throw devError;
  const eligible=(developments??[]).filter((d:any)=>{
   const geo=d.extra_attributes?.geocoding??{};
   if(!force&&geo.status==="source_gone")return false;
   const attempted=geo.attempted_at;
   return force||!attempted||Date.now()-new Date(attempted).getTime()>30*24*3600000;
  }).slice(0,limit);
  const results:any[]=[];
  for(let i=0;i<eligible.length;i++){
   const d=eligible[i];
   if(i>0)await sleep(1100);
   let primarySource:any=null;
   try{
    const {data:resolvedPrimarySource,error:primaryError}=await admin.from("data_sources").select("id,name,base_url")
     .eq("id",d.primary_source_id).maybeSingle();
    if(primaryError)throw primaryError;
    primarySource=resolvedPrimarySource;
    if(!primarySource?.base_url)throw new Error("Primary official source URL missing");
    const response=await fetch(primarySource.base_url,{headers:{
     "User-Agent":"Mozilla/5.0 (compatible; RadarImobiliarioPB/1.0; +https://github.com/radarimobdados/radar-imobiliario-pb)",
     "Accept":"text/html,application/xhtml+xml"
    },signal:AbortSignal.timeout(15000),redirect:"follow"});
    if(!response.ok)throw new Error("Official page HTTP "+response.status);
    const html=await response.text();
    const coordinates=extractCoordinates(html);
    if(!coordinates){
     const attrs={...(d.extra_attributes??{}),geocoding:{attempted_at:now.toISOString(),status:"no_official_map_coordinates",
      provider:"official_project_page_map_embed",source_url:primarySource.base_url}};
     await admin.from("developments").update({extra_attributes:attrs,updated_at:new Date().toISOString()}).eq("id",d.id);
     results.push({development:d.name,status:"no_official_map_coordinates",source:primarySource.name});continue;
    }
    const {data:updated,error:updateError}=await admin.rpc("radar_set_development_geocode",{
     p_development_id:d.id,p_latitude:coordinates.lat,p_longitude:coordinates.lon,p_accuracy:"official_map_pin",
     p_confidence:98,p_display_name:"Coordinates extracted from official project map: "+primarySource.name,
     p_source_id:primarySource.id,p_source_url:primarySource.base_url,p_osm_type:"official_project_page_map_embed",
     p_osm_id:null,p_observed_at:now.toISOString()
    });
    if(updateError)throw updateError;
    results.push({development:d.name,status:updated?"geocoded":"not_updated",latitude:coordinates.lat,longitude:coordinates.lon,source:primarySource.name});
   }catch(error){
    const message=error instanceof Error?error.message:String(error);
    if(message.includes("HTTP 410")){
     const attrs={...(d.extra_attributes??{}),geocoding:{attempted_at:now.toISOString(),status:"source_gone",
      provider:"official_project_page_map_embed",source_url:primarySource?.base_url??null,http_status:410}};
     await admin.from("developments").update({extra_attributes:attrs,updated_at:new Date().toISOString()}).eq("id",d.id);
     results.push({development:d.name,status:"source_gone",http_status:410});
    }else{
     results.push({development:d.name,status:"failed",error:message});
    }
   }
  }
  const geocoded=results.filter(x=>x.status==="geocoded").length;
  const failures=results.filter(x=>x.status==="failed").length;
  const finished=new Date().toISOString();
  const status=failures?"failed":"success";
  await admin.from("collection_runs").update({status,finished_at:finished,records_seen:eligible.length,
   records_inserted:geocoded,records_rejected:results.filter(x=>x.status==="no_official_map_coordinates").length,
   error_summary:failures?JSON.stringify(results.filter(x=>x.status==="failed")):null,
   metrics:{municipality:"Campina Grande",provider:"official_project_page_map_embed",rate_limit_ms:1100,results}}).eq("id",runId);
  await admin.from("data_sources").update({last_success_at:failures?source.last_success_at:finished,last_attempt_at:finished}).eq("id",source.id);
  await admin.from("collection_schedules").update({last_started_at:now.toISOString(),last_finished_at:finished,last_status:status,updated_at:finished})
   .eq("name","weekly_development_geocoding");
  return new Response(JSON.stringify({ok:failures===0,processed:results.length,geocoded,failures,results}),{status:failures?207:200,headers:cors});
 }catch(error){
  const message=error instanceof Error?(error.stack??error.message):String(error);
  if(runId)await admin.from("collection_runs").update({status:"failed",finished_at:new Date().toISOString(),error_summary:message}).eq("id",runId);
  if(sourceId)await admin.from("data_sources").update({last_attempt_at:new Date().toISOString()}).eq("id",sourceId);
  return new Response(JSON.stringify({ok:false,error:message}),{status:502,headers:cors});
 }
});
