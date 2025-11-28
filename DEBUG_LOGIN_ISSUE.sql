-- ============================================================================
-- DEBUG LOGIN FAILURE - Why can't we find the user?
-- ============================================================================

-- Step 1: Check if user exists in public.users by email
SELECT '1️⃣ Searching for paupaumuan@gmail.com in public.users:' as step;

SELECT id, email, full_name, created_at, subscription_status
FROM public.users
WHERE email = 'paupaumuan@gmail.com';

-- Step 2: Check auth.users for this email
SELECT '' as step;
SELECT '2️⃣ Searching for paupaumuan@gmail.com in auth.users:' as step;

SELECT id, email, created_at, email_confirmed_at
FROM auth.users
WHERE email = 'paupaumuan@gmail.com';

-- Step 3: Check if IDs match
SELECT '' as step;
SELECT '3️⃣ Checking if IDs match between auth.users and public.users:' as step;

SELECT
    au.id as auth_id,
    pu.id as public_id,
    au.email,
    CASE
        WHEN au.id = pu.id THEN '✅ IDs Match'
        ELSE '❌ IDs DO NOT MATCH - This is the problem!'
    END as status
FROM auth.users au
LEFT JOIN public.users pu ON au.email = pu.email
WHERE au.email = 'paupaumuan@gmail.com';

-- Step 4: Check RLS policies on users table
SELECT '' as step;
SELECT '4️⃣ Checking RLS policies on users table:' as step;

SELECT
    schemaname,
    tablename,
    policyname,
    permissive,
    roles,
    cmd,
    qual,
    with_check
FROM pg_policies
WHERE tablename = 'users';

-- Step 5: Show all users with mismatched IDs
SELECT '' as step;
SELECT '5️⃣ All users with mismatched IDs between auth.users and public.users:' as step;

SELECT
    au.email,
    au.id as auth_id,
    pu.id as public_id,
    'MISMATCH' as issue
FROM auth.users au
INNER JOIN public.users pu ON au.email = pu.email
WHERE au.id != pu.id;

SELECT '✅ DEBUG COMPLETE - Check results above' as result;
