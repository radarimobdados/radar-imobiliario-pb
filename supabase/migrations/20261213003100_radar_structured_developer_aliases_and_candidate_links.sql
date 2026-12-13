create table if not exists public.developer_aliases(
 id uuid primary key default gen_random_uuid(),
 developer_id uuid not null references public.developers(id) on delete cascade,
 alias text not null,
 normalized_alias text generated always as (lower(regexp_replace(alias,'[^[:alnum:]]+',' ','g'))) stored,
 source_id uuid references public.data_sources(id) on delete set null,
 confidence numeric not null default 100,
 created_at timestamptz not null default now()
);
create index if not exists developer_aliases_normalized_idx on public.developer_aliases(normalized_alias);
create index if not exists developer_aliases_developer_idx on public.developer_aliases(developer_id);
alter table public.developer_aliases enable row level security;
grant all privileges on table public.developer_aliases to service_role;

insert into public.developers(legal_name,trade_name,cnpj,identity_key,notes)
select distinct c.raw_claims->>'company_name',c.candidate_name,c.raw_claims->>'cnpj',
'cnpj:'||regexp_replace(c.raw_claims->>'cnpj','[^0-9]','','g'),
'SPE/empresa associada a candidato de empreendimento; dados extraídos de diretório empresarial secundário. Confirmar situação cadastral e vínculo societário na Receita Federal.'
from public.discovery_candidates c join public.data_sources s on s.id=c.source_id
where s.name='CNPJDato - CNAE 4110-7/00 Campina Grande'
and c.raw_claims ? 'cnpj' and c.raw_claims->>'cnpj' is not null
and not exists(select 1 from public.developers d where d.identity_key='cnpj:'||regexp_replace(c.raw_claims->>'cnpj','[^0-9]','','g'));

insert into public.developer_aliases(developer_id,alias,confidence)
select d.id,v.alias,100
from public.developers d cross join lateral (values(d.trade_name),(d.legal_name)) v(alias)
where v.alias is not null and btrim(v.alias)<>''
and not exists(select 1 from public.developer_aliases a where a.developer_id=d.id and a.normalized_alias=lower(regexp_replace(v.alias,'[^[:alnum:]]+',' ','g')));

insert into public.developer_aliases(developer_id,alias,confidence)
select d.id,v.alias,v.confidence
from (values
('brand:andrade-marinho-lmf','LMF Construções',95),
('brand:andrade-marinho-lmf','Andrade Marinho e LMF',95),
('cnpj:33957708000194','Plano Incorporações',100),
('cnpj:33957708000194','Plano Incorporações LTDA',100),
('cnpj:09323098000192','Construtora Rocha Cavalcante',100),
('cnpj:09323098000192','Rocha Cavalcante',100),
('cnpj:15674200000105','Alpha Construções',100),
('cnpj:09024568000117','Ourovel Construções',100),
('brand:planta-transformacoes-urbanas','Planta Empreendimentos',95),
('brand:planta-transformacoes-urbanas','Planta Construtora',95),
('cnpj:07989796000104','Construart',100),
('brand:rl-construcoes','RL Construções',95),
('brand:colinas-engenharia','Colinas Engenharia',95),
('brand:fronteira-engenharia','Fronteira Engenharia',95),
('brand:jar-construcoes','JAR Construções',95),
('brand:convive-construtora','Convive Construtora',95),
('brand:dijuan-construtora','Dijuan Construtora',95),
('brand:paraiba-construcoes','Paraíba Construções',95),
('brand:mh-incorporadora','MH Construtora',95),
('brand:wanderley-construcoes','Wanderley Construções',95)
) v(identity_key,alias,confidence)
join public.developers d on d.identity_key=v.identity_key
where not exists(select 1 from public.developer_aliases a where a.developer_id=d.id and a.normalized_alias=lower(regexp_replace(v.alias,'[^[:alnum:]]+',' ','g')));

update public.discovery_candidates c set proposed_developer_id=d.id
from public.developers d
where c.proposed_developer_id is null and c.raw_claims->>'cnpj' is not null
and d.cnpj=c.raw_claims->>'cnpj';

update public.discovery_candidates c
set proposed_developer_id=(
 select a.developer_id from public.developer_aliases a
 where a.normalized_alias=lower(regexp_replace(coalesce(c.proposed_developer,''),'[^[:alnum:]]+',' ','g'))
 order by a.confidence desc limit 1
)
where c.proposed_developer_id is null and c.proposed_developer is not null
and exists(select 1 from public.developer_aliases a where a.normalized_alias=lower(regexp_replace(coalesce(c.proposed_developer,''),'[^[:alnum:]]+',' ','g')));

update public.source_records sr set developer_id=c.proposed_developer_id
from public.discovery_candidates c
where sr.candidate_id=c.id and c.proposed_developer_id is not null and sr.developer_id is null;

update public.evidence_records e set developer_id=c.proposed_developer_id
from public.discovery_candidates c
where e.candidate_id=c.id and c.proposed_developer_id is not null and e.developer_id is null;

create or replace view public.development_poi_summary_1km
with (security_invoker=true) as
select development_id,sum(category_count) poi_count,
jsonb_object_agg(category,category_count) category_counts
from (
 select p.development_id,c.category,count(*)::integer category_count
 from public.development_poi_within_1km p
 join public.points_of_interest poi on poi.id=p.poi_id
 join public.poi_categories c on c.id=poi.category_id
 group by p.development_id,c.category
) counts
group by development_id;