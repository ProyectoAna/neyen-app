-- DRAFT for Perplexity review (8 Dec 2026, Claude, r3). NOT applied. Needs Ana's yes.
-- Ana's kill switch for app access through OAuth (Perplexity review e6566862, point 3).
-- Claude-owned table, like public.brainapi_tokens; no change to any brain_* table.
create table public.brainapi_oauth_clients (
  id uuid primary key default gen_random_uuid(),
  label text not null unique,                                   -- e.g. 'chatgpt'
  client_id text not null unique,                               -- Supabase OAuth client id (public, not a secret)
  participant_id uuid not null references public.brain_participants(id),
  created_at timestamptz not null default now(),
  revoked_at timestamptz                                        -- set = access ends on the next request
);
alter table public.brainapi_oauth_clients enable row level security;   -- no policies: service role only
revoke all on table public.brainapi_oauth_clients from public, anon, authenticated;
comment on table public.brainapi_oauth_clients is 'OAuth clients allowed to read the brain via brain-api /mcp. To cut access at once: update public.brainapi_oauth_clients set revoked_at = now() where label = ''chatgpt'';';

-- At activation only (after the throwaway-client test), with Ana's yes:
--   insert into public.brainapi_oauth_clients (label, client_id, participant_id)
--   values ('chatgpt', '<ChatGPT OAuth client id>', (select id from public.brain_participants where slug = 'chatgpt'));
-- To restore access later: update public.brainapi_oauth_clients set revoked_at = null where label = 'chatgpt';
