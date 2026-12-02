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
