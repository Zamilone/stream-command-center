-- SCC Studio media storage setup
-- Run once in Supabase SQL Editor for project flgcijgbgplfkuifsyby.
-- Files are public-read so PRISM's browser source can display them.
-- Upload/delete are restricted to the authenticated owner's folder.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'scc-media',
  'scc-media',
  true,
  52428800,
  array['image/png','image/jpeg','image/webp','image/gif','video/mp4','video/webm']
)
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "SCC Studio upload own media" on storage.objects;
create policy "SCC Studio upload own media"
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'scc-media'
  and (storage.foldername(name))[1] = (select auth.uid()::text)
);

drop policy if exists "SCC Studio delete own media" on storage.objects;
create policy "SCC Studio delete own media"
on storage.objects
for delete
to authenticated
using (
  bucket_id = 'scc-media'
  and (storage.foldername(name))[1] = (select auth.uid()::text)
);
