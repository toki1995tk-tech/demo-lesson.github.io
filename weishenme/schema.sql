-- WèiShénMe pilot: isolated tables in the separate 'demolesson' Supabase project.
-- IMPORTANT: Passwordless demo. Public role can read/write these demo records.
-- Do not store phone numbers, addresses, emails or sensitive data.
create table if not exists public.weishenme_progress (
  profile text not null check (profile in ('tolkyn','yulia','aruzhan','milana')),
  lesson integer not null check (lesson between 1 and 18),
  known jsonb not null default '[]'::jsonb check (jsonb_typeof(known)='array'),
  practice boolean not null default false,
  best integer not null default 0 check (best between 0 and 100),
  updated_at timestamptz not null default now(),
  primary key (profile,lesson)
);
create table if not exists public.weishenme_attempts (
  id bigint generated always as identity primary key,
  profile text not null check (profile in ('tolkyn','yulia','aruzhan','milana')),
  lesson integer not null check (lesson between 1 and 18),
  score integer not null check (score between 0 and 100),
  created_at timestamptz not null default now()
);
alter table public.weishenme_progress enable row level security;
alter table public.weishenme_attempts enable row level security;
grant select,insert,update on public.weishenme_progress to anon;
grant select,insert on public.weishenme_attempts to anon;
create policy "ws_demo_progress_select" on public.weishenme_progress for select to anon using (true);
create policy "ws_demo_progress_insert" on public.weishenme_progress for insert to anon with check (true);
create policy "ws_demo_progress_update" on public.weishenme_progress for update to anon using (true) with check (true);
create policy "ws_demo_attempts_select" on public.weishenme_attempts for select to anon using (true);
create policy "ws_demo_attempts_insert" on public.weishenme_attempts for insert to anon with check (true);
