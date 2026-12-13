import { createClient } from "npm:@supabase/supabase-js@2";

const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Content-Type":"application/json"};
const supabaseUrl=Deno.env.get("SUPABASE_URL")!;
const serviceRoleKey=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const admin=createClient(supabaseUrl,serviceRoleKey,{auth:{persistSession:false}});

function cleanHtml(value:string):string {
 return value.replace(/<script[\s\S]*?<\/script>/gi," ").replace(/<style[\s\S]*?<\/style>/gi," ")
  .replace(/<[^>]+>/g," ").replace(/&nbsp;|&#160;/gi," ").replace(/&#0*38;|&#x26;/gi,"&")
  .replace(/&amp;/gi,"&").replace(/&quot;/gi,'"').replace(/&#39;|&apos;/gi,"'")
  .replace(/&lt;/gi,"<").replace(/&gt;/gi,">").replace(/\s+/g," ").trim();
}
function toNumber(value:string|null|undefined):number|null {
 if(!value)return null;
 let normalized=value.replace(/[^\d,.-]/g,"");
 if(normalized.includes(",")&&normalized.includes("."))normalized=normalized.replace(/\./g,"").replace(",",".");
 else if(normalized.includes(","))normalized=normalized.replace(",",".");
 else if(normalized.split(".").length>2)normalized=normalized.replace(/\./g,"");
 else if(normalized.includes(".")&&normalized.split(".")[1].length===3)normalized=normalized.replace(/\./g,"");
 const n=Number(normalized);
 return Number.isFinite(n)?n:null;
}
function matchOne(text:string,pattern:RegExp):string|null {
 const m=text.match(pattern);
 return m?.[1]?.trim()??null;
}
function matchRange(text:string,labels:string[]):number[]|null {
 for(const label of labels){
  const m=text.match(new RegExp(label+"\\s+(\\d+(?:[.,]\\d+)?)\\s*a\\s*(\\d+(?:[.,]\\d+)?)","i"));
  if(m)return [toNumber(m[1])!,toNumber(m[2])!];
 }
 return null;
}
async function sha256(value:string):Promise<string>{
 const bytes=new TextEncoder().encode(value);
 const digest=await crypto.subtle.digest("SHA-256",bytes);
 return Array.from(new Uint8Array(digest)).map(x=>x.toString(16).padStart(2,"0")).join("");
}
function parseDetail(html:string,record:any,observedAt:string){
 const text=cleanHtml(html);
 const title=cleanHtml((html.match(/<title[^>]*>([\s\S]*?)<\/title>/i)??[])[1]??"");
 const listingId=record.external_id.replace("kenlo:","");
 const catalog=record.payload??{};
 const advertisedStatus=catalog.advertised_status??null;
 const statusLower=String(advertisedStatus??"").toLowerCase();
 const claimedStage=statusLower.includes("pronto")||statusLower.includes("conclu")?"completed":
  statusLower.includes("constru")||statusLower.includes("obras")?"under_construction":
  statusLower.includes("futuro")||statusLower.includes("breve")||statusLower.includes("pré")||statusLower.includes("planta")?"pre_launch":
  statusLower==="lançamento"?"launch":catalog.claimed_stage??null;

 const rawLocation=matchOne(text,/Localização\s+(.+?)(?=\s+Características|\s+Condomínio|\s+Sobre a região)/i);
 const validAddress=(value:string|null)=>!!value&&/^\s*(?:Rua|Avenida|Av\.|Travessa|Alameda|Praça|Rodovia|Estrada|BR-\d+)/i.test(value);
 const cleanAddress=(value:string|null)=>{
  if(!value)return null;
  let cleaned=value.replace(/\s+(?:Fale com a imobiliária|Unidades|Contato por WhatsApp|IMPORTANTE:|Ver mais|Enviar mensagem|Explore imóveis)[\s\S]*$/i,"")
   .replace(/\s*,?\s*(?:à venda|Venda\s+A partir|A partir de\s+R\$)[\s\S]*$/i,"").trim();
  const cityEnd=cleaned.match(/^(.+?Campina Grande(?:\/PB|\s*-\s*PB)?)/i);
  if(cityEnd)cleaned=cityEnd[1];
  return cleaned.length<=180?cleaned:null;
 };
 const locationHeading=validAddress(rawLocation)?cleanAddress(rawLocation):null;
 const footerMatches=[...text.matchAll(/anúncio publicitário:[\s\S]{0,800}?\s+na\s+((?:Rua|Avenida|Av\.|Travessa|Alameda|Praça|Rodovia|Estrada|BR-[^ ]+)[\s\S]{0,180}?)(?=\s+\.\s+O Kenlo Portal)/gi)];
 const rawFooterLocation=footerMatches.length?footerMatches[footerMatches.length-1][1].trim():null;
 const footerLocation=cleanAddress(rawFooterLocation);
 const locationClaim=locationHeading??(validAddress(footerLocation)?footerLocation:null);
 const streetMatches=[...text.matchAll(/\b(?:Rua|Avenida|Av\.|Travessa|Alameda|Praça|Rodovia|Estrada)\s+([\p{L}\d]+\.?(?:\s+[\p{L}\d]+\.?){1,8})/gu)].map(m=>m[0].trim().replace(/\s+/g," ")).filter(x=>!/(asfaltada|pavimentada|principal|acesso|lazer|circulação)/i.test(x));
 const streetClaims=[...new Set(streetMatches)];
 const locationStreet=locationClaim?.match(/\b(?:Rua|Avenida|Av\.|Travessa|Alameda|Praça|Rodovia|Estrada)\s+[\p{L}\d]+\.?(?:\s+[\p{L}\d]+\.?){1,8}/u)?.[0]?.trim()??null;
 const normalizedStreet=(s:string)=>s.normalize("NFD").replace(/[\u0300-\u036f]/g,"").toLowerCase().replace(/[^a-z0-9]/g,"");
 const headingStreet=locationHeading?.match(/\\b(?:Rua|Avenida|Av\\.|Travessa|Alameda|Praça|Rodovia|Estrada)\\s+[\\p{L}\\d]+\\.?(?:\\s+[\\p{L}\\d]+\\.?){1,8}/u)?.[0]?.trim()??null;
 const footerStreet=footerLocation?.match(/\\b(?:Rua|Avenida|Av\\.|Travessa|Alameda|Praça|Rodovia|Estrada)\\s+[\\p{L}\\d]+\\.?(?:\\s+[\\p{L}\\d]+\\.?){1,8}/u)?.[0]?.trim()??null;
 const addressConflict=!!headingStreet&&!!footerStreet&&normalizedStreet(headingStreet)!==normalizedStreet(footerStreet);
 const addressClaims=[...new Set([locationHeading,footerLocation,...streetClaims].filter(Boolean))];
 const areaRange=matchRange(text,["Área útil","Área bruta"])??(()=>{const m=text.match(/(\d+(?:[.,]\d+)?)\s*a\s*(\d+(?:[.,]\d+)?)\s*m²/i);return m?[toNumber(m[1])!,toNumber(m[2])!]:null;})();
 const bedrooms=matchRange(text,["Quartos"])??(()=>{const m=text.match(/(\d+)\s*a\s*(\d+)\s+Quartos/i);return m?[Number(m[1]),Number(m[2])]:null;})();
 const suites=matchRange(text,["Suítes","Suites"]);
 const bathrooms=matchRange(text,["Banheiros"]);
 const parking=matchRange(text,["Vagas"]);
 const priceText=matchOne(text,/(?:Venda\s+)?A partir de\s+R\$\s*([\d.,]+)/i);
 const priceMin=toNumber(priceText);
 const registryIndex=text.search(/Registro de Incorporação/i);
 const registryWindow=registryIndex>=0?text.slice(registryIndex,registryIndex+300):"";
 const registryNumber=matchOne(registryWindow,/\b(R-?\d{1,3}\s*[-–/]\s*\d{1,3}(?:\.\d{3,6})?)\b/i);
 const matriculaNumber=matchOne(text,/Matrícula(?:\s+n[ºo])?\s*([0-9.]+)/i);
 const deliveryEstimate=matchOne(text,/(?:Entrega em|Data de Entrega|Previsão de entrega|Entrega prevista(?: para)?)\s*:?\s*(.*?)(?=\s+(?:Registro de Incorporação|Forma de pagamento|Fluxo de pagamento|Correção|Reajuste|Sobre a região|Ver mais|Fale com a imobiliária|IMPORTANTE)|$)/i);
 const paymentTerms=matchOne(text,/(?:Forma|Fluxo) de pagamento(?: diferenciado)?\s*:\s*(.*?)(?=\s+(?:Correção|Reajuste|Registro de Incorporação|Entrega em|Data de Entrega|Previsão de entrega)|$)/i);
 const correctionTerms=matchOne(text,/(?:Correção|Reajuste):\s*(.*?)(?=\s+(?:Registro de Incorporação|Entrega em|Data de Entrega|Previsão de entrega|Sobre a região)|$)/i);
 const architect=matchOne(text,/Arquiteto:\s*([^.;]+)/i);
 const towerMatch=text.match(/(uma|um|duas|dois|três|tres|quatro|cinco|seis|\d+)\s+torres?(?:\s+com\s+(\d+)\s+andares?\s+cada)?/i);
 const towerWords:Record<string,number>={uma:1,um:1,duas:2,dois:2,"três":3,tres:3,quatro:4,cinco:5,seis:6};
 const towerCount=towerMatch?(towerWords[towerMatch[1].toLowerCase()]??Number(towerMatch[1])):null;
 const floorsPerTower=towerMatch?.[2]?Number(towerMatch[2]):null;
 let amenities:string[]=[];
 const featureHeading=html.search(/<h[23][^>]*>\s*Características\s*<\/h[23]/i);
 if(featureHeading>=0){
  const afterHeading=html.indexOf(">",featureHeading)+1;
  const nextHeadingRel=html.slice(afterHeading).search(/<h[23][^>]*>/i);
  const sectionHtml=html.slice(afterHeading,nextHeadingRel>=0?afterHeading+nextHeadingRel:Math.min(html.length,afterHeading+30000));
  amenities=[...sectionHtml.matchAll(/<li[^>]*>([\s\S]*?)<\/li>/gi)].map(m=>cleanHtml(m[1])).filter(x=>x.length>1&&x.length<100);
 }
 amenities=[...new Set(amenities)];

 let unitRows:any[]=[];
 const unitsHeading=html.search(/<h[23][^>]*>\s*Unidades\s*<\/h[23]/i);
 if(unitsHeading>=0){
  const unitHtml=html.slice(unitsHeading);
  const tables=[...unitHtml.matchAll(/<table[^>]*>([\s\S]*?)<\/table>/gi)];
  for(const table of tables){
   const rows=[...table[1].matchAll(/<tr[^>]*>([\s\S]*?)<\/tr>/gi)];
   for(const row of rows){
    const cells=[...row[1].matchAll(/<t[dh][^>]*>([\s\S]*?)<\/t[dh]>/gi)].map(m=>cleanHtml(m[1]));
    if(cells.length<8||(/^(tipo|apartamento)$/i.test(cells[0])&&/andar/i.test(cells[1]??"")))continue;
    if(!/apartamento|casa|studio|flat|loja|sala|terreno/i.test(cells[0]))continue;
    unitRows.push({unit_type:cells[0],floor:cells[1]??null,area_usable_m2:toNumber(cells[2]),area_gross_m2:toNumber(cells[3]),final:cells[4]??null,bedrooms:toNumber(cells[5]),suites:toNumber(cells[6]),bathrooms:toNumber(cells[7]),parking:toNumber(cells[8])});
   }
  }
 }
 const typologyText=matchOne(text,/TIPOLOGIAS:\s*(.*?)(?=\s+Arquiteto:|\s+Forma de pagamento:|\s+Correção:|\s+Registro de Incorporação:|\s+Entrega em|$)/i);
 const description=matchOne(text,/Condomínio\s+(.*?)(?=\s+TIPOLOGIAS:|\s+Arquiteto:|\s+Forma de pagamento:|\s+Registro de Incorporação:)/i);
 const regionDescription=matchOne(text,/Sobre a região\s+(.*?)(?=\s+Fale com a imobiliária|$)/i);

 const rawMedia=[...html.matchAll(/<img\b([^>]*?)>/gi)].map(m=>{
  const attrs=m[1];
  const url=(attrs.match(/(?:src|data-src|data-lazy-src)=["']([^"']+)["']/i)??[])[1]??null;
  const alt=(attrs.match(/alt=["']([^"']*)["']/i)??[])[1]??null;
  return {url,alt};
 }).filter((x:any)=>!!x.url);
 const ogImage=(html.match(/<meta[^>]+property=["']og:image["'][^>]+content=["']([^"']+)["']/i)??[])[1]??null;
 if(ogImage)rawMedia.push({url:ogImage,alt:"Imagem principal do anúncio"});
 const mediaItems=[...new Map(rawMedia.map((item:any)=>{
  const url=item.url.startsWith("//")?"https:"+item.url:new URL(item.url,record.payload.detail_url).toString();
  return [url,{url,alt:item.alt,media_type:/planta|floor.?plan|layout/i.test(item.alt??"")?"floor_plan":/fachada|perspectiva|render|maquete|implantação/i.test(item.alt??"")?"render":"photo"}];
 })).values()].filter((item:any)=>/\.(?:jpe?g|png|webp|gif|avif)(?:[?#].*)?$/i.test(item.url)).slice(0,50);
 const mediaUrls=mediaItems.map((item:any)=>item.url);
 const brokerName=matchOne(text,/Contato\s+por\s+WhatsApp\s+(.+?)\s+(?:Unidades|Andares|Tipo)\b/i);
 const whatsappHref=[...html.matchAll(/href=["']([^"']*(?:wa\.me|api\.whatsapp)[^"']*)["']/gi)].map(m=>m[1]).find(x=>x.includes("phone=")||x.includes("wa.me"))??null;
 const hrefPhone=whatsappHref?.match(/(?:phone=|wa.me\/)(\+?\d{10,15})/i)?.[1]??null;
 const phoneText=matchOne(text,/(?:WhatsApp|Whatsapp|Fala comigo pelo|contato pelo WhatsApp)[\s\S]{0,30}?(?:\+?55\s*)?(\(?\d{2}\)?\s*(?:9?\d{4,5})[-.\s]?\d{4})/i);
 const shortPhone=matchOne(text,/(?:Fala comigo pelo|WhatsApp)\s*(\d{4,5}[-.\s]?\d{4})/i);
 const brokerPhoneClaim=phoneText??shortPhone;
 const phoneDigits=phoneText?.replace(/\D/g,"")??null;
 const whatsappPhone=hrefPhone??(phoneDigits&&phoneDigits.length>=10?(phoneDigits.startsWith("55")?phoneDigits:"55"+phoneDigits):null);
 const sourceDisclaimer=/não garante a precisão ou veracidade|responsabilidade da imobiliária/i.test(text);
 const updatedLabel=matchOne(text,/Atualizado\s+(há\s+\d+\s+[^.]{1,30})/i);
 const developerClaim=matchOne(text,/(?:Construtora|Incorporadora|Realização):\s*([^.;]+)/i);
 return {
  listing_id:listingId,project_name:record.payload?.candidate_name??title,detail_url:record.payload?.detail_url??null,
  detail_page_title:title,advertised_status:advertisedStatus,claimed_stage:claimedStage,
  location_claim:locationClaim,location_heading_claim:locationHeading,advertisement_address_claim:footerLocation,address_claims:addressClaims,address_conflict:addressConflict,location_heading_street:headingStreet,advertisement_footer_street:footerStreet,street_claims:streetClaims,
  area_m2:areaRange,bedrooms,suites,bathrooms,parking,price_min_brl:priceMin,price_status:priceMin?"starting_from":"sob_consulta",
  registry_number:registryNumber,matricula_number:matriculaNumber,delivery_estimate:deliveryEstimate,payment_terms:paymentTerms,correction_terms:correctionTerms,
  architect,tower_count:towerCount,floors_per_tower:floorsPerTower,unit_table_rows:unitRows,unit_table_row_count:unitRows.length,
  typology_text:typologyText,amenities,amenity_count:amenities.length,description:description?.slice(0,5000)??null,
  region_description:regionDescription?.slice(0,3000)??null,broker_name:brokerName,broker_phone_claim:brokerPhoneClaim,broker_whatsapp_url:whatsappHref,broker_whatsapp_phone:whatsappPhone,
  developer_claim:developerClaim,media_urls:mediaUrls,media_items:mediaItems,media_count:mediaUrls.length,source_disclaimer:sourceDisclaimer,
  source_updated_label:updatedLabel,source_confidence:70,availability_status:"not_confirmed",
  observed_at:observedAt,html_length:html.length,text_excerpt:text.slice(0,8000)
 };
}

Deno.serve(async(req:Request)=>{
 if(req.method==="OPTIONS")return new Response("ok",{headers:cors});
 if(req.method!=="POST")return new Response(JSON.stringify({ok:false,error:"Method not allowed"}),{status:405,headers:cors});
 let runId:string|null=null;
 let detailSource:any=null;
 const now=new Date().toISOString();
 try{
  const body=await req.json().catch(()=>({}));
  const limit=Math.max(1,Math.min(200,Number(body?.limit)||200));
  const force=body?.force===true;
  const {data:catalogSource,error:catalogError}=await admin.from("data_sources").select("id").eq("base_url","https://portal.kenlo.com.br/imoveis/novos/campina-grande").single();
  if(catalogError||!catalogSource)throw catalogError??new Error("Kenlo catalog source not found");
  const {data:source,error:sourceError}=await admin.from("data_sources").select("id,name,last_success_at,last_attempt_at,enabled").eq("base_url","https://portal.kenlo.com.br/empreendimento/").single();
  if(sourceError||!source)throw sourceError??new Error("Kenlo detail source not found");
  detailSource=source;
  if(!source.enabled)throw new Error("Kenlo detail source is disabled");
  if(!force&&source.last_success_at&&Date.now()-new Date(source.last_success_at).getTime()<6*24*3600000)
   return new Response(JSON.stringify({ok:true,skipped:"weekly cooldown",source:source.name}),{headers:cors});
  if(!force&&source.last_attempt_at&&Date.now()-new Date(source.last_attempt_at).getTime()<12*3600000)
   return new Response(JSON.stringify({ok:true,skipped:"attempt cooldown",source:source.name}),{headers:cors});
  const cutoff=new Date(Date.now()-12*3600000).toISOString();
  const {data:claimed,error:claimError}=await admin.from("data_sources").update({last_attempt_at:now}).eq("id",source.id).or("last_attempt_at.is.null,last_attempt_at.lt."+cutoff).select("id").maybeSingle();
  if(claimError)throw claimError;
  if(!claimed&&!force)return new Response(JSON.stringify({ok:true,skipped:"another run claimed source"}),{headers:cors});

  await admin.from("collection_schedules").update({last_started_at:now,last_status:"running",updated_at:now}).eq("name","weekly_kenlo_detail_refresh");
  const {data:run,error:runError}=await admin.from("collection_runs").insert({source_id:source.id,status:"running",started_at:now}).select("id").single();
  if(runError)throw runError;
  runId=run.id;

  const {data:listings,error:listError}=await admin.from("source_records").select("external_id,candidate_id,payload").eq("source_id",catalogSource.id).like("external_id","kenlo:%").limit(500);
  if(listError)throw listError;
  const records=(listings??[]).filter((r:any)=>r.external_id.startsWith("kenlo:")&&!r.external_id.startsWith("kenlo-page:")&&r.payload?.detail_url&&r.candidate_id).slice(0,limit);
  let processed=0,changed=0,failures:any[]=[],addressConflicts=0,unitRows=0,amenityTotal=0,mediaTotal=0;
  const concurrency=4;
  for(let i=0;i<records.length;i+=concurrency){
   const batch=records.slice(i,i+concurrency);
   const results=await Promise.all(batch.map(async(record:any)=>{
    try{
     const url=record.payload.detail_url;
     const response=await fetch(url,{headers:{"User-Agent":"RadarImobiliarioPB/1.0 (public listing detail collector)","Accept":"text/html,application/xhtml+xml"},signal:AbortSignal.timeout(15000),redirect:"follow"});
     if(!response.ok)throw new Error("HTTP "+response.status);
     const html=await response.text();
     const observedAt=new Date().toISOString();
     const payload=parseDetail(html,record,observedAt);
     const {observed_at,source_updated_label,html_length,text_excerpt,...stablePayload}=payload;
     const payloadHash=await sha256(JSON.stringify(stablePayload));
     const listingId=record.external_id.replace("kenlo:","");
     const {data:upsertResult,error:upsertError}=await admin.rpc("radar_upsert_kenlo_detail_record",{
      p_source_id:source.id,p_candidate_id:record.candidate_id,p_listing_id:listingId,p_source_url:url,p_payload:payload,p_payload_hash:payloadHash
     });
     if(upsertError)throw upsertError;
     return {ok:true,changed:upsertResult?.changed===true,address_conflict:payload.address_conflict===true,unit_rows:payload.unit_table_row_count,amenities:payload.amenity_count,media:payload.media_count,listing_id:listingId};
    }catch(error){
     return {ok:false,listing_id:record.external_id,error:error instanceof Error?error.message:JSON.stringify(error)};
    }
   }));
   for(const result of results){
    if(result.ok){processed++;if(result.changed)changed++;if(result.address_conflict)addressConflicts++;unitRows+=result.unit_rows??0;amenityTotal+=result.amenities??0;mediaTotal+=result.media??0;}
    else failures.push(result);
   }
  }
  const metrics={source_name:source.name,source_catalog:"Kenlo novos Campina Grande",records_available:records.length,records_processed:processed,records_changed:changed,failures,address_conflicts:addressConflicts,unit_table_rows:unitRows,amenity_mentions:amenityTotal,media_urls:mediaTotal,concurrency};
  const finishedAt=new Date().toISOString();
  await admin.from("collection_runs").update({status:failures.length?"failed":"success",finished_at:finishedAt,records_seen:records.length,records_inserted:changed,records_updated:processed-changed,records_rejected:failures.length,error_summary:failures.length?JSON.stringify(failures.slice(0,20)):null,metrics}).eq("id",runId);
  await admin.from("collection_schedules").update({last_finished_at:finishedAt,last_status:failures.length?"failed":"success",updated_at:finishedAt}).eq("name","weekly_kenlo_detail_refresh");
  if(!failures.length)await admin.from("data_sources").update({last_success_at:finishedAt,last_attempt_at:finishedAt}).eq("id",source.id);
  return new Response(JSON.stringify({ok:failures.length===0,...metrics}),{status:failures.length?207:200,headers:cors});
 }catch(error){
  const message=error instanceof Error?(error.stack??error.message):JSON.stringify(error);
  if(runId)await admin.from("collection_runs").update({status:"failed",finished_at:new Date().toISOString(),error_summary:message}).eq("id",runId);
  const failedAt=new Date().toISOString();
  if(detailSource)await admin.from("data_sources").update({last_attempt_at:failedAt}).eq("id",detailSource.id);
  await admin.from("collection_schedules").update({last_finished_at:failedAt,last_status:"error",updated_at:failedAt}).eq("name","weekly_kenlo_detail_refresh");
  return new Response(JSON.stringify({ok:false,error:message}),{status:500,headers:cors});
 }
});
