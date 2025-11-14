-- ============================================================================
-- EMERGENCY FIX - Sign Up & Analytics Errors
-- ============================================================================
-- This fixes the "Database error saving new user" issue
-- Run this IMMEDIATELY in Supabase SQL Editor
-- ============================================================================

-- Step 1: Drop the problematic trigger that's breaking sign-ups
DROP TRIGGER IF EXISTS on_user_created_cohort ON auth.users;
DROP FUNCTION IF EXISTS create_user_cohort();

-- Step 2: Make analytics_events.user_id nullable (allow tracking before user record exists)
ALTER TABLE analytics_events ALTER COLUMN user_id DROP NOT NULL;

-- Step 3: Recreate the cohort function WITHOUT the trigger (we'll call it manually)
CREATE OR REPLACE FUNCTION create_user_cohort_manual(p_user_id UUID)
RETURNS VOID AS $$
BEGIN
    INSERT INTO user_cohorts (
        user_id,
        signup_date,
        signup_week,
        signup_month
    )
    SELECT
        p_user_id,
        DATE(created_at),
        DATE_TRUNC('week', created_at)::DATE,
        DATE_TRUNC('month', created_at)::DATE
    FROM auth.users
    WHERE id = p_user_id
    ON CONFLICT (user_id) DO NOTHING;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Step 4: Create cohorts for existing users
INSERT INTO user_cohorts (user_id, signup_date, signup_week, signup_month)
SELECT 
    id,
    DATE(created_at),
    DATE_TRUNC('week', created_at)::DATE,
    DATE_TRUNC('month', created_at)::DATE
FROM auth.users
ON CONFLICT (user_id) DO NOTHING;

-- ============================================================================
-- VERIFICATION
-- ============================================================================

SELECT '✅ Sign-up errors should now be fixed!' as status;
SELECT 'Total users: ' || COUNT(*) as user_count FROM auth.users;
SELECT 'User cohorts: ' || COUNT(*) as cohort_count FROM user_cohorts;

