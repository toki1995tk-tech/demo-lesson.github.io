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

-- Отдельный прогресс полноэкранного свободного повторения (без влияния на экзамены)
create table if not exists public.weishenme_free_cards (
 profile text not null check (profile in ('tolkyn','yulia','aruzhan','milana')),
 card_id text not null check (card_id ~ '^(?:[1-9]|1[0-8]):[0-9]{1,3}$'),
 status text not null check (status in ('known','learning')),
 reviews integer not null default 1 check (reviews between 0 and 100000),
 updated_at timestamptz not null default now(),
 primary key(profile,card_id)
);
alter table public.weishenme_free_cards enable row level security;
grant select,insert,update on public.weishenme_free_cards to anon;
create policy weishenme_free_select on public.weishenme_free_cards for select to anon using (true);
create policy weishenme_free_insert on public.weishenme_free_cards for insert to anon with check (true);
create policy weishenme_free_update on public.weishenme_free_cards for update to anon using (true) with check (true);

-- HSK1 2025 supplementary flashcards use IDs of the form hsk1:1 - hsk1:300
alter table public.weishenme_free_cards drop constraint if exists weishenme_free_cards_card_id_check;
alter table public.weishenme_free_cards add constraint weishenme_free_cards_card_id_check check (card_id ~ '^(?:[1-9]|1[0-8]):[0-9]{1,3}$' or card_id ~ '^hsk1:[0-9]{1,3}$');
