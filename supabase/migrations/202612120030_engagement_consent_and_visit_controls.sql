drop policy if exists lead_inquiries_public_insert on public.lead_inquiries;
create policy lead_inquiries_public_insert on public.lead_inquiries
for insert to anon, authenticated
with check (
  status = 'new'
  and assigned_to is null
  and consent_to_contact = true
  and consent_at is not null
  and (customer_user_id is null or customer_user_id = (select auth.uid()))
  and exists (
    select 1 from public.developments d
    where d.id = development_id
      and d.is_published = true
      and d.is_new_property = true
      and d.verification_status = 'verified'
  )
  and (
    unit_id is null or exists (
      select 1 from public.units u
      where u.id = unit_id and u.development_id = development_id and u.is_new = true
    )
  )
);

drop policy if exists property_visit_public_insert on public.property_visit_requests;
create policy property_visit_customer_insert on public.property_visit_requests
for insert to authenticated
with check (
  status = 'requested'
  and assigned_to is null
  and internal_notes is null
  and customer_user_id = (select auth.uid())
  and (
    lead_id is null or exists (
      select 1 from public.lead_inquiries l
      where l.id = lead_id and l.customer_user_id = (select auth.uid())
    )
  )
  and exists (
    select 1 from public.developments d
    where d.id = development_id
      and d.is_published = true
      and d.is_new_property = true
      and d.verification_status = 'verified'
  )
  and (
    unit_id is null or exists (
      select 1 from public.units u
      where u.id = unit_id and u.development_id = development_id and u.is_new = true
    )
  )
);
revoke insert on public.property_visit_requests from anon;
