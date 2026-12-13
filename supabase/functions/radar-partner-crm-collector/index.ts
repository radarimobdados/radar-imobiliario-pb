import { createClient } from "npm:@supabase/supabase-js@2";

const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Content-Type":"application/json"};
const admin=createClient(Deno.env.get("SUPABASE_URL")!,Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,{auth:{persistSession:false}});
function clean(value:string):string{
 return value.replace(/<script[\s\S]*?<\/script>/gi," ").replace(/<style[\s\S]*?<\/style>/gi," ")
 .replace(/<[^>]+>/g," ").replace(/&nbsp;|&#160;/gi," ").replace(/&amp;/gi,"&")
 .replace(/&quot;/gi,'"').replace(/&#39;|&apos;/gi,"'").replace(/&lt;/gi,"<")
 .replace(/&gt;/gi,">").replace(/\s+/g," ").trim();
}
function money(value:string):number|null{
 const cleaned=value.replace(/[^0-9,.-]/g,"");
 let normalized=cleaned;
 if(cleaned.includes(",")&&cleaned.includes(".")){
  normalized=cleaned.lastIndexOf(".")>cleaned.lastIndexOf(",")?cleaned.replace(/,/g,""):cleaned.replace(/\./g,"").replace(",",".");
 }else if(cleaned.includes(",")){
  normalized=cleaned.replace(",",".");
 }
 const parsed=Number(normalized);
 return Number.isFinite(parsed)&&parsed>0?parsed:null;
}
function decimalNumber(value:string):number|null{
 const parsed=Number(value.trim().replace(",","."));
 return Number.isFinite(parsed)&&parsed>0?parsed:null;
}
function match(text:string,pattern:RegExp):string|null{
 const result=text.match(pattern);return result?.[1]??null;
}
async function sha(value:string):Promise<string>{
 const bytes=new TextEncoder().encode(value);
 const digest=await crypto.subtle.digest("SHA-256",bytes);
 return Array.from(new Uint8Array(digest)).map(x=>x.toString(16).padStart(2,"0")).join("");
}
Deno.serve(async(req:Request)=>{
 if(req.method==="OPTIONS")return new Response("ok",{headers:cors});
 if(req.method!=="POST")return new Response(JSON.stringify({ok:false,error:"Method not allowed"}),{status:405,headers:cors});
 const body=await req.json().catch(()=>({}));
 const force=body?.force===true;
 const now=new Date();
 const results:any[]=[];
 try{
  const {data:sources,error}=await admin.from("data_sources").select("id,name,base_url,configuration,last_success_at,last_attempt_at")
   .eq("enabled",true).eq("source_type","partner_catalog").ilike("base_url","%app.reaisystems.com.br%");
  if(error)throw error;
  for(const source of sources??[]){
   if(!force&&source.last_success_at&&Date.now()-new Date(source.last_success_at).getTime()<6*24*3600000){
    results.push({source:source.name,skipped:"weekly cooldown"});continue;
   }
   const {data:run,error:runError}=await admin.from("collection_runs")
    .insert({source_id:source.id,status:"running",started_at:now.toISOString()}).select("id").single();
   if(runError){results.push({source:source.name,error:String(runError)});continue;}
   try{
    const response=await fetch(source.base_url,{headers:{"User-Agent":"RadarImobiliarioPB/1.0 (partner catalog refresh)","Accept":"text/html,application/xhtml+xml"},signal:AbortSignal.timeout(20000),redirect:"follow"});
    if(!response.ok)throw new Error("HTTP "+response.status);
    const html=await response.text();
    const text=clean(html);
    const projectName=source.configuration?.project;
    if(!projectName)throw new Error("Source configuration.project is required");
    const {data:development,error:devError}=await admin.from("developments").select("id,name,sales_status,construction_stage")
     .eq("name",projectName).maybeSingle();
    if(devError)throw devError;
    if(!development)throw new Error("Canonical development not found: "+projectName);

    const availabilityText=match(text,/Disponibilidade\s*:\s*(VENDER|VENDA|UNIDADES DISPON[IÍ]VEIS|ESGOTADO|INDISPON[IÍ]VEL)/i);
    const statusText=match(text,/Situa[cç][aã]o do Empreendimento\s*:\s*([^.;]+)/i);
    const crmDate=source.configuration?.price_table_date??match(text,/(?:Atualizada em|Atualizado em)\s*:\s*(\d{4}-\d{2}-\d{2})/i);
    const observedAt=crmDate?new Date(crmDate+"T12:00:00-03:00").toISOString():now.toISOString();
    const priceText=match(text,/A partir de\\s*:?\\s*(?:R\\$|\\$)?\\s*([\\d.,]+)/i);
    const price=priceText?money(priceText):null;
    const areaText=match(text,/Área Privativa\s*:\s*([\d.,]+)\s*m²/i);
    const area=areaText?decimalNumber(areaText):null;
    const bedroomsText=match(text,/(\d+)\s*Quarto\(s\)/i);
    const bedrooms=bedroomsText?Number(bedroomsText):null;
    const bathroomsText=match(text,/(\d+)\s*WC Sociais/i);
    const bathrooms=bathroomsText?Number(bathroomsText):null;
    const parkingText=match(text,/(\d+)\s*vaga\(s\) de garagem/i);
    const parking=parkingText?Number(parkingText):null;
    const unitReference=source.configuration?.unit_reference??match(text,/Referência\s*:\s*([A-Z0-9_-]+)/i);
    const sourceIsCurrent=Date.now()-new Date(observedAt).getTime()<90*24*3600000;
    const available=availabilityText?.toUpperCase()==="VENDER"||/UNIDADES DISPON[IÍ]VEIS/i.test(statusText??"");
    const soldOut=/ESGOTADO|INDISPON[IÍ]VEL/i.test((availabilityText??"")+" "+(statusText??""));
    const payload={project_name:projectName,source_url:source.base_url,availability_text:availabilityText,status_text:statusText,
     price_text:priceText,price_brl:price,area_m2:area,bedrooms,bathrooms,parking,unit_reference:unitReference,
     crm_observed_at:observedAt,observed_at:now.toISOString(),text_excerpt:text.slice(0,16000),html_sha256:await sha(html)};
    const payloadHash=await sha(JSON.stringify(payload));
    const {data:prior}=await admin.from("source_records").select("id,payload_hash").eq("source_id",source.id)
     .eq("external_id","partner-crm-snapshot").maybeSingle();
    if(prior){
     const patch:any={payload,payload_hash:payloadHash,last_seen_at:now.toISOString()};
     if(prior.payload_hash!==payloadHash)patch.last_changed_at=now.toISOString();
     await admin.from("source_records").update(patch).eq("id",prior.id);
    }else{
     await admin.from("source_records").insert({source_id:source.id,external_id:"partner-crm-snapshot",entity_type:"partner_catalog_snapshot",
      source_url:source.base_url,payload,payload_hash:payloadHash,first_seen_at:now.toISOString(),last_seen_at:now.toISOString(),last_changed_at:now.toISOString()});
    }

    let unitTypeId:string|null=null;
    if(unitReference){
     const externalRef=projectName==="Mirante do Vale"?"mirante-do-vale:crm-43.77":
      projectName==="Vista Borborema"?"vista-borborema:apt53":String(unitReference).toLowerCase();
     const {data:unitType}=await admin.from("development_unit_types").select("id")
      .eq("development_id",development.id).eq("external_reference",externalRef).maybeSingle();
     unitTypeId=unitType?.id??null;
     if(unitTypeId&&area){
      await admin.from("development_unit_types").update({area_m2:area,area_min_m2:area,area_max_m2:area,
       bedrooms:bedrooms??undefined,bathrooms:bathrooms??undefined,parking_spaces:parking??undefined,
       source_id:source.id,source_url:source.base_url,confidence:95,updated_at:now.toISOString()}).eq("id",unitTypeId);
     }
    }
    let priceInserted=0,availabilityInserted=0;
    if(price&&sourceIsCurrent){
     const {data:existingPrice}=await admin.from("price_observations").select("id").eq("development_id",development.id)
      .eq("source_id",source.id).eq("amount",price).gte("observed_at",new Date(Date.now()-6*24*3600000).toISOString()).limit(1).maybeSingle();
     if(!existingPrice){
      const {error:priceError}=await admin.from("price_observations").insert({development_id:development.id,unit_type_id:unitTypeId,
       price_type:"advertised_from",amount:price,observed_at:observedAt,source_id:source.id,source_url:source.base_url,
       confidence:95,metadata:{source_classification:"developer_sales_crm",unit_reference:unitReference,availability_text:availabilityText}});
      if(priceError)throw priceError;priceInserted=1;
     }
    }
    if(available||soldOut){
     const availability=soldOut?"unknown":"available";
     const {data:existingAvailability}=await admin.from("availability_observations").select("id").eq("development_id",development.id)
      .eq("source_id",source.id).gte("observed_at",new Date(Date.now()-6*24*3600000).toISOString()).limit(1).maybeSingle();
     if(!existingAvailability){
      const {error:availabilityError}=await admin.from("availability_observations").insert({development_id:development.id,unit_type_id:unitTypeId,
       availability,observed_at:observedAt,source_id:source.id,source_url:source.base_url,confidence:95,
       metadata:{source_classification:"developer_sales_crm",status_text:statusText,availability_text:availabilityText}});
      if(availabilityError)throw availabilityError;availabilityInserted=1;
     }
    }
    if(sourceIsCurrent&&available){
     await admin.from("developments").update({sales_status:"available",last_verified_at:now.toISOString(),updated_at:now.toISOString()})
      .eq("id",development.id);
    }
    await admin.from("collection_runs").update({status:"success",finished_at:new Date().toISOString(),
     records_seen:1,records_inserted:priceInserted+availabilityInserted,records_updated:prior?1:0,
     metrics:{project:projectName,availability_text:availabilityText,status_text:statusText,price_brl:price,
      observed_at:observedAt,source_is_current:sourceIsCurrent,price_observations_inserted:priceInserted,
      availability_observations_inserted:availabilityInserted,unit_reference:unitReference,area_m2:area}})
     .eq("id",run.id);
    await admin.from("data_sources").update({last_success_at:now.toISOString(),last_attempt_at:now.toISOString()}).eq("id",source.id);
    results.push({source:source.name,project:projectName,status:"success",price,availability:available?"available":soldOut?"sold_out":null,
     observed_at:observedAt,price_observations_inserted:priceInserted,availability_observations_inserted:availabilityInserted});
   }catch(error){
    const message=error instanceof Error?(error.stack??error.message):String(error);
    await admin.from("collection_runs").update({status:"failed",finished_at:new Date().toISOString(),error_summary:message}).eq("id",run.id);
    results.push({source:source.name,status:"failed",error:message});
   }
  }
  const successes=results.filter(x=>x.status==="success").length;
  return new Response(JSON.stringify({ok:successes>0,processed:results.length,successes,results}),{status:successes>0?200:502,headers:cors});
 }catch(error){
  return new Response(JSON.stringify({ok:false,error:String(error)}),{status:500,headers:cors});
 }
});
