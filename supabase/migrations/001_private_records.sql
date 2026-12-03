begin;
create table if not exists public.health_entries (
 user_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
 kind text not null check (kind in ('weight','dose','week','diary','vitamin','goal','settings')),
 id text not null check (length(id) between 1 and 100),
 date date,
 data jsonb not null check (jsonb_typeof(data)='object' and octet_length(data::text)<=65536),
 version bigint not null default 1,
 updated_at timestamptz not null default now(),
 deleted_at timestamptz,
 primary key (user_id,kind,id),
 constraint valid_entry_date check (kind='settings' or date between '1900-01-01' and '2100-12-31'),
 constraint date_required check(kind='settings' or date is not null),
 constraint valid_weight check(kind<>'weight' or ((data->>'weight')::numeric between 20 and 500)),
 constraint weight_required check(kind<>'weight' or data ? 'weight'),
 constraint valid_dose check(kind<>'dose' or ((data->>'dose')::numeric >0 and (data->>'dose')::numeric<=100)),
 constraint dose_required check(kind<>'dose' or data ? 'dose')
);
create unique index if not exists one_weight_per_day on public.health_entries(user_id,date) where kind='weight' and deleted_at is null;
alter table public.health_entries enable row level security;
alter table public.health_entries force row level security;
revoke all on public.health_entries from anon, authenticated;
grant select,insert,update on public.health_entries to authenticated;
create policy read_own on public.health_entries for select to authenticated using(user_id=(select auth.uid()));
create policy insert_own on public.health_entries for insert to authenticated with check(user_id=(select auth.uid()));
create policy update_own on public.health_entries for update to authenticated using(user_id=(select auth.uid())) with check(user_id=(select auth.uid()));
create function public.entry_version() returns trigger language plpgsql set search_path='' as $$
begin
 if tg_op='INSERT' then new.version:=1; else new.version:=old.version+1; end if;
 new.updated_at:=now(); return new;
end $$;
create trigger version_health_entry before insert or update on public.health_entries for each row execute function public.entry_version();
create function public.import_health_backup(records jsonb, preferences jsonb) returns integer language plpgsql security invoker set search_path='' as $$
declare r jsonb; n integer:=0; affected integer;
begin
 if auth.uid() is null then raise exception 'Authentication required'; end if;
 if jsonb_typeof(records)<>'array' or jsonb_array_length(records)>10000 or jsonb_typeof(preferences)<>'object' then raise exception 'Invalid backup'; end if;
 for r in select * from jsonb_array_elements(records) loop
  if r->>'kind'='settings' then raise exception 'Invalid record type'; end if;
  insert into public.health_entries(user_id,kind,id,date,data) values(auth.uid(),r->>'kind',r->>'id',(r->>'date')::date,r->'data') on conflict do nothing;
  get diagnostics affected = row_count; n:=n+affected;
 end loop;
 insert into public.health_entries(user_id,kind,id,data) values(auth.uid(),'settings','profile',preferences) on conflict do nothing;
 return n;
end $$;
revoke all on function public.import_health_backup(jsonb,jsonb) from public,anon;
grant execute on function public.import_health_backup(jsonb,jsonb) to authenticated;
revoke all on function public.entry_version() from public,anon,authenticated;
alter publication supabase_realtime add table public.health_entries;
commit;
