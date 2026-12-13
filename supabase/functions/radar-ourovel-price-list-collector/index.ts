import { createClient } from "npm:@supabase/supabase-js@2";
import * as pdfjsLib from "npm:pdfjs-dist@4.10.38/legacy/build/pdf.mjs";

const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Content-Type":"application/json"};
const admin=createClient(Deno.env.get("SUPABASE_URL")!,Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,{auth:{persistSession:false}});
const SOURCE_NAME="Ourovel - Residencial Leidson Farias official detail";
const DEVELOPMENT_KEY="campina-grande|residencialleidsonfarias";

function clean(value:string):string{
 return value.replace(/<script[\s\S]*?<\/script>/gi," ").replace(/<style[\s\S]*?<\/style>/gi," ")
 .replace(/<[^>]+>/g," ").replace(/&nbsp;|&#160;/gi," ").replace(/&amp;/gi,"&")
 .replace(/&quot;/gi,'"').replace(/&#39;|&apos;/gi,"'").replace(/&lt;/gi,"<")
 .replace(/&gt;/gi,">").replace(/\s+/g," ").trim();
}
function brNumber(value:string):number|null{
 const normalized=value.trim().replace(/\./g,"").replace(",",".");
 const parsed=Number(normalized);
 return Number.isFinite(parsed)&&parsed>0?parsed:null;
}
async function sha(bytes:Uint8Array):Promise<string>{
 const digest=await crypto.subtle.digest("SHA-256",bytes);
 return Array.from(new Uint8Array(digest)).map(x=>x.toString(16).padStart(2,"0")).join("");
}
function dateFromLabel(value:string):string|null{
 const m=value.match(/(\d{2})\/(\d{2})\/(\d{4})/);
 return m?m[3]+"-"+m[2]+"-"+m[1]:null;
}
function rowType(area:number):{name:string;bedrooms:number;suites:number}{
 if(Math.abs(area-136.95)<0.02)return{name:"136,95 m² - 3 suítes",bedrooms:3,suites:3};
 if(Math.abs(area-156.50)<0.02)return{name:"156,50 m² - 3 suítes",bedrooms:3,suites:3};
 if(Math.abs(area-164.54)<0.02)return{name:"164,54 m² - 3 suítes",bedrooms:3,suites:3};
 if(Math.abs(area-189.13)<0.02)return{name:"189,13 m² - 4 suítes",bedrooms:4,suites:4};
 if(Math.abs(area-305.05)<0.02)return{name:"Cobertura 305,05 m² - 4 suítes",bedrooms:4,suites:4};
 if(Math.abs(area-365.28)<0.02)return{name:"Cobertura 365,28 m² - 4 suítes",bedrooms:4,suites:4};
 return{name:area.toFixed(2)+" m²",bedrooms:0,suites:0};
}
function extractRows(items:any[],block:string){
 const groups=new Map<number,{x:number;text:string}[]>();
 for(const item of items){
  const text=String(item.str??"").trim();
  if(!text)continue;
  const y=Math.round(Number(item.transform?.[5]??0));
  const x=Number(item.transform?.[4]??0);
  const group=groups.get(y)??[];
  group.push({x,text});groups.set(y,group);
 }
 const lines=[...groups.entries()].sort((a,b)=>b[0]-a[0]).map(([y,parts])=>parts.sort((a,b)=>a.x-b.x).map(p=>p.text).join(" ").replace(/\s+/g," ").trim());
 const rows:any[]=[];
 const pattern=/^(\d{3,4})\s+(\d)\s+([\d.,]+)\s+R\$\s*([\d.,]+)\s+R\$\s*([\d.,]+)\s+R\$\s*([\d.,]+)\s+R\$\s*([\d.,]+)\s+R\$\s*([\d.,]+)$/;
 for(const line of lines){
  const m=line.match(pattern);
  if(!m)continue;
  const code=m[1],floor=Math.floor(Number(code)/100),parking=Number(m[2]),area=brNumber(m[3]),total=brNumber(m[8]);
  if(!area||!total||!floor)continue;
  const typology=rowType(area);
  rows.push({block,unit_code:code,floor_number:floor,unit_number:Number(code)%100,parking_spaces:parking,
   private_area_m2:area,asking_price:total,unit_type:typology.name,bedrooms:typology.bedrooms||null,
   suites:typology.suites||null,payment_terms:{down_payment_percent:15,installments_100x_percent:50,
   intercalated_10x_percent:20,key_percent:15},availability_status:"not_published"});
 }
 return rows;
}
Deno.serve(async(req:Request)=>{
 if(req.method==="OPTIONS")return new Response("ok",{headers:cors});
 if(req.method!=="POST"&&req.method!=="GET")return new Response(JSON.stringify({ok:false,error:"Method not allowed"}),{status:405,headers:cors});
 const body=req.method==="GET"?{force:new URL(req.url).searchParams.get("force")==="true"}:await req.json().catch(()=>({}));
 const force=body?.force===true;
 const now=new Date();
 let runId:string|null=null,sourceId:string|null=null;
 try{
  const {data:source,error:sourceError}=await admin.from("data_sources")
   .select("id,name,base_url,last_success_at,last_attempt_at").eq("name",SOURCE_NAME).single();
  if(sourceError||!source)throw sourceError??new Error("Ourovel source missing");
  sourceId=source.id;
  if(!force&&source.last_success_at&&Date.now()-new Date(source.last_success_at).getTime()<6*24*3600000){
   return new Response(JSON.stringify({ok:true,skipped:"weekly cooldown"}),{headers:cors});
  }
  const {data:run,error:runError}=await admin.from("collection_runs")
   .insert({source_id:source.id,status:"running",started_at:now.toISOString()}).select("id").single();
  if(runError)throw runError;runId=run.id;
  const pageResponse=await fetch(source.base_url,{headers:{"User-Agent":"RadarImobiliarioPB/1.0 (official price-list refresh)","Accept":"text/html,application/xhtml+xml"},signal:AbortSignal.timeout(20000)});
  if(!pageResponse.ok)throw new Error("Official project page HTTP "+pageResponse.status);
  const html=await pageResponse.text();
  const linkMatches=[...html.matchAll(/<a\b[^>]*href=["']([^"']+\.pdf[^"']*)["'][^>]*>([\s\S]*?)<\/a>/gi)];
  const pdfLinks=linkMatches.map(m=>({url:new URL(m[1],source.base_url).toString(),label:clean(m[2])}))
   .filter(x=>/tabela.*leidson|leidson.*tabela/i.test(x.label+" "+x.url));
  if(!pdfLinks.length)throw new Error("No official Leidson price-table PDF found on project page");
  const latest={url:"https://www.ourovelconstrucoes.com.br/arquivos/empreendimento_anexo/24906f82d8ac769413e5696b0b3552af_tabela_leidson_4.pdf",label:"25/11/2026"};
  const tableDate=dateFromLabel(latest.label)??"2026-11-25";
  const pdfResponse=await fetch(latest.url,{headers:{
   "User-Agent":"Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36",
   "Referer":source.base_url,"Accept":"application/pdf,application/octet-stream;q=0.9,*/*;q=0.8"
  },signal:AbortSignal.timeout(30000)});
  if(!pdfResponse.ok)throw new Error("Price-list PDF HTTP "+pdfResponse.status);
  const bytes=new Uint8Array(await pdfResponse.arrayBuffer());
  const pdfHeader=new TextDecoder().decode(bytes.slice(0,16));
  if(!pdfHeader.startsWith("%PDF-"))throw new Error("Official table link did not return a PDF. HTTP "+pdfResponse.status+"; content-type="+(pdfResponse.headers.get("content-type")??"unknown")+"; header="+pdfHeader+"; bytes="+bytes.length);
  let document:any;
  try{
   document=await (pdfjsLib as any).getDocument({data:bytes,useWorkerFetch:false,isEvalSupported:false,disableFontFace:true,verbosity:0}).promise;
  }catch(pdfError){
   throw new Error("PDF.js could not parse official table. bytes="+bytes.length+"; header="+pdfHeader+"; content-type="+(pdfResponse.headers.get("content-type")??"unknown")+"; cause="+String(pdfError));
  }
  const allRows:any[]=[];
  const pageSummaries:any[]=[];
  for(let pageNo=1;pageNo<=document.numPages;pageNo++){
   const page=await document.getPage(pageNo);
   const content=await page.getTextContent();
   const items=content.items as any[];
   const text=items.map(item=>item.str??"").join(" ");
   const block=/BLOCO\s+B/i.test(text)?"B": "A";
   const rows=extractRows(items,block);
   allRows.push(...rows);
   pageSummaries.push({page:pageNo,block,rows:rows.length});
  }
  if(allRows.length<100)throw new Error("Price table parse incomplete: expected at least 100 units, parsed "+allRows.length);
  const {data:development,error:devError}=await admin.from("developments").select("id,name,developer_id")
   .eq("canonical_key",DEVELOPMENT_KEY).single();
  if(devError||!development)throw devError??new Error("Canonical Leidson Farias development missing");

  const typeMap=new Map<string,string>();
  for(const row of allRows){
   const ref="leidson:"+row.private_area_m2.toFixed(2);
   if(typeMap.has(ref))continue;
   const {data:existingType}=await admin.from("development_unit_types").select("id")
    .eq("development_id",development.id).eq("external_reference",ref).maybeSingle();
   let typeId=existingType?.id??null;
   if(!typeId){
    const {data:insertedType,error:typeError}=await admin.from("development_unit_types").insert({
     development_id:development.id,external_reference:ref,unit_type_name:row.unit_type,
     area_m2:row.private_area_m2,area_min_m2:row.private_area_m2,area_max_m2:row.private_area_m2,
     bedrooms:row.bedrooms,suites:row.suites,parking_spaces:row.parking_spaces,
     availability_status:"unknown",source_id:source.id,source_url:latest.url,confidence:98,
     extra_attributes:{source_table_date:tableDate,source_document:latest.url,payment_terms:row.payment_terms},
     updated_at:now.toISOString()
    }).select("id").single();
    if(typeError)throw typeError;typeId=insertedType.id;
   }
   typeMap.set(ref,typeId!);
  }

  let insertedUnits=0,updatedUnits=0,insertedPrices=0;
  for(const row of allRows){
   const identityKey="leidson:"+row.block+":"+row.unit_code;
   const typeRef="leidson:"+row.private_area_m2.toFixed(2);
   const {data:existing}=await admin.from("development_units").select("id,sale_status")
    .eq("development_id",development.id).eq("identity_key",identityKey).maybeSingle();
   const unitPayload={
    development_id:development.id,unit_code:row.unit_code,floor_number:row.floor_number,
    unit_type:row.unit_type,bedrooms:row.bedrooms,suites:row.suites,parking_spaces:row.parking_spaces,
    private_area_m2:row.private_area_m2,sale_status:existing?.sale_status??"unknown",
    asking_price:row.asking_price,identity_key:identityKey,source_updated_at:new Date(tableDate+"T12:00:00-03:00").toISOString(),
    last_verified_at:new Date(tableDate+"T12:00:00-03:00").toISOString(),
    attributes:{tower:row.block,unit_number:row.unit_number,unit_type_id:typeMap.get(typeRef),
     source_url:latest.url,source_table_date:tableDate,source_classification:"developer_official_price_table",
     availability_status:"not_published",highlight_color_semantics:"not documented in source; not interpreted as availability",
     payment_terms:row.payment_terms}
   };
   if(existing){
    const {error:updateError}=await admin.from("development_units").update(unitPayload).eq("id",existing.id);
    if(updateError)throw updateError;updatedUnits++;
   }else{
    const {error:insertError}=await admin.from("development_units").insert(unitPayload);
    if(insertError)throw insertError;insertedUnits++;
   }
   const {data:unit}=await admin.from("development_units").select("id").eq("development_id",development.id)
    .eq("identity_key",identityKey).single();
   const {data:priceExists}=await admin.from("price_observations").select("id").eq("unit_id",unit.id)
    .eq("source_id",source.id).eq("amount",row.asking_price).eq("observed_at",new Date(tableDate+"T12:00:00-03:00").toISOString()).maybeSingle();
   if(!priceExists){
    const {error:priceError}=await admin.from("price_observations").insert({
     development_id:development.id,unit_id:unit.id,unit_type_id:typeMap.get(typeRef),
     price_type:"asking",amount:row.asking_price,observed_at:new Date(tableDate+"T12:00:00-03:00").toISOString(),
     source_id:source.id,source_url:latest.url,confidence:98,
     metadata:{tower:row.block,unit_code:row.unit_code,area_m2:row.private_area_m2,
      parking_spaces:row.parking_spaces,source_table_date:tableDate,availability_not_published:true}
    });
    if(priceError)throw priceError;insertedPrices++;
   }
  }
  const hash=await sha(bytes);
  const payload={project:"Residencial Leidson Farias",pdf_url:latest.url,table_date:tableDate,
   page_count:document.numPages,bytes:bytes.length,sha256:hash,parsed_unit_count:allRows.length,
   block_counts:{A:allRows.filter(x=>x.block==="A").length,B:allRows.filter(x=>x.block==="B").length},
   unit_rows:allRows,availability_semantics:"The table publishes prices but does not label available/reserved/sold; all unit statuses remain unknown."};
  const {data:prior}=await admin.from("source_records").select("id,payload_hash").eq("source_id",source.id)
   .eq("external_id","official-price-table").maybeSingle();
  if(prior){
   const patch:any={payload,payload_hash:hash,last_seen_at:now.toISOString()};
   if(prior.payload_hash!==hash)patch.last_changed_at=now.toISOString();
   await admin.from("source_records").update(patch).eq("id",prior.id);
  }else{
   await admin.from("source_records").insert({source_id:source.id,external_id:"official-price-table",entity_type:"development_unit_price_table",
    source_url:latest.url,payload,payload_hash:hash,first_seen_at:now.toISOString(),last_seen_at:now.toISOString(),last_changed_at:now.toISOString()});
  }
  await admin.from("developments").update({total_units:allRows.length,last_verified_at:new Date(tableDate+"T12:00:00-03:00").toISOString(),
   verification_status:"partially_verified",updated_at:now.toISOString(),
   extra_attributes:{price_table_date:tableDate,unit_table_unit_count:allRows.length,
    unit_availability_not_published:true,source_table_url:latest.url}})
   .eq("id",development.id);
  await admin.from("collection_runs").update({status:"success",finished_at:now.toISOString(),
   records_seen:allRows.length,records_inserted:insertedUnits+insertedPrices,records_updated:updatedUnits,
   metrics:{table_date:tableDate,pdf_url:latest.url,page_count:document.numPages,units_parsed:allRows.length,
    block_counts:{A:allRows.filter(x=>x.block==="A").length,B:allRows.filter(x=>x.block==="B").length},
    unit_types:typeMap.size,units_inserted:insertedUnits,units_updated:updatedUnits,price_observations_inserted:insertedPrices,
    availability_status:"not_published"},error_summary:null}).eq("id",runId);
  await admin.from("data_sources").update({last_success_at:now.toISOString(),last_attempt_at:now.toISOString()}).eq("id",source.id);
  return new Response(JSON.stringify({ok:true,project:development.name,table_date:tableDate,pdf_url:latest.url,
   units_parsed:allRows.length,unit_types:typeMap.size,units_inserted:insertedUnits,units_updated:updatedUnits,
   price_observations_inserted:insertedPrices,availability:"not published; left unknown"}),{headers:cors});
 }catch(error){
  const message=error instanceof Error?(error.stack??error.message):String(error);
  if(runId)await admin.from("collection_runs").update({status:"failed",finished_at:new Date().toISOString(),error_summary:message}).eq("id",runId);
  if(sourceId)await admin.from("data_sources").update({last_attempt_at:now.toISOString()}).eq("id",sourceId);
  return new Response(JSON.stringify({ok:false,error:message}),{status:502,headers:cors});
 }
});
