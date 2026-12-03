begin;
create or replace function public.import_health_backup(records jsonb, preferences jsonb) returns integer language plpgsql security invoker set search_path='' as $$
declare r jsonb; n integer:=0; affected integer;
begin
 if auth.uid() is null then raise exception 'Authentication required'; end if;
 if jsonb_typeof(records)<>'array' or jsonb_array_length(records)>10000 or jsonb_typeof(preferences)<>'object' then raise exception 'Invalid backup'; end if;
 for r in select * from jsonb_array_elements(records) loop
  if r->>'kind'='settings' then raise exception 'Invalid record type'; end if;
  insert into public.health_entries(user_id,kind,id,date,data,deleted_at) values(auth.uid(),r->>'kind',r->>'id',(r->>'date')::date,r->'data',nullif(r->>'deleted_at','')::timestamptz) on conflict do nothing;
  get diagnostics affected = row_count; n:=n+affected;
 end loop;
 insert into public.health_entries(user_id,kind,id,data) values(auth.uid(),'settings','profile',preferences) on conflict do nothing;
 return n;
end $$;
commit;
