create table if not exists public.developer_relationships(
 id uuid primary key default gen_random_uuid(),child_developer_id uuid not null references public.developers(id) on delete cascade,
 parent_developer_id uuid not null references public.developers(id) on delete cascade,
 relationship_type text not null check(relationship_type in ('SPE_OF','BRANCH_OF','SAME_LEGAL_ENTITY','BRAND_OF','SHARED_REGISTERED_CONTACT')),
 relationship_status text not null default 'proposed' check(relationship_status in ('proposed','confirmed','rejected')),
 confidence numeric(5,2) not null default 0 check(confidence>=0 and confidence<=100),evidence jsonb not null default '{}'::jsonb,
 created_at timestamptz not null default now(),updated_at timestamptz not null default now(),unique(child_developer_id,parent_developer_id,relationship_type),
 check(child_developer_id<>parent_developer_id)
);
create index if not exists developer_relationships_child_idx on public.developer_relationships(child_developer_id,relationship_status);
create index if not exists developer_relationships_parent_idx on public.developer_relationships(parent_developer_id,relationship_status);
alter table public.developer_relationships enable row level security;
revoke all on public.developer_relationships from anon,authenticated;
grant select,insert,update,delete on public.developer_relationships to service_role;
with relationships(child_name,parent_name,relationship_type,confidence,rule) as (
 values
 ('Residencial Jardins das Azaleias','Colinas Engenharia','BRANCH_OF',95,'Exact legal-name match to operating parent company'),
 ('Residencial Jardins das Lavandas','Colinas Engenharia','BRANCH_OF',95,'Exact legal-name match to operating parent company'),
 ('Residencial Vista Campina','Colinas Engenharia','BRANCH_OF',95,'Exact legal-name match to operating parent company'),
 ('Inspire Itararé Residence II','Plano Incorporações','BRANCH_OF',98,'Same legal entity name and CNPJ root; matriz/filial relationship'),
 ('Condomínio Residencial Vibe 02','Vibe 02 AM LMF Construções SPE','BRANCH_OF',98,'Same legal entity name and CNPJ root; matriz/filial relationship'),
 ('Residencial Go Bela Vista','Go Bela Vista Empreendimentos SPE','BRANCH_OF',98,'Same legal entity name and CNPJ root; matriz/filial relationship'),
 ('Vitta 37 Construções SPE','Vitta 37 Construções SPE - matriz','BRANCH_OF',98,'Same legal entity name and CNPJ root; matriz/filial relationship'),
 ('Viva Bellagio Residence','Viva Bellagio Empreendimentos SPE','BRANCH_OF',98,'Same legal entity name and CNPJ root; matriz/filial relationship'),
 ('Residencial Skyline','Smart e Advice Construção e Incorporação SPE','BRANCH_OF',98,'Same legal entity name and CNPJ root; matriz/filial relationship')
)
insert into public.developer_relationships(child_developer_id,parent_developer_id,relationship_type,relationship_status,confidence,evidence,updated_at)
select child.id,parent.id,r.relationship_type,'confirmed',r.confidence,
 jsonb_build_object('matching_rule',r.rule,'child_legal_name',child.legal_name,'parent_legal_name',parent.legal_name,
 'child_cnpj',child.cnpj,'parent_cnpj',parent.cnpj,'verified_by','exact_legal_name_and_or_cnpj_root'),now()
from relationships r join public.developers child on child.trade_name=r.child_name
join public.developers parent on parent.trade_name=r.parent_name
on conflict(child_developer_id,parent_developer_id,relationship_type) do update set relationship_status='confirmed',
 confidence=excluded.confidence,evidence=excluded.evidence,updated_at=now();

create or replace view public.developer_contact_directory with (security_invoker=true) as
select d.id developer_id,d.trade_name,d.legal_name,d.cnpj,d.website_url,
 p.id parent_developer_id,p.trade_name parent_developer_name,
 coalesce(nullif(d.sales_phone,''),nullif(p.sales_phone,''),nullif(d.registered_phone,''),nullif(p.registered_phone,'')) contact_phone,
 coalesce(nullif(d.sales_whatsapp,''),nullif(p.sales_whatsapp,'')) contact_whatsapp,
 coalesce(nullif(d.sales_email,''),nullif(p.sales_email,''),nullif(d.registered_email,''),nullif(p.registered_email,'')) contact_email,
 coalesce(d.website_url,p.website_url) contact_url,
 case when nullif(d.sales_phone,'') is not null or nullif(d.sales_whatsapp,'') is not null or nullif(d.sales_email,'') is not null then 'direct_sales'
  when nullif(p.sales_phone,'') is not null or nullif(p.sales_whatsapp,'') is not null or nullif(p.sales_email,'') is not null then 'parent_company_sales'
  when nullif(d.registered_phone,'') is not null or nullif(d.registered_email,'') is not null or nullif(p.registered_phone,'') is not null or nullif(p.registered_email,'') is not null then 'registered_company_contact'
  else 'not_available' end contact_type,
 case when nullif(d.sales_phone,'') is not null or nullif(d.sales_whatsapp,'') is not null or nullif(d.sales_email,'') is not null then 'Contato comercial cadastrado diretamente para esta empresa.'
  when nullif(p.sales_phone,'') is not null or nullif(p.sales_whatsapp,'') is not null or nullif(p.sales_email,'') is not null then 'Contato comercial público da empresa matriz/grupo relacionado; confirmar o canal responsável pelo empreendimento.'
  when nullif(d.registered_phone,'') is not null or nullif(d.registered_email,'') is not null or nullif(p.registered_phone,'') is not null or nullif(p.registered_email,'') is not null then 'Contato cadastral de CNPJ; não confirmado como canal comercial.'
  else 'Contato comercial público ainda não localizado.' end contact_note
from public.developers d
left join lateral (
 select parent.* from public.developer_relationships r join public.developers parent on parent.id=r.parent_developer_id
 where r.child_developer_id=d.id and r.relationship_status='confirmed'
 order by r.confidence desc limit 1
) p on true;
revoke all on public.developer_contact_directory from public,anon,authenticated;
grant select on public.developer_contact_directory to service_role;
