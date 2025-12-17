-- ============================================================================
-- FIX RLS SECURITY ERRORS
-- ============================================================================
-- This migration enables Row Level Security on tables that were missing it:
-- - daily_metrics
-- - feature_flags
-- - user_feature_flags
-- - feature_usage (if exists)
-- ============================================================================

-- ============================================================================
-- ENABLE RLS ON MISSING TABLES
-- ============================================================================

-- Enable RLS on daily_metrics
ALTER TABLE public.daily_metrics ENABLE ROW LEVEL SECURITY;

-- Enable RLS on feature_flags
ALTER TABLE public.feature_flags ENABLE ROW LEVEL SECURITY;

-- Enable RLS on user_feature_flags
ALTER TABLE public.user_feature_flags ENABLE ROW LEVEL SECURITY;

-- Check if feature_usage table exists and enable RLS
DO $$
BEGIN
    IF EXISTS (
        SELECT FROM information_schema.tables 
        WHERE table_schema = 'public' 
        AND table_name = 'feature_usage'
    ) THEN
        EXECUTE 'ALTER TABLE public.feature_usage ENABLE ROW LEVEL SECURITY';
    END IF;
END $$;

-- ============================================================================
-- DAILY_METRICS POLICIES
-- ============================================================================
-- Daily metrics are aggregated data - only service role and admins should access

-- Service role has full access (for analytics aggregation)
CREATE POLICY "Service role can view daily metrics"
    ON public.daily_metrics FOR SELECT
    USING (auth.jwt()->>'role' = 'service_role');

CREATE POLICY "Service role can insert daily metrics"
    ON public.daily_metrics FOR INSERT
    WITH CHECK (auth.jwt()->>'role' = 'service_role');

CREATE POLICY "Service role can update daily metrics"
    ON public.daily_metrics FOR UPDATE
    USING (auth.jwt()->>'role' = 'service_role');

-- Optional: Allow authenticated users to view metrics (read-only dashboard)
-- Uncomment if you want users to see aggregate metrics:
-- CREATE POLICY "Authenticated users can view daily metrics"
--     ON public.daily_metrics FOR SELECT
--     USING (auth.uid() IS NOT NULL);

-- ============================================================================
-- FEATURE_FLAGS POLICIES
-- ============================================================================
-- Feature flags should be readable by all authenticated users but only writable by service role

-- All authenticated users can view active feature flags
CREATE POLICY "Authenticated users can view feature flags"
    ON public.feature_flags FOR SELECT
    USING (auth.uid() IS NOT NULL);

-- Service role can manage feature flags (admin function)
CREATE POLICY "Service role can insert feature flags"
    ON public.feature_flags FOR INSERT
    WITH CHECK (auth.jwt()->>'role' = 'service_role');

CREATE POLICY "Service role can update feature flags"
    ON public.feature_flags FOR UPDATE
    USING (auth.jwt()->>'role' = 'service_role');

CREATE POLICY "Service role can delete feature flags"
    ON public.feature_flags FOR DELETE
    USING (auth.jwt()->>'role' = 'service_role');

-- ============================================================================
-- USER_FEATURE_FLAGS POLICIES
-- ============================================================================
-- Users can view their own feature flag assignments

-- Users can view their own feature flag assignments
CREATE POLICY "Users can view own feature flags"
    ON public.user_feature_flags FOR SELECT
    USING (auth.uid() = user_id);

-- Service role can assign feature flags to users
CREATE POLICY "Service role can insert user feature flags"
    ON public.user_feature_flags FOR INSERT
    WITH CHECK (auth.jwt()->>'role' = 'service_role');

CREATE POLICY "Service role can update user feature flags"
    ON public.user_feature_flags FOR UPDATE
    USING (auth.jwt()->>'role' = 'service_role');

-- Users can update their own conversion status
CREATE POLICY "Users can update own feature flag conversion"
    ON public.user_feature_flags FOR UPDATE
    USING (auth.uid() = user_id)
    WITH CHECK (auth.uid() = user_id);

-- ============================================================================
-- FEATURE_USAGE POLICIES (if table exists)
-- ============================================================================

-- Create policies for feature_usage if the table exists
DO $$
BEGIN
    IF EXISTS (
        SELECT FROM information_schema.tables 
        WHERE table_schema = 'public' 
        AND table_name = 'feature_usage'
    ) THEN
        -- Users can view their own feature usage
        EXECUTE 'CREATE POLICY "Users can view own feature usage"
            ON public.feature_usage FOR SELECT
            USING (auth.uid() = user_id)';

        -- Users can insert their own feature usage
        EXECUTE 'CREATE POLICY "Users can insert own feature usage"
            ON public.feature_usage FOR INSERT
            WITH CHECK (auth.uid() = user_id)';

        -- Service role has full access (for analytics)
        EXECUTE 'CREATE POLICY "Service role can view all feature usage"
            ON public.feature_usage FOR SELECT
            USING (auth.jwt()->>''role'' = ''service_role'')';
    END IF;
END $$;

-- ============================================================================
-- VERIFICATION
-- ============================================================================
-- Run this to verify RLS is enabled on all tables:

SELECT 
    schemaname,
    tablename,
    rowsecurity AS rls_enabled
FROM pg_tables
WHERE schemaname = 'public'
AND tablename IN ('daily_metrics', 'feature_flags', 'user_feature_flags', 'feature_usage')
ORDER BY tablename;

-- ============================================================================
-- END OF MIGRATION
-- ============================================================================
