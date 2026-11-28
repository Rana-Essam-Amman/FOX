-- Phase D5: resolve Supabase function search_path and RLS init-plan advisories.
-- Keep this function restricted to service_role by migration 004.

CREATE OR REPLACE FUNCTION public.cleanup_expired_rate_limits()
RETURNS void
LANGUAGE sql
SET search_path = ''
AS $$
    DELETE FROM public.rate_limit_counters
    WHERE expires_at < pg_catalog.now();
$$;

GRANT EXECUTE
    ON FUNCTION public.cleanup_expired_rate_limits()
    TO service_role;

DROP POLICY IF EXISTS task_ownership_select_own ON public.task_ownership;
CREATE POLICY task_ownership_select_own
    ON public.task_ownership
    FOR SELECT
    TO authenticated
    USING (
        owner_id = (SELECT current_setting('request.jwt.claim.sub', true))
    );
