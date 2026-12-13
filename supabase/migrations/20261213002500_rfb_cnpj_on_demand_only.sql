-- Keep the national CNPJ registry as optional enrichment, not primary discovery.
update public.sources
set default_frequency='on_demand',
    notes=concat_ws(E'\n', nullif(notes,''), 'Uso auxiliar sob demanda: validar/enriquecer CNPJ de responsável por empreendimento já descoberto. Não usar como rotina de descoberta imobiliária nem baixar a base nacional semanalmente.')
where code='RFB_CNPJ_PUBLICO';
