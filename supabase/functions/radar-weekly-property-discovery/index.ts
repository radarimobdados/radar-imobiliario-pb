import { createClient } from "npm:@supabase/supabase-js@2";

const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Content-Type":"application/json"};
const supabaseUrl=Deno.env.get("SUPABASE_URL")!;
const serviceRoleKey=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const admin=createClient(supabaseUrl,serviceRoleKey,{auth:{persistSession:false}});
const SOURCE_TYPES=["developer_official_site","partner_catalog","real_estate_listing_portal","broker_listing_catalog","broker_listing","business_registry","business_directory","official_public_record"];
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
function cleanProjectHeading(value:string):string {
 let name=cleanHtml(value).trim();
 name=name.replace(/\s*[—–]\s*(?:seu novo|apartamento|casa|lançamento|imóvel|imovel)[\s\S]*$/i,"");
 name=name.replace(/^\s*lançamento\s+/i,"");
 name=name.replace(/^\s*apartamento\s+à\s+venda\s+no\s+[^-–—]+\s*[-–—]\s*/i,"");
 name=name.replace(/^\s*apartamento\s+no\s+[^\s]+\s+((?:residencial|residence|resort|club|park|home|village|mirante|inspire|eleve|life|trend|zuhaus|vibe|jardins|terras|aqua|alta)\b.*)$/i,"$1");
 name=name.replace(/,\s*(?:apartamentos?|casas?|studios?|flats?|lojas?|terrenos?|lotes?|com\s+\d+)[\s\S]*$/i,"");
 name=name.replace(/\s+com\s+\d+(?:\s*a\s*\d+)?\s*(?:quartos?|suítes?|m²|metros?)[\s\S]*$/i,"");
 return name.replace(/\s+/g," ").replace(/[,:;–—-]+$/g,"").trim();
}
function isProjectHeading(value:string):boolean {
 const genericListing=/^(apartamento|casa|im[oó]vel|flat|flats|terreno|sala|loja)\b/i.test(value)
  && !/(residencial|residence|resort|home|club|park|village|mirante|inspire|eleve|life|trend|zuhaus|vibe|jardins|terras|aqua|alta|alpha|vitta|skyville|sierra|concept|prestige|n[oó]z|heron|mandriani|leidson)/i.test(value);
 if(genericListing)return false;
 return /(residencial|residence|resort|flats|home|club|park|inspire|eleve|life|sunflower|recanto|harmony|uniq|trend|gerson|mandriani|leidson|n[oó]z|space|heron|village|skyville|sierra|concept|prestige|vitta|alpha|mirante|zuhaus|uni\s*501|campina\s+residence|vibe|jardins|terras|aqua)/i.test(value);
}
Deno.serve(async(req:Request)=>{
 if(req.method==="OPTIONS") return new Response("ok",{headers:cors});
 if(req.method!=="POST") return new Response(JSON.stringify({ok:false,error:"Method not allowed"}),{status:405,headers:cors});
 const body=await req.json().catch(()=>({}));
 const force=body?.force===true;
 const now=new Date().toISOString();
 try{
  const {data:sources,error}=await admin.from("data_sources").select("id,name,source_type,base_url,configuration,last_success_at,last_attempt_at").in("source_type",SOURCE_TYPES).eq("enabled",true).not("base_url","is",null);
  if(error) throw error;
  const results:any[]=[];
  for(const source of (sources??[])){
   if(!force&&source.last_success_at&&Date.now()-new Date(source.last_success_at).getTime()<24*3600000){results.push({source:source.name,skipped:"weekly cooldown"});continue;}
   if(!force&&source.last_attempt_at&&Date.now()-new Date(source.last_attempt_at).getTime()<12*3600000){results.push({source:source.name,skipped:"attempt cooldown"});continue;}
   const attemptCutoff=new Date(Date.now()-12*3600000).toISOString();
   const {data:claimedSource,error:claimError}=await admin.from("data_sources").update({last_attempt_at:now}).eq("id",source.id).or("last_attempt_at.is.null,last_attempt_at.lt."+attemptCutoff).select("id").maybeSingle();
   if(claimError)throw claimError;
   if(!claimedSource){results.push({source:source.name,skipped:"another collection run claimed this source"});continue;}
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
    const isKenloCatalog=source.base_url?.includes("portal.kenlo.com.br/imoveis/novos/campina-grande")===true;
    const headings=isKenloCatalog||["business_registry","business_directory"].includes(source.source_type)?[]:extractHeadings(html);
    const projectHeadings=headings.map(original=>({original,name:cleanProjectHeading(original)}))
      .filter(item=>item.name.length>=4&&isProjectHeading(item.name));
    const hash=await sha256(html);
    const payload={source_name:source.name,source_url:source.base_url,fetched_at:new Date().toISOString(),http_status:response.status,content_type:contentType,title,text_excerpt:textContent,headings,html_length:html.length,sha256:hash};
    const {data:existing}=await admin.from("source_records").select("id,payload_hash,first_seen_at,last_changed_at").eq("source_id",source.id).eq("external_id","weekly-page-snapshot").maybeSingle();
    if(existing){
      await admin.from("source_records").update({payload,payload_hash:hash,last_seen_at:new Date().toISOString(),last_changed_at:existing.payload_hash===hash?existing.last_changed_at:new Date().toISOString(),source_url:source.base_url}).eq("id",existing.id);
    }else{
      await admin.from("source_records").insert({source_id:source.id,external_id:"weekly-page-snapshot",entity_type:"source_page_snapshot",source_url:source.base_url,payload,payload_hash:hash});
    }
    let candidatesInserted=0,candidatesSeen=0;
    for(const item of projectHeadings){
      const heading=item.name;
      const key=`heading:${slug(heading)}`;
      let {data:prior}=await admin.from("discovery_candidates").select("id,proposed_developer,raw_claims").eq("source_id",source.id).eq("external_key",key).maybeSingle();
      if(!prior){const {data:nameMatch}=await admin.from("discovery_candidates").select("id,proposed_developer,raw_claims").eq("source_id",source.id).eq("candidate_name",heading).limit(1).maybeSingle();prior=nameMatch;}
      if(prior){
        await admin.from("discovery_candidates").update({candidate_name:heading,last_seen_at:new Date().toISOString(),proposed_developer:prior.proposed_developer??source.configuration?.developer??null,raw_claims:{...(prior.raw_claims??{}),discovered_heading:item.original,normalized_heading:heading,page_title:title,page_hash:hash,source_url:source.base_url,discovery_method:"weekly_html_heading"}}).eq("id",prior.id);
        candidatesSeen++;
      }else{
        const {data:municipality}=await admin.from("municipalities").select("id").eq("ibge_code","2504009").single();
        if(!municipality)throw new Error("Campina Grande municipality is not configured");
        const {error:insertError}=await admin.from("discovery_candidates").insert({municipality_id:municipality.id,source_id:source.id,external_key:key,candidate_name:heading,proposed_developer:source.configuration?.developer??null,source_url:source.base_url,review_status:"needs_validation",confidence:source.source_type==="official_public_record"?85:source.source_type==="developer_official_site"?65:35,raw_claims:{discovered_heading:item.original,normalized_heading:heading,page_title:title,page_hash:hash,source_url:source.base_url,discovery_method:"weekly_html_heading"}});
        if(!insertError)candidatesInserted++;
      }
    }
    let kenloCardsProcessed=0;
    let kenloPagesFetched=0,kenloPagesExpected=0,kenloTotalListings=0;
    let kenloPageIdCounts:{page:number;listing_ids:string[]}[]=[];
    const kenloPageFailures:string[]=[];
    if(source.base_url?.includes("portal.kenlo.com.br/imoveis/novos/campina-grande")){
      const listingIdRegex=/\b(\d{6,}-[A-Z0-9]{3,})\b/g;
      const statusRegex=/(Futuro lançamento|Breve lançamento|Pré-lançamento|Em construção|Em obras|Obras avançadas|Últimas unidades|Pronto para morar|Entrega imediata|Concluído|Concluída|Lançamento|Na planta|Pronto)\s*$/i;
      const totalRaw=(textContent.match(/Exibindo\s+([\d.]+)\s+Empreendimentos/i)??[])[1]??"0";
      kenloTotalListings=Number(totalRaw.replace(/\./g,""))||0;
      kenloPagesExpected=Math.max(1,Math.min(20,Math.ceil(kenloTotalListings/12)));
      const {data:municipality}=await admin.from("municipalities").select("id").eq("ibge_code","2504009").single();
      const pages:{page:number;text:string;hash:string;url:string;html:string}[]=[{page:1,text:textContent,hash,url:source.base_url,html}];
      kenloPagesFetched=1;
      for(let pageNo=2;pageNo<=kenloPagesExpected;pageNo++){
        const pageUrl=source.base_url+(source.base_url.includes("?")?"&":"?")+"pagina="+pageNo;
        try{
          const pageResponse=await fetch(pageUrl,{headers:{"User-Agent":"RadarImobiliarioPB/1.0 (new-development discovery)","Accept":"text/html,application/xhtml+xml"},signal:AbortSignal.timeout(10000),redirect:"follow"});
          if(!pageResponse.ok)throw new Error("HTTP "+pageResponse.status);
          const pageHtml=await pageResponse.text();
          const pageText=cleanHtml(pageHtml).slice(0,50000);
          const pageHash=await sha256(pageHtml);
          pages.push({page:pageNo,text:pageText,hash:pageHash,url:pageUrl,html:pageHtml});
          kenloPagesFetched++;
        }catch(pageError){kenloPageFailures.push("page "+pageNo+": "+String(pageError));}
      }
      for(const page of pages){
        const listingMatches=[...page.text.matchAll(listingIdRegex)];
        const pageListingIds=listingMatches.map((x:any)=>x[1]);
        kenloPageIdCounts.push({page:page.page,listing_ids:pageListingIds});
        const pagePayload={page_number:page.page,total_listings:kenloTotalListings,listing_ids:pageListingIds,text_excerpt:page.text.slice(0,14000),page_hash:page.hash,detail_links:[...page.html.matchAll(/<a\\b[^>]*href=(?:"([^"]+)"|'([^']+)'|([^\\s>]+))[^>]*>/gi)].map((x:any)=>x[1]??x[2]??x[3]).filter((h:string)=>/empreendimento|imovel/i.test(h)).slice(0,100)};
        const pagePayloadHash=await sha256(JSON.stringify(pagePayload));
        const pageExternalId="kenlo-page:"+page.page;
        const {data:priorPage}=await admin.from("source_records").select("id").eq("source_id",source.id).eq("external_id",pageExternalId).maybeSingle();
        if(priorPage)await admin.from("source_records").update({source_url:page.url,payload:pagePayload,payload_hash:pagePayloadHash,last_seen_at:new Date().toISOString(),last_changed_at:new Date().toISOString()}).eq("id",priorPage.id);
        else await admin.from("source_records").insert({source_id:source.id,external_id:pageExternalId,entity_type:"source_page_snapshot",source_url:page.url,payload:pagePayload,payload_hash:pagePayloadHash,first_seen_at:new Date().toISOString(),last_seen_at:new Date().toISOString(),last_changed_at:new Date().toISOString()});
        for(let cardIndex=0;cardIndex<listingMatches.length;cardIndex++){
          const card=listingMatches[cardIndex];
          const listingId=card[1];
          const idPosition=page.html.indexOf(listingId);
          const anchorStart=idPosition>=0?page.html.lastIndexOf("<a",idPosition):-1;
          const anchorEnd=idPosition>=0?page.html.indexOf(">",idPosition):-1;
          const anchorTag=anchorStart>=0&&anchorEnd>anchorStart?page.html.slice(anchorStart,anchorEnd+1):"";
          const hrefMatch=anchorTag.match(/href=(?:"([^"]+)"|'([^']+)'|([^\s>]+))/i);
          const detailHref=hrefMatch?.[1]??hrefMatch?.[2]??hrefMatch?.[3]??null;
          const detailUrl=detailHref?new URL(detailHref,page.url).toString():null;
          const detailUrlProbe=detailUrl?null:(idPosition>=0?page.html.slice(Math.max(0,idPosition-300),idPosition+300):null);
          const cardStart=(card.index??0)+card[0].length;
          const cardEnd=listingMatches[cardIndex+1]?.index??page.text.length;
          const cardText=page.text.slice(cardStart,cardEnd).split(/Ver mais|Explore imóveis|Filtros/i)[0].trim();
          if(cardText.length<8)continue;
          const before=page.text.slice(Math.max(0,(card.index??0)-120),card.index??0);
          const status=(before.match(statusRegex)??[])[1]??"Status não identificado";
          const typeMatch=cardText.match(/^(Apartamento(?:\s+garden|\s+duplex|\s+triplex)?|Casa|Studio|Flat|Loja|Terreno|Terrenos|Village|Sobrado|Cobertura|Sala|Lote|Bangalô)\s+/i);
          const propertyType=typeMatch?.[1]??null;
          const details=typeMatch?cardText.slice(typeMatch[0].length).trim():cardText;
          const nameMatch=details.match(/^(.+?)(?=,\s*(?:apartamentos?|casas?|studios?|flats?|lojas?|terrenos?|lotes?)\b|,\s*com\s+|,\s*\d|\s+Venda\b|\s+\d+(?:[.,]\d+)?\s*m²|$)/i);
          if(!nameMatch||!municipality)continue;
          const projectName=nameMatch[1].trim().replace(/\s+/g," ");
          const range=(pattern:string)=>{const m=details.match(pattern);return m?m.slice(1).map((x:string)=>Number(x.replace(",","."))):null;};
          const areaRanges=[...details.matchAll(/(\d+(?:[.,]\d+)?)\s*(?:a|até|-)\s*(\d+(?:[.,]\d+)?)\s*m²/gi)];
          const area=areaRanges.length?areaRanges[areaRanges.length-1].slice(1).map((x:string)=>Number(x.replace(",","."))):range(/(\d+(?:[.,]\d+)?)\s*m²/i);
          const bedrooms=range(/(\d+)\s*a\s*(\d+)\s+Quartos/i)??range(/(\d+)\s+Quartos/i);
          const suites=range(/(\d+)\s*a\s*(\d+)\s+Suítes/i)??range(/(\d+)\s+Suítes/i);
          const bathrooms=range(/(\d+)\s*a\s*(\d+)\s+Banheiros/i)??range(/(\d+)\s+Banheiros/i);
          const parking=range(/(\d+)\s*a\s*(\d+)\s+Vagas/i)??range(/(\d+)\s+Vagas/i);
          const priceMatch=details.match(/Venda\s+A partir de\s+R\$\s*([\d.]+)/i);
          const priceMin=priceMatch?Number(priceMatch[1].replace(/\./g,"").replace(",", ".")):null;
          const statusLower=status.toLowerCase();
          const stage=statusLower.includes("pronto")||statusLower.includes("conclu")||statusLower.includes("entrega imediata")?"completed":statusLower.includes("constru")||statusLower.includes("obras")?"under_construction":statusLower.includes("futuro")||statusLower.includes("breve")||statusLower.includes("pré")||statusLower.includes("na planta")?"pre_launch":statusLower==="lançamento"?"launch":null;
          const payload={listing_reference:listingId,detail_url:detailUrl,detail_url_probe:detailUrl?null:detailUrlProbe,advertised_status:status,claimed_stage:stage,property_type:propertyType,area_min_m2:area?.[0]??null,area_max_m2:area?.[1]??area?.[0]??null,bedrooms_min:bedrooms?.[0]??null,bedrooms_max:bedrooms?.[1]??bedrooms?.[0]??null,suites_min:suites?.[0]??null,suites_max:suites?.[1]??suites?.[0]??null,bathrooms_min:bathrooms?.[0]??null,bathrooms_max:bathrooms?.[1]??bathrooms?.[0]??null,parking_min:parking?.[0]??null,parking_max:parking?.[1]??parking?.[0]??null,price_min_brl:priceMin,price_status:priceMin?"starting_from":"sob_consulta",availability:"not_confirmed",source_url:page.url,page_number:page.page,page_hash:page.hash,total_listings:kenloTotalListings,observed_at:new Date().toISOString(),raw_card_text:cardText.slice(0,3000)};
          const recordPayload={candidate_name:projectName,...payload};
          const recordHash=await sha256(JSON.stringify(recordPayload));
          const {data:upsertResult,error:upsertError}=await admin.rpc("radar_upsert_kenlo_candidate",{
            p_source_id:source.id,p_municipality_id:municipality.id,p_listing_id:listingId,p_candidate_name:projectName,
            p_claimed_stage:stage,p_confidence:65,p_source_url:page.url,p_payload:payload,p_payload_hash:recordHash
          });
          if(upsertError)throw upsertError;
          if(upsertResult?.inserted)candidatesInserted++;else candidatesSeen++;
          kenloCardsProcessed++;
        }
      }
      if(kenloPageFailures.length>0)throw new Error("Kenlo pagination incomplete: "+kenloPageFailures.join("; "));
    }
    await admin.from("collection_runs").update({status:"success",finished_at:new Date().toISOString(),records_seen:headings.length+kenloCardsProcessed+1,records_inserted:candidatesInserted,records_updated:candidatesSeen,records_unchanged:existing&&existing.payload_hash===hash?1:0,metrics:{source_name:source.name,http_status:response.status,content_type:contentType,html_length:html.length,headings:headings.length,kenlo_cards_processed:kenloCardsProcessed,kenlo_pages_expected:kenloPagesExpected,kenlo_pages_fetched:kenloPagesFetched,kenlo_page_failures:kenloPageFailures,kenlo_page_id_counts:kenloPageIdCounts,kenlo_unparsed_count:Math.max(0,kenloTotalListings-kenloCardsProcessed),kenlo_complete:kenloCardsProcessed>=kenloTotalListings,candidates_inserted:candidatesInserted,candidates_seen:candidatesSeen,sha256:hash}}).eq("id",run.id);
    await admin.from("data_sources").update({last_success_at:new Date().toISOString(),last_attempt_at:new Date().toISOString()}).eq("id",source.id);
    results.push({source:source.name,status:"success",headings:headings.length,kenlo_cards_processed:kenloCardsProcessed,kenlo_pages_expected:kenloPagesExpected,kenlo_pages_fetched:kenloPagesFetched,kenlo_unparsed_count:Math.max(0,kenloTotalListings-kenloCardsProcessed),kenlo_complete:kenloCardsProcessed>=kenloTotalListings,candidates_inserted:candidatesInserted,candidates_seen:candidatesSeen,changed:!existing||existing.payload_hash!==hash});
   }catch(err){
    await admin.from("collection_runs").update({status:"failed",finished_at:new Date().toISOString(),error_summary:String(err)}).eq("id",run.id);
    results.push({source:source.name,status:"failed",error:String(err)});
   }
  }
  const successes=results.filter(x=>x.status==="success").length;
  return new Response(JSON.stringify({ok:successes>0,processed:results.length,successes,results}),{status:successes>0?200:502,headers:cors});
 }catch(err){return new Response(JSON.stringify({ok:false,error:String(err)}),{status:500,headers:cors});}
});
