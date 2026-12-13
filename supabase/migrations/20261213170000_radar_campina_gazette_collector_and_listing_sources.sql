
-- Campina Grande only: add complementary public listing catalogs and the municipal official gazette.
insert into public.data_sources
(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
values
('IACOINO Imobiliária - Catálogo de empreendimentos novos Campina Grande','broker_listing_catalog','https://www.rodrigoiacoinoimoveis.com.br/imoveis/novos/campina-grande','public_web','Catálogo público de empreendimentos novos à venda em Campina Grande; anúncios são pistas comerciais e não confirmam estoque atual.',true,'weekly',75,'{"municipality":"Campina Grande","scope":"new_properties_for_sale","source_role":"discovery"}'::jsonb),
('Gold Imóveis - Lançamentos Campina Grande','broker_listing_catalog','https://goldimoveiscg.com.br/','public_web','Portal imobiliário local com lançamentos e imóveis novos à venda em Campina Grande; preço e estoque dependem de confirmação comercial.',true,'weekly',70,'{"municipality":"Campina Grande","scope":"new_properties_for_sale","source_role":"discovery"}'::jsonb),
('Vieira e Silva Imobiliária - Lançamentos Campina Grande','broker_listing_catalog','https://imobvieiraesilva.com.br/','public_web','Portal imobiliário local com lançamentos e empreendimentos novos em Campina Grande; anúncios são fontes secundárias.',true,'weekly',70,'{"municipality":"Campina Grande","scope":"new_properties_for_sale","source_role":"discovery"}'::jsonb),
('Prefeitura de Campina Grande - Semanário Oficial','official_government','https://campinagrande.pb.gov.br/category/semanario-oficial/','public_web','Índice oficial de edições e separatas do Semanário Oficial; coletar PDFs para identificar atos públicos relacionados a licenciamento, alvarás, habite-se e empreendimentos. Não é prova automática de disponibilidade comercial.',true,'weekly',95,'{"municipality":"Campina Grande","document_index":true,"collector":"radar-campina-gazette-collector","scope":"official_legal_evidence"}'::jsonb)
on conflict(name) do update set
 base_url=excluded.base_url,source_type=excluded.source_type,access_method=excluded.access_method,
 coverage_notes=excluded.coverage_notes,enabled=true,collection_frequency='weekly',
 reliability_score=excluded.reliability_score,configuration=excluded.configuration,updated_at=now();

insert into public.collection_schedules(name,cron_expression,timezone,enabled,config)
values('weekly_campina_gazette_refresh','0 9 * * 1','America/Fortaleza',true,
 '{"function":"radar-campina-gazette-collector","scope":"Campina Grande","purpose":"indexar atos municipais e evidências documentais"}'::jsonb)
on conflict(name) do update set cron_expression=excluded.cron_expression,timezone=excluded.timezone,enabled=true,config=excluded.config,updated_at=now();

create or replace function public.radar_campina_gazette_collector_health()
returns jsonb
language sql
security invoker
set search_path=public
as $$
 select jsonb_build_object(
  'source',ds.name,
  'enabled',ds.enabled,
  'last_success_at',ds.last_success_at,
  'last_attempt_at',ds.last_attempt_at,
  'last_run_status',cr.status,
  'last_run_at',cr.started_at,
  'last_run_records_seen',cr.records_seen,
  'last_run_error',cr.error_summary
 )
 from public.data_sources ds
 left join lateral (
  select * from public.collection_runs r where r.source_id=ds.id order by r.started_at desc limit 1
 ) cr on true
 where ds.name='Prefeitura de Campina Grande - Semanário Oficial'
 limit 1;
$$;

do $$
begin
 if not exists(select 1 from cron.job where jobname='radar-weekly-campina-gazette-monday') then
  perform cron.schedule(
   'radar-weekly-campina-gazette-monday',
   '0 12 * * 1',
   $job$select net.http_post(
    url := 'https://eftakdnrioyeuwtxbpzv.supabase.co/functions/v1/radar-campina-gazette-collector',
    headers := jsonb_build_object('Content-Type','application/json'),
    body := '{}'::jsonb
   );$job$
  );
 end if;
end $$;
