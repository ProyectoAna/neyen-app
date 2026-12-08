-- 8 Dec 2026: role created (step 1, migration create_role_oauth_reader) and function created (step 2,
-- migration create_custom_access_token_hook_inactive), both with Ana's yes. Hook NOT enabled (step 3).
-- Originally a DRAFT for Perplexity review (8 Dec 2026, Claude). Needs Ana's yes before it is applied.
-- Purpose (Perplexity review 73792d9a, R1, option A): a token that Supabase Auth issues to an OAuth client (ChatGPT)
-- must not be usable against Ana's app tables (profiles, journal_entries, user_settings, …) through the database API.
-- How: a Custom Access Token Hook gives every OAuth-client token the role 'oauth_reader', which has no grants at all.
-- PostgREST switches to the JWT's role, so such a token can read or write nothing. brain-api (service role) still
-- serves the brain to it, read-only, and refuses OAuth tokens that do not carry this role.
-- Normal sessions (Ana's approval page, the old app) are returned unchanged.

-- 1. A role with no privileges. PostgREST's login role must be allowed to switch to it, or requests fail at the gateway.
create role oauth_reader nologin noinherit;
grant oauth_reader to authenticator;
-- Deliberately NO grants: no usage on schema public, no table, sequence or function privileges.
revoke all on schema public from oauth_reader;

-- 2. The hook. Supabase Auth calls it for every token it issues; client_id is present only for OAuth-client tokens.
create or replace function public.custom_access_token_hook(event jsonb)
returns jsonb
language plpgsql
stable
set search_path = ''
as $$
declare
  claims jsonb := event->'claims';
begin
  -- APPLIED 8 Dec 2026 (step 2) in this form: client_id looked for at the top of the event and inside claims.
  if coalesce(event->>'client_id', '') <> '' or coalesce(event->'claims'->>'client_id', '') <> '' then
    claims := jsonb_set(claims, '{role}', to_jsonb('oauth_reader'::text));
    return jsonb_set(event, '{claims}', claims);
  end if;
  return event;
end;
$$;

-- Only Supabase Auth may run the hook.
grant execute on function public.custom_access_token_hook(jsonb) to supabase_auth_admin;
revoke execute on function public.custom_access_token_hook(jsonb) from public, anon, authenticated;

-- 3. Then, in the dashboard (Ana's step): Authentication → Hooks → Customize Access Token (JWT) Claims →
--    Postgres function public.custom_access_token_hook → enable.

-- CAVEAT found while drafting: schema public grants USAGE to PUBLIC (acl "=U"), and functions get EXECUTE for PUBLIC by
-- default, so oauth_reader would still be able to call functions open to PUBLIC (e.g. SECURITY DEFINER
-- public.weekly_anchor_snapshot()). Before enabling the hook, run and review:
--   select p.oid::regprocedure, p.prosecdef from pg_proc p join pg_namespace n on n.oid = p.pronamespace
--   where n.nspname = 'public' and has_function_privilege('oauth_reader', p.oid, 'EXECUTE');
--   select c.oid::regclass from pg_class c join pg_namespace n on n.oid = c.relnamespace
--   where n.nspname = 'public' and has_table_privilege('oauth_reader', c.oid, 'SELECT');
-- Any security-definer function in that list must be closed (revoke execute from public) with Ana's yes.

-- Open questions for review / first test:
-- [?] event->>'client_id' is the hook input field for OAuth tokens (Supabase docs say the hook receives client_id).
-- [?] db.auth.getUser() in brain-api still accepts a token whose role is 'oauth_reader'.
-- [?] Token refresh also goes through the hook (role stays oauth_reader after refresh).
-- Rollback: disable the hook in the dashboard; drop function public.custom_access_token_hook(jsonb); drop role oauth_reader.
