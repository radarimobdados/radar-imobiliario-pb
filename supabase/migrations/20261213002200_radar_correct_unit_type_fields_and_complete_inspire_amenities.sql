update public.development_unit_types set suites=null,unit_type_name='2 dormitórios · 42,07 m² · vaga não informada',parking_spaces=null,stock_as_of='2026-12-10T12:00:00Z'::timestamptz
where external_reference='A1' and development_id=(select id from public.developments where canonical_key='campina-grande|inspire-itarare-residence-i');
update public.development_unit_types set suites=null,stock_as_of='2026-12-10T12:00:00Z'::timestamptz
where external_reference='B802' and development_id=(select id from public.developments where canonical_key='campina-grande|inspire-itarare-residence-i');
update public.development_unit_types set suites=null
where external_reference='B1' and development_id=(select id from public.developments where canonical_key='campina-grande|life-jardim-tavares-residence');

insert into public.price_observations(development_id,unit_type_id,price_type,amount,currency,observed_at,source_id,source_url,confidence)
select ut.development_id,ut.id,'advertised_from',ut.last_reported_price,'BRL','2026-12-10T12:00:00Z'::timestamptz,ut.source_id,ut.source_url,75
from public.development_unit_types ut join public.developments d on d.id=ut.development_id
where d.canonical_key='campina-grande|inspire-itarare-residence-i' and ut.last_reported_price is not null
and not exists(select 1 from public.price_observations po where po.unit_type_id=ut.id and po.observed_at='2026-12-10T12:00:00Z'::timestamptz and po.amount=ut.last_reported_price);

insert into public.availability_observations(development_id,unit_type_id,availability,reported_quantity,observed_at,source_id,source_url,confidence)
select ut.development_id,ut.id,'available',ut.reported_stock,ut.stock_as_of,ut.source_id,ut.source_url,75
from public.development_unit_types ut join public.developments d on d.id=ut.development_id
where d.canonical_key='campina-grande|inspire-itarare-residence-i' and ut.reported_stock is not null
and not exists(select 1 from public.availability_observations a where a.unit_type_id=ut.id and a.observed_at=ut.stock_as_of and a.source_id=ut.source_id);

update public.source_records set payload=payload||jsonb_build_object('amenities',jsonb_build_array(
jsonb_build_object('slug','academia','label','Academia','category','fitness'),
jsonb_build_object('slug','academia_externa','label','Academia externa','category','fitness'),
jsonb_build_object('slug','churrasqueira_condominial','label','Churrasqueira condominial','category','leisure'),
jsonb_build_object('slug','coworking','label','Coworking','category','services'),
jsonb_build_object('slug','deck_molhado','label','Deck molhado','category','leisure'),
jsonb_build_object('slug','elevador_social','label','Elevador social','category','services'),
jsonb_build_object('slug','espaco_gourmet','label','Espaço gourmet','category','leisure'),
jsonb_build_object('slug','jardim','label','Jardim','category','outdoor'),
jsonb_build_object('slug','lounge','label','Lounge','category','leisure'),
jsonb_build_object('slug','market','label','Market','category','convenience'),
jsonb_build_object('slug','pet_place','label','Pet place','category','pets'),
jsonb_build_object('slug','piscina_adulto','label','Piscina adulto','category','leisure'),
jsonb_build_object('slug','playground','label','Playground','category','children'),
jsonb_build_object('slug','portaria','label','Portaria','category','security'),
jsonb_build_object('slug','praca','label','Praça','category','outdoor'),
jsonb_build_object('slug','quadra_poliesportiva','label','Quadra poliesportiva','category','sports'),
jsonb_build_object('slug','sala_reunioes','label','Sala de reuniões','category','services'),
jsonb_build_object('slug','salao_festas','label','Salão de festas','category','leisure'),
jsonb_build_object('slug','seguranca','label','Segurança','category','security'),
jsonb_build_object('slug','solarium','label','Solarium','category','leisure')
)),payload_hash=md5((payload||jsonb_build_object('amenities','[]'::jsonb))::text),last_seen_at=now(),last_changed_at=now()
where external_id='inspire-itarare-residence-i-full' and source_id=(select id from public.data_sources where name='Yincorp/Órulo - Catálogo de empreendimentos');

insert into public.evidence_records(source_id,development_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select sr.source_id,sr.canonical_development_id,'amenity',a.value,sr.source_url,75,'2026-12-10T12:00:00Z'::timestamptz,true
from public.source_records sr cross join lateral jsonb_array_elements(coalesce(sr.payload->'amenities','[]'::jsonb)) a
where sr.external_id='inspire-itarare-residence-i-full'
and not exists(select 1 from public.evidence_records e where e.development_id=sr.canonical_development_id and e.field_name='amenity' and e.field_value->>'slug'=a.value->>'slug' and e.source_id=sr.source_id and e.is_current=true);

insert into public.development_amenities(development_id,amenity_id,status,details,source_evidence_id)
select e.development_id,c.id,'included',e.field_value->>'label',e.id
from public.evidence_records e join public.amenity_catalog c on c.normalized_name=e.field_value->>'slug'
where e.field_name='amenity' and e.development_id=(select id from public.developments where canonical_key='campina-grande|inspire-itarare-residence-i')
and e.source_id=(select id from public.data_sources where name='Yincorp/Órulo - Catálogo de empreendimentos')
on conflict(development_id,amenity_id) do update set status='included',details=excluded.details,source_evidence_id=excluded.source_evidence_id;

insert into public.evidence_records(source_id,development_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select sr.source_id,sr.canonical_development_id,'unit_types',sr.payload->'unit_types',sr.source_url,75,'2026-12-10T12:00:00Z'::timestamptz,true
from public.source_records sr
where sr.external_id='inspire-itarare-residence-i-full'
and not exists(select 1 from public.evidence_records e where e.development_id=sr.canonical_development_id and e.field_name='unit_types' and e.source_id=sr.source_id and e.is_current=true);