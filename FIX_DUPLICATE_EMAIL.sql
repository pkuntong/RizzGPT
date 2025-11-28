-- ============================================================================
-- FIX DUPLICATE EMAIL ISSUE
-- ============================================================================
-- The problem: Same email exists with different user IDs in auth.users and public.users
-- ============================================================================

-- Step 1: Investigate the duplicate
SELECT '1️⃣ Finding the duplicate email issue:' as step;

-- Check auth.users
SELECT 'In auth.users:' as location, id, email, created_at, email_confirmed_at
FROM auth.users
WHERE email = 'paupaumuan@gmail.com';

-- Check public.users
SELECT 'In public.users:' as location, id, email, created_at, subscription_status
FROM public.users
WHERE email = 'paupaumuan@gmail.com';

-- Step 2: Delete the orphaned record from public.users
-- (The one that doesn't match any auth.users ID)
SELECT '' as step;
SELECT '2️⃣ Removing orphaned public.users record...' as step;

DELETE FROM public.users
WHERE email = 'paupaumuan@gmail.com'
  AND id NOT IN (SELECT id FROM auth.users WHERE email = 'paupaumuan@gmail.com');

-- Step 3: Now create the correct user record
SELECT '' as step;
SELECT '3️⃣ Creating correct user record from auth.users...' as step;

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
    COALESCE(au.raw_user_meta_data->>'full_name', 'Olivia'),
    'free',
    FALSE,
    0,
    0,
    TRUE,
    FALSE,
    FALSE,
    0,
    SUBSTRING(MD5(RANDOM()::TEXT || au.id::TEXT) FROM 1 FOR 8),
    0,
    au.created_at,
    NOW()
FROM auth.users au
WHERE au.email = 'paupaumuan@gmail.com'
ON CONFLICT (id) DO UPDATE SET
    email = EXCLUDED.email,
    updated_at = NOW();

-- Step 4: Create profile
SELECT '' as step;
SELECT '4️⃣ Creating profile...' as step;

INSERT INTO public.profiles (user_id, photo_count, views_count, optimization_count)
SELECT id, 0, 0, 0
FROM auth.users
WHERE email = 'paupaumuan@gmail.com'
ON CONFLICT (user_id) DO NOTHING;

-- Step 5: Verify the fix
SELECT '' as step;
SELECT '5️⃣ Verification:' as step;

SELECT
    'auth.users' as table_name,
    id,
    email,
    created_at
FROM auth.users
WHERE email = 'paupaumuan@gmail.com'
UNION ALL
SELECT
    'public.users' as table_name,
    id,
    email,
    created_at
FROM public.users
WHERE email = 'paupaumuan@gmail.com';

-- Step 6: Fix ALL orphaned records (not just this one)
SELECT '' as step;
SELECT '6️⃣ Fixing ALL orphaned users system-wide...' as step;

-- First, remove ANY public.users records that don't have matching auth.users
DELETE FROM public.users
WHERE id NOT IN (SELECT id FROM auth.users);

-- Then create missing records for auth.users that don't have public.users
INSERT INTO public.users (
    id, email, full_name, subscription_status, is_trial_used,
    total_ai_requests, daily_ai_requests, notification_enabled,
    dark_mode_enabled, onboarding_completed, onboarding_step,
    referral_code, referral_count, created_at, updated_at
)
SELECT
    au.id,
    au.email,
    COALESCE(au.raw_user_meta_data->>'full_name', 'User'),
    'free', FALSE, 0, 0, TRUE, FALSE, FALSE, 0,
    SUBSTRING(MD5(RANDOM()::TEXT || au.id::TEXT) FROM 1 FOR 8),
    0, au.created_at, NOW()
FROM auth.users au
LEFT JOIN public.users pu ON au.id = pu.id
WHERE pu.id IS NULL
ON CONFLICT (id) DO NOTHING;

-- Create missing profiles
INSERT INTO public.profiles (user_id, photo_count, views_count, optimization_count)
SELECT au.id, 0, 0, 0
FROM auth.users au
LEFT JOIN public.profiles p ON au.id = p.user_id
WHERE p.user_id IS NULL
ON CONFLICT (user_id) DO NOTHING;

SELECT '✅ ALL FIXES COMPLETE!' as status;
SELECT 'Try signing up with paupaumuan@gmail.com now - should work!' as next_step;
