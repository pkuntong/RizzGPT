-- ============================================================================
-- SYNC AUTH USERS TO PUBLIC.USERS TABLE
-- ============================================================================
-- This fixes the mismatch between auth.users and public.users
-- Run this in Supabase SQL Editor NOW
-- ============================================================================

-- Step 1: Show current state
SELECT 'Auth users: ' || COUNT(*) as auth_count FROM auth.users;
SELECT 'Public users: ' || COUNT(*) as public_count FROM public.users;

-- Step 2: Find orphaned auth users (in auth but not in public.users)
SELECT 
    'Orphaned auth users:' as status,
    au.id,
    au.email,
    au.created_at
FROM auth.users au
LEFT JOIN public.users pu ON au.id = pu.id
WHERE pu.id IS NULL
ORDER BY au.created_at DESC;

-- Step 3: Delete duplicate emails from public.users (keep the newest by auth.users ID)
DELETE FROM public.users
WHERE email IN (
    SELECT email 
    FROM public.users
    GROUP BY email
    HAVING COUNT(*) > 1
)
AND id NOT IN (
    SELECT au.id
    FROM auth.users au
    INNER JOIN public.users pu ON au.email = pu.email
    WHERE au.email IN (
        SELECT email 
        FROM public.users
        GROUP BY email
        HAVING COUNT(*) > 1
    )
);

-- Step 4: Delete users in public.users that don't exist in auth.users
DELETE FROM public.users
WHERE id NOT IN (SELECT id FROM auth.users);

-- Step 5: Create missing user records for all auth.users
INSERT INTO public.users (
    id,
    email,
    full_name,
    subscription_status,
    created_at,
    updated_at
)
SELECT 
    au.id,
    au.email,
    COALESCE(au.raw_user_meta_data->>'full_name', au.raw_user_meta_data->>'name', 'User'),
    'free',
    au.created_at,
    NOW()
FROM auth.users au
LEFT JOIN public.users pu ON au.id = pu.id
WHERE pu.id IS NULL
ON CONFLICT (id) DO UPDATE SET
    email = EXCLUDED.email,
    updated_at = NOW();

-- Step 6: Verify sync
SELECT '✅ Sync complete!' as status;
SELECT 'Auth users: ' || COUNT(*) as final_auth_count FROM auth.users;
SELECT 'Public users: ' || COUNT(*) as final_public_count FROM public.users;

-- Step 7: Show all users
SELECT 
    au.email,
    au.id as auth_id,
    pu.id as public_id,
    pu.subscription_status,
    CASE 
        WHEN pu.id IS NULL THEN '❌ MISSING'
        WHEN au.id = pu.id THEN '✅ SYNCED'
        ELSE '⚠️ MISMATCH'
    END as status
FROM auth.users au
FULL OUTER JOIN public.users pu ON au.id = pu.id
ORDER BY au.created_at DESC;

