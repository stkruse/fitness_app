-- Users can delete their own account, and only their own.
begin;
select plan(6);

select tests.create_user('11111111-1111-1111-1111-111111111111', 'alice@example.com');
select tests.create_user('22222222-2222-2222-2222-222222222222', 'bob@example.com');

-- Alice has a custom exercise that is used in a plan and a finished workout.
insert into public.exercises (id, owner_id, name, category)
values ('eeeeeeee-0000-0000-0000-00000000000a', '11111111-1111-1111-1111-111111111111', 'Alice curl', 'arms');

insert into public.workout_plans (id, user_id, name, mode)
values ('aaaaaaaa-0000-0000-0000-00000000000a', '11111111-1111-1111-1111-111111111111', 'Arms', 'sets');

insert into public.plan_exercises (plan_id, exercise_id, position)
values ('aaaaaaaa-0000-0000-0000-00000000000a', 'eeeeeeee-0000-0000-0000-00000000000a', 0);

insert into public.workout_sessions (id, user_id, plan_id, plan_snapshot)
values ('cccccccc-0000-0000-0000-00000000000a', '11111111-1111-1111-1111-111111111111', 'aaaaaaaa-0000-0000-0000-00000000000a', '{}');

insert into public.performed_sets (session_id, exercise_id, set_index, reps)
values ('cccccccc-0000-0000-0000-00000000000a', 'eeeeeeee-0000-0000-0000-00000000000a', 0, 12);

-- An exercise that is still in use cannot be deleted on its own.
-- Exercise references are checked at commit; `set constraints all immediate`
-- runs those checks right away.
savepoint before_exercise_delete;
select throws_ok(
  $$
    delete from public.exercises where id = 'eeeeeeee-0000-0000-0000-00000000000a';
    set constraints all immediate;
  $$,
  '23503',
  null,
  'an exercise in use cannot be deleted'
);
rollback to savepoint before_exercise_delete;

-- Anonymous clients cannot call the function.
select tests.authenticate_as_anon();
select throws_ok(
  'select public.delete_own_account()',
  '42501',
  null,
  'anonymous clients cannot delete accounts'
);
reset role;

-- Alice deletes her account.
select tests.authenticate_as('11111111-1111-1111-1111-111111111111');
select lives_ok(
  $$
    select public.delete_own_account();
    set constraints all immediate;
  $$,
  'users can delete their own account'
);
reset role;

select is_empty(
  $$ select 1 from auth.users where id = '11111111-1111-1111-1111-111111111111' $$,
  'the auth user is gone'
);

select is(
  (
    select count(*)::int from (
      select user_id from public.user_profiles where user_id = '11111111-1111-1111-1111-111111111111'
      union all select owner_id from public.exercises where owner_id = '11111111-1111-1111-1111-111111111111'
      union all select user_id from public.workout_plans where user_id = '11111111-1111-1111-1111-111111111111'
      union all select user_id from public.workout_sessions where user_id = '11111111-1111-1111-1111-111111111111'
    ) as remaining
  ),
  0,
  'all of the user''s data is deleted'
);

select isnt_empty(
  $$ select 1 from auth.users where id = '22222222-2222-2222-2222-222222222222' $$,
  'other users are not affected'
);

select * from finish();
rollback;
