import { createClient } from "npm:@supabase/supabase-js@2";
import * as pdfjsLib from "npm:pdfjs-dist@4.10.38/legacy/build/pdf.mjs";
const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Content-Type":"application/json"};
const admin=createClient(Deno.env.get("SUPABASE_URL")!,Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,{auth:{persistSession:false}});
async function sha256(value:string){const b=await crypto.subtle.digest("SHA-256",new TextEncoder().encode(value));return Array.from(new Uint8Array(b)).map(x=>x.toString(16).padStart(2,"0")).join("");}
Deno.serve(async(req:Request)=>{
 if(req.method==="OPTIONS")return new Response("ok",{headers:cors});
 if(req.method!=="POST")return new Response(JSON.stringify({ok:false,error:"Method not allowed"}),{status:405,headers:cors});
 const body=await req.json().catch(()=>({}));
 const force=body?.force===true;
 try{
  const now=new Date();
  const {data:source,error:sourceError}=await admin.from("data_sources").select("id,name,base_url,last_success_at,last_attempt_at").eq("name","CEHAP-PB - Homologações de empreendimentos 2026").single();
  if(sourceError||!source)throw sourceError??new Error("CEHAP source missing");
  if(!force&&source.last_success_at&&Date.now()-new Date(source.last_success_at).getTime()<24*3600000)return new Response(JSON.stringify({ok:true,skipped:"success cooldown"}),{headers:cors});
  if(!force&&source.last_attempt_at&&Date.now()-new Date(source.last_attempt_at).getTime()<12*3600000)return new Response(JSON.stringify({ok:true,skipped:"attempt cooldown"}),{headers:cors});
  await admin.from("data_sources").update({last_attempt_at:now.toISOString()}).eq("id",source.id);
  const {data:run,error:runError}=await admin.from("collection_runs").insert({source_id:source.id,status:"running",started_at:now.toISOString()}).select("id").single();
  if(runError)throw runError;
  try{
   const response=await fetch(source.base_url,{headers:{"User-Agent":"RadarImobiliarioPB/1.0 (public CEHAP document indexing)","Accept":"application/pdf"},signal:AbortSignal.timeout(30000)});
   if(!response.ok)throw new Error("PDF HTTP "+response.status);
   const bytes=new Uint8Array(await response.arrayBuffer());
   const pdf=await (pdfjsLib as any).getDocument({data:bytes,useWorkerFetch:false,isEvalSupported:false,disableFontFace:true}).promise;
   const pages:string[]=[];
   for(let pageNo=1;pageNo<=pdf.numPages;pageNo++){
    const page=await pdf.getPage(pageNo);
    const content=await page.getTextContent();
    pages.push(content.items.map((item:any)=>item.str??"").join(" "));
   }
   const fullText=pages.join("\n");
   if(!/Campina Grande/i.test(fullText))throw new Error("Documento carregado, mas sem ocorrência de Campina Grande.");
   const hash=await sha256(fullText);
   const normalized=(value:string)=>value.normalize("NFD").replace(/[\u0300-\u036f]/g,"").toLowerCase().replace(/[^a-z0-9\s]/g," ").replace(/\blet\s+s\b/g,"lets").replace(/\s+/g," ").trim();
   const searchableText=normalized(fullText);
   const {data:candidates,error:candidateError}=await admin.from("discovery_candidates").select("id,candidate_name,external_key,raw_claims").eq("source_id",source.id).neq("review_status","rejected");
   if(candidateError)throw candidateError;
   let matches=0,updated=0,unmatched:string[]=[];
   for(const candidate of (candidates??[])){
    const name=normalized(candidate.candidate_name);
    const idx=searchableText.indexOf(name);
    if(idx<0){unmatched.push(candidate.candidate_name);continue;}
    matches++;
    const excerpt=searchableText.slice(Math.max(0,idx-900),Math.min(searchableText.length,idx+2200));
    const rawClaims={...(candidate.raw_claims??{}),cehap_document_url:source.base_url,cehap_document_hash:hash,cehap_page_count:pdf.numPages,cehap_excerpt:excerpt,cehap_observed_at:now.toISOString(),cehap_document_match:true};
    const {error:updateError}=await admin.from("discovery_candidates").update({raw_claims:rawClaims}).eq("id",candidate.id);
    if(updateError)throw updateError;
    await admin.from("evidence_records").update({is_current:false}).eq("candidate_id",candidate.id).eq("source_id",source.id).eq("field_name","cehap_homologation").eq("is_current",true);
    const {error:evidenceError}=await admin.from("evidence_records").insert({source_id:source.id,candidate_id:candidate.id,field_name:"cehap_homologation",field_value:{candidate_name:candidate.candidate_name,document_url:source.base_url,document_hash:hash,page_count:pdf.numPages,excerpt},source_url:source.base_url,confidence:95,observed_at:now.toISOString(),is_current:true});
    if(evidenceError)throw evidenceError;
    const ext="cehap:"+candidate.external_key;
    const {data:existing}=await admin.from("source_records").select("id").eq("source_id",source.id).eq("external_id",ext).maybeSingle();
    const payload={candidate_name:candidate.candidate_name,document_url:source.base_url,document_hash:hash,page_count:pdf.numPages,excerpt,observed_at:now.toISOString()};
    if(existing)await admin.from("source_records").update({candidate_id:candidate.id,entity_type:"development_candidate",source_url:source.base_url,payload,payload_hash:hash,last_seen_at:now.toISOString(),last_changed_at:now.toISOString()}).eq("id",existing.id);
    else await admin.from("source_records").insert({source_id:source.id,external_id:ext,entity_type:"development_candidate",candidate_id:candidate.id,source_url:source.base_url,payload,payload_hash:hash,first_seen_at:now.toISOString(),last_seen_at:now.toISOString(),last_changed_at:now.toISOString()});
    updated++;
   }
   if(matches===0)throw new Error("Nenhum empreendimento candidato foi localizado no PDF CEHAP.");

   await admin.from("collection_runs").update({status:"success",finished_at:new Date().toISOString(),records_seen:matches,records_inserted:updated,records_updated:0,metrics:{page_count:pdf.numPages,bytes:bytes.length,sha256:hash,campina_grande_matches:matches}}).eq("id",run.id);
   await admin.from("data_sources").update({last_success_at:new Date().toISOString(),last_attempt_at:new Date().toISOString()}).eq("id",source.id);
   return new Response(JSON.stringify({ok:true,pages:pdf.numPages,matches,updated,sha256:hash}),{headers:cors});
  }catch(err){
   await admin.from("collection_runs").update({status:"failed",finished_at:new Date().toISOString(),error_summary:String(err)}).eq("id",run.id);
   return new Response(JSON.stringify({ok:false,error:String(err)}),{status:502,headers:cors});
  }
 }catch(err){return new Response(JSON.stringify({ok:false,error:String(err)}),{status:500,headers:cors});}
});
