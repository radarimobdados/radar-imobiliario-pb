CREATE OR REPLACE FUNCTION public.get_broker_development_feed()
 RETURNS SETOF jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'auth', 'pg_temp'
AS $function$
begin
  if auth.role() <> 'service_role' and not exists (
    select 1 from public.app_access_roles ar
    where ar.user_id = auth.uid()
      and ar.is_active = true
      and ar.role in ('broker','admin')
  ) then
    raise exception 'broker_access_required' using errcode = '42501';
  end if;

  return query
  select
    to_jsonb(r) || jsonb_build_object(
      'total_units', d.total_units,
      'development_type', d.development_type,
      'property_types', d.property_types,
      'sales_status', d.sales_status,
      'construction_stage', d.construction_stage,
      'developer_id', d.developer_id,
      'developer_cnpj', dev.cnpj,
      'last_verified_at', d.last_verified_at,
      'primary_source_url', src.base_url,
      'address_provenance', coalesce(d.extra_attributes->>'project_address_provenance',d.extra_attributes->'official_candidate_claims'->>'address_provenance'),
      'address_note', case
        when coalesce(d.extra_attributes->>'project_address_provenance',d.extra_attributes->'official_candidate_claims'->>'address_provenance') like 'verified_cnpj_branch_address%' 
          or d.extra_attributes->'official_candidate_claims'->>'address_provenance' like 'CNPJ establishment address%'
        then 'Endereço cadastral da filial; confirmar o local exato do empreendimento antes de visita ou proposta.'
        else null
      end,
      'identity_evidence', d.extra_attributes->>'identity_evidence',
      'catalog_visibility', 'internal_broker',
      'price_display_note', case
        when r.latest_price_amount is null then 'Preço não informado'
        else 'Último preço observado; conferir data e fonte antes de negociar.'
      end,
      'unit_stock_note', 'Disponibilidade individual de unidades não é presumida.'
    )
  from public.development_broker_readiness r
  join public.developments d on d.id = r.id
  left join public.developers dev on dev.id = d.developer_id
  left join public.data_sources src on src.id = d.primary_source_id
  where r.broker_minimum_ready = true
  order by d.name;
end;
$function$
;