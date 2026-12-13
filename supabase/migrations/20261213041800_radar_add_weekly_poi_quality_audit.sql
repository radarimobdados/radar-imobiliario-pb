insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
select 'Radar - Auditoria semanal de qualidade de POIs','internal_quality_audit','internal://poi-quality-audit','internal_sql','Auditoria interna de coordenadas, limite municipal, categorias, duplicidades, atualização e cobertura de POIs em raio de 1 km; não coleta dados externos.',true,'weekly',100,'{"city_ibge":"2504009","radius_m":1000}'::jsonb
where not exists(select 1 from public.data_sources where base_url='internal://poi-quality-audit');

create or replace function public.radar_poi_quality_audit()
returns jsonb language plpgsql security definer set search_path=public,extensions as $$
declare v_source uuid; v_run uuid; v_metrics jsonb; v_total integer;
begin
 select id into v_source from public.data_sources where base_url='internal://poi-quality-audit' limit 1;
 if v_source is null then raise exception 'POI audit source missing'; end if;
 insert into public.collection_runs(source_id,status,started_at,records_seen,records_inserted,records_updated,records_rejected,metrics)
 values(v_source,'running',now(),0,0,0,0,'{}'::jsonb) returning id into v_run;
 with boundary as (
  select st_setsrid(st_geomfromgeojson(boundary_geojson::text),4326) geom
  from public.municipality_boundaries b join public.municipalities m on m.id=b.municipality_id
  where m.ibge_code='2504009' order by b.observed_at desc limit 1
 ),
 poi_stats as (
  select count(*) total,
   count(*) filter(where p.latitude is null or p.longitude is null) missing_coordinates,
   count(*) filter(where p.category_id is null) missing_category,
   count(*) filter(where p.phone is null) missing_phone,
   count(*) filter(where p.website_url is null) missing_website,
   count(*) filter(where p.last_verified_at is null) never_verified,
   count(*) filter(where p.last_verified_at<now()-interval '180 days') stale_180d,
   count(*) filter(where boundary.geom is not null and p.latitude is not null and p.longitude is not null and st_contains(boundary.geom,st_setsrid(st_makepoint(p.longitude,p.latitude),4326))) inside_boundary,
   count(*) filter(where boundary.geom is not null and p.latitude is not null and p.longitude is not null and not st_contains(boundary.geom,st_setsrid(st_makepoint(p.longitude,p.latitude),4326))) outside_boundary
  from public.points_of_interest p cross join boundary
 ),
 duplicates as (
  select count(*) duplicate_groups,sum(n-1) duplicate_excess from (
   select lower(trim(name)),round(latitude::numeric,4),round(longitude::numeric,4),count(*) n
   from public.points_of_interest where latitude is not null and longitude is not null
   group by 1,2,3 having count(*)>1
  ) d
 ),
 categories as (
  select coalesce(jsonb_agg(jsonb_build_object('category',category,'subcategory',subcategory,'count',n) order by n desc),'[]'::jsonb) category_distribution
  from (select c.category,c.subcategory,count(*) n from public.points_of_interest p left join public.poi_categories c on c.id=p.category_id group by c.category,c.subcategory) x
 ),
 coverage as (
  select coalesce(jsonb_agg(jsonb_build_object('development',d.name,'poi_within_1km',x.n) order by d.name),'[]'::jsonb) development_coverage
  from public.developments d cross join lateral(select count(*) n from public.points_of_interest p where d.location is not null and p.location is not null and st_dwithin(p.location,d.location,1000)) x
 )
 select jsonb_build_object('municipality','Campina Grande/PB','municipality_ibge','2504009','audit_at',now(),
  'total',p.total,'inside_boundary',p.inside_boundary,'outside_boundary',p.outside_boundary,
  'missing_coordinates',p.missing_coordinates,'missing_category',p.missing_category,'missing_phone',p.missing_phone,
  'missing_website',p.missing_website,'never_verified',p.never_verified,'stale_180d',p.stale_180d,
  'duplicate_groups',d.duplicate_groups,'duplicate_excess',d.duplicate_excess,
  'category_distribution',c.category_distribution,'development_coverage_1km',v.development_coverage)
 into v_metrics from poi_stats p cross join duplicates d cross join categories c cross join coverage v;
 v_total:=coalesce((v_metrics->>'total')::integer,0);
 update public.collection_runs set status='success',finished_at=now(),records_seen=v_total,
  records_rejected=coalesce((v_metrics->>'outside_boundary')::integer,0)+coalesce((v_metrics->>'duplicate_excess')::integer,0),
  metrics=v_metrics where id=v_run;
 update public.data_sources set last_success_at=now(),last_attempt_at=now() where id=v_source;
 return v_metrics;
exception when others then
 if v_run is not null then update public.collection_runs set status='failed',finished_at=now(),error_summary=sqlerrm where id=v_run; end if;
 raise;
end $$;
revoke all on function public.radar_poi_quality_audit() from public,anon,authenticated;
grant execute on function public.radar_poi_quality_audit() to service_role;
do $$ declare v_job bigint; begin
 select jobid into v_job from cron.job where jobname='radar-weekly-poi-quality-audit-monday' limit 1;
 if v_job is not null then perform cron.unschedule(v_job); end if;
 perform cron.schedule('radar-weekly-poi-quality-audit-monday','30 11 * * 1','select public.radar_poi_quality_audit();');
end $$;
