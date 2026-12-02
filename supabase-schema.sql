create table if not exists public.bubble_scores (
  id bigint generated always as identity primary key,
  player_name text not null,
  score integer not null,
  created_at timestamptz not null default now(),
  constraint bubble_scores_player_name_length
    check (char_length(btrim(player_name)) between 1 and 16),
  constraint bubble_scores_score_range
    check (score between 0 and 10000000)
);

create index if not exists bubble_scores_score_created_at_idx
  on public.bubble_scores (score desc, created_at asc);

alter table public.bubble_scores enable row level security;

drop policy if exists "Anyone can read bubble scores" on public.bubble_scores;
create policy "Anyone can read bubble scores"
  on public.bubble_scores for select
  to anon
  using (true);

drop policy if exists "Anyone can submit bubble scores" on public.bubble_scores;
create policy "Anyone can submit bubble scores"
  on public.bubble_scores for insert
  to anon
  with check (
    char_length(btrim(player_name)) between 1 and 16
    and score between 0 and 10000000
  );

grant usage on schema public to anon;
revoke all on public.bubble_scores from anon;
grant select on public.bubble_scores to anon;
grant insert (player_name, score) on public.bubble_scores to anon;

create schema if not exists private;

create table if not exists private.bubble_admin_emails (
  email text primary key check (email = lower(email)),
  created_at timestamptz not null default now()
);

alter table private.bubble_admin_emails enable row level security;

revoke all on schema private from public, anon, authenticated;
revoke all on private.bubble_admin_emails from public, anon, authenticated;

create or replace function public.is_bubble_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from private.bubble_admin_emails
    where email = lower(coalesce(auth.jwt() ->> 'email', ''))
  );
$$;

revoke all on function public.is_bubble_admin() from public;
grant execute on function public.is_bubble_admin() to authenticated;

drop policy if exists "Authenticated users can read bubble scores" on public.bubble_scores;
create policy "Authenticated users can read bubble scores"
  on public.bubble_scores for select
  to authenticated
  using (true);

drop policy if exists "Bubble admins can update scores" on public.bubble_scores;
create policy "Bubble admins can update scores"
  on public.bubble_scores for update
  to authenticated
  using (public.is_bubble_admin())
  with check (
    public.is_bubble_admin()
    and score between 0 and 10000000
  );

grant usage on schema public to authenticated;
grant select on public.bubble_scores to authenticated;
grant update (score) on public.bubble_scores to authenticated;
