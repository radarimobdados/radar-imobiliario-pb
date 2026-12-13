
create or replace function public.radar_project_confirmed_kenlo_details()
returns jsonb
language plpgsql
security definer
set search_path=public,extensions
as $$
declare
 r record;
 v_unit jsonb;
 v_media jsonb;
 v_amenity text;
 v_normalized text;
 v_category text;
 v_amenity_id uuid;
 v_evidence_id uuid;
 v_units integer:=0;
 v_media_count integer:=0;
 v_amenities integer:=0;
 v_prices integer:=0;
 v_developments integer:=0;
 v_now timestamptz:=now();
begin
 for r in
  select distinct on (sr.external_id)
   sr.id record_id,sr.source_id,sr.candidate_id,sr.source_url,sr.payload,sr.external_id,
   m.development_id,d.name development_name
  from public.source_records sr
  join public.data_sources ds on ds.id=sr.source_id and ds.base_url='https://portal.kenlo.com.br/empreendimento/'
  join public.development_candidate_matches m on m.candidate_id=sr.candidate_id and m.match_status='confirmed'
  join public.developments d on d.id=m.development_id
  where sr.external_id like 'kenlo-detail:%'
  order by sr.external_id,sr.last_seen_at desc
 loop
  select id into v_evidence_id from public.evidence_records
   where source_id=r.source_id and candidate_id=r.candidate_id
    and field_name='kenlo_detail_snapshot:'||replace(r.external_id,'kenlo-detail:','')
    and is_current=true order by observed_at desc limit 1;

  update public.developments
  set address=case when nullif(trim(address),'') is null and coalesce((r.payload->>'address_conflict')::boolean,false)=false then nullif(r.payload->>'location_claim','') else address end,
   construction_stage=case when construction_stage in ('unknown','candidate') and nullif(r.payload->>'claimed_stage','') is not null then r.payload->>'claimed_stage' else construction_stage end,
   total_towers=coalesce(total_towers,nullif(r.payload->>'tower_count','')::integer),
   total_units=coalesce(total_units,case when coalesce(r.payload->>'description','') ~* '[0-9]{1,4}\\s+apartamentos' then (regexp_match(r.payload->>'description','([0-9]{1,4})\\s+apartamentos','i'))[1]::integer else null end),
   floors_per_tower=coalesce(floors_per_tower,case when coalesce(r.payload->>'description','') ~* '[0-9]{1,2}\\s+andares' then (regexp_match(r.payload->>'description','([0-9]{1,2})\\s+andares','i'))[1]::integer else null end),
   updated_at=v_now
  where id=r.development_id;
  v_developments:=v_developments+1;

  for v_unit in select value from jsonb_array_elements(coalesce(r.payload->'unit_table_rows','[]'::jsonb))
  loop
   insert into public.development_unit_types(
    development_id,external_reference,unit_type_name,area_m2,area_min_m2,area_max_m2,
    bedrooms,suites,bathrooms,parking_spaces,availability_status,source_id,source_url,
    confidence,extra_attributes,updated_at
   ) values (
    r.development_id,
    r.external_id||':'||coalesce(v_unit->>'final','row')||':'||coalesce(v_unit->>'floor',''),
    coalesce(nullif(v_unit->>'unit_type',''),'Unidade'),
    nullif(v_unit->>'area_usable_m2','')::numeric,
    nullif(v_unit->>'area_usable_m2','')::numeric,
    nullif(v_unit->>'area_gross_m2','')::numeric,
    nullif(v_unit->>'bedrooms','')::integer,
    nullif(v_unit->>'suites','')::integer,
    nullif(v_unit->>'bathrooms','')::numeric,
    nullif(v_unit->>'parking','')::integer,
    'unknown',r.source_id,r.source_url,70,
    jsonb_build_object('floor_range',v_unit->>'floor','unit_final',v_unit->>'final','listing_reference',r.external_id,'data_classification','advertised_floorplan_not_individual_unit','observed_at',r.payload->>'observed_at'),
    v_now
   )
   on conflict(development_id,external_reference) do update set
    unit_type_name=excluded.unit_type_name,area_m2=excluded.area_m2,
    area_min_m2=excluded.area_min_m2,area_max_m2=excluded.area_max_m2,
    bedrooms=excluded.bedrooms,suites=excluded.suites,bathrooms=excluded.bathrooms,
    parking_spaces=excluded.parking_spaces,source_id=excluded.source_id,source_url=excluded.source_url,
    confidence=greatest(coalesce(public.development_unit_types.confidence,0),excluded.confidence),
    extra_attributes=excluded.extra_attributes,updated_at=v_now;
   v_units:=v_units+1;
  end loop;

  for v_media in select value from jsonb_array_elements(coalesce(r.payload->'media_items','[]'::jsonb))
  loop
   if nullif(v_media->>'url','') is not null then
    insert into public.media_assets(development_id,media_type,title,description,source_url,is_primary,captured_at,source_id,metadata)
    values(r.development_id,coalesce(nullif(v_media->>'media_type',''),'photo'),coalesce(nullif(v_media->>'alt',''),r.development_name),
     'Mídia publicada no anúncio de empreendimento; confirmar titularidade e atualidade antes de republicação.',
     v_media->>'url',false,nullif(r.payload->>'observed_at','')::timestamptz,r.source_id,
     jsonb_build_object('listing_reference',r.external_id,'candidate_id',r.candidate_id,'source_disclaimer',coalesce((r.payload->>'source_disclaimer')::boolean,true)))
    on conflict(source_url) do update set
     development_id=coalesce(public.media_assets.development_id,excluded.development_id),
     source_id=coalesce(public.media_assets.source_id,excluded.source_id),
     metadata=public.media_assets.metadata||excluded.metadata;
    v_media_count:=v_media_count+1;
   end if;
  end loop;

  for v_amenity in select jsonb_array_elements_text(coalesce(r.payload->'amenities','[]'::jsonb))
  loop
   v_normalized:=trim(both '_' from regexp_replace(translate(lower(trim(v_amenity)),
    'áàâãäéèêëíìîïóòôõöúùûüç','aaaaaeeeeiiiiooooouuuuc'),'[^a-z0-9]+','_','g'));
   v_category:=case
    when v_normalized ~ '(academia|fitness|musculacao)' then 'fitness'
    when v_normalized ~ '(piscina|playground|brinquedoteca|quadra|pista|jogos|pet|praca|gourmet|churrasqueira)' then 'leisure'
    when v_normalized ~ '(sauna|spa|hidromassagem|massagem)' then 'wellness'
    when v_normalized ~ '(portaria|seguranca|camera|guarita|incendio)' then 'security'
    when v_normalized ~ '(elevador|gerador|acessibilidade|acesso|agua|esgoto|gas|internet)' then 'infrastructure'
    when v_normalized ~ '(festas|coworking|salao)' then 'events'
    else 'other' end;
   insert into public.amenity_catalog(category,name,normalized_name)
   values(v_category,v_amenity,v_normalized)
   on conflict(normalized_name) do update set name=case when length(excluded.name)>length(public.amenity_catalog.name) then excluded.name else public.amenity_catalog.name end
   returning id into v_amenity_id;
   insert into public.development_amenities(development_id,amenity_id,status,details,source_evidence_id)
   values(r.development_id,v_amenity_id,'included','Característica anunciada em ficha pública; confirmação técnica/contratual pendente.',v_evidence_id)
   on conflict(development_id,amenity_id) do update set
    status='included',details=excluded.details,source_evidence_id=coalesce(excluded.source_evidence_id,public.development_amenities.source_evidence_id);
   v_amenities:=v_amenities+1;
  end loop;

  if nullif(r.payload->>'price_min_brl','') is not null and (r.payload->>'price_min_brl')::numeric>0 then
   if not exists(select 1 from public.price_observations p where p.development_id=r.development_id and p.source_id=r.source_id
    and p.source_url=r.source_url and p.price_type='advertised_from' and p.amount=(r.payload->>'price_min_brl')::numeric
    and p.observed_at>v_now-interval '7 days') then
    insert into public.price_observations(development_id,price_type,amount,observed_at,source_id,source_url,confidence,metadata)
    values(r.development_id,'advertised_from',(r.payload->>'price_min_brl')::numeric,
     coalesce(nullif(r.payload->>'observed_at','')::timestamptz,v_now),r.source_id,r.source_url,70,
     jsonb_build_object('listing_reference',r.external_id,'price_status',r.payload->>'price_status','source_disclaimer',coalesce((r.payload->>'source_disclaimer')::boolean,true)));
    v_prices:=v_prices+1;
   end if;
  end if;

  update public.evidence_records set is_current=false
   where source_id=r.source_id and development_id=r.development_id and field_name='kenlo_catalog_detail:'||r.external_id and is_current=true;
  insert into public.evidence_records(source_id,development_id,candidate_id,field_name,field_value,source_url,observed_at,confidence,is_current)
  values(r.source_id,r.development_id,r.candidate_id,'kenlo_catalog_detail:'||r.external_id,
   jsonb_build_object('listing_reference',r.external_id,'claimed_stage',r.payload->>'claimed_stage','location_claim',r.payload->>'location_claim',
    'registry_number_reported',r.payload->>'registry_number','unit_table_row_count',r.payload->>'unit_table_row_count',
    'amenity_count',r.payload->>'amenity_count','media_count',r.payload->>'media_count','source_disclaimer',coalesce((r.payload->>'source_disclaimer')::boolean,true)),
   r.source_url,coalesce(nullif(r.payload->>'observed_at','')::timestamptz,v_now),70,true);
 end loop;
 return jsonb_build_object('status','success','developments_touched',v_developments,'unit_types_upserted',v_units,
  'media_assets_upserted',v_media_count,'amenity_links_upserted',v_amenities,'price_observations_inserted',v_prices,'finished_at',now());
end;
$$;

insert into public.collection_schedules(name,cron_expression,timezone,enabled,config)
values('weekly_confirmed_kenlo_detail_projection','20 7 * * 1','America/Fortaleza',true,
 '{"function":"radar_project_confirmed_kenlo_details","scope":"Campina Grande","purpose":"projectar detalhes confirmados para catálogo canônico"}'::jsonb)
on conflict(name) do update set cron_expression=excluded.cron_expression,timezone=excluded.timezone,enabled=true,config=excluded.config,updated_at=now();

do $$
begin
 if not exists(select 1 from cron.job where jobname='radar-weekly-confirmed-kenlo-detail-projection-monday') then
  perform cron.schedule('radar-weekly-confirmed-kenlo-detail-projection-monday','20 10 * * 1',
   'select public.radar_project_confirmed_kenlo_details();');
 end if;
end $$;
