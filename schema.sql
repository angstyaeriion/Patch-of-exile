create table if not exists public.atlas_votes(voter uuid not null, patch_id integer not null, reaction text not null check(reaction in ('Happy','Sad','Thoughtful')), primary key(voter,patch_id));
create table if not exists public.atlas_events(id bigint generated always as identity primary key, voter uuid not null, patch_id integer not null, reaction text, created_at timestamptz not null default now());
create index if not exists atlas_events_voter_time on public.atlas_events(voter,created_at desc);
alter table public.atlas_votes enable row level security;
alter table public.atlas_events enable row level security;
create or replace function public.atlas_cast(p_voter uuid,p_patch integer,p_reaction text) returns jsonb language plpgsql set search_path=public as $$
begin
perform pg_advisory_xact_lock(hashtext(p_voter::text));
if (select count(*) from atlas_events where voter=p_voter and created_at>now()-interval '1 minute')>=30 then raise exception 'Rate limit'; end if;
if p_reaction is null then delete from atlas_votes where voter=p_voter and patch_id=p_patch; if not found then return '{}'::jsonb; end if;
else insert into atlas_votes values(p_voter,p_patch,p_reaction) on conflict(voter,patch_id) do update set reaction=excluded.reaction where atlas_votes.reaction<>excluded.reaction; if not found then return '{}'::jsonb; end if; end if;
insert into atlas_events(voter,patch_id,reaction) values(p_voter,p_patch,p_reaction); return '{}'::jsonb;
end $$;
create or replace function public.atlas_snapshot(p_voter uuid) returns jsonb language sql stable set search_path=public as $$
select jsonb_build_object('totals',coalesce((select jsonb_object_agg(patch_id,counts) from (select patch_id,jsonb_object_agg(reaction,n) counts from (select patch_id,reaction,count(*) n from atlas_votes group by 1,2) a group by 1) b),'{}'::jsonb),'mine',coalesce((select jsonb_object_agg('p'||patch_id,reaction) from atlas_votes where voter=p_voter),'{}'::jsonb),'events',coalesce((select jsonb_agg(to_jsonb(e) order by id desc) from (select id,patch_id,reaction,created_at from atlas_events order by id desc limit 30) e),'[]'::jsonb));
$$;
revoke all on function public.atlas_cast(uuid,integer,text) from public,anon,authenticated;
revoke all on function public.atlas_snapshot(uuid) from public,anon,authenticated;
grant execute on function public.atlas_cast(uuid,integer,text) to service_role;
grant execute on function public.atlas_snapshot(uuid) to service_role;
