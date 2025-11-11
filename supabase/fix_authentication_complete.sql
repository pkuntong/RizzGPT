-- ============================================================================
-- COMPREHENSIVE AUTHENTICATION FIX FOR RIZZGPT
-- ============================================================================
-- This script fixes all known authentication issues:
-- 1. Ensures database schema exists
-- 2. Fixes RLS policies for proper UUID handling
-- 3. Adds debugging views
-- 4. Verifies everything is working
-- ============================================================================

-- Enable necessary extensions (safe to run multiple times)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================================
-- STEP 1: VERIFY TABLES EXIST
-- ============================================================================

DO $$
BEGIN
    -- Check if users table exists
    IF NOT EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'users') THEN
        RAISE NOTICE '❌ CRITICAL: users table does not exist!';
        RAISE NOTICE '➡️  You need to run schema.sql first!';
        RAISE EXCEPTION 'Missing users table - run schema.sql first';
    ELSE
        RAISE NOTICE '✅ users table exists';
    END IF;

    -- Check if profiles table exists
    IF NOT EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'profiles') THEN
        RAISE NOTICE '❌ CRITICAL: profiles table does not exist!';
        RAISE NOTICE '➡️  You need to run schema.sql first!';
        RAISE EXCEPTION 'Missing profiles table - run schema.sql first';
    ELSE
        RAISE NOTICE '✅ profiles table exists';
    END IF;
END $$;

-- ============================================================================
-- STEP 2: FIX RLS POLICIES FOR USERS TABLE
-- ============================================================================

-- Drop and recreate INSERT policy with proper UUID handling
DROP POLICY IF EXISTS "Users can insert own profile" ON public.users;

-- This policy allows users to insert their own record during signup
-- Using id::uuid to ensure proper type conversion from string if needed
CREATE POLICY "Users can insert own profile"
    ON public.users FOR INSERT
    WITH CHECK (
        auth.uid() = id::uuid OR
        auth.uid()::text = id::text
    );

-- Ensure SELECT policy exists (users can view their own profile)
DROP POLICY IF EXISTS "Users can view own profile" ON public.users;

CREATE POLICY "Users can view own profile"
    ON public.users FOR SELECT
    USING (auth.uid() = id OR auth.uid()::text = id::text);

-- Ensure UPDATE policy exists (users can update their own profile)
DROP POLICY IF EXISTS "Users can update own profile" ON public.users;

CREATE POLICY "Users can update own profile"
    ON public.users FOR UPDATE
    USING (auth.uid() = id OR auth.uid()::text = id::text);

-- Ensure DELETE policy exists (users can delete their own account)
DROP POLICY IF EXISTS "Users can delete own account" ON public.users;

CREATE POLICY "Users can delete own account"
    ON public.users FOR DELETE
    USING (auth.uid() = id OR auth.uid()::text = id::text);

RAISE NOTICE '✅ Fixed users table RLS policies';

-- ============================================================================
-- STEP 3: FIX RLS POLICIES FOR PROFILES TABLE
-- ============================================================================

-- Drop and recreate INSERT policy for profiles
DROP POLICY IF EXISTS "Users can create own profile" ON public.profiles;

CREATE POLICY "Users can create own profile"
    ON public.profiles FOR INSERT
    WITH CHECK (
        auth.uid() = user_id::uuid OR
        auth.uid()::text = user_id::text
    );

-- Ensure SELECT policy exists
DROP POLICY IF EXISTS "Users can view own profile data" ON public.profiles;

CREATE POLICY "Users can view own profile data"
    ON public.profiles FOR SELECT
    USING (auth.uid() = user_id OR auth.uid()::text = user_id::text);

-- Ensure UPDATE policy exists
DROP POLICY IF EXISTS "Users can update own profile data" ON public.profiles;

CREATE POLICY "Users can update own profile data"
    ON public.profiles FOR UPDATE
    USING (auth.uid() = user_id OR auth.uid()::text = user_id::text);

-- Ensure DELETE policy exists
DROP POLICY IF EXISTS "Users can delete own profile" ON public.profiles;

CREATE POLICY "Users can delete own profile"
    ON public.profiles FOR DELETE
    USING (auth.uid() = user_id OR auth.uid()::text = user_id::text);

RAISE NOTICE '✅ Fixed profiles table RLS policies';

-- ============================================================================
-- STEP 4: ENSURE RLS IS ENABLED
-- ============================================================================

ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

RAISE NOTICE '✅ RLS enabled on users and profiles tables';

-- ============================================================================
-- STEP 5: CREATE DEBUGGING VIEW (FOR TROUBLESHOOTING)
-- ============================================================================

-- Create a view to help debug authentication issues
CREATE OR REPLACE VIEW public.debug_auth_status AS
SELECT
    'auth.users count' as check_name,
    COUNT(*)::text as value,
    CASE WHEN COUNT(*) > 0 THEN '✅' ELSE '❌' END as status
FROM auth.users
UNION ALL
SELECT
    'public.users count',
    COUNT(*)::text,
    CASE WHEN COUNT(*) > 0 THEN '✅' ELSE '⚠️' END
FROM public.users
UNION ALL
SELECT
    'orphaned auth users (no public.users record)',
    COUNT(*)::text,
    CASE WHEN COUNT(*) = 0 THEN '✅' ELSE '⚠️' END
FROM auth.users au
LEFT JOIN public.users pu ON au.id = pu.id
WHERE pu.id IS NULL
UNION ALL
SELECT
    'orphaned public users (no auth.users record)',
    COUNT(*)::text,
    CASE WHEN COUNT(*) = 0 THEN '✅' ELSE '⚠️' END
FROM public.users pu
LEFT JOIN auth.users au ON pu.id = au.id
WHERE au.id IS NULL;

RAISE NOTICE '✅ Created debug_auth_status view';

-- ============================================================================
-- STEP 6: CREATE HELPER FUNCTION FOR TESTING AUTH
-- ============================================================================

-- Function to test if a user can insert their own record
CREATE OR REPLACE FUNCTION test_user_insert()
RETURNS TABLE(test_name TEXT, result TEXT, details TEXT) AS $$
BEGIN
    -- Test 1: Check if auth.uid() is available
    RETURN QUERY
    SELECT
        'auth.uid() available'::TEXT,
        CASE
            WHEN auth.uid() IS NOT NULL THEN '✅ PASS'
            ELSE '❌ FAIL'
        END,
        COALESCE('User ID: ' || auth.uid()::text, 'Not authenticated');

    -- Test 2: Check if user exists in public.users
    RETURN QUERY
    SELECT
        'User exists in public.users'::TEXT,
        CASE
            WHEN EXISTS(SELECT 1 FROM public.users WHERE id = auth.uid()) THEN '✅ PASS'
            ELSE '⚠️  Not yet created'
        END,
        CASE
            WHEN EXISTS(SELECT 1 FROM public.users WHERE id = auth.uid())
            THEN (SELECT email FROM public.users WHERE id = auth.uid())
            ELSE 'No record found'
        END;

    -- Test 3: Check if RLS is enabled
    RETURN QUERY
    SELECT
        'RLS enabled on users table'::TEXT,
        CASE
            WHEN (SELECT relrowsecurity FROM pg_class WHERE relname = 'users' AND relnamespace = 'public'::regnamespace)
            THEN '✅ PASS'
            ELSE '❌ FAIL'
        END,
        'RLS is required for security';
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

RAISE NOTICE '✅ Created test_user_insert() helper function';

-- ============================================================================
-- STEP 7: VERIFY POLICIES ARE ACTIVE
-- ============================================================================

DO $$
DECLARE
    policy_count INTEGER;
BEGIN
    -- Count INSERT policies on users table
    SELECT COUNT(*) INTO policy_count
    FROM pg_policies
    WHERE tablename = 'users'
    AND cmd = 'INSERT';

    IF policy_count = 0 THEN
        RAISE EXCEPTION '❌ No INSERT policy found on users table!';
    ELSE
        RAISE NOTICE '✅ Found % INSERT policy(ies) on users table', policy_count;
    END IF;

    -- Count INSERT policies on profiles table
    SELECT COUNT(*) INTO policy_count
    FROM pg_policies
    WHERE tablename = 'profiles'
    AND cmd = 'INSERT';

    IF policy_count = 0 THEN
        RAISE EXCEPTION '❌ No INSERT policy found on profiles table!';
    ELSE
        RAISE NOTICE '✅ Found % INSERT policy(ies) on profiles table', policy_count;
    END IF;
END $$;

-- ============================================================================
-- STEP 8: SHOW CURRENT STATUS
-- ============================================================================

-- Show all policies on users table
SELECT
    '📋 USERS TABLE POLICIES' as info,
    policyname,
    cmd as operation,
    CASE
        WHEN cmd = 'SELECT' THEN '👁️'
        WHEN cmd = 'INSERT' THEN '➕'
        WHEN cmd = 'UPDATE' THEN '✏️'
        WHEN cmd = 'DELETE' THEN '🗑️'
        ELSE '❓'
    END as icon
FROM pg_policies
WHERE tablename = 'users'
ORDER BY cmd;

-- Show all policies on profiles table
SELECT
    '📋 PROFILES TABLE POLICIES' as info,
    policyname,
    cmd as operation,
    CASE
        WHEN cmd = 'SELECT' THEN '👁️'
        WHEN cmd = 'INSERT' THEN '➕'
        WHEN cmd = 'UPDATE' THEN '✏️'
        WHEN cmd = 'DELETE' THEN '🗑️'
        ELSE '❓'
    END as icon
FROM pg_policies
WHERE tablename = 'profiles'
ORDER BY cmd;

-- Show authentication status
SELECT * FROM public.debug_auth_status;

-- ============================================================================
-- FINAL NOTICE
-- ============================================================================

DO $$
BEGIN
    RAISE NOTICE '';
    RAISE NOTICE '╔═══════════════════════════════════════════════════════════════╗';
    RAISE NOTICE '║                  ✅ AUTHENTICATION FIX COMPLETE                 ║';
    RAISE NOTICE '╚═══════════════════════════════════════════════════════════════╝';
    RAISE NOTICE '';
    RAISE NOTICE 'Next steps:';
    RAISE NOTICE '1. Go to Authentication → Providers in Supabase Dashboard';
    RAISE NOTICE '2. Ensure "Email" provider is ENABLED';
    RAISE NOTICE '3. DISABLE "Email confirmations" for testing';
    RAISE NOTICE '4. Try signing up in your iOS app';
    RAISE NOTICE '';
    RAISE NOTICE 'For debugging, you can run:';
    RAISE NOTICE '  SELECT * FROM test_user_insert();';
    RAISE NOTICE '  SELECT * FROM debug_auth_status;';
    RAISE NOTICE '';
END $$;
