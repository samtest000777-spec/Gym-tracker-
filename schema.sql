-- GYM TRACKER: execute this script in Supabase SQL Editor.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'Атлет',
  age integer check (age is null or age between 5 and 110),
  height numeric check (height is null or height between 50 and 250),
  body_weight numeric check (body_weight is null or body_weight between 10 and 400),
  experience text not null default '',
  main_goal text not null default 'Сила и мышечная масса',
  baseline jsonb not null default '[]'::jsonb,
  goals jsonb not null default '[]'::jsonb,
  custom_exercises jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.workouts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null default 'Тренировка',
  workout_date date not null default current_date,
  notes text not null default '',
  exercises jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists workouts_user_date_idx on public.workouts(user_id, workout_date desc);
alter table public.profiles enable row level security;
alter table public.workouts enable row level security;
drop policy if exists "Users can read own profile" on public.profiles;
create policy "Users can read own profile" on public.profiles for select to authenticated using (auth.uid() = id);
drop policy if exists "Users can insert own profile" on public.profiles;
create policy "Users can insert own profile" on public.profiles for insert to authenticated with check (auth.uid() = id);
drop policy if exists "Users can update own profile" on public.profiles;
create policy "Users can update own profile" on public.profiles for update to authenticated using (auth.uid() = id) with check (auth.uid() = id);
drop policy if exists "Users can read own workouts" on public.workouts;
create policy "Users can read own workouts" on public.workouts for select to authenticated using (auth.uid() = user_id);
drop policy if exists "Users can insert own workouts" on public.workouts;
create policy "Users can insert own workouts" on public.workouts for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "Users can update own workouts" on public.workouts;
create policy "Users can update own workouts" on public.workouts for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "Users can delete own workouts" on public.workouts;
create policy "Users can delete own workouts" on public.workouts for delete to authenticated using (auth.uid() = user_id);
-- Do not expose service_role keys in frontend code. Use only the publishable/anon key.
