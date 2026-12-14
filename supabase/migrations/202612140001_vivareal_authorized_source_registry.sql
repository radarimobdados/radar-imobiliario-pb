insert into public.data_sources
(name, source_type, base_url, access_method, terms_url, coverage_notes, enabled, collection_frequency, reliability_score, configuration)
select
  'Viva Real - anúncios de imóveis novos em Campina Grande (integração autorizada)',
  'real_estate_listing_portal',
  'https://www.vivareal.com.br/venda/paraiba/campina-grande/',
  'partner_authorized_feed_required',
  'https://cdnfiles.vivareal.com/publicidade/termos-e-condicoes-olx-brasil-incorporadoras.pdf',
  'Fonte registrada para futura integração somente mediante autorização formal do Grupo OLX/Viva Real ou fornecimento de feed/API licenciado. Não executar scraping, robôs, spiders ou copiar textos/imagens do portal. Escopo estrito: Campina Grande/PB, imóveis novos, finalidade venda. Anúncios usados, aluguel e outros municípios devem ser descartados. Fotos somente por URL/licença autorizada; sem cópia para Storage sem direito de reutilização.',
  false,
  'weekly',
  null,
  jsonb_build_object(
    'municipality','Campina Grande',
    'state_code','PB',
    'ibge_code','2504009',
    'transaction_type','sale',
    'property_condition','new_only',
    'excluded_conditions',jsonb_build_array('used','rental'),
    'automated_collection_allowed',false,
    'requires_written_authorization',true,
    'ingestion_mode','authorized_partner_feed_or_api_only',
    'portal_page_is_discovery_reference_only',true,
    'photo_reuse_requires_license',true,
    'publication_requires_broker_activation',true,
    'deduplication','external_listing_id_then_normalized_development_identity'
  )
where not exists (
  select 1 from public.data_sources
  where base_url='https://www.vivareal.com.br/venda/paraiba/campina-grande/'
);
