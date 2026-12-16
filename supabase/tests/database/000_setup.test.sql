-- Installs helpers shared by all database tests. Runs first because of its
-- file name and is committed, so that later test files can use the helpers.
-- These objects only exist in the local test database, never in production.

create extension if not exists pgtap with schema extensions;

create schema if not exists tests;

-- Creates an auth user with a fixed id. The sign-up trigger creates the profile.
create or replace function tests.create_user(user_id uuid, email text)
returns uuid
language sql
as $$
  insert into auth.users (id, email, aud, role)
  values (user_id, email, 'authenticated', 'authenticated')
  returning id;
$$;

-- Acts as the given user until `reset role` or the end of the transaction.
create or replace function tests.authenticate_as(user_id uuid)
returns void
language plpgsql
as $$
begin
  perform set_config(
    'request.jwt.claims',
    json_build_object('sub', user_id, 'role', 'authenticated')::text,
    true
  );
  perform set_config('role', 'authenticated', true);
end;
$$;

-- Acts as an anonymous client until `reset role` or the end of the transaction.
create or replace function tests.authenticate_as_anon()
returns void
language plpgsql
as $$
begin
  perform set_config('request.jwt.claims', json_build_object('role', 'anon')::text, true);
  perform set_config('role', 'anon', true);
end;
$$;

begin;
select plan(1);
select has_function('tests', 'authenticate_as', array['uuid'], 'test helpers are installed');
select * from finish();
rollback;
