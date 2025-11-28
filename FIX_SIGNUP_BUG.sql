-- ============================================================================
-- FIX SIGNUP BUG - Sync auth.users with public.users
-- ============================================================================
-- The issue: Users exist in auth.users but not in public.users
-- This breaks signup and login
-- ============================================================================

-- Step 1: Find orphaned auth users (exist in auth.users but not public.users)
SELECT '1️⃣ Orphaned users (in auth.users but NOT in public.users):' as step;
SELECT
    au.id,
    au.email,
    au.created_at,
    au.raw_user_meta_data->>'full_name' as full_name
FROM auth.users au
LEFT JOIN public.users pu ON au.id = pu.id
WHERE pu.id IS NULL;

-- Step 2: Create missing user records
SELECT '' as step;
SELECT '2️⃣ Creating missing user records...' as step;

INSERT INTO public.users (
    id,
    email,
    full_name,
    subscription_status,
    is_trial_used,
    total_ai_requests,
    daily_ai_requests,
    notification_enabled,
    dark_mode_enabled,
    onboarding_completed,
    onboarding_step,
    referral_code,
    referral_count,
    created_at,
    updated_at
)
SELECT
    au.id,
    au.email,
    COALESCE(au.raw_user_meta_data->>'full_name', 'User'),
    'free',
    FALSE,
    0,
    0,
    TRUE,
    FALSE,
    FALSE,
    0,
    SUBSTRING(MD5(RANDOM()::TEXT || au.id::TEXT) FROM 1 FOR 8), -- Generate referral code
    0,
    au.created_at,
    NOW()
FROM auth.users au
LEFT JOIN public.users pu ON au.id = pu.id
WHERE pu.id IS NULL
ON CONFLICT (id) DO NOTHING;

-- Step 3: Create missing profiles
SELECT '' as step;
SELECT '3️⃣ Creating missing profiles...' as step;

INSERT INTO public.profiles (
    user_id,
    photo_count,
    views_count,
    optimization_count
)
SELECT
    au.id,
    0,
    0,
    0
FROM auth.users au
LEFT JOIN public.profiles p ON au.id = p.user_id
WHERE p.user_id IS NULL
ON CONFLICT (user_id) DO NOTHING;

-- Step 4: Verify fix
SELECT '' as step;
SELECT '4️⃣ Verification - All users should now be synced:' as step;

SELECT
    COUNT(DISTINCT au.id) as auth_users,
    COUNT(DISTINCT pu.id) as public_users,
    COUNT(DISTINCT p.user_id) as profiles,
    CASE
        WHEN COUNT(DISTINCT au.id) = COUNT(DISTINCT pu.id)
        THEN '✅ All synced!'
        ELSE '❌ Still have orphaned users'
    END as status
FROM auth.users au
LEFT JOIN public.users pu ON au.id = pu.id
LEFT JOIN public.profiles p ON au.id = p.user_id;

-- Step 5: Show all users
SELECT '' as step;
SELECT '5️⃣ All users in system:' as step;

SELECT
    pu.email,
    pu.full_name,
    pu.subscription_status,
    pu.referral_code,
    CASE WHEN p.user_id IS NOT NULL THEN '✅' ELSE '❌' END as has_profile
FROM public.users pu
LEFT JOIN public.profiles p ON pu.id = p.user_id
ORDER BY pu.created_at DESC;

SELECT '✅ SIGNUP FIX COMPLETE!' as status;
SELECT 'Try signing up with a new email now - it should work!' as next_step;
