import { createClient } from "npm:@supabase/supabase-js@2";

const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Content-Type":"application/json"};
const admin=createClient(Deno.env.get("SUPABASE_URL")!,Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,{auth:{persistSession:false}});
function clean(value:string):string {
 return value.replace(/<script[\s\S]*?<\/script>/gi," ").replace(/<style[\s\S]*?<\/style>/gi," ").replace(/<[^>]+>/g," ").replace(/&nbsp;|&#160;/gi," ").replace(/&amp;|&#0*38;|&#x26;/gi,"&").replace(/&quot;/gi,'"').replace(/&#39;|&apos;/gi,"'").replace(/&lt;/gi,"<").replace(/&gt;/gi,">").replace(/\s+/g," ").trim();
}
function numberBR(value:string|undefined|null):number|null {
 if(!value)return null;
 const n=Number(value.replace(/\./g,"").replace(",",".").replace(/[^\d.-]/g,""));
 return Number.isFinite(n)?n:null;
}
function dateBR(value:string|undefined|null):string|null {
 if(!value)return null;
 const m=value.match(/(\d{2})\/(\d{2})\/(\d{4})/);
 return m?m[3]+"-"+m[2]+"-"+m[1]:null;
}
async function sha256(value:string):Promise<string>{
 const digest=await crypto.subtle.digest("SHA-256",new TextEncoder().encode(value));
 return Array.from(new Uint8Array(digest)).map(x=>x.toString(16).padStart(2,"0")).join("");
}
function parseDetail(html:string){
 const text=clean(html);
 const compareStart=text.indexOf("Compare as configurações");
 const techStart=compareStart>=0?text.indexOf("Ficha técnica",compareStart):-1;
 const configText=compareStart>=0?text.slice(compareStart,techStart>compareStart?techStart:undefined):text;
 const unitTypes:any[]=[];
 const blocks=[...configText.matchAll(/(?:Apartamento|Garden)\s*[·•]\s*ref\.?\s*([A-Z0-9-]+)\s*[·•]\s*([\d.,]+)\s*m²([\s\S]*?)(?=(?:Apartamento|Garden)\s*[·•]\s*ref\.?|$)/gi)];
 for(const m of blocks){
  const block=m[3]??"";
  const stock=numberBR((block.match(/Estoque informado\s*:?\s*([\d.]+)/i)??[])[1]);
  const price=numberBR((block.match(/Preço informado\s*:?\s*R\$\s*([\d.,]+)/i)??[])[1]);
  const bedrooms=numberBR((block.match(/(\d+)\s*(?:dormitórios|dormitório|quartos|quarto)/i)??[])[1]);
  const suites=numberBR((block.match(/(\d+)\s*suítes?/i)??[])[1]);
  const bathrooms=numberBR((block.match(/(\d+)\s*banheiros?/i)??[])[1]);
  const parking=numberBR((block.match(/(\d+)\s*vagas?/i)??[])[1]);
  const area=numberBR(m[2]);
  unitTypes.push({reference:m[1],unit_type_name:(m[0].startsWith("Garden")?"Garden":"Apartamento")+" ref. "+m[1]+" · "+m[2]+" m²",area_m2:area,bedrooms,suites,bathrooms,parking_spaces:parking,reported_stock:stock,last_reported_price:price,availability_status:stock===null?"unknown":stock>0?"reported_available":"sold_out",extra_attributes:{unit_reference_type:"catalog_configuration_not_physical_unit",source_excerpt:block.slice(0,1200)}});
 }
 const stocks=[...text.matchAll(/Estoque informado\s*:?\s*([\d.]+)/gi)].map(m=>numberBR(m[1])).filter((x):x is number=>x!==null);
 const totalUnits=numberBR((text.match(/Unidades totais\s*:?\s*([\d.]+)/i)??[])[1]);
 const towers=numberBR((text.match(/Torres\s*:?\s*(\d+)/i)??[])[1]);
 const floors=numberBR((text.match(/Pavimentos\s*:?\s*(\d+)/i)??[])[1]);
 const apartmentsPerFloor=numberBR((text.match(/Apartamentos por andar\s*:?\s*(\d+)/i)??[])[1]);
 const delivery=dateBR((text.match(/Entrega informada\s*:?\s*(\d{2}\/\d{2}\/\d{4})/i)??[])[1]);
 const launch=dateBR((text.match(/Lançamento\s*:?\s*(\d{2}\/\d{2}\/\d{4})/i)??[])[1]);
 const address=(text.match(/((?:Rua|Avenida|Av\.|Rodovia)\s+[^·]{4,100})\s*·\s*CEP/i)??[])[1]?.trim()??null;
 const postal=(text.match(/CEP\s*([\d-]{8,9})/i)??[])[1]??null;
 const neighborhood=(text.match(/CEP\s*[\d-]{8,9}\s*·\s*([^·]+?)\s*·\s*Campina Grande/i)??[])[1]?.trim()??null;
 const coords=html.match(/query=(-?\d+\.\d+)(?:%2C|,)(-?\d+\.\d+)/i);
 const lat=coords?Number(coords[1]):null, lon=coords?Number(coords[2]):null;
 const stage=/em construção|em obras|obra em andamento/i.test(text)?"under_construction":/pronto para morar|concluído|entregue/i.test(text)?"completed":null;
 const title=clean((html.match(/<title[^>]*>([\s\S]*?)<\/title>/i)??[])[1]??"");
 const updatedLabel=(title+" "+text).match(/Atualizado há (\d+) dias?/i)?.[0]??null;
 const updatedDays=updatedLabel?Number((updatedLabel.match(/(\d+)/)??[])[1]):null;
 const sourceUpdatedAt=updatedDays!==null?new Date(Date.now()-updatedDays*86400000).toISOString():null;
 const reportedStockTotal=stocks.length?stocks[stocks.length-1]:null;
 const firstPrice=numberBR((text.match(/A partir de\s*R\$\s*([\d.,]+)/i)??[])[1])??(unitTypes.map(x=>x.last_reported_price).filter((x:any)=>x!==null).sort((a:number,b:number)=>a-b)[0]??null);
 return {title,source_updated_label:updatedLabel,source_updated_at:sourceUpdatedAt,text_excerpt:text.slice(0,10000),configuration_excerpt:configText.slice(0,5000),total_units:totalUnits,total_towers:towers,floors_per_tower:floors,apartments_per_floor:apartmentsPerFloor,estimated_delivery_date:delivery,launch_date:launch,address,postal_code:postal,neighborhood,latitude:lat,longitude:lon,construction_stage:stage,reported_stock_total:reportedStockTotal,starting_price:firstPrice,unit_types:unitTypes};
}
Deno.serve(async(req:Request)=>{
 if(req.method==="OPTIONS")return new Response("ok",{headers:cors});
 if(req.method!=="POST")return new Response(JSON.stringify({ok:false,error:"Method not allowed"}),{status:405,headers:cors});
 const body=await req.json().catch(()=>({}));
 const force=body?.force===true;
 const now=new Date();
 try{
  const {data:source,error:sourceError}=await admin.from("data_sources").select("id,name,configuration,last_success_at,last_attempt_at").eq("name","Yincorp/Órulo - Catálogo de empreendimentos").single();
  if(sourceError||!source)throw sourceError??new Error("Yincorp source missing");
  if(!force&&source.last_success_at&&Date.now()-new Date(source.last_success_at).getTime()<24*3600000)return new Response(JSON.stringify({ok:true,skipped:"success cooldown"}),{headers:cors});
  if(!force&&source.last_attempt_at&&Date.now()-new Date(source.last_attempt_at).getTime()<12*3600000)return new Response(JSON.stringify({ok:true,skipped:"attempt cooldown"}),{headers:cors});
  await admin.from("data_sources").update({last_attempt_at:now.toISOString()}).eq("id",source.id);
  const pages=source.configuration?.detail_pages??[];
  if(!Array.isArray(pages)||pages.length===0)throw new Error("Yincorp detail_pages configuration is empty");
  const results:any[]=[];
  for(const page of pages){
   const {data:run,error:runError}=await admin.from("collection_runs").insert({source_id:source.id,status:"running",started_at:new Date().toISOString()}).select("id").single();
   if(runError){results.push({canonical_key:page.canonical_key,error:String(runError)});continue;}
   try{
    const response=await fetch(page.url,{headers:{"User-Agent":"RadarImobiliarioPB/1.0 (catalog detail refresh)","Accept":"text/html,application/xhtml+xml"},signal:AbortSignal.timeout(20000),redirect:"follow"});
    if(!response.ok)throw new Error("HTTP "+response.status);
    const html=await response.text();
    const parsed=parseDetail(html);
    if(parsed.unit_types.length===0)throw new Error("Nenhuma configuração de unidade identificada; página não será considerada atualizada.");
    const hash=await sha256(html);
    const {data:development,error:devError}=await admin.from("developments").select("id,name,extra_attributes").eq("canonical_key",page.canonical_key).single();
    if(devError||!development)throw devError??new Error("Canonical development not found: "+page.canonical_key);
    const observedAt=new Date().toISOString(), dayStart=observedAt.slice(0,10)+"T00:00:00.000Z", dayEnd=observedAt.slice(0,10)+"T23:59:59.999Z";
    const update:any={source_confidence:75,extra_attributes:{...(development.extra_attributes??{}),reported_stock_total:parsed.reported_stock_total,stock_as_of:parsed.source_updated_at,source_updated_at:parsed.source_updated_at,source_updated_label:parsed.source_updated_label,unit_types_last_seen:observedAt,detail_page_hash:hash,availability_note:"Estoque e preços reportados pelo catálogo parceiro; reconfirmação direta ainda necessária."}};
    for(const [key,col] of [["total_units","total_units"],["total_towers","total_towers"],["floors_per_tower","floors_per_tower"],["estimated_delivery_date","estimated_delivery_date"],["launch_date","launch_date"],["address","address"],["postal_code","postal_code"],["neighborhood","neighborhood"],["latitude","latitude"],["longitude","longitude"],["construction_stage","construction_stage"]] as const){if(key==="postal_code"&&development.extra_attributes?.postal_code_conflict)continue;if((parsed as any)[key]!==null&&(parsed as any)[key]!==undefined)update[col]=(parsed as any)[key];}
    if(parsed.reported_stock_total!==null){update.extra_attributes.reported_stock_total=parsed.reported_stock_total;update.extra_attributes.stock_status_claim=parsed.reported_stock_total>0?"reported_available":"reported_zero_stock";update.extra_attributes.stock_requires_direct_confirmation=true;}
    await admin.from("developments").update(update).eq("id",development.id);
    let inserted=0,updated=0;
    for(const unit of parsed.unit_types){
      const {data:priorType}=await admin.from("development_unit_types").select("*").eq("development_id",development.id).eq("external_reference",unit.reference).maybeSingle();
      const row={development_id:development.id,external_reference:unit.reference,unit_type_name:unit.unit_type_name||priorType?.unit_type_name,area_m2:unit.area_m2??priorType?.area_m2,bedrooms:unit.bedrooms??priorType?.bedrooms,suites:unit.suites??priorType?.suites,bathrooms:unit.bathrooms??priorType?.bathrooms,parking_spaces:unit.parking_spaces??priorType?.parking_spaces,last_reported_price:unit.last_reported_price??priorType?.last_reported_price,reported_stock:unit.reported_stock??priorType?.reported_stock,stock_as_of:unit.reported_stock===null?(priorType?.stock_as_of??null):parsed.source_updated_at,availability_status:unit.reported_stock===null?(priorType?.availability_status??"unknown"):unit.availability_status,source_id:source.id,source_url:page.url,confidence:75,extra_attributes:{...(priorType?.extra_attributes??{}),...unit.extra_attributes,source_updated_label:parsed.source_updated_label,source_updated_at:parsed.source_updated_at}};
      const {data:saved,error:unitError}=await admin.from("development_unit_types").upsert(row,{onConflict:"development_id,external_reference"}).select("id").single();
      if(unitError)throw unitError;
      if(priorType)updated++;else inserted++;
      if(unit.last_reported_price!==null){
       const {data:pricePrior}=await admin.from("price_observations").select("id").eq("unit_type_id",saved.id).eq("amount",unit.last_reported_price).gte("observed_at",dayStart).lte("observed_at",dayEnd).limit(1).maybeSingle();
       if(!pricePrior)await admin.from("price_observations").insert({development_id:development.id,unit_type_id:saved.id,price_type:"advertised_from",amount:unit.last_reported_price,currency:"BRL",observed_at:observedAt,source_id:source.id,source_url:page.url,confidence:75,source_updated_at:parsed.source_updated_at});
      }
      if(unit.reported_stock!==null){
       const {data:stockPrior}=await admin.from("availability_observations").select("id").eq("unit_type_id",saved.id).eq("reported_quantity",unit.reported_stock).gte("observed_at",dayStart).lte("observed_at",dayEnd).limit(1).maybeSingle();
       if(!stockPrior)await admin.from("availability_observations").insert({development_id:development.id,unit_type_id:saved.id,availability:unit.reported_stock>0?"available":"sold_out",reported_quantity:unit.reported_stock,observed_at:observedAt,source_id:source.id,source_url:page.url,confidence:parsed.source_updated_at?75:65,source_updated_at:parsed.source_updated_at});
      }
    }
    if(parsed.reported_stock_total!==null){
      const {data:stockPrior}=await admin.from("availability_observations").select("id").eq("development_id",development.id).is("unit_type_id",null).eq("reported_quantity",parsed.reported_stock_total).gte("observed_at",dayStart).lte("observed_at",dayEnd).limit(1).maybeSingle();
      if(!stockPrior)await admin.from("availability_observations").insert({development_id:development.id,availability:parsed.reported_stock_total>0?"available":"sold_out",reported_quantity:parsed.reported_stock_total,observed_at:observedAt,source_id:source.id,source_url:page.url,confidence:parsed.source_updated_at?75:65,source_updated_at:parsed.source_updated_at});
    }
    const payload={...parsed,canonical_key:page.canonical_key,source_url:page.url,fetched_at:observedAt,sha256:hash};
    const externalId="detail:"+page.canonical_key;
    const {data:existing}=await admin.from("source_records").select("id,first_seen_at,payload_hash").eq("source_id",source.id).eq("external_id",externalId).maybeSingle();
    if(existing)await admin.from("source_records").update({entity_type:"development",canonical_development_id:development.id,source_url:page.url,payload,payload_hash:hash,last_seen_at:observedAt,last_changed_at:existing.payload_hash===hash?undefined:observedAt}).eq("id",existing.id);
    else await admin.from("source_records").insert({source_id:source.id,external_id:externalId,entity_type:"development",canonical_development_id:development.id,source_url:page.url,payload,payload_hash:hash,first_seen_at:observedAt,last_seen_at:observedAt,last_changed_at:observedAt});
    await admin.from("evidence_records").update({is_current:false}).eq("development_id",development.id).eq("source_id",source.id).eq("field_name","catalog_detail_snapshot").eq("is_current",true);
    await admin.from("evidence_records").insert({source_id:source.id,development_id:development.id,field_name:"catalog_detail_snapshot",field_value:payload,source_url:page.url,confidence:75,observed_at:observedAt,is_current:true});
    await admin.from("collection_runs").update({status:"success",finished_at:observedAt,records_seen:parsed.unit_types.length,records_inserted:inserted,records_updated:updated,metrics:{canonical_key:page.canonical_key,reported_stock_total:parsed.reported_stock_total,unit_types:parsed.unit_types.length,prices:parsed.unit_types.filter((x:any)=>x.last_reported_price!==null).length,stock_configurations:parsed.unit_types.filter((x:any)=>x.reported_stock!==null).length,sha256:hash}}).eq("id",run.id);
    results.push({name:development.name,status:"success",unit_types:parsed.unit_types.length,reported_stock_total:parsed.reported_stock_total,inserted,updated});
   }catch(err){
    await admin.from("collection_runs").update({status:"failed",finished_at:new Date().toISOString(),error_summary:String(err)}).eq("id",run.id);
    results.push({canonical_key:page.canonical_key,status:"failed",error:String(err)});
   }
  }
  const successes=results.filter(x=>x.status==="success").length;
  if(successes===pages.length)await admin.from("data_sources").update({last_success_at:new Date().toISOString(),last_attempt_at:new Date().toISOString()}).eq("id",source.id);
  return new Response(JSON.stringify({ok:successes>0,processed:results.length,successes,results}),{status:successes>0?200:502,headers:cors});
 }catch(err){return new Response(JSON.stringify({ok:false,error:String(err)}),{status:500,headers:cors});}
});
