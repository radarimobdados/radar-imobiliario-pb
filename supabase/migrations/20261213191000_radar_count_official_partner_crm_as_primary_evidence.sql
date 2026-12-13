
do $$
declare
 v_sql text;
 v_old_price text:='AND (ps.source_type = ANY (ARRAY[''developer_official_site''::text, ''broker_listing''::text]))';
 v_new_price text:='AND ((ps.source_type = ANY (ARRAY[''developer_official_site''::text, ''broker_listing''::text])) OR (ps.source_type = ''partner_catalog''::text AND ps.configuration ->> ''role'' = ''developer_sales_crm''))';
 v_old_availability text:='AND aps.source_type = ''developer_official_site''::text';
 v_new_availability text:='AND (aps.source_type = ''developer_official_site''::text OR (aps.source_type = ''partner_catalog''::text AND aps.configuration ->> ''role'' = ''developer_sales_crm''))';
begin
 v_sql:=pg_get_viewdef('public.development_broker_readiness'::regclass,true);
 if position(v_old_price in v_sql)=0 then raise exception 'Expected primary price predicate not found in readiness view'; end if;
 if position(v_old_availability in v_sql)=0 then raise exception 'Expected primary availability predicate not found in readiness view'; end if;
 v_sql:=replace(v_sql,v_old_price,v_new_price);
 v_sql:=replace(v_sql,v_old_availability,v_new_availability);
 execute 'create or replace view public.development_broker_readiness as '||v_sql;
end $$;

update public.developments
set sales_status='available',
 last_verified_at=now(),
 extra_attributes=extra_attributes||jsonb_build_object('availability_basis','Official Planta page lists seven named floor plans under "Plantas disponíveis"; individual unit codes and quantity remain unpublished.')
where canonical_key='campina-grande|noz' and sales_status='unknown';

insert into public.availability_observations(development_id,availability,observed_at,source_id,source_url,confidence,metadata)
select d.id,'available',now(),s.id,s.base_url,90,
 jsonb_build_object('official_claim','Plantas disponíveis','plan_labels',jsonb_build_array('Loft 04','Loft 05','Loft 07','Loft 09','Final 01','Final 02','Final 10'),
  'unit_level_stock','not published; only floor plan labels are visible')
from public.developments d join public.data_sources s on s.name='Planta Empreendimentos - NÓZ official detail'
where d.canonical_key='campina-grande|noz'
and not exists(select 1 from public.availability_observations a where a.development_id=d.id and a.source_id=s.id and a.observed_at>now()-interval '1 day');

update public.developments
set registry_number='R11-121.939',last_verified_at=now(),
 extra_attributes=extra_attributes||jsonb_build_object('registry_number_source','Ourovel official price table PDF dated 25/11/2026',
  'price_table_date','2026-11-25','unit_stock_semantics','Price table lists unit prices but does not explicitly state which units are available/reserved/sold.')
where canonical_key='campina-grande|residencialleidsonfarias';

insert into public.evidence_records(source_id,development_id,developer_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select s.id,d.id,d.developer_id,'incorporation_registry',
 jsonb_build_object('registry_number','R11-121.939','source_document','Ourovel official price table','table_date','2026-11-25',
  'unit_count_in_current_table',22,'availability_status','not published'),
 s.base_url,98,'2026-11-25T12:00:00-03:00'::timestamptz,true
from public.data_sources s,public.developments d
where s.name='Ourovel - Residencial Leidson Farias official detail'
 and d.canonical_key='campina-grande|residencialleidsonfarias'
 and not exists(select 1 from public.evidence_records e where e.development_id=d.id and e.source_id=s.id
  and e.field_name='incorporation_registry' and e.is_current=true);
