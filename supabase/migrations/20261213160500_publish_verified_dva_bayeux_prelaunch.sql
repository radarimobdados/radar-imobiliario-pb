update public.developments set is_published=true
where slug='dva-bayeux-residence-club' and is_new_property=true and verification_status='verified'
and exists(select 1 from public.evidence e join public.sources s on s.id=e.source_id
where e.development_id=developments.id and e.source_url='https://www.dvaconstrutora.com.br/empreendimentos/dva-bayeux'
and e.verification_status='verified' and s.permission_status='public_allowed');