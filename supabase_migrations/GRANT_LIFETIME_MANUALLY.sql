-- ============================================================================
-- MANUAL LIFETIME ACCESS GRANT
-- ============================================================================
-- Use this to manually grant yourself lifetime access
-- Replace YOUR_EMAIL with your actual email
-- ============================================================================

-- Step 1: Check your current status
SELECT 
    'Current Status for YOUR_EMAIL:' as info,
    id,
    email,
    subscription_status,
    subscription_expires_at
FROM public.users 
WHERE email = 'YOUR_EMAIL@gmail.com';  -- REPLACE THIS!

-- Step 2: Grant yourself lifetime access
UPDATE public.users 
SET 
    subscription_status = 'lifetime',
    subscription_expires_at = NULL,
    updated_at = NOW()
WHERE email = 'YOUR_EMAIL@gmail.com';  -- REPLACE THIS!

-- Step 3: Verify it worked
SELECT 
    '✅ Updated Status:' as info,
    id,
    email,
    subscription_status,
    subscription_expires_at
FROM public.users 
WHERE email = 'YOUR_EMAIL@gmail.com';  -- REPLACE THIS!

-- ============================================================================
-- ALTERNATIVE: Grant by User ID if you know it
-- ============================================================================
/*
UPDATE public.users 
SET 
    subscription_status = 'lifetime',
    subscription_expires_at = NULL,
    updated_at = NOW()
WHERE id = 'YOUR-USER-ID-HERE'::UUID;
*/

-- ============================================================================
-- Check all users
-- ============================================================================
SELECT 
    email,
    subscription_status,
    created_at,
    CASE 
        WHEN subscription_status = 'lifetime' THEN '✅ Lifetime'
        WHEN subscription_status LIKE 'premium%' THEN '💎 Premium'
        ELSE '🆓 Free'
    END as access_level
FROM public.users
ORDER BY created_at DESC;

-- ============================================================================
-- Check promo code redemptions
-- ============================================================================
SELECT 
    'Promo Code Redemptions:' as info;
    
SELECT 
    u.email,
    p.code,
    p.discount_type,
    r.redeemed_at,
    u.subscription_status
FROM promo_code_redemptions r
JOIN public.users u ON r.user_id = u.id
JOIN promo_codes p ON r.promo_code_id = p.id
ORDER BY r.redeemed_at DESC;

