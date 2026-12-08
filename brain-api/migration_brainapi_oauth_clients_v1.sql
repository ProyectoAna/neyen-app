-- DRAFT for Ana's decision (8 Dec 2026, Claude, r3.1). NOT applied.
-- Ana's kill switch for app access through OAuth (Perplexity review e6566862, point 3).
-- Claude-owned table, like public.brainapi_tokens; no change to any brain_* table, no change to grants elsewhere.
create table public.brainapi_oauth_clients (
  id uuid primary key default gen_random_uuid(),
  label text not null unique,                                   -- e.g. 'chatgpt'
  client_id text not null unique,                               -- Supabase OAuth client id (public, not a secret)
  participant_id uuid not null references public.brain_participants(id),
  created_at timestamptz not null default now(),
  revoked_at timestamptz                                        -- set = access ends on the next request
);
alter table public.brainapi_oauth_clients enable row level security;   -- no policies: nobody but the database admin and service role
revoke all on table public.brainapi_oauth_clients from public, anon, authenticated;
comment on table public.brainapi_oauth_clients is 'OAuth clients allowed to read the brain via brain-api /mcp. Cut access at once: update public.brainapi_oauth_clients set revoked_at = now() where label = ''chatgpt'';';

-- Every change is written to the brain's audit log, with the database login and the tool that made it
-- (application_name, e.g. the dashboard SQL editor vs an AI connector), so Ana can see who cut or restored access.
create or replace function public.brainapi_oauth_clients_audit()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  insert into public.brain_audit_log (actor, action, target, detail)
  values (
    'db:' || current_user,
    'oauth_client_' || lower(tg_op),
    coalesce(new.label, old.label),
    jsonb_build_object(
      'application_name', current_setting('application_name', true),
      'revoked_at_before', case when tg_op <> 'INSERT' then old.revoked_at end,
      'revoked_at_after',  case when tg_op <> 'DELETE' then new.revoked_at end)
  );
  return coalesce(new, old);
end;
$$;
revoke execute on function public.brainapi_oauth_clients_audit() from public, anon, authenticated;
create trigger brainapi_oauth_clients_audit
  after insert or update or delete on public.brainapi_oauth_clients
  for each row execute function public.brainapi_oauth_clients_audit();

-- The row for ChatGPT is NOT created here. It is added only at activation, with Ana's yes, after the throwaway-client test:
--   insert into public.brainapi_oauth_clients (label, client_id, participant_id)
--   values ('chatgpt', '<ChatGPT OAuth client id>', (select id from public.brain_participants where slug = 'chatgpt'));
-- Restore access later: update public.brainapi_oauth_clients set revoked_at = null where label = 'chatgpt';
-- Rollback of this migration: drop table public.brainapi_oauth_clients; drop function public.brainapi_oauth_clients_audit();
