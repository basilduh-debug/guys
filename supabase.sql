-- Run this once in Supabase: SQL Editor > New query > paste > Run
create table if not exists public.scores (
  char text primary key,
  best integer not null default 0,
  updated_at timestamptz not null default now()
);
alter table public.scores enable row level security;
drop policy if exists "anyone can read scores" on public.scores;
create policy "anyone can read scores" on public.scores for select using (true);

-- The only way to write: a score can only go up, never down.
create or replace function public.submit_score(c text, s integer)
returns void language plpgsql security definer set search_path = public as $$
begin
  if c not in ('khaled','yazan','rakan','jasser','abdullah','ghaleb') or s < 0 or s > 1000000 then
    return;
  end if;
  insert into public.scores(char, best, updated_at) values (c, s, now())
  on conflict (char) do update set best = excluded.best, updated_at = now()
  where public.scores.best < excluded.best;
end $$;
revoke all on function public.submit_score(text, integer) from public;
grant execute on function public.submit_score(text, integer) to anon, authenticated;

-- Make sure the website's public key can use these
grant usage on schema public to anon, authenticated;
grant select on public.scores to anon, authenticated;
notify pgrst, 'reload schema';
