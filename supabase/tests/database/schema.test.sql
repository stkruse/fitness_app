-- Schema structure and data integrity constraints.
begin;
select plan(13);

select has_table('public', t, format('table %s exists', t))
from unnest(array[
  'user_profiles', 'exercises', 'workout_plans', 'plan_exercises',
  'planned_sets', 'workout_sessions', 'performed_sets'
]) as t;

select is_empty(
  $$
    select c.relname
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity
  $$,
  'every public table has row level security enabled'
);

select is_empty(
  $$
    select table_name, privilege_type
    from information_schema.role_table_grants
    where table_schema = 'public' and grantee = 'anon'
  $$,
  'anonymous clients have no table privileges'
);

-- Fixtures: one user with a set-based plan containing one exercise.
select tests.create_user('11111111-1111-1111-1111-111111111111', 'owner@example.com');

insert into public.exercises (id, owner_id, name, category)
values ('eeeeeeee-0000-0000-0000-000000000001', null, 'Squat', 'legs');

insert into public.workout_plans (id, user_id, name, mode)
values ('aaaaaaaa-0000-0000-0000-000000000001', '11111111-1111-1111-1111-111111111111', 'Legs', 'sets');

insert into public.plan_exercises (id, plan_id, exercise_id, position)
values
  ('bbbbbbbb-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', 'eeeeeeee-0000-0000-0000-000000000001', 0),
  ('bbbbbbbb-0000-0000-0000-000000000002', 'aaaaaaaa-0000-0000-0000-000000000001', 'eeeeeeee-0000-0000-0000-000000000001', 1);

select is(
  (select count(*)::int from public.user_profiles where user_id = '11111111-1111-1111-1111-111111111111'),
  1,
  'signing up creates a profile'
);

select throws_ok(
  $$
    insert into public.planned_sets (plan_exercise_id, position, target_type, target_reps, target_duration_sec)
    values ('bbbbbbbb-0000-0000-0000-000000000001', 0, 'reps', 10, 30)
  $$,
  '23514',
  null,
  'a planned set cannot have both a rep and a duration target'
);

select throws_ok(
  $$
    insert into public.workout_plans (user_id, name, mode, rounds)
    values ('11111111-1111-1111-1111-111111111111', 'Bad', 'sets', 3)
  $$,
  '23514',
  null,
  'only circuit plans can have more than one round'
);

select lives_ok(
  $$
    update public.plan_exercises
    set position = 1 - position
    where plan_id = 'aaaaaaaa-0000-0000-0000-000000000001'
  $$,
  'plan exercises can swap positions in one statement'
);

select * from finish();
rollback;
