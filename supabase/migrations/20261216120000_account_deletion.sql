-- Account deletion from within the app (required by the App Store and GDPR).

-- Exercise references were `on delete restrict`, which is checked immediately
-- and fails while a user's data is removed by cascade: the user's custom
-- exercise can be deleted before the plans and sets that point to it.
-- Deferring the check to the end of the transaction lets the cascade finish
-- first, and still prevents deleting an exercise that is in use.
alter table public.plan_exercises
  drop constraint plan_exercises_exercise_id_fkey,
  add constraint plan_exercises_exercise_id_fkey
    foreign key (exercise_id) references public.exercises (id) on delete no action deferrable initially deferred;

alter table public.performed_sets
  drop constraint performed_sets_exercise_id_fkey,
  add constraint performed_sets_exercise_id_fkey
    foreign key (exercise_id) references public.exercises (id) on delete no action deferrable initially deferred;

-- Deletes the calling user. All user data is removed by cascade.
create function public.delete_own_account()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  current_user_id uuid := auth.uid();
begin
  if current_user_id is null then
    raise exception 'Not authenticated' using errcode = '42501';
  end if;

  delete from auth.users where id = current_user_id;
end;
$$;

comment on function public.delete_own_account() is
  'Deletes the calling user and, by cascade, all of their data.';

revoke execute on function public.delete_own_account() from public, anon;
grant execute on function public.delete_own_account() to authenticated;
