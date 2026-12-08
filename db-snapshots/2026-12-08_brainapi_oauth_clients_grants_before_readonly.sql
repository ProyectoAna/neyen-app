-- Snapshot 8 Dec 2026 ~05:36 UTC by Claude, BEFORE limiting service_role to read-only (authorised by Ana, 06:35 Madrid).
-- public.brainapi_oauth_clients: owner postgres; ACL {postgres=arwdDxtm/postgres,service_role=arwdDxtm/postgres}
--   service_role: SELECT, INSERT, UPDATE, DELETE, TRUNCATE, REFERENCES, TRIGGER, MAINTAIN
-- service_role is a member of no other role. No function or n8n workflow references the table; brain-api code only SELECTs it.
-- Table had 0 rows.
-- ROLLBACK (restores the exact previous state), only with Ana's yes:
grant insert, update, delete, truncate, references, trigger, maintain on table public.brainapi_oauth_clients to service_role;
