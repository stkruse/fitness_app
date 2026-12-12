-- Row level security: users only see and change their own data.
begin;
select plan(17);

-- Fixtures, created as the privileged test role.
select tests.create_user('11111111-1111-1111-1111-111111111111', 'alice@example.com');
select tests.create_user('22222222-2222-2222-2222-222222222222', 'bob@example.com');

insert into public.exercises (id, owner_id, name, category)
values
  ('eeeeeeee-0000-0000-0000-000000000001', null, 'Squat', 'legs'),
  ('eeeeeeee-0000-0000-0000-00000000000b', '22222222-2222-2222-2222-222222222222', 'Bob special', 'other');

insert into public.workout_plans (id, user_id, name, mode)
values ('aaaaaaaa-0000-0000-0000-00000000000b', '22222222-2222-2222-2222-222222222222', 'Bob plan', 'sets');

insert into public.plan_exercises (id, plan_id, exercise_id, position)
values ('bbbbbbbb-0000-0000-0000-00000000000b', 'aaaaaaaa-0000-0000-0000-00000000000b', 'eeeeeeee-0000-0000-0000-000000000001', 0);

insert into public.planned_sets (plan_exercise_id, position, target_type, target_reps)
values ('bbbbbbbb-0000-0000-0000-00000000000b', 0, 'reps', 10);

insert into public.workout_sessions (id, user_id, plan_id, plan_snapshot)
values ('cccccccc-0000-0000-0000-00000000000b', '22222222-2222-2222-2222-222222222222', 'aaaaaaaa-0000-0000-0000-00000000000b', '{}');

insert into public.performed_sets (session_id, exercise_id, set_index, reps)
values ('cccccccc-0000-0000-0000-00000000000b', 'eeeeeeee-0000-0000-0000-000000000001', 0, 10);

-- Anonymous clients see nothing.
select tests.authenticate_as_anon();

select throws_ok(
  'select * from public.exercises',
  '42501',
  null,
  'anonymous clients cannot read exercises'
);

reset role;

-- Alice acts from here on.
select tests.authenticate_as('11111111-1111-1111-1111-111111111111');

-- Profiles
select results_eq(
  'select user_id from public.user_profiles',
  $$ values ('11111111-1111-1111-1111-111111111111'::uuid) $$,
  'users only see their own profile'
);

select throws_ok(
  $$ delete from public.user_profiles $$,
  '42501',
  null,
  'users cannot delete profiles directly'
);

-- Exercises
select results_eq(
  'select name from public.exercises order by name',
  $$ values ('Squat') $$,
  'users see default exercises but not those of others'
);

select lives_ok(
  $$ insert into public.exercises (id, name, category) values ('eeeeeeee-0000-0000-0000-00000000000a', 'Alice curl', 'arms') $$,
  'users can create custom exercises, owned by them by default'
);

select is(
  (select owner_id from public.exercises where id = 'eeeeeeee-0000-0000-0000-00000000000a'),
  '11111111-1111-1111-1111-111111111111'::uuid,
  'new exercises are owned by the creator'
);

select throws_ok(
  $$ insert into public.exercises (name, category, owner_id) values ('Fake default', 'legs', null) $$,
  '42501',
  null,
  'users cannot create default exercises'
);

update public.exercises set name = 'Hacked' where id = 'eeeeeeee-0000-0000-0000-000000000001';
select is(
  (select name from public.exercises where id = 'eeeeeeee-0000-0000-0000-000000000001'),
  'Squat',
  'users cannot change default exercises'
);

-- Plans and their children
select is_empty('select * from public.workout_plans', 'users do not see plans of others');
select is_empty('select * from public.plan_exercises', 'users do not see plan exercises of others');
select is_empty('select * from public.planned_sets', 'users do not see planned sets of others');

select lives_ok(
  $$ insert into public.workout_plans (id, name, mode, rounds) values ('aaaaaaaa-0000-0000-0000-00000000000a', 'Alice circuit', 'circuit', 3) $$,
  'users can create plans for themselves'
);

select throws_ok(
  $$ insert into public.workout_plans (user_id, name, mode) values ('22222222-2222-2222-2222-222222222222', 'Sneaky', 'sets') $$,
  '42501',
  null,
  'users cannot create plans for others'
);

select throws_ok(
  $$
    insert into public.plan_exercises (plan_id, exercise_id, position)
    values ('aaaaaaaa-0000-0000-0000-00000000000b', 'eeeeeeee-0000-0000-0000-000000000001', 1)
  $$,
  '42501',
  null,
  'users cannot add exercises to plans of others'
);

select throws_ok(
  $$
    insert into public.plan_exercises (plan_id, exercise_id, position)
    values ('aaaaaaaa-0000-0000-0000-00000000000a', 'eeeeeeee-0000-0000-0000-00000000000b', 0)
  $$,
  '42501',
  null,
  'users cannot use custom exercises of others in their plans'
);

-- Sessions
select is_empty('select * from public.workout_sessions', 'users do not see sessions of others');
select is_empty('select * from public.performed_sets', 'users do not see performed sets of others');

reset role;

select * from finish();
rollback;
