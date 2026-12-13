update public.development_unit_types
set unit_type_name=coalesce(nullif(extra_attributes->'unit_table_row'->>'unit_type',''),'Unidade')
 ||case when nullif(extra_attributes->>'final','') is not null then ' - finais '||(extra_attributes->>'final') else '' end
 ||case when area_m2 is not null then ' ('||area_m2::text||' m²)' else '' end
where external_reference like 'kenlo:%:unit:%';

create or replace view public.development_candidate_cluster_summary with (security_invoker=true) as
select cl.id cluster_id,cl.cluster_key,cl.display_name,cl.normalized_street,cl.cluster_status,cl.confidence,
 cl.canonical_development_id,d.name canonical_development_name,
 count(distinct cm.candidate_id) listing_count,
 min(nullif(sr.payload->>'price_min_brl','')::numeric) lowest_advertised_price,
 max(nullif(sr.payload->>'price_min_brl','')::numeric) highest_advertised_price,
 sum(jsonb_array_length(coalesce(sr.payload->'unit_table_rows','[]'::jsonb))) unit_table_rows,
 sum(jsonb_array_length(coalesce(sr.payload->'amenities','[]'::jsonb))) amenity_mentions,
 sum(jsonb_array_length(coalesce(sr.payload->'media_items','[]'::jsonb))) media_items,
 max(sr.payload->>'delivery_estimate') advertised_delivery,
 max(sr.payload->>'registry_number') advertised_registry,
 array_agg(distinct c.claimed_address) filter(where c.claimed_address is not null) address_claims,
 array_agg(distinct cm.listing_id) listing_ids,
 array_agg(distinct sr.payload->>'broker_name') filter(where nullif(sr.payload->>'broker_name','') is not null) broker_names,
 array_agg(distinct sr.payload->>'broker_phone_claim') filter(where nullif(sr.payload->>'broker_phone_claim','') is not null) broker_phone_claims,
 array_agg(distinct sr.payload->>'broker_whatsapp_phone') filter(where nullif(sr.payload->>'broker_whatsapp_phone','') is not null) broker_whatsapp_phones,
 array_agg(distinct sr.payload->>'developer_claim') filter(where nullif(sr.payload->>'developer_claim','') is not null) developer_claims,
 array_agg(distinct sr.payload->>'registry_number') filter(where nullif(sr.payload->>'registry_number','') is not null) advertised_registry_numbers,
 array_agg(distinct sr.payload->>'matricula_number') filter(where nullif(sr.payload->>'matricula_number','') is not null) advertised_matricula_numbers,
 array_agg(distinct sr.payload->>'delivery_estimate') filter(where nullif(sr.payload->>'delivery_estimate','') is not null) advertised_delivery_estimates,
 array_agg(distinct sr.payload->>'payment_terms') filter(where nullif(sr.payload->>'payment_terms','') is not null) payment_terms_claims,
 array_agg(distinct sr.payload->>'correction_terms') filter(where nullif(sr.payload->>'correction_terms','') is not null) correction_terms_claims
from public.development_candidate_clusters cl
left join public.developments d on d.id=cl.canonical_development_id
left join public.development_candidate_cluster_members cm on cm.cluster_id=cl.id
left join public.discovery_candidates c on c.id=cm.candidate_id
left join public.source_records sr on sr.candidate_id=cm.candidate_id and sr.external_id='kenlo-detail:'||cm.listing_id
group by cl.id,cl.cluster_key,cl.display_name,cl.normalized_street,cl.cluster_status,cl.confidence,cl.canonical_development_id,d.name;
revoke all on public.development_candidate_cluster_summary from public,anon,authenticated;
grant select on public.development_candidate_cluster_summary to service_role;
