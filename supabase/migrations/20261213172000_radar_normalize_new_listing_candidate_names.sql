
create or replace function public.radar_clean_candidate_heading(p_value text)
returns text
language plpgsql
immutable
as $$
declare v text:=trim(coalesce(p_value,''));
begin
 v:=regexp_replace(v,'\\s*[—–]\\s*(seu novo|apartamento|casa|lançamento|imóvel|imovel).*$','','i');
 v:=regexp_replace(v,'^\\s*lançamento\\s+','','i');
 v:=regexp_replace(v,'^\\s*apartamento\\s+à\\s+venda\\s+no\\s+[^-–—]+\\s*[-–—]\\s*','','i');
 v:=regexp_replace(v,'^\\s*apartamento\\s+no\\s+[^[:space:]]+\\s+((residencial|residence|resort|club|park|home|village|mirante|inspire|eleve|life|trend|zuhaus|vibe|jardins|terras|aqua|alta)[^,]*)$','\\1','i');
 v:=regexp_replace(v,',\\s*(apartamentos?|casas?|studios?|flats?|lojas?|terrenos?|lotes?|com\\s+[0-9]+).*$','','i');
 v:=regexp_replace(v,'\\s+com\\s+[0-9]+.*$','','i');
 return trim(regexp_replace(v,'\\s+',' ','g'));
end $$;

with targets as (
 select c.id,c.candidate_name old_name,
  public.radar_clean_candidate_heading(c.candidate_name) clean_name,
  c.raw_claims
 from public.discovery_candidates c
 join public.data_sources ds on ds.id=c.source_id
 where ds.name in (
  'IACOINO Imobiliária - Catálogo de empreendimentos novos Campina Grande',
  'Gold Imóveis - Lançamentos Campina Grande',
  'Vieira e Silva Imobiliária - Lançamentos Campina Grande'
 )
), normalized as (
 select id,old_name,clean_name,
  'heading:'||trim(both '-' from regexp_replace(
   translate(lower(clean_name),'áàâãäéèêëíìîïóòôõöúùûüç','aaaaaeeeeiiiiooooouuuuc'),
   '[^a-z0-9]+','-','g')) new_key,
  raw_claims
 from targets
)
update public.discovery_candidates c
set candidate_name=n.clean_name,
 external_key=n.new_key,
 raw_claims=coalesce(n.raw_claims,'{}'::jsonb)||jsonb_build_object('source_heading_original',n.old_name,'normalized_heading',n.clean_name,'name_normalization','campina_listing_heading_v1'),
 review_status=case when n.clean_name ~* '^(apartamento|casa|im[oó]vel|flat|flats|terreno|sala|loja)\\b' and n.clean_name !~* '(residencial|residence|resort|home|club|park|village|mirante|inspire|eleve|life|trend|zuhaus|vibe|jardins|terras|aqua|alta|alpha|vitta|skyville|sierra|concept|prestige|n[oó]z|heron|mandriani|leidson)' then 'rejected' else c.review_status end
from normalized n where c.id=n.id;

do $$
begin
 if not exists(select 1 from cron.job where jobname='radar-weekly-cross-source-candidate-link-monday') then
  perform cron.schedule('radar-weekly-cross-source-candidate-link-monday','0 11 * * 1',
   'select public.radar_link_cross_source_candidates();');
 end if;
end $$;
