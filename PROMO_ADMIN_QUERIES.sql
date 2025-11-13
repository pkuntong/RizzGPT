-- ============================================
-- PROMO CODE ADMIN QUERIES
-- Quick reference for managing promo codes
-- ============================================

-- 📋 VIEW ALL PROMO CODES
-- Shows all codes with usage stats
SELECT 
    code,
    discount_type,
    discount_value,
    COALESCE(product_type, 'All') as applies_to,
    description,
    current_uses || '/' || COALESCE(max_uses::text, '∞') as usage,
    CASE 
        WHEN is_active = false THEN '❌ Disabled'
        WHEN valid_until IS NOT NULL AND valid_until < NOW() THEN '⏰ Expired'
        ELSE '✅ Active'
    END as status,
    created_at::date as created
FROM public.promo_codes
ORDER BY created_at DESC;


-- 🔍 SEARCH FOR SPECIFIC CODE
-- Replace 'WELCOME20' with your code
SELECT 
    code,
    discount_type,
    discount_value,
    product_type,
    description,
    current_uses,
    max_uses,
    is_active,
    valid_from,
    valid_until
FROM public.promo_codes
WHERE code ILIKE '%WELCOME%'  -- Change search term here
ORDER BY created_at DESC;


-- 📈 VIEW REDEMPTION HISTORY
-- See who used which codes
SELECT 
    pc.code,
    u.email as user_email,
    r.discount_amount,
    r.original_price,
    r.final_price,
    r.product_type,
    r.redeemed_at::date as redeemed_date
FROM public.promo_code_redemptions r
JOIN public.promo_codes pc ON r.promo_code_id = pc.id
JOIN public.users u ON r.user_id = u.id
ORDER BY r.redeemed_at DESC
LIMIT 50;


-- 🏆 TOP PERFORMING CODES
-- See which codes are most popular
SELECT 
    pc.code,
    pc.description,
    COUNT(*) as times_used,
    SUM(r.discount_amount) as total_discount_given,
    AVG(r.discount_amount) as avg_discount
FROM public.promo_code_redemptions r
JOIN public.promo_codes pc ON r.promo_code_id = pc.id
GROUP BY pc.code, pc.description
ORDER BY times_used DESC;


-- 🎯 CODES RUNNING LOW ON USES
-- Find codes that are almost used up
SELECT 
    code,
    description,
    current_uses,
    max_uses,
    (max_uses - current_uses) as remaining_uses
FROM public.promo_codes
WHERE max_uses IS NOT NULL
AND current_uses >= (max_uses * 0.8)  -- 80% used
AND is_active = true
ORDER BY remaining_uses ASC;


-- ⏰ CODES EXPIRING SOON
-- Find codes expiring in next 7 days
SELECT 
    code,
    description,
    valid_until,
    EXTRACT(days FROM (valid_until - NOW())) as days_remaining
FROM public.promo_codes
WHERE valid_until IS NOT NULL
AND valid_until > NOW()
AND valid_until < NOW() + INTERVAL '7 days'
ORDER BY valid_until ASC;


-- ============================================
-- ADMIN ACTIONS
-- ============================================

-- ➕ CREATE NEW CODE
-- Copy and modify this template
/*
INSERT INTO public.promo_codes (code, discount_type, discount_value, product_type, description, max_uses, valid_until)
VALUES ('NEWCODE', 'percentage', 20, NULL, 'Description here', 100, NULL);
*/


-- ✏️ DISABLE A CODE
-- Replace 'OLDCODE' with code to disable
/*
UPDATE public.promo_codes
SET is_active = false
WHERE code = 'OLDCODE';
*/


-- ♻️ REACTIVATE A CODE
/*
UPDATE public.promo_codes
SET is_active = true
WHERE code = 'REACTIVATE';
*/


-- 📈 INCREASE MAX USES
-- Add 50 more uses to a code
/*
UPDATE public.promo_codes
SET max_uses = max_uses + 50
WHERE code = 'POPULAR';
*/


-- ⏰ EXTEND EXPIRATION
-- Add 30 more days
/*
UPDATE public.promo_codes
SET valid_until = valid_until + INTERVAL '30 days'
WHERE code = 'EXTEND';
*/


-- 🗑️ DELETE A CODE
-- WARNING: This permanently deletes the code
/*
DELETE FROM public.promo_codes
WHERE code = 'DELETEME';
*/


-- ============================================
-- LIFETIME ACCESS MANAGEMENT
-- ============================================

-- 👑 GRANT LIFETIME ACCESS
-- For users who redeemed VIP codes
/*
-- Step 1: See who redeemed VIP codes
SELECT u.email, pc.code, r.redeemed_at
FROM public.promo_code_redemptions r
JOIN public.promo_codes pc ON r.promo_code_id = pc.id
JOIN public.users u ON r.user_id = u.id
WHERE pc.code LIKE 'VIPLIFE%'
AND u.subscription_status != 'lifetime';

-- Step 2: Grant them lifetime
UPDATE public.users
SET 
    subscription_status = 'lifetime',
    subscription_expires_at = NULL,
    updated_at = NOW()
WHERE id IN (
    SELECT r.user_id
    FROM public.promo_code_redemptions r
    JOIN public.promo_codes pc ON r.promo_code_id = pc.id
    WHERE pc.code LIKE 'VIPLIFE%'
);
*/


-- 👑 MANUALLY GRANT LIFETIME
-- Give specific user lifetime access
/*
UPDATE public.users
SET 
    subscription_status = 'lifetime',
    subscription_expires_at = NULL,
    updated_at = NOW()
WHERE email = 'special@user.com';
*/


-- 📋 VIEW ALL LIFETIME USERS
SELECT 
    email,
    full_name,
    subscription_status,
    created_at::date as member_since
FROM public.users
WHERE subscription_status = 'lifetime'
ORDER BY created_at DESC;


-- ============================================
-- REVENUE IMPACT
-- ============================================

-- 💰 TOTAL DISCOUNTS GIVEN
SELECT 
    COUNT(*) as total_redemptions,
    SUM(discount_amount) as total_discount_given,
    SUM(final_price) as total_revenue_after_discount,
    SUM(original_price) as would_have_been
FROM public.promo_code_redemptions;


-- 📊 DISCOUNT BY CODE
SELECT 
    pc.code,
    COUNT(*) as uses,
    SUM(r.discount_amount) as total_discount,
    AVG(r.discount_amount) as avg_discount
FROM public.promo_code_redemptions r
JOIN public.promo_codes pc ON r.promo_code_id = pc.id
GROUP BY pc.code
ORDER BY total_discount DESC;


-- 📅 REDEMPTIONS BY DATE
SELECT 
    r.redeemed_at::date as date,
    COUNT(*) as redemptions,
    SUM(r.discount_amount) as total_discount_given
FROM public.promo_code_redemptions r
GROUP BY r.redeemed_at::date
ORDER BY date DESC
LIMIT 30;

