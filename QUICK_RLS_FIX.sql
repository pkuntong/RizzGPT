-- ============================================================================
-- QUICK REFERENCE: RLS FIX
-- ============================================================================
-- Copy & paste these commands directly into Supabase SQL Editor
-- ============================================================================

-- 1️⃣ ENABLE RLS ON ALL TABLES
ALTER TABLE public.daily_metrics ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.feature_flags ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_feature_flags ENABLE ROW LEVEL SECURITY;

-- 2️⃣ DAILY METRICS POLICIES (Service role only)
CREATE POLICY "Service role can view daily metrics"
    ON public.daily_metrics FOR SELECT
    USING (auth.jwt()->>'role' = 'service_role');

CREATE POLICY "Service role can insert daily metrics"
    ON public.daily_metrics FOR INSERT
    WITH CHECK (auth.jwt()->>'role' = 'service_role');

CREATE POLICY "Service role can update daily metrics"
    ON public.daily_metrics FOR UPDATE
    USING (auth.jwt()->>'role' = 'service_role');

-- 3️⃣ FEATURE FLAGS POLICIES (Read by all, write by service)
CREATE POLICY "Authenticated users can view feature flags"
    ON public.feature_flags FOR SELECT
    USING (auth.uid() IS NOT NULL);

CREATE POLICY "Service role can manage feature flags"
    ON public.feature_flags FOR ALL
    USING (auth.jwt()->>'role' = 'service_role');

-- 4️⃣ USER FEATURE FLAGS POLICIES (Users see their own)
CREATE POLICY "Users can view own feature flags"
    ON public.user_feature_flags FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Service role can manage user feature flags"
    ON public.user_feature_flags FOR ALL
    USING (auth.jwt()->>'role' = 'service_role');

-- ============================================================================
-- ✅ VERIFICATION QUERY
-- ============================================================================
-- Run this to confirm RLS is enabled:

SELECT 
    tablename,
    rowsecurity AS rls_enabled
FROM pg_tables
WHERE schemaname = 'public'
AND tablename IN ('daily_metrics', 'feature_flags', 'user_feature_flags')
ORDER BY tablename;

-- Expected result: All should show rls_enabled = true

-- ============================================================================
-- 🧪 TEST QUERIES
-- ============================================================================

-- Test 1: Check existing feature flags
SELECT * FROM feature_flags;

-- Test 2: Check if you can insert (should fail for regular users)
-- INSERT INTO daily_metrics (date) VALUES (CURRENT_DATE);
-- ^ This should error with "permission denied" ✅

-- ============================================================================
-- DONE! Go refresh your Security Advisor in Supabase
-- ============================================================================
