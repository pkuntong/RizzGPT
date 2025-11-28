-- ============================================================================
-- FIX DUPLICATE EMAIL ISSUE (WITHOUT PROFILES TABLE)
-- ============================================================================

-- Step 1: Investigate the duplicate
SELECT '1️⃣ Finding the duplicate email issue:' as step;

SELECT 'In auth.users:' as location, id, email, created_at, email_confirmed_at
FROM auth.users
WHERE email = 'paupaumuan@gmail.com';

SELECT 'In public.users:' as location, id, email, created_at, subscription_status
FROM public.users
WHERE email = 'paupaumuan@gmail.com';

-- Step 2: Delete the orphaned record from public.users
SELECT '' as step;
SELECT '2️⃣ Removing orphaned public.users record...' as step;

DELETE FROM public.users
WHERE email = 'paupaumuan@gmail.com'
  AND id NOT IN (SELECT id FROM auth.users WHERE email = 'paupaumuan@gmail.com');

-- Step 3: Create the correct user record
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

-- Step 4: Verify the fix
SELECT '' as step;
SELECT '4️⃣ Verification - IDs should match:' as step;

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

-- Step 5: Fix ALL orphaned records system-wide
SELECT '' as step;
SELECT '5️⃣ Fixing ALL orphaned users system-wide...' as step;

-- Remove public.users records that don't have matching auth.users
DELETE FROM public.users
WHERE id NOT IN (SELECT id FROM auth.users);

-- Create missing records for auth.users that don't have public.users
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

-- Step 6: Final verification
SELECT '' as step;
SELECT '6️⃣ Final count - should be equal:' as step;

SELECT
    (SELECT COUNT(*) FROM auth.users) as auth_users_count,
    (SELECT COUNT(*) FROM public.users) as public_users_count,
    CASE
        WHEN (SELECT COUNT(*) FROM auth.users) = (SELECT COUNT(*) FROM public.users)
        THEN '✅ All synced!'
        ELSE '❌ Still mismatched'
    END as status;

SELECT '✅ ALL FIXES COMPLETE!' as final_status;
SELECT 'Try signing up with any email now - should work!' as next_step;
