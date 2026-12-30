create table if not exists public.trip_data (
  user_id uuid primary key references auth.users (id) on delete cascade,
  stays jsonb not null default '{}'::jsonb,
  reservations jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.trip_data enable row level security;

revoke all on public.trip_data from anon;
grant select, insert, update on public.trip_data to authenticated;

drop policy if exists "Users can read their trip data" on public.trip_data;
create policy "Users can read their trip data"
  on public.trip_data for select
  to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "Users can create their trip data" on public.trip_data;
create policy "Users can create their trip data"
  on public.trip_data for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can update their trip data" on public.trip_data;
create policy "Users can update their trip data"
  on public.trip_data for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create table if not exists public.trip_documents (
  id text primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  title text not null,
  type text not null default 'other',
  date date,
  filename text not null,
  mime text not null,
  size bigint not null default 0,
  storage_path text not null,
  created_at timestamptz not null default now()
);

alter table public.trip_documents enable row level security;
revoke all on public.trip_documents from anon;
grant select, insert, delete on public.trip_documents to authenticated;

drop policy if exists "Users can read their documents" on public.trip_documents;
create policy "Users can read their documents"
  on public.trip_documents for select
  to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "Users can create their documents" on public.trip_documents;
create policy "Users can create their documents"
  on public.trip_documents for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can delete their documents" on public.trip_documents;
create policy "Users can delete their documents"
  on public.trip_documents for delete
  to authenticated
  using ((select auth.uid()) = user_id);

insert into storage.buckets (id, name, public)
values ('trip-documents', 'trip-documents', false)
on conflict (id) do nothing;

drop policy if exists "Users can read their document files" on storage.objects;
create policy "Users can read their document files"
  on storage.objects for select
  to authenticated
  using (bucket_id = 'trip-documents' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "Users can upload their document files" on storage.objects;
create policy "Users can upload their document files"
  on storage.objects for insert
  to authenticated
  with check (bucket_id = 'trip-documents' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "Users can delete their document files" on storage.objects;
create policy "Users can delete their document files"
  on storage.objects for delete
  to authenticated
  using (bucket_id = 'trip-documents' and (storage.foldername(name))[1] = (select auth.uid())::text);
