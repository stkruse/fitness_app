-- Initial schema: exercises, training plans, workout sessions and user profiles.
--
-- Conventions:
--   * Every table with user data has row level security enabled and is
--     only reachable for the `authenticated` role.
--   * Primary keys are UUIDs that clients may generate themselves, so that
--     records created offline keep their id when they are synced.
--   * Weights are always stored in kilograms.

-- ---------------------------------------------------------------------------
-- Types
-- ---------------------------------------------------------------------------

create type public.plan_mode as enum ('sets', 'circuit');

create type public.target_type as enum ('reps', 'duration');

create type public.weight_unit as enum ('kg', 'lb');

create type public.training_goal as enum ('strength', 'hypertrophy', 'endurance', 'general_fitness');

create type public.experience_level as enum ('beginner', 'intermediate', 'advanced');

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------

create function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- User profiles
-- ---------------------------------------------------------------------------

create table public.user_profiles (
  user_id uuid primary key references auth.users (id) on delete cascade,
  goal public.training_goal,
  experience_level public.experience_level,
  equipment text[] not null default '{}',
  weight_unit public.weight_unit not null default 'kg',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on table public.user_profiles is
  'Per-user settings and training context. Created automatically on sign-up.';

create trigger user_profiles_set_updated_at
  before update on public.user_profiles
  for each row execute function public.set_updated_at();

-- Creates a profile for every new auth user.
create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.user_profiles (user_id) values (new.id);
  return new;
end;
$$;

revoke execute on function public.handle_new_user() from public, anon, authenticated;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------------------------------------------------------------------------
-- Exercises
-- ---------------------------------------------------------------------------

create table public.exercises (
  id uuid primary key default gen_random_uuid(),
  -- NULL marks a curated default exercise that every user can see. Defaults to
  -- the current user, so curated exercises are only created by migrations.
  owner_id uuid default auth.uid() references auth.users (id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 100),
  category text not null check (char_length(trim(category)) between 1 and 50),
  default_target_type public.target_type not null default 'reps',
  equipment text[] not null default '{}',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on column public.exercises.owner_id is
  'Owner of a custom exercise. NULL for curated default exercises.';

create index exercises_owner_id_idx on public.exercises (owner_id);

create trigger exercises_set_updated_at
  before update on public.exercises
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- Training plans
-- ---------------------------------------------------------------------------

create table public.workout_plans (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 100),
  mode public.plan_mode not null,
  rounds integer not null default 1 check (rounds between 1 and 100),
  rest_between_rounds_sec integer not null default 0 check (rest_between_rounds_sec between 0 and 3600),
  archived_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  -- Set-based plans run once; rounds only apply to circuits.
  constraint workout_plans_rounds_only_for_circuits check (mode = 'circuit' or rounds = 1)
);

create index workout_plans_user_id_idx on public.workout_plans (user_id);

create trigger workout_plans_set_updated_at
  before update on public.workout_plans
  for each row execute function public.set_updated_at();

create table public.plan_exercises (
  id uuid primary key default gen_random_uuid(),
  plan_id uuid not null references public.workout_plans (id) on delete cascade,
  exercise_id uuid not null references public.exercises (id) on delete restrict,
  position integer not null check (position >= 0),
  -- In circuits: rest before the next exercise. In set-based plans: rest
  -- before the next exercise after the last set.
  rest_after_sec integer not null default 0 check (rest_after_sec between 0 and 3600),
  notes text check (char_length(notes) <= 500),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  -- Deferred so that exercises can be reordered within one transaction.
  constraint plan_exercises_position_unique unique (plan_id, position) deferrable initially deferred
);

create index plan_exercises_exercise_id_idx on public.plan_exercises (exercise_id);

create trigger plan_exercises_set_updated_at
  before update on public.plan_exercises
  for each row execute function public.set_updated_at();

create table public.planned_sets (
  id uuid primary key default gen_random_uuid(),
  plan_exercise_id uuid not null references public.plan_exercises (id) on delete cascade,
  position integer not null check (position >= 0),
  target_type public.target_type not null,
  target_reps integer check (target_reps between 1 and 1000),
  target_duration_sec integer check (target_duration_sec between 1 and 86400),
  weight_kg numeric(6, 2) check (weight_kg >= 0),
  rest_after_sec integer not null default 0 check (rest_after_sec between 0 and 3600),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint planned_sets_position_unique unique (plan_exercise_id, position) deferrable initially deferred,
  -- Exactly the field matching the target type is set.
  constraint planned_sets_target_matches_type check (
    (target_type = 'reps' and target_reps is not null and target_duration_sec is null)
    or (target_type = 'duration' and target_duration_sec is not null and target_reps is null)
  )
);

create trigger planned_sets_set_updated_at
  before update on public.planned_sets
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- Workout sessions
-- ---------------------------------------------------------------------------

create table public.workout_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  plan_id uuid references public.workout_plans (id) on delete set null,
  -- The plan as it was when the session started, so that later plan
  -- changes do not alter the history.
  plan_snapshot jsonb not null,
  started_at timestamptz not null default now(),
  finished_at timestamptz,
  notes text check (char_length(notes) <= 2000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint workout_sessions_finished_after_start check (finished_at is null or finished_at >= started_at)
);

create index workout_sessions_user_started_idx on public.workout_sessions (user_id, started_at desc);
create index workout_sessions_plan_id_idx on public.workout_sessions (plan_id);

create trigger workout_sessions_set_updated_at
  before update on public.workout_sessions
  for each row execute function public.set_updated_at();

create table public.performed_sets (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references public.workout_sessions (id) on delete cascade,
  exercise_id uuid not null references public.exercises (id) on delete restrict,
  round integer not null default 1 check (round >= 1),
  set_index integer not null check (set_index >= 0),
  reps integer check (reps between 0 and 1000),
  duration_sec integer check (duration_sec between 0 and 86400),
  weight_kg numeric(6, 2) check (weight_kg >= 0),
  completed_at timestamptz not null default now(),
  constraint performed_sets_has_result check (reps is not null or duration_sec is not null)
);

create index performed_sets_session_id_idx on public.performed_sets (session_id);
create index performed_sets_exercise_id_idx on public.performed_sets (exercise_id, completed_at desc);

-- ---------------------------------------------------------------------------
-- Access control
-- ---------------------------------------------------------------------------

-- Anonymous clients get no access to any table.
revoke all on
  public.user_profiles,
  public.exercises,
  public.workout_plans,
  public.plan_exercises,
  public.planned_sets,
  public.workout_sessions,
  public.performed_sets
from anon;

alter table public.user_profiles enable row level security;
alter table public.exercises enable row level security;
alter table public.workout_plans enable row level security;
alter table public.plan_exercises enable row level security;
alter table public.planned_sets enable row level security;
alter table public.workout_sessions enable row level security;
alter table public.performed_sets enable row level security;

-- Profiles are created by trigger and removed by cascade, users only read and update their own.
revoke insert, delete on public.user_profiles from authenticated;

create policy "Users read their own profile"
  on public.user_profiles for select to authenticated
  using (user_id = (select auth.uid()));

create policy "Users update their own profile"
  on public.user_profiles for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

-- Exercises: curated defaults are read-only, custom exercises belong to their owner.
create policy "Users read default and own exercises"
  on public.exercises for select to authenticated
  using (owner_id is null or owner_id = (select auth.uid()));

create policy "Users create own exercises"
  on public.exercises for insert to authenticated
  with check (owner_id = (select auth.uid()));

create policy "Users update own exercises"
  on public.exercises for update to authenticated
  using (owner_id = (select auth.uid()))
  with check (owner_id = (select auth.uid()));

create policy "Users delete own exercises"
  on public.exercises for delete to authenticated
  using (owner_id = (select auth.uid()));

-- Plans belong to their user.
create policy "Users manage own plans"
  on public.workout_plans for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

-- Plan exercises inherit ownership from their plan and may only reference
-- exercises that the user can see.
create policy "Users manage exercises of own plans"
  on public.plan_exercises for all to authenticated
  using (
    exists (
      select 1 from public.workout_plans p
      where p.id = plan_id and p.user_id = (select auth.uid())
    )
  )
  with check (
    exists (
      select 1 from public.workout_plans p
      where p.id = plan_id and p.user_id = (select auth.uid())
    )
    and exists (
      select 1 from public.exercises e
      where e.id = exercise_id and (e.owner_id is null or e.owner_id = (select auth.uid()))
    )
  );

create policy "Users manage sets of own plans"
  on public.planned_sets for all to authenticated
  using (
    exists (
      select 1
      from public.plan_exercises pe
      join public.workout_plans p on p.id = pe.plan_id
      where pe.id = plan_exercise_id and p.user_id = (select auth.uid())
    )
  )
  with check (
    exists (
      select 1
      from public.plan_exercises pe
      join public.workout_plans p on p.id = pe.plan_id
      where pe.id = plan_exercise_id and p.user_id = (select auth.uid())
    )
  );

-- Sessions belong to their user and may only reference the user's own plans.
create policy "Users manage own sessions"
  on public.workout_sessions for all to authenticated
  using (user_id = (select auth.uid()))
  with check (
    user_id = (select auth.uid())
    and (
      plan_id is null
      or exists (
        select 1 from public.workout_plans p
        where p.id = plan_id and p.user_id = (select auth.uid())
      )
    )
  );

create policy "Users manage sets of own sessions"
  on public.performed_sets for all to authenticated
  using (
    exists (
      select 1 from public.workout_sessions s
      where s.id = session_id and s.user_id = (select auth.uid())
    )
  )
  with check (
    exists (
      select 1 from public.workout_sessions s
      where s.id = session_id and s.user_id = (select auth.uid())
    )
    and exists (
      select 1 from public.exercises e
      where e.id = exercise_id and (e.owner_id is null or e.owner_id = (select auth.uid()))
    )
  );
