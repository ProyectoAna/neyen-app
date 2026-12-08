-- Snapshot taken 8 Dec 2026 ~05:22 UTC by Claude, BEFORE revoking EXECUTE (authorised by Ana, 06:21 Madrid).
-- Project neyen-mvp (gsmtzdramqzcqdywboro), schema public. All 16 functions: owner postgres, SECURITY DEFINER,
-- proconfig empty (no search_path set), identical ACL:
--   {=X/postgres,postgres=X/postgres,anon=X/postgres,authenticated=X/postgres,service_role=X/postgres}
-- (=X is EXECUTE for PUBLIC). postgres and service_role grants are NOT changed by the revoke.
-- Trigger functions handle_new_user, snapshot_link_count, rls_auto_enable are out of scope and untouched.

-- ROLLBACK (restores the exact previous state). Run in Supabase SQL Editor only with Ana's yes:
grant execute on function public.anchor_trend(text,integer) to public, anon, authenticated;
grant execute on function public.backfill_link_snapshots(integer) to public, anon, authenticated;
grant execute on function public.compare_nodes(text,text,integer) to public, anon, authenticated;
grant execute on function public.declining_nodes(integer,integer) to public, anon, authenticated;
grant execute on function public.get_history(text,integer) to public, anon, authenticated;
grant execute on function public.graph_data() to public, anon, authenticated;
grant execute on function public.increment_xp(uuid,integer) to public, anon, authenticated;
grant execute on function public.leaderboard(integer) to public, anon, authenticated;
grant execute on function public.orphaned_nodes(integer,integer) to public, anon, authenticated;
grant execute on function public.role_distribution() to public, anon, authenticated;
grant execute on function public.search_entries(text,integer) to public, anon, authenticated;
grant execute on function public.slowest_growing(integer,integer,integer) to public, anon, authenticated;
grant execute on function public.top_node_spotlight() to public, anon, authenticated;
grant execute on function public.trend_sparkline(text,integer) to public, anon, authenticated;
grant execute on function public.weekly_anchor_snapshot() to public, anon, authenticated;
grant execute on function public.weekly_digest(integer) to public, anon, authenticated;
