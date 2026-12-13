import { createClient } from "npm:@supabase/supabase-js@2";
import * as pdfjsLib from "npm:pdfjs-dist@4.10.38/legacy/build/pdf.mjs";

const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Content-Type":"application/json"};
const admin=createClient(Deno.env.get("SUPABASE_URL")!,Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,{auth:{persistSession:false}});
const IBGE="2504009";
const CITY_ID="1dede5cd-5889-44b3-ae57-6af557b267a8";
const CNPJ_SOURCE="BrasilAPI - Consulta CNPJ (agregador público)";
const NEIGHBORHOODS=["Alto Branco","Aluízio Campos","Acácio Figueiredo","Alvorada","Bento Figueiredo","Araxá","Santa Cruz","Bairro das Cidades","Bela Vista","Bodocongó","Catolé","Centenário","Centro","Cruzeiro","Dinamérica","Distrito Industrial","Estação Velha","Itararé","Jardim Itararé","Jardim Paulistano","Jardim Tavares","José Pinheiro","Lauritzen","Liberdade","Malvinas","Mirante","Monte Santo","Novo Bodocongó","Palmeira","Prata","Presidente Médici","Ramadinha","Sandra Cavalcante","Santa Rosa","Santo Antônio","Serrotão","São José","São Januário","Tambor","Três Irmãs","Universitário","Vila Cabral","Vila Castelo Branco","Vila Ramadinha"];
const norm=(s:string)=>s.normalize("NFD").replace(/[\u0300-\u036f]/g,"").toLowerCase().replace(/[^a-z0-9]+/g," ").trim().replace(/\s+/g," ");
const slug=(s:string)=>norm(s).replace(/ /g,"-").slice(0,100);
const projectNorm=(s:string)=>norm(s).replace(/^(residencial|condominio|edificio)\s+/,"").trim();
const clean=(s:string)=>s.replace(/<script[\s\S]*?<\/script>/gi," ").replace(/<style[\s\S]*?<\/style>/gi," ").replace(/<[^>]+>/g," ").replace(/&nbsp;|&#160;/gi," ").replace(/&amp;/gi,"&").replace(/&quot;/gi,'"').replace(/&#39;|&apos;/gi,"'").replace(/&lt;/gi,"<").replace(/&gt;/gi,">").replace(/\s+/g," ").trim();
const hash=async(s:string)=>{const d=await crypto.subtle.digest("SHA-256",new TextEncoder().encode(s));return Array.from(new Uint8Array(d)).map(x=>x.toString(16).padStart(2,"0")).join("");};
function findDeep(obj:any,keys:string[]):string|null{if(!obj||typeof obj!=="object")return null;for(const [k,v] of Object.entries(obj)){if(keys.includes(k.toLowerCase())&&typeof v==="string"){const m=v.match(/\d{2}\.?\d{3}\.?\d{3}\/?\d{4}-?\d{2}/);if(m)return m[0].replace(/\D/g,"");}if(v&&typeof v==="object"){const x=findDeep(v,keys);if(x)return x;}}return null;}
function findCnpj(raw:any,text=""):string|null{const from=findDeep(raw,["cnpj","branch_cnpj","cnpj_filial","document"]);const m=(JSON.stringify(raw??{})+" "+text).match(/\b\d{2}\.?\d{3}\.?\d{3}\/?\d{4}-?\d{2}\b/);return from??(m?m[0].replace(/\D/g,""):null);}
function neighborhoodFrom(address:string|null):string|null{if(!address)return null;const n=norm(address);return [...NEIGHBORHOODS].sort((a,b)=>norm(b).length-norm(a).length).find(x=>n.includes(norm(x)))??null;}
function extractProjectAddress(c:any,reg:any):{address:string|null;neighborhood:string|null;provenance:string|null}{
 const raw=c.raw_claims??{};
 const direct=c.claimed_address??raw.location_claim??raw.advertisement_address_claim??raw.address??raw.registered_address_text??null;
 const claimedNeighborhood=raw.claimed_neighborhood??raw.neighborhood_claim??null;
 const regAddr=reg? [reg.logradouro,reg.numero,reg.complemento,reg.bairro,reg.municipio,reg.uf].filter(Boolean).join(", "):null;
 const cnpj=findCnpj(raw);
 const branchCnpj=Number(cnpj?.slice(8,12))>1||/FILIAL/i.test(String(reg?.descricao_identificador_matriz_filial??""));
 const chosen=direct??(branchCnpj&&reg?.municipio?.toLowerCase()==="campina grande"?regAddr:null);
 const hasNeighborhoodConflict=Array.isArray(raw.neighborhood_conflict)&&raw.neighborhood_conflict.length>1;
 const nb=hasNeighborhoodConflict?null:(neighborhoodFrom(direct??"")??(branchCnpj?neighborhoodFrom(regAddr??""):null)??neighborhoodFrom(claimedNeighborhood??""));
 return {address:chosen,neighborhood:nb,provenance:direct?"candidate_or_source_address":branchCnpj&&chosen?"verified_cnpj_branch_address":claimedNeighborhood?"secondary_directory_neighborhood":null};
}
function brandName(s:string):boolean{return /residencial|residence|resort|park|home|club|village|vibe|solar|bosques|bela vista|belle vie|living|inspire|eleve|life|trend|sunflower|paradise|mirante|jardins|reserva|vitta|allure|mall|parque|novo bosque|executar|merces|merc[eê]s/i.test(s)&&!/^edificio multifamiliar$/i.test(s)&&!/construcoes|construtora|incorporacoes|incorporadora/i.test(s);}
function cnpjDigits(s:string|null):string|null{if(!s)return null;const d=s.replace(/\D/g,"");return d.length===14?d:null;}
async function fetchPage(url:string):Promise<{text:string;html:string;pdf:boolean;hash:string}>{
 const r=await fetch(url,{headers:{"User-Agent":"RadarImobiliarioPB/1.0 (public real-estate records)","Accept":"text/html,application/xhtml+xml,application/pdf,*/*"},signal:AbortSignal.timeout(18000),redirect:"follow"});
 if(!r.ok)throw new Error("HTTP "+r.status+" "+url);
 const ct=r.headers.get("content-type")??"";
 if(ct.includes("pdf")||url.toLowerCase().endsWith(".pdf")){
  const bytes=new Uint8Array(await r.arrayBuffer());
  const pdf=await (pdfjsLib as any).getDocument({data:bytes,useWorkerFetch:false,isEvalSupported:false,disableFontFace:true}).promise;
  const pages:string[]=[];for(let i=1;i<=Math.min(pdf.numPages,80);i++){const page=await pdf.getPage(i);const c=await page.getTextContent();pages.push(c.items.map((x:any)=>x.str??"").join(" "));}
  const text=pages.join("\n");return {text,html:"",pdf:true,hash:await hash(text)};
 }
 const html=await r.text();return {text:clean(html),html,pdf:false,hash:await hash(html)};
}
async function verifyCnpj(cnpj:string):Promise<any>{
 const r=await fetch("https://brasilapi.com.br/api/cnpj/v1/"+cnpj,{headers:{"User-Agent":"RadarImobiliarioPB/1.0","Accept":"application/json"},signal:AbortSignal.timeout(12000)});
 if(!r.ok)throw new Error("BrasilAPI CNPJ HTTP "+r.status);
 return await r.json();
}
function stageFor(s:string|null):string{
 const n=norm(s??"");
 if(/pronto|concluid|habite se|entregue/.test(n))return "completed";
 if(/obras avancadas|fase final/.test(n))return "advanced_construction";
 if(/em construcao|em obras|instalacao concedida/.test(n))return "under_construction";
 if(/lancamento/.test(n))return "launch";
 if(/pre lancamento|pre lancamento|breve lancamento|licenca previa requerida/.test(n))return "pre_launch";
 return "unknown";
}
async function upsertDeveloper(cnpj:string,reg:any,sourceId:string,sourceUrl:string):Promise<string>{
 const {data:foundByKey}=await admin.from("developers").select("id,cnpj,legal_name,trade_name,website_url,sales_phone,sales_email").eq("identity_key","cnpj:"+cnpj).maybeSingle();
 const {data:foundByCnpj}=foundByKey?{data:null}:await admin.from("developers").select("id,cnpj,legal_name,trade_name,website_url,sales_phone,sales_email").eq("cnpj",cnpj).limit(1).maybeSingle();
 const found=foundByKey??foundByCnpj;
 const patch:any={legal_name:reg.razao_social??reg.nome??null,trade_name:reg.nome_fantasia||null,cnpj:found?.cnpj??cnpj,registered_address:{street:reg.logradouro??null,number:reg.numero??null,complement:reg.complemento??null,district:reg.bairro??null,city:reg.municipio??null,state:reg.uf??null,postal_code:reg.cep??null},registered_phone:[reg.ddd_telefone_1,reg.ddd_telefone_2].filter(Boolean).join(" / ")||null,registered_email:reg.email||null,cnae_primary_code:String(reg.cnae_fiscal??"")||null,cnae_primary_description:reg.cnae_fiscal_descricao??null,registration_status:reg.descricao_situacao_cadastral??null,registration_status_code:reg.situacao_cadastral??null,registration_status_date:reg.data_situacao_cadastral??null,cnpj_verified_at:new Date().toISOString(),cnpj_data_source_id:sourceId,updated_at:new Date().toISOString()};
 if(found){for(const k of ["legal_name","trade_name","registered_address","registered_phone","registered_email","cnae_primary_code","cnae_primary_description","registration_status","registration_status_code","registration_status_date","cnpj_verified_at","cnpj_data_source_id","updated_at"])if(patch[k]===null||patch[k]==="")delete patch[k];const {error}=await admin.from("developers").update(patch).eq("id",found.id);if(error)throw error;return found.id;}
 const {data,error}=await admin.from("developers").insert({...patch,identity_key:"cnpj:"+cnpj,notes:"Cadastro empresarial validado via BrasilAPI; endereço cadastral não deve ser presumido como endereço da obra."}).select("id").single();if(error)throw error;return data.id;
}
async function evidence(sourceId:string,candidateId:string,field:string,value:any,url:string,confidence:number,developerId:string|null,developmentId:string|null){
 const {data:old}=await admin.from("evidence_records").select("id,field_value").eq("candidate_id",candidateId).eq("source_id",sourceId).eq("field_name",field).eq("is_current",true).limit(1).maybeSingle();
 if(old&&JSON.stringify(old.field_value)===JSON.stringify(value))return;
 if(old)await admin.from("evidence_records").update({is_current:false}).eq("id",old.id);
 await admin.from("evidence_records").insert({source_id:sourceId,candidate_id:candidateId,developer_id:developerId,development_id:developmentId,field_name:field,field_value:value,source_url:url,observed_at:new Date().toISOString(),confidence,is_current:true});
}
Deno.serve(async(req:Request)=>{
 if(req.method==="OPTIONS")return new Response("ok",{headers:cors});
 if(req.method!=="POST")return new Response(JSON.stringify({ok:false,error:"Method not allowed"}),{status:405,headers:cors});
 const {data:jobAuth,error:jobAuthError}=await admin.from("radar_internal_job_tokens").select("token").eq("job_name","candidate-enrichment").maybeSingle();
 if(jobAuthError||!jobAuth||req.headers.get("x-radar-internal-token")!==jobAuth.token)
  return new Response(JSON.stringify({ok:false,error:"Unauthorized"}),{status:401,headers:cors});
 let runId:string|null=null;let cnpjSourceId:string|null=null;
 try{
  const body=await req.json().catch(()=>({}));
  const limit=Math.max(1,Math.min(12,Number(body?.limit)||10));
  const force=body?.force===true;
  const {data:cnpjSource}=await admin.from("data_sources").select("id,base_url").eq("name",CNPJ_SOURCE).maybeSingle();
  cnpjSourceId=cnpjSource?.id??null;
  const {data:runSource}=await admin.from("data_sources").select("id").eq("name","CNPJDato - CNAE 4110-7/00 Campina Grande").maybeSingle();
  const runSourceId=cnpjSourceId??runSource?.id;
  if(!runSourceId)throw new Error("Fonte para registrar execução não encontrada.");
  const {data:run,error:runErr}=await admin.from("collection_runs").insert({source_id:runSourceId,status:"running",started_at:new Date().toISOString()}).select("id").single();
  if(runErr)throw runErr;runId=run.id;
  const discovery:any[]=[];const discoveryErrors:any[]=[];
  const {data:directorySources}=await admin.from("data_sources").select("id,name,base_url,configuration").eq("enabled",true).eq("source_type","business_directory");
  for(const source of directorySources??[]){
   if(source.configuration?.candidate_discovery!==true||!source.base_url)continue;
   const pages=Math.max(1,Math.min(3,Number(source.configuration?.discovery_pages)||1));
   const totalPages=Math.max(pages,Math.min(20,Number(source.configuration?.discovery_total_pages)||5));
   const startPage=Math.min(totalPages,Math.max(1,Number(source.configuration?.discovery_page_cursor)||1));
   const param=String(source.configuration?.pagination_parameter??"pagina");
   for(let pageOffset=0;pageOffset<pages;pageOffset++){
    const pg=((startPage-1+pageOffset)%totalPages)+1;
    try{
     const url=new URL(source.base_url);if(pg>1)url.searchParams.set(param,String(pg));
     const page=await fetchPage(url.toString());
     const blockText=page.html.replace(/<(?:br|\/p|\/div|\/li|\/article|\/section|\/tr|\/h[1-6])\b[^>]*>/gi,"\n").replace(/<[^>]+>/g," ").replace(/&nbsp;|&#160;/gi," ").replace(/&amp;/gi,"&").replace(/&quot;/gi,'"').replace(/&#39;|&apos;|&#x27;/gi,"'").replace(/&lt;/gi,"<").replace(/&gt;/gi,">").replace(/[ \t]+/g," ").replace(/\n\s*/g,"\n").trim();
     const lines=blockText.split("\n").map(x=>x.trim()).filter(Boolean);
     const cnpjLines=lines.map((line,i)=>({line,i,match:line.match(/\b(\d{2}\.?\d{3}\.?\d{3}\/?\d{4}-?\d{2})\b/)})).filter(x=>x.match);
     for(let mi=0;mi<cnpjLines.length;mi++){
      const entry=cnpjLines[mi];const cnpj=cnpjDigits(entry.match![1]);if(!cnpj)continue;
      const end=cnpjLines[mi+1]?.i??Math.min(lines.length,entry.i+10);
      const cardLines=lines.slice(entry.i+1,end);
      const context=lines.slice(entry.i,Math.min(end,entry.i+9)).join(" | ");
      const companyLine=cardLines.find(x=>/(?:LTDA|SPE|S\/A|CONSTRUCOES|CONSTRUÇÕES|INCORPORACOES|INCORPORAÇÕES)/i.test(x))??"";
      const fantasiaLine=cardLines.find(x=>/fantasia\s*:/i.test(x))??companyLine;
      const fantasia=fantasiaLine.match(/fantasia\s*:\s*(.+)$/i);
      const company=companyLine.replace(/\s+Campina Grande.*$/i,"").replace(/\s+·.*$/,"").trim()||null;
      let name=(fantasia?.[1]??"").trim().replace(/\s+(?:CNAE|Ativa|Filial|Matriz|Campina Grande|PB|Aberta em|Incorporacao).*/i,"").trim();
      if(name.length<4&&company)name=company;
      if(name.length<4)continue;
      const externalKey="cnpj:"+cnpj;
      const raw={cnpj,company_name:company,registration_trade_name:name,source_type:"secondary_business_directory",directory_name:source.name,directory_page:url.toString(),directory_context:context.slice(0,1000),cnae:"4110-7/00",not_proof_of_stock:true};
      const {data:existing}=await admin.from("discovery_candidates").select("id,raw_claims").eq("source_id",source.id).eq("external_key",externalKey).maybeSingle();
      if(existing){
       await admin.from("discovery_candidates").update({candidate_name:name,proposed_developer:company??undefined,source_url:url.toString(),last_seen_at:new Date().toISOString(),raw_claims:{...(existing.raw_claims??{}),...raw}}).eq("id",existing.id);
      }else{
       const {error}=await admin.from("discovery_candidates").insert({municipality_id:CITY_ID,source_id:source.id,external_key:externalKey,candidate_name:name,proposed_developer:company,source_url:url.toString(),review_status:"needs_validation",confidence:55,raw_claims:raw});
       if(!error)discovery.push({name,cnpj,source:source.name});
      }
     }
     if(source.name.toLowerCase().includes("cnpjdados")){
      const rowMatches=[...page.html.matchAll(/<tr\b[^>]*>([\s\S]*?)<\/tr>/gi)];
      const rows=rowMatches.map((row:any)=>{
       const rowHtml=String(row[1]??"");
       const cells=[...rowHtml.matchAll(/<t[dh]\b[^>]*>([\s\S]*?)<\/t[dh]>/gi)].map((cell:any)=>cell[1].replace(/<[^>]+>/g," ").replace(/&nbsp;|&#160;/gi," ").replace(/&amp;/gi,"&").replace(/&quot;/gi,'"').replace(/&#39;|&apos;|&#x27;/gi,"'").replace(/\s+/g," ").trim());
       const anchor=rowHtml.match(/<a\b[^>]*href=["']([^"']+)["'][^>]*>([\s\S]*?)<\/a>/i);
       const detailUrl=anchor?new URL(anchor[1],url.toString()).toString():null;
       const anchorName=anchor?anchor[2].replace(/<[^>]+>/g," ").replace(/&amp;/gi,"&").replace(/\s+/g," ").trim():null;
       const cnpjMatch=detailUrl?.match(/(?:consulta-empresa\/|ir\/consulta-empresa\/)(\d{14})-/i);
       return {cells,detailUrl,anchorName,cnpj:cnpjMatch?.[1]??null};
      }).filter((r:any)=>r.cells.length>=4);
      const textRows=[...blockText.matchAll(/([A-ZÀ-Ü0-9][A-ZÀ-Ü0-9 .&'/-]{2,90})\s*\|\s*Incorpora[cç][aã]o de empreendimentos imobili[aá]rios\s*\|\s*([A-ZÀ-Ü][A-ZÀ-Ü ]{2,50})\s*\|\s*(\d{2}\/\d{2}\/\d{4})/gi)].map((m:any)=>({cells:[m[1],"Incorporação de empreendimentos imobiliários",m[2],m[3]],detailUrl:null,anchorName:null,cnpj:null}));
      for(const row of (rows.length?rows:textRows)){
       const cells=row.cells;
       const name=String(row.anchorName??cells[0]??"").replace(/^[A-Z]{1,3}\s+/,"").trim();
       const activity=cells[1]??"";
       const neighborhood=String(cells[2]??"").trim();
       const openedAt=String(cells[3]??"").trim();
       if(name.length<4||!/4110|incorpora[cç][aã]o de empreendimentos imobili[aá]rios/i.test(String(activity))||!neighborhood)continue;
       const openedIso=openedAt.includes("/")?openedAt.split("/").reverse().join("-"):openedAt;
       const minimumOpeningDate=String(source.configuration?.minimum_opening_date??"2024-01-01");
       if(openedIso&&openedIso<minimumOpeningDate)continue;
       const cnpj=row.cnpj??null;
       const isBranch=!!cnpj&&Number(cnpj.slice(8,12))>1;
       const externalKey=cnpj?"cnpj:"+cnpj:"directory-row:"+slug(name)+":"+openedAt.replace(/\D/g,"");
       const raw={source_type:"secondary_business_directory",directory_name:source.name,directory_page:url.toString(),company_name:name,claimed_neighborhood:neighborhood,opened_at:openedAt,cnae:"4110-7/00",cnpj,secondary_detail_url:row.detailUrl,directory_context:isBranch?"Filial":"Matriz",evidence_type:isBranch?"secondary_cnpj_branch_record":"secondary_cnpj_matrix_record",not_proof_of_project_sales_or_stock:true};
       const {data:existingByKey}=await admin.from("discovery_candidates").select("id,raw_claims").eq("source_id",source.id).eq("external_key",externalKey).maybeSingle();
       const {data:existingByName}=existingByKey?{data:null}:await admin.from("discovery_candidates").select("id,raw_claims").eq("source_id",source.id).ilike("candidate_name","%"+name+"%").limit(1).maybeSingle();
       const existing=existingByKey??existingByName;
       const updatePayload={external_key:externalKey,candidate_name:name,proposed_developer:name,claimed_stage:"CNPJ de incorporadora recém-identificado",source_url:row.detailUrl??url.toString(),last_seen_at:new Date().toISOString(),confidence:isBranch?75:55,raw_claims:{...(existing?.raw_claims??{}),...raw}};
       if(existing)await admin.from("discovery_candidates").update(updatePayload).eq("id",existing.id);
       else{
        const {error}=await admin.from("discovery_candidates").insert({municipality_id:CITY_ID,source_id:source.id,...updatePayload,review_status:"needs_validation",first_discovered_at:new Date().toISOString()});
        if(!error)discovery.push({name,cnpj,neighborhood,source:source.name});
       }
      }
     }
    }catch(e){discoveryErrors.push({source:source.name,page:pg,error:String(e)});}
   }
   await admin.from("data_sources").update({configuration:{...(source.configuration??{}),discovery_page_cursor:((startPage-1+pages)%totalPages)+1},updated_at:new Date().toISOString()}).eq("id",source.id);
  }
  const {data:candidates,error:candidateErr}=await admin.from("discovery_candidates").select("id,municipality_id,source_id,external_key,candidate_name,proposed_developer,claimed_stage,claimed_address,source_url,review_status,confidence,raw_claims,canonical_development_id,proposed_developer_id,first_discovered_at").in("review_status",["needs_validation","validating","accepted"]).order("first_discovered_at",{ascending:true}).limit(1200);
  if(candidateErr)throw candidateErr;
  const now=Date.now();
  const eligible=(candidates??[]).filter((c:any)=>{
   const e=c.raw_claims?.radar_enrichment;
   if(force)return true;
   if(!e?.last_processed_at)return true;
   const age=now-new Date(e.last_processed_at).getTime();
   return age>(e.status==="error"?24:6*24)*3600000;
  });
  eligible.sort((a:any,b:any)=>{
   const score=(c:any)=>{const e=c.raw_claims?.radar_enrichment;const claim=c.raw_claims??{};const hasCnpj=!!findCnpj(claim);if(claim.evidence_type==="CEHAP official delivery")return -1;if(claim.evidence_type==="secondary_cnpj_branch_record")return -0.5;if(claim.evidence_type==="developer_official_portfolio")return -0.25;if(claim.evidence_type==="CEHAP public homologation"||claim.evidence_type==="municipal_official_gazette")return 0;if(claim.evidence_type==="broker_listing_detail")return 0.25;if(hasCnpj&&(!e?.legal_entity?.verified_at||e?.cnpj_error))return 1;if(!e?.last_processed_at)return 2;return 3;};
   return score(a)-score(b)||new Date(a.first_discovered_at).getTime()-new Date(b.first_discovered_at).getTime();
  });
  const queue=eligible.slice(0,limit);
  const {data:developments}=await admin.from("developments").select("id,name,normalized_name,address,neighborhood,developer_id,verification_status,canonical_key,total_units,construction_stage,development_type,property_types,extra_attributes").eq("municipality_id",CITY_ID);
  const {data:developerRows}=await admin.from("developers").select("id,cnpj");
  const developerRootById=new Map((developerRows??[]).map((d:any)=>[d.id,String(d.cnpj??"").replace(/\D/g,"").slice(0,8)]));
  const results:any[]=[];let materialized=0,matched=0,verified=0,failed=0;
  for(const c of queue){
   try{
    const source=(await admin.from("data_sources").select("id,name,source_type,base_url").eq("id",c.source_id).maybeSingle()).data;
    const raw=c.raw_claims??{};
    let textContent="";let pageHash:string|null=null;let fetchError:string|null=null;
    const detailUrl=raw.detail_url??raw.kenlo_detail_pages?.[raw.listing_reference]?.detail_url??null;
    const targetUrl=detailUrl??c.source_url;
    const rawCnpj=cnpjDigits(findCnpj(raw));
    const genericCatalog=!detailUrl&&/\/imoveis\/novos\/|\/lancamentos(?:[/?]|$)|\/campina-grande(?:[/?]|$)/i.test(c.source_url??"");
    const skipPageFetch=genericCatalog||(source?.source_type==="business_directory"&&!detailUrl)||(!!rawCnpj&&["municipal_official_document","official_government"].includes(source?.source_type)&&!detailUrl);
    if(targetUrl&&!skipPageFetch){try{const page=await fetchPage(targetUrl);textContent=page.text.slice(0,40000);pageHash=page.hash;}catch(e){fetchError=String(e);}}
    const cnpj=cnpjDigits(findCnpj(raw,textContent));
    let reg:any=null;let developerId:string|null=null;let cnpjError:string|null=null;
    if(cnpj&&cnpjSourceId){
     try{reg=await verifyCnpj(cnpj);developerId=await upsertDeveloper(cnpj,reg,cnpjSourceId,"https://brasilapi.com.br/api/cnpj/v1/"+cnpj);verified++;}
     catch(e){cnpjError=e instanceof Error?e.message:JSON.stringify(e);}
    }
    const addr=extractProjectAddress(c,reg);
    const combined=norm(c.candidate_name);
    const identityName=projectNorm(c.candidate_name);
    const candidateUnits=Number(raw.units??raw.claimed_units??raw.total_units)||null;
    const isCommercial=/mall|shopping|centro comercial|galeria comercial|salas comerciais|lojas comerciais/i.test(c.candidate_name)||raw.property_type_hint==="commercial";
    const isMixed=/uso misto|mixed use|residencial e comercial/i.test(c.candidate_name)||raw.property_type_hint==="mixed";
    const hasNeighborhoodConflict=Array.isArray(raw.neighborhood_conflict)&&raw.neighborhood_conflict.length>1;
    const candidateNeighborhood=neighborhoodFrom(c.claimed_address);
    const branchIdentityOk=source?.source_type!=="business_directory"||(Number(cnpj?.slice(8,12))>1||/FILIAL/i.test(String(reg?.descricao_identificador_matriz_filial??"")));
    const directProjectAddressOk=source?.source_type==="business_directory"?branchIdentityOk:!!c.claimed_address;
    const canAutoMaterialize=branchIdentityOk&&directProjectAddressOk;
    const sourceTrustedLocation=["municipal_official_document","official_government","official_public_record"].includes(source?.source_type)||(source?.source_type==="business_directory"&&branchIdentityOk);
    const exact=(developments??[]).filter((d:any)=>{
      const sameName=projectNorm(d.name)===identityName||projectNorm(d.normalized_name??"")===identityName;
      const canonicalRoot=developerRootById.get(d.developer_id);
      const candidateRoot=cnpj?cnpj.slice(0,8):null;
      const sameDeveloper=(!!developerId&&d.developer_id===developerId)||!!candidateRoot&&!!canonicalRoot&&candidateRoot===canonicalRoot;
      const developerCompatible=!developerId||!d.developer_id||sameDeveloper;
      const oldNeighborhood=norm(d.neighborhood??"");
      const newNeighborhood=norm(candidateNeighborhood??"");
      const locationCompatible=!hasNeighborhoodConflict&&(!newNeighborhood||!oldNeighborhood||newNeighborhood===oldNeighborhood||newNeighborhood.includes(oldNeighborhood)||oldNeighborhood.includes(newNeighborhood));
      return sameName&&developerCompatible&&(sameDeveloper?!hasNeighborhoodConflict:locationCompatible);
    });
    let developmentId:string|null=null;
    if(exact.length===1){
     developmentId=exact[0].id;matched++;
     await admin.from("developments").update({neighborhood:sourceTrustedLocation&&addr.neighborhood?addr.neighborhood:(exact[0].neighborhood??addr.neighborhood??undefined),address:sourceTrustedLocation&&addr.address?addr.address:(exact[0].address??addr.address??undefined),last_verified_at:new Date().toISOString(),verification_status:exact[0].verification_status==="unverified"?"partially_verified":exact[0].verification_status,developer_id:exact[0].developer_id??developerId??undefined,total_units:exact[0].total_units??candidateUnits??undefined,construction_stage:stageFor(c.claimed_stage)==="completed"?"completed":exact[0].construction_stage??undefined,development_type:exact[0].development_type??(isCommercial?"commercial":isMixed?"mixed":"residential"),property_types:exact[0].property_types??(isCommercial?["commercial_unit"]:isMixed?["apartment","commercial_unit"]:["apartment"]),extra_attributes:{...(exact[0].extra_attributes??{}),candidate_source_url:c.source_url,official_candidate_claims:raw},updated_at:new Date().toISOString()}).eq("id",developmentId);
     await admin.from("development_candidate_matches").upsert({candidate_id:c.id,development_id:developmentId,match_status:"confirmed",match_method:"exact_normalized_name",confidence:99,source_id:c.source_id,evidence:{candidate_name:c.candidate_name,canonical_name:exact[0].name,source_url:c.source_url,cnpj:cnpj??null,automated_rule:"unique exact normalized name"},verified_at:new Date().toISOString(),updated_at:new Date().toISOString()},{onConflict:"candidate_id"});
     await admin.from("discovery_candidates").update({canonical_development_id:developmentId,proposed_developer_id:developerId??c.proposed_developer_id,review_status:"accepted",reviewer_notes:"Vinculado automaticamente por correspondência única de nome normalizado; verificar demais campos no histórico de evidências."}).eq("id",c.id);
    }else if(!c.canonical_development_id&&cnpj&&reg&&/ATIVA/i.test(reg.descricao_situacao_cadastral??"")&&reg.municipio?.toLowerCase()==="campina grande"&&addr.neighborhood&&brandName(c.candidate_name)&&source&&["municipal_official_document","official_government","official_public_record","business_directory"].includes(source.source_type)&&canAutoMaterialize){
     const baseKey="campina-grande:"+slug(c.candidate_name);
     const keyCollision=(developments??[]).some((d:any)=>d.canonical_key===baseKey);
     const key=keyCollision?baseKey+"-"+(cnpj?cnpj.slice(-4):slug(c.candidate_name).slice(-4)):baseKey;
     const prior=(developments??[]).find((d:any)=>d.canonical_key===key);
     if(prior){developmentId=prior.id;matched++;}
     else{
      const payload={municipality_id:CITY_ID,developer_id:developerId,name:c.candidate_name,normalized_name:combined,development_type:isCommercial?"commercial":isMixed?"mixed":"residential",property_types:isCommercial?["commercial_unit"]:isMixed?["apartment","commercial_unit"]:["apartment"],total_units:candidateUnits,sales_status:"unknown",construction_stage:stageFor(c.claimed_stage),address:addr.address,neighborhood:addr.neighborhood,city:"Campina Grande",state_code:"PB",verification_status:"partially_verified",last_verified_at:new Date().toISOString(),public_listing:false,primary_source_id:c.source_id,source_confidence:c.confidence??70,canonical_key:key,extra_attributes:{auto_created_from_candidate:true,identity_evidence:"active CNPJ branch + project trade name + municipality/neighborhood",candidate_id:c.id,source_url:c.source_url,registered_cnpj:cnpj,registered_company:reg.razao_social,project_address_provenance:addr.provenance,public_catalog_gate:"closed",unit_availability:"unknown"}};
      const {data:created,error:createError}=await admin.from("developments").insert(payload).select("id,name,normalized_name,address,neighborhood,developer_id,verification_status,canonical_key").single();
      if(createError)throw createError;developmentId=created.id;(developments as any[]).push(created);materialized++;
     }
     if(developmentId){
      await admin.from("development_candidate_matches").upsert({candidate_id:c.id,development_id:developmentId,match_status:"confirmed",match_method:"verified_cnpj_branch_identity",confidence:96,source_id:c.source_id,evidence:{cnpj,trade_name:reg.nome_fantasia,registered_address:reg.logradouro,neighborhood:addr.neighborhood,source_url:c.source_url,automated_rule:"active CNPJ branch, matching project trade name, Campina Grande address"},verified_at:new Date().toISOString(),updated_at:new Date().toISOString()},{onConflict:"candidate_id"});
      await admin.from("discovery_candidates").update({canonical_development_id:developmentId,proposed_developer_id:developerId,review_status:"accepted",reviewer_notes:"Materializado como parcialmente verificado para ficha interna do corretor; catálogo público permanece fechado."}).eq("id",c.id);
     }
    }
    if(developerId)await admin.from("discovery_candidates").update({proposed_developer_id:developerId}).eq("id",c.id);
    const legal={cnpj,legal_name:reg?.razao_social??null,trade_name:reg?.nome_fantasia??null,status:reg?.descricao_situacao_cadastral??null,status_code:reg?.situacao_cadastral??null,opened_at:reg?.data_inicio_atividade??null,cnae:reg?.cnae_fiscal_descricao??null,registered_address:reg?{street:reg.logradouro??null,number:reg.numero??null,district:reg.bairro??null,city:reg.municipio??null,state:reg.uf??null,postal_code:reg.cep??null}:null,phone:reg?.ddd_telefone_1??null,email:reg?.email??null,verified_at:reg?new Date().toISOString():null};
    const enrichment={last_processed_at:new Date().toISOString(),status:cnpjError?"partial":cnpj?"verified_cnpj":fetchError?"partial":"reviewed",target_url:targetUrl,source_page_hash:pageHash,fetch_error:fetchError,cnpj_error:cnpjError,cnpj,legal_entity:legal,project_address:addr.address,neighborhood:addr.neighborhood,address_provenance:addr.provenance,canonical_development_id:developmentId,developer_id:developerId,broker_internal_ready_candidate:!!developmentId&&!!addr.neighborhood,public_catalog_ready:false,unit_availability:"not_confirmed",next_missing_fields:["incorporation_registry_certificate","current_price","unit_level_stock","project_media","construction_stage_confirmation"].filter(x=>!(raw[x]))};
    const updatedRaw={...raw,radar_enrichment:enrichment};
    if(textContent){
     const facts:any={};
     const patterns:any={registry_number:/(?:R\s*[-/]\s*\d+\s*[-/]\s*[\d.]+|R\.I\.\s*\d+\s*[-/]\s*[\d.]+)/i,phone:/(?:\+?55\s*)?\(?\d{2}\)?\s*9?\d{4}[-. ]?\d{4}/,email:/[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}/i,price:/R\$\s*[\d.]+(?:,\d{2})?/i,area:/(\d+(?:[,.]\d+)?)\s*m²/i,bedrooms:/(\d+)\s*(?:quartos|dormitórios)/i};
     for(const [k,re] of Object.entries(patterns)){const m=textContent.match(re as RegExp);if(m)facts[k]=m[0];}
     if(Object.keys(facts).length)updatedRaw.radar_enrichment.page_facts=facts;
    }
    await admin.from("discovery_candidates").update({raw_claims:updatedRaw,last_seen_at:new Date().toISOString()}).eq("id",c.id);
    if(cnpj&&reg&&cnpjSourceId)await evidence(cnpjSourceId,c.id,"cnpj_verified",legal,"https://brasilapi.com.br/api/cnpj/v1/"+cnpj,99,developerId,developmentId);
    if(addr.address)await evidence(c.source_id,c.id,"project_address_claim", {address:addr.address,neighborhood:addr.neighborhood,provenance:addr.provenance},c.source_url,c.confidence??70,developerId,developmentId);
    if(developmentId)await evidence(c.source_id,c.id,"candidate_to_canonical_link",{development_id:developmentId,method:exact.length?"exact_normalized_name":"verified_cnpj_branch_identity"},c.source_url,96,developerId,developmentId);
    if(c.source_id){
     const ext="candidate-enrichment:"+c.id;
     const payload={candidate_id:c.id,candidate_name:c.candidate_name,source_url:targetUrl,source_page_hash:pageHash,legal_entity:legal,project_address:addr,canonical_development_id:developmentId,observed_at:new Date().toISOString()};
     const {data:old}=await admin.from("source_records").select("id").eq("source_id",c.source_id).eq("external_id",ext).maybeSingle();
     if(old)await admin.from("source_records").update({payload,payload_hash:await hash(JSON.stringify(payload)),last_seen_at:new Date().toISOString(),last_changed_at:new Date().toISOString(),canonical_development_id:developmentId,developer_id:developerId,candidate_id:c.id,source_url:targetUrl}).eq("id",old.id);
     else await admin.from("source_records").insert({source_id:c.source_id,external_id:ext,entity_type:"candidate_enrichment_snapshot",payload,payload_hash:await hash(JSON.stringify(payload)),source_url:targetUrl,candidate_id:c.id,developer_id:developerId,canonical_development_id:developmentId});
    }
    results.push({candidate:c.candidate_name,cnpj,neighborhood:addr.neighborhood,developer_verified:!!developerId,canonical_development_id:developmentId,status:enrichment.status});
   }catch(e){
    failed++;const msg=String(e);
    await admin.from("discovery_candidates").update({raw_claims:{...(c.raw_claims??{}),radar_enrichment:{...(c.raw_claims?.radar_enrichment??{}),last_processed_at:new Date().toISOString(),status:"error",error:msg}}}).eq("id",c.id);
    results.push({candidate:c.candidate_name,error:msg});
   }
  }
  const postPipeline:Record<string,any>={};
  for(const fn of ["radar_link_cross_source_candidates","radar_refresh_all_candidate_clusters","radar_materialize_multisource_clusters","radar_project_confirmed_kenlo_details"]){
   const {data,error}=await admin.rpc(fn);
   postPipeline[fn]=error?{status:"error",message:error.message}:{status:"success",data};
  }
  const pipelineFailures=Object.values(postPipeline).filter((x:any)=>x.status==="error").length;
  const totalFailures=failed+pipelineFailures;
  const finished=new Date().toISOString();
  await admin.from("collection_runs").update({status:totalFailures?"partial":"success",finished_at:finished,records_seen:queue.length+discovery.length,records_inserted:discovery.length+materialized,records_updated:matched+verified,error_summary:totalFailures?totalFailures+" falhas entre enriquecimento e pipeline; detalhes em metrics.":null,metrics:{directory_candidates_discovered:discovery.length,directory_discovery_errors:discoveryErrors,candidates_processed:queue.length,cnpj_verified:verified,canonical_matches:matched,canonical_materialized:materialized,failures:failed,pipeline_failures:pipelineFailures,post_enrichment_pipeline:postPipeline,results}}).eq("id",runId);
  await admin.from("collection_schedules").update({last_started_at:finished,last_finished_at:finished,last_status:totalFailures?"partial":"success",updated_at:finished}).eq("name","every_3h_candidate_discovery_and_enrichment");
  return new Response(JSON.stringify({ok:totalFailures===0,directory_candidates_discovered:discovery.length,candidates_processed:queue.length,cnpj_verified:verified,canonical_matches:matched,canonical_materialized:materialized,failed,pipeline_failures:pipelineFailures,post_enrichment_pipeline:postPipeline,results,discovery_errors:discoveryErrors}),{status:totalFailures?207:200,headers:cors});
 }catch(e){
  const finished=new Date().toISOString();if(runId)await admin.from("collection_runs").update({status:"failed",finished_at:finished,error_summary:String(e)}).eq("id",runId);
  await admin.from("collection_schedules").update({last_finished_at:finished,last_status:"failed",updated_at:finished}).eq("name","every_3h_candidate_discovery_and_enrichment");
  return new Response(JSON.stringify({ok:false,error:String(e)}),{status:500,headers:cors});
 }
});