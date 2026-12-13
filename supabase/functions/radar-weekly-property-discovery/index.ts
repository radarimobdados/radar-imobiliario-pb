import { createClient } from "npm:@supabase/supabase-js@2";

const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Content-Type":"application/json"};
const supabaseUrl=Deno.env.get("SUPABASE_URL")!;
const serviceRoleKey=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const admin=createClient(supabaseUrl,serviceRoleKey,{auth:{persistSession:false}});
const SOURCE_TYPES=["developer_official_site","partner_catalog","real_estate_listing_portal","broker_listing_catalog","broker_listing","business_registry","business_directory"];
const BLACKLIST=new Set(["empreendimentos","conheca nossos empreendimentos","conheça nossos empreendimentos","todos os imoveis","todos os imóveis","pre lancamentos","pré-lançamentos","lancamentos","lançamentos","em construcao","em construção","pronto para morar","ver mais imoveis","ver mais imóveis","institucional","contato","blog","home","menu","fale conosco","saiba mais"]);
function cleanHtml(value:string):string {
 return value.replace(/<script[\s\S]*?<\/script>/gi," ").replace(/<style[\s\S]*?<\/style>/gi," ").replace(/<[^>]+>/g," ").replace(/&nbsp;|&#160;/gi," ").replace(/&#0*38;|&#x26;/gi,"&").replace(/&amp;/gi,"&").replace(/&quot;/gi,'"').replace(/&#39;|&apos;/gi,"'").replace(/&lt;/gi,"<").replace(/&gt;/gi,">").replace(/\s+/g," ").trim();
}
function slug(value:string):string {
 return value.normalize("NFD").replace(/[\u0300-\u036f]/g,"").toLowerCase().replace(/[^a-z0-9]+/g,"-").replace(/^-|-$/g,"").slice(0,100);
}
async function sha256(value:string):Promise<string>{
 const bytes=new TextEncoder().encode(value);
 const digest=await crypto.subtle.digest("SHA-256",bytes);
 return Array.from(new Uint8Array(digest)).map(x=>x.toString(16).padStart(2,"0")).join("");
}
function extractHeadings(html:string):string[]{
 const found=[...html.matchAll(/<h[23][^>]*>([\s\S]*?)<\/h[23]>/gi)].map(m=>cleanHtml(m[1]));
 return [...new Set(found)].filter(x=>x.length>=4&&!BLACKLIST.has(x.toLowerCase())&&x.length<=120).slice(0,80);
}
function isProjectHeading(value:string):boolean {
 return /(residencial|residence|resort|flats|home|club|park|inspire|eleve|life|sunflower|recanto|harmony|uniq|trend|gerson|mandriani|leidson|n[oó]z|space|heron|village|skyville|sierra|concept|prestige|vitta|alpha|mirante|zuhaus|uni\s*501|campina\s+residence|vibe|jardins)/i.test(value);
}
Deno.serve(async(req:Request)=>{
 if(req.method==="OPTIONS") return new Response("ok",{headers:cors});
 if(req.method!=="POST") return new Response(JSON.stringify({ok:false,error:"Method not allowed"}),{status:405,headers:cors});
 const now=new Date().toISOString();
 try{
  const {data:sources,error}=await admin.from("data_sources").select("id,name,source_type,base_url,configuration,last_success_at,last_attempt_at").in("source_type",SOURCE_TYPES).eq("enabled",true).not("base_url","is",null);
  if(error) throw error;
  const results:any[]=[];
  for(const source of (sources??[])){
   if(source.last_success_at&&Date.now()-new Date(source.last_success_at).getTime()<24*3600000){results.push({source:source.name,skipped:"weekly cooldown"});continue;}
   if(source.last_attempt_at&&Date.now()-new Date(source.last_attempt_at).getTime()<12*3600000){results.push({source:source.name,skipped:"attempt cooldown"});continue;}
   await admin.from("data_sources").update({last_attempt_at:now}).eq("id",source.id);
   const {data:run,error:runError}=await admin.from("collection_runs").insert({source_id:source.id,status:"running",started_at:now}).select("id").single();
   if(runError){results.push({source:source.name,error:String(runError)});continue;}
   try{
    const response=await fetch(source.base_url,{headers:{"User-Agent":"RadarImobiliarioPB/1.0 (public-source-indexer)","Accept":"text/html,application/xhtml+xml,application/pdf;q=0.9,*/*;q=0.8"},signal:AbortSignal.timeout(15000),redirect:"follow"});
    if(!response.ok) throw new Error(`HTTP ${response.status}`);
    const contentType=response.headers.get("content-type")??"";
    if(contentType.includes("pdf")) throw new Error("PDF detectado; coletor HTML não tenta interpretar documentos PDF.");
    const html=await response.text();
    const title=cleanHtml((html.match(/<title[^>]*>([\s\S]*?)<\/title>/i)??[])[1]??source.name);
    const textContent=cleanHtml(html).slice(0,12000);
    const headings=["business_registry","business_directory"].includes(source.source_type)?[]:extractHeadings(html);
    const projectHeadings=headings.filter(isProjectHeading);
    const hash=await sha256(html);
    const payload={source_name:source.name,source_url:source.base_url,fetched_at:new Date().toISOString(),http_status:response.status,content_type:contentType,title,text_excerpt:textContent,headings,html_length:html.length,sha256:hash};
    const {data:existing}=await admin.from("source_records").select("id,payload_hash,first_seen_at,last_changed_at").eq("source_id",source.id).eq("external_id","weekly-page-snapshot").maybeSingle();
    if(existing){
      await admin.from("source_records").update({payload,payload_hash:hash,last_seen_at:new Date().toISOString(),last_changed_at:existing.payload_hash===hash?existing.last_changed_at:new Date().toISOString(),source_url:source.base_url}).eq("id",existing.id);
    }else{
      await admin.from("source_records").insert({source_id:source.id,external_id:"weekly-page-snapshot",entity_type:"source_page_snapshot",source_url:source.base_url,payload,payload_hash:hash});
    }
    let candidatesInserted=0,candidatesSeen=0;
    for(const heading of projectHeadings){
      const key=`heading:${slug(heading)}`;
      let {data:prior}=await admin.from("discovery_candidates").select("id,proposed_developer").eq("source_id",source.id).eq("external_key",key).maybeSingle();
      if(!prior){const {data:nameMatch}=await admin.from("discovery_candidates").select("id,proposed_developer").eq("source_id",source.id).eq("candidate_name",heading).limit(1).maybeSingle();prior=nameMatch;}
      if(prior){
        await admin.from("discovery_candidates").update({last_seen_at:new Date().toISOString(),proposed_developer:prior.proposed_developer??source.configuration?.developer??null,raw_claims:{discovered_heading:heading,page_title:title,page_hash:hash,source_url:source.base_url,discovery_method:"weekly_html_heading"}}).eq("id",prior.id);
        candidatesSeen++;
      }else{
        const {error:insertError}=await admin.from("discovery_candidates").insert({municipality_id:(await admin.from("municipalities").select("id").eq("ibge_code","2504009").single()).data.id,source_id:source.id,external_key:key,candidate_name:heading,proposed_developer:source.configuration?.developer??null,source_url:source.base_url,review_status:"needs_validation",confidence:source.source_type==="developer_official_site"?65:35,raw_claims:{discovered_heading:heading,page_title:title,page_hash:hash,source_url:source.base_url,discovery_method:"weekly_html_heading"}});
        if(!insertError)candidatesInserted++;
      }
    }
    await admin.from("collection_runs").update({status:"success",finished_at:new Date().toISOString(),records_seen:headings.length+1,records_inserted:candidatesInserted,records_updated:candidatesSeen,records_unchanged:existing&&existing.payload_hash===hash?1:0,metrics:{source_name:source.name,http_status:response.status,content_type:contentType,html_length:html.length,headings:headings.length,candidates_inserted:candidatesInserted,candidates_seen:candidatesSeen,sha256:hash}}).eq("id",run.id);
    await admin.from("data_sources").update({last_success_at:new Date().toISOString(),last_attempt_at:new Date().toISOString()}).eq("id",source.id);
    results.push({source:source.name,status:"success",headings:headings.length,candidates_inserted:candidatesInserted,candidates_seen:candidatesSeen,changed:!existing||existing.payload_hash!==hash});
   }catch(err){
    await admin.from("collection_runs").update({status:"failed",finished_at:new Date().toISOString(),error_summary:String(err)}).eq("id",run.id);
    results.push({source:source.name,status:"failed",error:String(err)});
   }
  }
  const successes=results.filter(x=>x.status==="success").length;
  return new Response(JSON.stringify({ok:successes>0,processed:results.length,successes,results}),{status:successes>0?200:502,headers:cors});
 }catch(err){return new Response(JSON.stringify({ok:false,error:String(err)}),{status:500,headers:cors});}
});
