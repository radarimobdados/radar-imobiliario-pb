import { createClient } from "npm:@supabase/supabase-js@2";
const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Content-Type":"application/json"};
const admin=createClient(Deno.env.get("SUPABASE_URL")!,Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,{auth:{persistSession:false}});
function digits(v:string){return v.replace(/\D/g,"");}
function dateRF(v:any):string|null{
 if(!v)return null;
 const s=String(v);
 if(/^\d{8}$/.test(s))return s.slice(0,4)+"-"+s.slice(4,6)+"-"+s.slice(6,8);
 if(/^\d{4}-\d{2}-\d{2}/.test(s))return s.slice(0,10);
 return null;
}
function money(v:any):number|null{
 if(v===null||v===undefined||v==="")return null;
 const n=Number(String(v).replace(/\./g,"").replace(",","."));
 return Number.isFinite(n)?n:null;
}
async function delay(ms:number){await new Promise(r=>setTimeout(r,ms));}
Deno.serve(async(req:Request)=>{
 if(req.method==="OPTIONS")return new Response("ok",{headers:cors});
 if(req.method!=="POST")return new Response(JSON.stringify({ok:false,error:"Method not allowed"}),{status:405,headers:cors});
 const now=new Date();
 try{
  const body=await req.json().catch(()=>({}));
  const limit=Math.max(1,Math.min(Number(body.limit)||100,100));
  const force=body?.force===true;
  const {data:source,error:sourceError}=await admin.from("data_sources").select("id,name,last_success_at,last_attempt_at").eq("name","BrasilAPI - Consulta CNPJ (agregador público)").single();
  if(sourceError||!source)throw sourceError??new Error("BrasilAPI source missing");
  if(!force&&source.last_success_at&&Date.now()-new Date(source.last_success_at).getTime()<24*3600000)return new Response(JSON.stringify({ok:true,skipped:"success cooldown"}),{headers:cors});
  if(!force&&source.last_attempt_at&&Date.now()-new Date(source.last_attempt_at).getTime()<12*3600000)return new Response(JSON.stringify({ok:true,skipped:"attempt cooldown"}),{headers:cors});
  await admin.from("data_sources").update({last_attempt_at:now.toISOString()}).eq("id",source.id);
  const {data:developers,error:devError}=await admin.from("developers").select("id,cnpj,legal_name,trade_name,identity_key").not("cnpj","is",null).order("cnpj").limit(limit);
  if(devError)throw devError;
  const {data:run,error:runError}=await admin.from("collection_runs").insert({source_id:source.id,status:"running",started_at:now.toISOString()}).select("id").single();
  if(runError)throw runError;
  let successes=0,failures=0,inserted=0,updated=0;
  const results:any[]=[];
  const batchSize=3;
  for(let i=0;i<(developers??[]).length;i+=batchSize){
   const batch=(developers??[]).slice(i,i+batchSize);
   const batchResults=await Promise.all(batch.map(async(dev:any)=>{
    const cnpj=digits(dev.cnpj??"");
    if(cnpj.length!==14)return {developer:dev.trade_name??dev.legal_name,status:"skipped",error:"CNPJ não contém 14 dígitos."};
    const url="https://brasilapi.com.br/api/cnpj/v1/"+cnpj;
    try{
     const response=await fetch(url,{headers:{"User-Agent":"RadarImobiliarioPB/1.0 (public CNPJ data validation)","Accept":"application/json"},signal:AbortSignal.timeout(8000)});
     const rawText=await response.text(); let payload:any=null;try{payload=JSON.parse(rawText);}catch{payload={raw:rawText.slice(0,2000)};} const safePayload=payload&&typeof payload==="object"?Object.fromEntries(Object.entries(payload).filter(([key])=>key!=="qsa")):payload;
     if(!response.ok){
      await admin.from("cnpj_verifications").insert({developer_id:dev.id,source_id:source.id,cnpj:dev.cnpj,http_status:response.status,raw_payload:payload,error_message:payload?.message??("HTTP "+response.status),observed_at:new Date().toISOString()});
      return {developer:dev.trade_name??dev.legal_name,status:"failed",http_status:response.status,error:payload?.message??"Consulta temporariamente indisponível."};
     }
     const address={street:payload.logradouro??null,number:payload.numero??null,complement:payload.complemento??null,district:payload.bairro??null,city:payload.municipio??null,state:payload.uf??null,postal_code:payload.cep??null};
     const row={developer_id:dev.id,source_id:source.id,cnpj:dev.cnpj,http_status:200,legal_name:payload.razao_social??null,trade_name:payload.nome_fantasia??null,registration_status:payload.descricao_situacao_cadastral??null,registration_status_code:payload.situacao_cadastral===null||payload.situacao_cadastral===undefined?null:Number(payload.situacao_cadastral),registration_status_date:dateRF(payload.data_situacao_cadastral),cnae_primary_code:payload.cnae_fiscal?String(payload.cnae_fiscal):null,cnae_primary_description:payload.cnae_fiscal_descricao??null,registered_address:address,registered_phone:payload.ddd_telefone_1??payload.ddd_telefone_2??null,registered_email:payload.correio_eletronico??null,capital_social:money(payload.capital_social),raw_payload:safePayload,observed_at:new Date().toISOString()};
     const {error:insertError}=await admin.from("cnpj_verifications").insert(row);
     if(insertError)throw insertError;
     await admin.from("developers").update({legal_name:row.legal_name??dev.legal_name,registered_address:address,registered_phone:row.registered_phone,registered_email:row.registered_email,cnae_primary_code:row.cnae_primary_code,cnae_primary_description:row.cnae_primary_description,registration_status:row.registration_status,registration_status_code:row.registration_status_code,registration_status_date:row.registration_status_date,cnpj_verified_at:row.observed_at,cnpj_data_source_id:source.id}).eq("id",dev.id);
     const ext="cnpj:"+cnpj;
     const {data:sr}=await admin.from("source_records").select("id,first_seen_at").eq("source_id",source.id).eq("external_id",ext).maybeSingle();
     const snapshot={...row,developer_name:dev.trade_name,source_url:url};
     if(sr)await admin.from("source_records").update({developer_id:dev.id,entity_type:"developer",source_url:url,payload:snapshot,payload_hash:await crypto.subtle.digest("SHA-256",new TextEncoder().encode(JSON.stringify(payload))).then(b=>Array.from(new Uint8Array(b)).map(x=>x.toString(16).padStart(2,"0")).join("")),last_seen_at:row.observed_at,last_changed_at:row.observed_at}).eq("id",sr.id);
     else await admin.from("source_records").insert({source_id:source.id,external_id:ext,entity_type:"developer",developer_id:dev.id,source_url:url,payload:snapshot,payload_hash:await crypto.subtle.digest("SHA-256",new TextEncoder().encode(JSON.stringify(payload))).then(b=>Array.from(new Uint8Array(b)).map(x=>x.toString(16).padStart(2,"0")).join("")),first_seen_at:row.observed_at,last_seen_at:row.observed_at,last_changed_at:row.observed_at});
     await admin.from("evidence_records").update({is_current:false}).eq("developer_id",dev.id).eq("source_id",source.id).eq("field_name","cnpj_verification").eq("is_current",true);
     await admin.from("evidence_records").insert({source_id:source.id,developer_id:dev.id,field_name:"cnpj_verification",field_value:{cnpj:dev.cnpj,registration_status:row.registration_status,registration_status_code:row.registration_status_code,legal_name:row.legal_name,cnae_primary_code:row.cnae_primary_code,registered_address:address},source_url:url,confidence:85,observed_at:row.observed_at,is_current:true});
     return {developer:dev.trade_name??dev.legal_name,status:"success",registration_status:row.registration_status,cnae:row.cnae_primary_code};
    }catch(err){
     await admin.from("cnpj_verifications").insert({developer_id:dev.id,source_id:source.id,cnpj:dev.cnpj,http_status:0,error_message:String(err),observed_at:new Date().toISOString()});
     return {developer:dev.trade_name??dev.legal_name,status:"failed",error:String(err)};
    }
   }));
   for(const result of batchResults){results.push(result);if(result.status==="success"){successes++;inserted++;}else if(result.status==="failed")failures++;}
   if(i+batchSize<(developers??[]).length)await delay(1000);
  }
  const finishedAt=new Date().toISOString();
  await admin.from("collection_runs").update({status:successes>0?"success":"failed",finished_at:finishedAt,records_seen:developers?.length??0,records_inserted:inserted,records_updated:updated,error_summary:failures?failures+" consultas CNPJ falharam ou foram bloqueadas.":null,metrics:{successes,failures,processed:results.length,limit}}).eq("id",run.id);
  if(successes>0)await admin.from("data_sources").update({last_success_at:finishedAt,last_attempt_at:finishedAt}).eq("id",source.id);
  return new Response(JSON.stringify({ok:successes>0,processed:results.length,successes,failures,results}),{status:successes>0?200:502,headers:cors});
 }catch(err){return new Response(JSON.stringify({ok:false,error:String(err)}),{status:500,headers:cors});}
});
