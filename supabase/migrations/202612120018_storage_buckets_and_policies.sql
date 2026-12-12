-- Private Storage buckets for media and internal evidence documents.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('development-media','development-media',false,10485760,
   array['image/jpeg','image/png','image/webp','image/avif']),
  ('development-documents','development-documents',false,26214400,
   array['application/pdf'])
on conflict (id) do update set
  name=excluded.name,
  public=false,
  file_size_limit=excluded.file_size_limit,
  allowed_mime_types=excluded.allowed_mime_types;

create or replace function public.can_read_public_development_media(object_path text)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.development_media dm
    join public.developments d on d.id = dm.development_id
    where dm.storage_path = object_path
      and dm.is_public = true
      and d.is_published = true
  );
$$;

revoke all on function public.can_read_public_development_media(text) from public;
grant execute on function public.can_read_public_development_media(text) to anon, authenticated;

grant select on table public.development_media to anon;
drop policy if exists development_media_public_published_read on public.development_media;
create policy development_media_public_published_read
on public.development_media
for select to anon, authenticated
using (
  is_public = true
  and exists (
    select 1 from public.developments d
    where d.id = development_media.development_id
      and d.is_published = true
  )
);

drop policy if exists development_media_objects_public_read on storage.objects;
create policy development_media_objects_public_read
on storage.objects
for select to anon, authenticated
using (
  bucket_id = 'development-media'
  and public.can_read_public_development_media(name)
);

drop policy if exists development_media_objects_manager_insert on storage.objects;
create policy development_media_objects_manager_insert
on storage.objects
for insert to authenticated
with check (
  bucket_id = 'development-media'
  and public.can_manage_catalog()
  and exists (
    select 1 from public.developments d
    where d.id::text = (storage.foldername(name))[1]
  )
);

drop policy if exists development_media_objects_manager_update on storage.objects;
create policy development_media_objects_manager_update
on storage.objects
for update to authenticated
using (bucket_id = 'development-media' and public.can_manage_catalog())
with check (bucket_id = 'development-media' and public.can_manage_catalog());

drop policy if exists development_media_objects_manager_delete on storage.objects;
create policy development_media_objects_manager_delete
on storage.objects
for delete to authenticated
using (bucket_id = 'development-media' and public.can_manage_catalog());

drop policy if exists development_documents_objects_staff_read on storage.objects;
create policy development_documents_objects_staff_read
on storage.objects
for select to authenticated
using (
  bucket_id = 'development-documents'
  and public.is_staff()
  and exists (
    select 1 from public.development_documents dd
    where dd.storage_path = storage.objects.name
  )
);

drop policy if exists development_documents_objects_manager_insert on storage.objects;
create policy development_documents_objects_manager_insert
on storage.objects
for insert to authenticated
with check (
  bucket_id = 'development-documents'
  and public.can_manage_catalog()
  and exists (
    select 1 from public.developments d
    where d.id::text = (storage.foldername(name))[1]
  )
);

drop policy if exists development_documents_objects_manager_update on storage.objects;
create policy development_documents_objects_manager_update
on storage.objects
for update to authenticated
using (bucket_id = 'development-documents' and public.can_manage_catalog())
with check (bucket_id = 'development-documents' and public.can_manage_catalog());

drop policy if exists development_documents_objects_manager_delete on storage.objects;
create policy development_documents_objects_manager_delete
on storage.objects
for delete to authenticated
using (bucket_id = 'development-documents' and public.can_manage_catalog());
