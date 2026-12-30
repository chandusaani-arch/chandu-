-- Apply once in the Flash News Supabase project. Only published images belong here.
begin;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values ('flash-photos','flash-photos',true,150000,array['image/webp']);
create policy flash_editor_add on storage.objects for insert to authenticated
with check(bucket_id='flash-photos' and (select auth.uid())='e0c1ccb9-e674-4b6b-b73b-57041546883b'::uuid);
create function public.flash_usage() returns jsonb
language plpgsql security definer set search_path = '' as $$
begin
 if auth.uid() is distinct from 'e0c1ccb9-e674-4b6b-b73b-57041546883b'::uuid then
   raise exception 'Editor only';
 end if;
 return jsonb_build_object('database_bytes',pg_database_size(current_database()),
 'file_bytes',(select coalesce(sum((metadata->>'size')::bigint),0) from storage.objects));
end; $$;
revoke all on function public.flash_usage() from public,anon;
grant execute on function public.flash_usage() to authenticated;
commit;