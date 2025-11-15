-- ============================================================================
-- DEBUG VIPLIFE4 PROMO CODE - Find the exact problem
-- ============================================================================
-- Run this in Supabase SQL Editor to see what's wrong
-- ============================================================================

-- Step 1: Check if promo_codes table exists
SELECT '1️⃣ Checking if promo_codes table exists...' as step;
SELECT EXISTS (
    SELECT FROM information_schema.tables
    WHERE table_schema = 'public'
    AND table_name = 'promo_codes'
) as table_exists;

-- Step 2: Check if VIPLIFE4 code exists
SELECT '2️⃣ Checking if VIPLIFE4 exists...' as step;
SELECT * FROM promo_codes WHERE UPPER(code) = 'VIPLIFE4';

-- Step 3: Check if validate_promo_code function exists
SELECT '3️⃣ Checking if validate_promo_code function exists...' as step;
SELECT EXISTS (
    SELECT FROM pg_proc
    WHERE proname = 'validate_promo_code'
) as function_exists;

-- Step 4: Check if redeem_promo_code function exists
SELECT '4️⃣ Checking if redeem_promo_code function exists...' as step;
SELECT EXISTS (
    SELECT FROM pg_proc
    WHERE proname = 'redeem_promo_code'
) as function_exists;

-- Step 5: Check function signature
SELECT '5️⃣ Function signature for redeem_promo_code:' as step;
SELECT
    p.proname as function_name,
    pg_get_function_arguments(p.oid) as arguments,
    pg_get_function_result(p.oid) as return_type
FROM pg_proc p
WHERE p.proname = 'redeem_promo_code';

-- Step 6: Check if promo_code_redemptions table exists
SELECT '6️⃣ Checking promo_code_redemptions table...' as step;
SELECT EXISTS (
    SELECT FROM information_schema.tables
    WHERE table_schema = 'public'
    AND table_name = 'promo_code_redemptions'
) as redemptions_table_exists;

-- Step 7: Check users table for subscription_status column
SELECT '7️⃣ Checking users table structure...' as step;
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'users'
AND column_name IN ('subscription_status', 'subscription_expires_at');

-- Step 8: Try calling the function directly with test data
SELECT '8️⃣ Testing redeem_promo_code function call...' as step;
-- We'll use a fake UUID to test the function
SELECT redeem_promo_code(
    '00000000-0000-0000-0000-000000000000'::uuid,
    (SELECT id FROM promo_codes WHERE code = 'VIPLIFE4' LIMIT 1),
    NULL,
    0,
    0,
    0,
    'premium_yearly'
);

-- ============================================================================
-- RESULTS INTERPRETATION:
-- ============================================================================
-- If step 1 is FALSE: promo_codes table doesn't exist
-- If step 2 is empty: VIPLIFE4 code wasn't created
-- If step 3-4 is FALSE: Functions don't exist
-- If step 6 is FALSE: redemptions table doesn't exist
-- If step 7 is empty: users table missing columns
-- If step 8 fails: Check the error message
-- ============================================================================
