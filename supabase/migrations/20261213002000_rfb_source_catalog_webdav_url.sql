-- Keep the RFB source catalog aligned with the public WebDAV endpoint used by the importer.
UPDATE public.sources
SET base_url = 'https://arquivos.receitafederal.gov.br/public.php/webdav/Dados/Cadastros/CNPJ/',
    updated_at = now()
WHERE code = 'RFB_CNPJ_PUBLICO';
