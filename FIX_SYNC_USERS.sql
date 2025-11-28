-- ============================================================================
-- FIX USER SYNC - Make auth.users and public.users match by ID
-- ============================================================================

-- Delete any public.users that don't match auth.users IDs
DELETE FROM public.users
WHERE id NOT IN (SELECT id FROM auth.users);

-- Create missing user records from auth.users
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
ON CONFLICT (id) DO UPDATE SET
    email = EXCLUDED.email,
    full_name = EXCLUDED.full_name,
    updated_at = NOW();

-- Verify sync
SELECT
    (SELECT COUNT(*) FROM auth.users) as auth_count,
    (SELECT COUNT(*) FROM public.users) as public_count,
    CASE
        WHEN (SELECT COUNT(*) FROM auth.users) = (SELECT COUNT(*) FROM public.users)
        THEN '✅ Synced!'
        ELSE '❌ Still mismatched'
    END as status;

SELECT '✅ SYNC COMPLETE - Try signing in now!' as result;
