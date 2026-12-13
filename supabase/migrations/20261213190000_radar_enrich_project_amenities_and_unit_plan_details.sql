
with amenity_values(name,category) as (
 values
 ('Interfone','security'),('Playground','leisure'),('Portaria 24h','security'),('Espaço gourmet','leisure'),
 ('Quadra poliesportiva','sports'),('Rua calçada','infrastructure'),('Bicicletário','service'),
 ('Estacionamento','service'),('Piscina','leisure'),('Lavanderia compartilhada','service'),
 ('Muro alto','security'),('Portão eletrônico','security'),('Salão de festas','leisure'),
 ('Salão de jogos','leisure'),('Sistema de segurança','security'),('Piscina aquecida','leisure'),
 ('Quadra de beach tennis','sports'),('Academia','fitness'),('Churrasqueira','leisure'),('Deck','leisure'),
 ('Espaço chef','leisure'),('Brinquedoteca','leisure'),('Ducha pet','pet'),('Espaço pet','pet'),
 ('Minimercado','service'),('Pista de cooper','sports'),('Coworking','service'),('Espaço kids','leisure'),
 ('Espaço gourmet rooftop','leisure'),('Piscina rooftop','leisure'),('Espaço fitness','fitness'),
 ('Spa','leisure'),('Sauna','leisure'),('Lobby','service'),('Hall privativo','service'),
 ('Varanda gourmet','leisure'),('Salão de convivência','leisure'),('Solário','leisure'),('Terraço','leisure'),
 ('Sala de estudos','service'),('Espaço adulto','leisure'),('Paisagismo integrado','landscaping')
)
insert into public.amenity_catalog(name,category,normalized_name)
select name,category,regexp_replace(translate(lower(name),'áàâãäéèêëíìîïóòôõöúùûüç','aaaaaeeeeiiiiooooouuuuc'),'[^a-z0-9]+','-','g')
from amenity_values
on conflict(normalized_name) do update set name=excluded.name,category=excluded.category;

with project_amenities(project_key,source_name,amenity_name,detail) as (
 values
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Interfone','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Playground','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Portaria 24h','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Espaço gourmet','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Quadra poliesportiva','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Rua calçada','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Bicicletário','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Estacionamento','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Piscina','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Lavanderia compartilhada','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Muro alto','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Portão eletrônico','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Salão de festas','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Salão de jogos','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Sistema de segurança','Informado no CRM comercial da Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Interfone','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Portaria 24h','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Espaço gourmet','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Rua calçada','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Piscina','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Lavanderia compartilhada','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Muro alto','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Salão de festas','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Sistema de segurança','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Piscina aquecida','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Quadra de beach tennis','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Academia','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Churrasqueira','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Deck','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Espaço chef','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Bicicletário','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Brinquedoteca','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Ducha pet','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Espaço pet','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Minimercado','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Pista de cooper','CRM Colinas'),
 ('campina-grande|noz','Planta Empreendimentos - NÓZ official detail','Piscina rooftop','Página oficial do NÓZ'),
 ('campina-grande|noz','Planta Empreendimentos - NÓZ official detail','Espaço fitness','Página oficial do NÓZ'),
 ('campina-grande|noz','Planta Empreendimentos - NÓZ official detail','Espaço gourmet rooftop','Página oficial do NÓZ'),
 ('campina-grande|noz','Planta Empreendimentos - NÓZ official detail','Coworking','Página oficial do NÓZ'),
 ('campina-grande|noz','Planta Empreendimentos - NÓZ official detail','Espaço pet','Página oficial do NÓZ'),
 ('campina-grande|zuhausclubresidence','Ourovel - ZUHAUS Club Residence official detail','Piscina','Página oficial Ourovel'),
 ('campina-grande|zuhausclubresidence','Ourovel - ZUHAUS Club Residence official detail','Quadra de street basket','Página oficial Ourovel'),
 ('campina-grande|zuhausclubresidence','Ourovel - ZUHAUS Club Residence official detail','Sala de jogos','Página oficial Ourovel'),
 ('campina-grande|zuhausclubresidence','Ourovel - ZUHAUS Club Residence official detail','Espaço kids','Página oficial Ourovel'),
 ('campina-grande|zuhausclubresidence','Ourovel - ZUHAUS Club Residence official detail','Playground','Página oficial Ourovel'),
 ('campina-grande|zuhausclubresidence','Ourovel - ZUHAUS Club Residence official detail','Terraço','Página oficial Ourovel'),
 ('campina-grande|zuhausclubresidence','Ourovel - ZUHAUS Club Residence official detail','Academia','Página oficial Ourovel'),
 ('campina-grande|zuhausclubresidence','Ourovel - ZUHAUS Club Residence official detail','Salão de festas','Página oficial Ourovel'),
 ('campina-grande|zuhausclubresidence','Ourovel - ZUHAUS Club Residence official detail','Lounge de eventos','Página oficial Ourovel'),
 ('campina-grande|zuhausclubresidence','Ourovel - ZUHAUS Club Residence official detail','Espaço gourmet rooftop','Página oficial Ourovel'),
 ('campina-grande|zuhausclubresidence','Ourovel - ZUHAUS Club Residence official detail','Espaço churrasqueira','Página oficial Ourovel'),
 ('campina-grande|residencialleidsonfarias','Ourovel - Residencial Leidson Farias official detail','Lobby','Página oficial Ourovel'),
 ('campina-grande|residencialleidsonfarias','Ourovel - Residencial Leidson Farias official detail','Salão de festas','Página oficial Ourovel'),
 ('campina-grande|residencialleidsonfarias','Ourovel - Residencial Leidson Farias official detail','Coworking','Página oficial Ourovel'),
 ('campina-grande|residencialleidsonfarias','Ourovel - Residencial Leidson Farias official detail','Espaço kids','Página oficial Ourovel'),
 ('campina-grande|residencialleidsonfarias','Ourovel - Residencial Leidson Farias official detail','Espaço adulto','Página oficial Ourovel'),
 ('campina-grande|residencialleidsonfarias','Ourovel - Residencial Leidson Farias official detail','Salão de convivência','Página oficial Ourovel'),
 ('campina-grande|residencialleidsonfarias','Ourovel - Residencial Leidson Farias official detail','Academia','Página oficial Ourovel'),
 ('campina-grande|residencialleidsonfarias','Ourovel - Residencial Leidson Farias official detail','Piscina aquecida','Página oficial Ourovel'),
 ('campina-grande|residencialleidsonfarias','Ourovel - Residencial Leidson Farias official detail','Spa','Página oficial Ourovel'),
 ('campina-grande|residencialleidsonfarias','Ourovel - Residencial Leidson Farias official detail','Sauna','Página oficial Ourovel'),
 ('campina-grande|residencialleidsonfarias','Ourovel - Residencial Leidson Farias official detail','Varanda gourmet','Página oficial Ourovel')
)
with project_amenities(project_key,source_name,amenity_name,detail) as (
 values
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Interfone','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Playground','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Portaria 24h','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Espaço gourmet','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Quadra poliesportiva','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Rua calçada','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Bicicletário','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Estacionamento','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Piscina','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Lavanderia compartilhada','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Muro alto','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Portão eletrônico','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Salão de festas','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Salão de jogos','Informado no CRM comercial da Colinas'),
 ('campina-grande|mirantedovale','Colinas CRM - Mirante do Vale unit type 43.77','Sistema de segurança','Informado no CRM comercial da Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Interfone','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Portaria 24h','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Espaço gourmet','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Rua calçada','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Piscina','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Lavanderia compartilhada','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Muro alto','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Salão de festas','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Sistema de segurança','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Piscina aquecida','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Quadra de beach tennis','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Academia','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Churrasqueira','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Deck','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Espaço chef','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Bicicletário','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Brinquedoteca','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Ducha pet','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Espaço pet','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Minimercado','CRM Colinas'),
 ('campina-grande|vistaborborema','Colinas CRM - Vista Borborema project and pricing','Pista de cooper','CRM Colinas'),
 ('campina-grande|noz','Planta Empreendimentos - NÓZ official detail','Piscina rooftop','Página oficial do NÓZ'),
 ('campina-grande|noz','Planta Empreendimentos - NÓZ official detail','Espaço fitness','Página oficial do NÓZ'),
 ('campina-grande|noz','Planta Empreendimentos - NÓZ official detail','Espaço gourmet rooftop','Página oficial do NÓZ'),
 ('campina-grande|noz','Planta Empreendimentos - NÓZ official detail','Coworking','Página oficial do NÓZ'),
 ('campina-grande|noz','Planta Empreendimentos - NÓZ official detail','Espaço pet','Página oficial do NÓZ'),
 ('campina-grande|zuhausclubresidence','Ourovel - ZUHAUS Club Residence official detail','Piscina','Página oficial Ourovel'),
 ('campina-grande|zuhausclubresidence','Ourovel - ZUHAUS Club Residence official detail','Quadra de street basket','Página oficial Ourovel'),
 ('campina-grande|zuhausclubresidence','Ourovel - ZUHAUS Club Residence official detail','Sala de jogos','Página oficial Ourovel'),
 ('campina-grande|zuhausclubresidence','Ourovel - ZUHAUS Club Residence official detail','Espaço kids','Página oficial Ourovel'),
 ('campina-grande|zuhausclubresidence','Ourovel - ZUHAUS Club Residence official detail','Playground','Página oficial Ourovel'),
 ('campina-grande|zuhausclubresidence','Ourovel - ZUHAUS Club Residence official detail','Terraço','Página oficial Ourovel'),
 ('campina-grande|zuhausclubresidence','Ourovel - ZUHAUS Club Residence official detail','Academia','Página oficial Ourovel'),
 ('campina-grande|zuhausclubresidence','Ourovel - ZUHAUS Club Residence official detail','Salão de festas','Página oficial Ourovel'),
 ('campina-grande|zuhausclubresidence','Ourovel - ZUHAUS Club Residence official detail','Lounge de eventos','Página oficial Ourovel'),
 ('campina-grande|zuhausclubresidence','Ourovel - ZUHAUS Club Residence official detail','Espaço gourmet rooftop','Página oficial Ourovel'),
 ('campina-grande|zuhausclubresidence','Ourovel - ZUHAUS Club Residence official detail','Espaço churrasqueira','Página oficial Ourovel'),
 ('campina-grande|residencialleidsonfarias','Ourovel - Residencial Leidson Farias official detail','Lobby','Página oficial Ourovel'),
 ('campina-grande|residencialleidsonfarias','Ourovel - Residencial Leidson Farias official detail','Salão de festas','Página oficial Ourovel'),
 ('campina-grande|residencialleidsonfarias','Ourovel - Residencial Leidson Farias official detail','Coworking','Página oficial Ourovel'),
 ('campina-grande|residencialleidsonfarias','Ourovel - Residencial Leidson Farias official detail','Espaço kids','Página oficial Ourovel'),
 ('campina-grande|residencialleidsonfarias','Ourovel - Residencial Leidson Farias official detail','Espaço adulto','Página oficial Ourovel'),
 ('campina-grande|residencialleidsonfarias','Ourovel - Residencial Leidson Farias official detail','Salão de convivência','Página oficial Ourovel'),
 ('campina-grande|residencialleidsonfarias','Ourovel - Residencial Leidson Farias official detail','Academia','Página oficial Ourovel'),
 ('campina-grande|residencialleidsonfarias','Ourovel - Residencial Leidson Farias official detail','Piscina aquecida','Página oficial Ourovel'),
 ('campina-grande|residencialleidsonfarias','Ourovel - Residencial Leidson Farias official detail','Spa','Página oficial Ourovel'),
 ('campina-grande|residencialleidsonfarias','Ourovel - Residencial Leidson Farias official detail','Sauna','Página oficial Ourovel'),
 ('campina-grande|residencialleidsonfarias','Ourovel - Residencial Leidson Farias official detail','Varanda gourmet','Página oficial Ourovel')
), evidence_upsert as (
 insert into public.evidence_records(source_id,development_id,developer_id,field_name,field_value,source_url,confidence,observed_at,is_current)
 select s.id,d.id,d.developer_id,'official_project_amenities',
  jsonb_build_object('amenities',jsonb_agg(distinct pa.amenity_name),'evidence_note','Amenity names extracted from the linked official or partner project page.'),
  s.base_url,case when s.source_type='developer_official_site' then 98 else 95 end,now(),true
 from project_amenities pa
 join public.developments d on d.canonical_key=pa.project_key
 join public.data_sources s on s.name=pa.source_name
 group by s.id,d.id,d.developer_id,s.base_url,s.source_type
 returning id,development_id,source_id
), evidence_ids as (
 select id,development_id,source_id from evidence_upsert
 union all
 select e.id,e.development_id,e.source_id from public.evidence_records e
 join public.developments d on d.id=e.development_id
 join public.data_sources s on s.id=e.source_id
 where e.field_name='official_project_amenities' and e.is_current=true
  and exists(select 1 from project_amenities pa where pa.project_key=d.canonical_key and pa.source_name=s.name)
)
insert into public.development_amenities(development_id,amenity_id,status,source_evidence_id,details)
select d.id,a.id,'included',ev.id,pa.detail
from project_amenities pa
join public.developments d on d.canonical_key=pa.project_key
join public.data_sources s on s.name=pa.source_name
join public.amenity_catalog a on a.normalized_name=regexp_replace(translate(lower(pa.amenity_name),
 'áàâãäéèêëíìîïóòôöúùûüç','aaaaaeeeeiiiiooooouuuuc'),'[^a-z0-9]+','-','g')
join evidence_ids ev on ev.development_id=d.id and ev.source_id=s.id
on conflict(development_id,amenity_id) do update set status='included',
 source_evidence_id=excluded.source_evidence_id,details=excluded.details;

update public.developments set address='Avenida Marechal Floriano Peixoto, 2870, Dinamérica, Campina Grande/PB',
 neighborhood='Dinamérica',
 extra_attributes=extra_attributes||jsonb_build_object('address_alternative_from_architectural_plan','Avenida Marechal Floriano Peixoto, 2880, Dinamérica',
  'crm_address_alternative','Avenida Marechal Floriano Peixoto, 2870, Jardim Tavares',
  'address_primary_basis','Official Colinas project page; conflicting address variants preserved in source evidence'),
 updated_at=now()
where canonical_key='campina-grande|vistaborborema';

insert into public.development_unit_types(development_id,external_reference,unit_type_name,area_min_m2,area_max_m2,
 bedrooms,availability_status,source_id,source_url,confidence,extra_attributes,updated_at)
select d.id,x.ref,x.name,null,null,null,'unknown',s.id,s.base_url,98,
 jsonb_build_object('official_plan_label',x.plan,'availability','not confirmed; plan label only'),now()
from public.developments d
join public.data_sources s on s.name='Planta Empreendimentos - NÓZ official detail'
join (values
 ('noz:loft04','Loft - Planta 04','Loft 04'),
 ('noz:loft05','Loft - Planta 05','Loft 05'),
 ('noz:loft07','Loft - Planta 07','Loft 07'),
 ('noz:loft09','Loft - Planta 09','Loft 09'),
 ('noz:final01','Apartamento final - Planta 01','Final 01'),
 ('noz:final02','Apartamento final - Planta 02','Final 02'),
 ('noz:final10','Apartamento final - Planta 10','Final 10')
) x(ref,name,plan) on true
where d.canonical_key='campina-grande|noz'
on conflict(development_id,external_reference) do update set unit_type_name=excluded.unit_type_name,
 source_id=excluded.source_id,source_url=excluded.source_url,confidence=98,
 extra_attributes=excluded.extra_attributes,updated_at=now();

update public.developments
set extra_attributes=extra_attributes||jsonb_build_object('construction_progress_breakdown',jsonb_build_object(
 'preparation_percent',100,'structure_percent',53.89,'windows_percent',0,'masonry_percent',9.36,
 'installations_percent',9.22,'finishes_percent',0),
 'official_plans_available',jsonb_build_array('Loft 04','Loft 05','Loft 07','Loft 09','Final 01','Final 02','Final 10')),
 updated_at=now()
where canonical_key='campina-grande|noz';
