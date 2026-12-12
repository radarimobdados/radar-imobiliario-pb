-- Respect document access_level in both metadata and Storage object reads.
grant select on table public.development_documents to anon;

drop policy if exists development_documents_staff_read on public.development_documents;
create policy development_documents_access_read
on public.development_documents
for select to anon, authenticated
using (
  (
    access_level = 'public'
    and exists (
      select 1 from public.developments d
      where d.id = development_documents.development_id
        and d.is_published = true
        and d.is_new_property = true
        and d.verification_status = 'verified'
    )
  )
  or (access_level = 'staff' and public.is_staff())
  or (access_level = 'admin' and public.is_admin())
);

create or replace function public.can_read_development_document(object_path text)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.development_documents dd
    join public.developments d on d.id = dd.development_id
    where dd.storage_path = object_path
      and (
        (
          dd.access_level = 'public'
          and d.is_published = true
          and d.is_new_property = true
          and d.verification_status = 'verified'
        )
        or (dd.access_level = 'staff' and public.is_staff())
        or (dd.access_level = 'admin' and public.is_admin())
      )
  );
$$;

revoke all on function public.can_read_development_document(text) from public;
grant execute on function public.can_read_development_document(text) to anon, authenticated;

drop policy if exists development_documents_objects_staff_read on storage.objects;
create policy development_documents_objects_access_read
on storage.objects
for select to anon, authenticated
using (
  bucket_id = 'development-documents'
  and public.can_read_development_document(name)
);
