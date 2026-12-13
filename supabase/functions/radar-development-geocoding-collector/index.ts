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
   .eq("name","Photon - OpenStreetMap Geocoding").single();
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
  const {data:developments,error:devError}=await admin.from("developments").select("id,name,address,neighborhood,extra_attributes,primary_source_id")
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
   try{
    let result:any=null;
    let geocodeSourceId=source.id;
    let geocodeSourceUrl="";
    let provider="Photon";
    if(d.primary_source_id){
     const {data:primarySource}=await admin.from("data_sources").select("id,name,base_url")
      .eq("id",d.primary_source_id).maybeSingle();
     if(primarySource?.base_url){
      try{
       const pageResponse=await fetch(primarySource.base_url,{headers:{
        "User-Agent":"Mozilla/5.0 (compatible; RadarImobiliarioPB/1.0; +https://github.com/radarimobdados/radar-imobiliario-pb)",
        "Accept":"text/html,application/xhtml+xml"
       },signal:AbortSignal.timeout(12000)});
       if(pageResponse.ok){
        const html=await pageResponse.text();
        const patterns=[
         /!3d(-?\\d{1,2}\\.\\d+)!4d(-?\\d{1,3}\\.\\d+)/i,
         /(?:og:latitude|latitude|data-latitude|data-lat|\\blat)\\s*["']?\\s*[:=]\\s*["']?(-?\\d{1,2}\\.\\d+)[\\s\\S]{0,180}?(?:og:longitude|longitude|data-longitude|data-lng|\\blng|\\blon)\\s*["']?\\s*[:=]\\s*["']?(-?\\d{1,3}\\.\\d+)/i,
         /(?:q|query|center|ll)=(-?\\d{1,2}\\.\\d+)[,%20]+(-?\\d{1,3}\\.\\d+)/i,
         /geo:(-?\\d{1,2}\\.\\d+),(-?\\d{1,3}\\.\\d+)/i,
         /"latitude"\\s*:\\s*(-?\\d{1,2}\\.\\d+)[\\s\\S]{0,180}?"longitude"\\s*:\\s*(-?\\d{1,3}\\.\\d+)/i
        ];
        for(const pattern of patterns){
         const found=html.match(pattern);
         if(found){
          result={lat:found[1],lon:found[2],display_name:"Official map coordinates from "+primarySource.name,
           addresstype:"official_map_pin",osm_type:"official_project_page",osm_id:null,
           address:{city:"Campina Grande",state:"Paraíba"}};
          geocodeSourceId=primarySource.id;geocodeSourceUrl=primarySource.base_url;provider="official_project_page";
          break;
         }
        }
       }
      }catch(_){/* fall back to Photon if official page cannot be read */}
     }
    }
    let url:URL|null=null;
    if(!result){
     url=new URL("https://photon.komoot.io/api/");
     url.searchParams.set("lang","pt");url.searchParams.set("limit","1");
     url.searchParams.set("lat","-7.23");url.searchParams.set("lon","-35.88");url.searchParams.set("q",query);
     const response=await fetch(url.toString(),{headers:{
      "User-Agent":"RadarImobiliarioPB/1.0 (+https://github.com/radarimobdados/radar-imobiliario-pb)",
      "Accept":"application/geo+json,application/json"
     },signal:AbortSignal.timeout(15000)});
     if(!response.ok)throw new Error("Photon HTTP "+response.status);
     const geojson=await response.json();
     const feature=Array.isArray(geojson.features)?geojson.features[0]:null;
     if(feature){
      const coords=feature.geometry?.coordinates??[];
      const props=feature.properties??{};
      result={lat:coords[1],lon:coords[0],
       display_name:[props.name,props.housenumber,props.street,props.district,props.city,props.state,props.country].filter(Boolean).join(", "),
       addresstype:props.type??props.osm_key??"unknown",osm_type:props.osm_type??null,osm_id:props.osm_id??null,
       address:{city:props.city??props.locality??"",state:props.state??""}};
      geocodeSourceUrl=url.toString();
     }
    }
    if(!result){
     const attrs={...(d.extra_attributes??{}),geocoding:{attempted_at:now.toISOString(),status:"no_match",query,provider}};
     await admin.from("developments").update({extra_attributes:attrs,updated_at:new Date().toISOString()}).eq("id",d.id);
     results.push({development:d.name,status:"no_match",provider});continue;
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
    const accuracy=provider==="official_project_page"?"official_map_pin":exact?"house_or_building":"street_level";
    const confidence=provider==="official_project_page"?98:exact?92:78;
    const {data:updated,error:updateError}=await admin.rpc("radar_set_development_geocode",{
     p_development_id:d.id,p_latitude:lat,p_longitude:lon,p_accuracy:accuracy,p_confidence:confidence,
     p_display_name:display,p_source_id:geocodeSourceId,p_source_url:geocodeSourceUrl||url?.toString()||"",p_osm_type:result.osm_type??null,
     p_osm_id:result.osm_id??null,p_observed_at:now.toISOString()
    });
    if(updateError)throw updateError;
    results.push({development:d.name,status:updated?"geocoded":"not_updated",latitude:lat,longitude:lon,accuracy,confidence,provider,display_name:display});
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
