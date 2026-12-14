-- FinPlanner cloud storage for saved scenarios (Supabase).
--
-- Run this once in the SAME Supabase project used by LendLedger (SQL Editor -> New query -> Run).
-- It reuses that project's sign-in (email/password and Google); only a new table is added.
--
-- Then:
--  1. Authentication -> URL Configuration -> Redirect URLs: add https://varathana.github.io/FinPlanner/
--     (keep the LendLedger address; the Site URL can stay as it is).
--  2. Put the Project URL and the publishable (anon) key in the CLOUD block near the
--     "Cloud sync (Supabase)" comment in index.html (already filled in for this project).
--
-- Never put the service_role / secret key in the page.

create table if not exists public.finplanner_scenarios (
  user_id    uuid        not null default auth.uid() references auth.users (id) on delete cascade,
  name       text        not null,
  data       jsonb       not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, name)
);

alter table public.finplanner_scenarios enable row level security;

-- Newer Supabase projects do not grant table access to the API roles automatically.
grant select, insert, update, delete on public.finplanner_scenarios to authenticated;

drop policy if exists "finplanner: owner full access" on public.finplanner_scenarios;
create policy "finplanner: owner full access" on public.finplanner_scenarios
  for all to authenticated
  using      (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

-- Reuses touch_updated_at() from the LendLedger script; defined here too so this file runs on its own.
create or replace function public.touch_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at = now();
  return new;
end $$;

drop trigger if exists finplanner_touch on public.finplanner_scenarios;
create trigger finplanner_touch before update on public.finplanner_scenarios
  for each row execute function public.touch_updated_at();
