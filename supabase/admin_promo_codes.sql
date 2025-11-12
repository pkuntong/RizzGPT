-- ============================================================================
-- ADMIN: Promo Code Management Script
-- ============================================================================
-- This script provides easy SQL commands for creating and managing promo codes
-- Run these commands in your Supabase SQL Editor or via CLI

-- ============================================================================
-- CREATE PROMO CODES FOR FAMILY & FRIENDS
-- ============================================================================

-- Example 1: 50% off for family (unlimited uses, valid for 1 year)
INSERT INTO public.promo_codes (
    code,
    description,
    discount_type,
    discount_value,
    max_uses,
    valid_from,
    valid_until,
    applicable_products,
    status,
    created_by
) VALUES (
    'FAMILY50',
    'Family discount - 50% off any subscription',
    'percentage',
    50.00,
    NULL, -- unlimited uses
    NOW(),
    NOW() + INTERVAL '1 year',
    NULL, -- applies to all products
    'active',
    'admin'
);

-- Example 2: $10 off for friends (max 20 uses, valid for 6 months)
INSERT INTO public.promo_codes (
    code,
    description,
    discount_type,
    discount_value,
    max_uses,
    valid_from,
    valid_until,
    applicable_products,
    status,
    created_by
) VALUES (
    'FRIEND10',
    'Friend discount - $10 off',
    'fixed_amount',
    10.00,
    20,
    NOW(),
    NOW() + INTERVAL '6 months',
    NULL,
    'active',
    'admin'
);

-- Example 3: First month free (only for yearly subscription, 10 uses)
INSERT INTO public.promo_codes (
    code,
    description,
    discount_type,
    discount_value,
    max_uses,
    valid_from,
    valid_until,
    applicable_products,
    status,
    created_by
) VALUES (
    'FREEMONTH',
    'First month free on yearly subscription',
    'free_period',
    30.00, -- days
    10,
    NOW(),
    NOW() + INTERVAL '3 months',
    ARRAY['premium_yearly'],
    'active',
    'admin'
);

-- Example 4: Birthday discount (100% off for one special person, single use)
INSERT INTO public.promo_codes (
    code,
    description,
    discount_type,
    discount_value,
    max_uses,
    valid_from,
    valid_until,
    applicable_products,
    status,
    created_by
) VALUES (
    'BDAYSPECIAL',
    'Birthday special - 100% off',
    'percentage',
    100.00,
    1,
    NOW(),
    NOW() + INTERVAL '1 month',
    NULL,
    'active',
    'admin'
);

-- Example 5: Early adopter discount (25% off, unlimited for first month)
INSERT INTO public.promo_codes (
    code,
    description,
    discount_type,
    discount_value,
    max_uses,
    valid_from,
    valid_until,
    applicable_products,
    status,
    created_by
) VALUES (
    'EARLY25',
    'Early adopter special - 25% off',
    'percentage',
    25.00,
    NULL,
    NOW(),
    NOW() + INTERVAL '1 month',
    NULL,
    'active',
    'admin'
);

-- ============================================================================
-- QUERY: View all active promo codes
-- ============================================================================
SELECT
    code,
    description,
    discount_type,
    discount_value,
    max_uses,
    current_uses,
    CASE
        WHEN max_uses IS NULL THEN 'Unlimited'
        ELSE (max_uses - current_uses)::text || ' remaining'
    END as uses_remaining,
    TO_CHAR(valid_from, 'YYYY-MM-DD') as valid_from,
    TO_CHAR(valid_until, 'YYYY-MM-DD') as valid_until,
    status,
    created_at
FROM public.promo_codes
WHERE status = 'active'
ORDER BY created_at DESC;

-- ============================================================================
-- QUERY: View promo code redemption history
-- ============================================================================
SELECT
    pc.code,
    pc.description,
    COUNT(pcr.id) as total_redemptions,
    SUM(pcr.discount_amount) as total_discount_given,
    MIN(pcr.redeemed_at) as first_redemption,
    MAX(pcr.redeemed_at) as last_redemption
FROM public.promo_codes pc
LEFT JOIN public.promo_code_redemptions pcr ON pc.id = pcr.promo_code_id
WHERE pc.status = 'active'
GROUP BY pc.id, pc.code, pc.description
ORDER BY total_redemptions DESC;

-- ============================================================================
-- QUERY: View who used which promo codes
-- ============================================================================
SELECT
    u.email,
    pc.code,
    pcr.discount_amount,
    pcr.final_price,
    pcr.product_type,
    TO_CHAR(pcr.redeemed_at, 'YYYY-MM-DD HH24:MI') as redeemed_at
FROM public.promo_code_redemptions pcr
JOIN public.users u ON pcr.user_id = u.id
JOIN public.promo_codes pc ON pcr.promo_code_id = pc.id
ORDER BY pcr.redeemed_at DESC
LIMIT 50;

-- ============================================================================
-- UPDATE: Deactivate a promo code
-- ============================================================================
-- Replace 'CODE_TO_DISABLE' with the actual code
-- UPDATE public.promo_codes
-- SET status = 'inactive'
-- WHERE code = 'CODE_TO_DISABLE';

-- ============================================================================
-- UPDATE: Extend expiration date
-- ============================================================================
-- Replace 'CODE_TO_EXTEND' with the actual code
-- UPDATE public.promo_codes
-- SET valid_until = NOW() + INTERVAL '6 months'
-- WHERE code = 'CODE_TO_EXTEND';

-- ============================================================================
-- UPDATE: Increase max uses
-- ============================================================================
-- Replace 'CODE_TO_UPDATE' with the actual code
-- UPDATE public.promo_codes
-- SET max_uses = 50
-- WHERE code = 'CODE_TO_UPDATE';

-- ============================================================================
-- DELETE: Remove a promo code (careful!)
-- ============================================================================
-- Replace 'CODE_TO_DELETE' with the actual code
-- DELETE FROM public.promo_codes WHERE code = 'CODE_TO_DELETE';

-- ============================================================================
-- QUICK CREATE TEMPLATE
-- ============================================================================
-- Copy and modify this template to quickly create new codes:
/*
INSERT INTO public.promo_codes (
    code,                    -- UPPERCASE code (e.g., 'SUMMER50')
    description,             -- Description for admin reference
    discount_type,           -- 'percentage', 'fixed_amount', or 'free_period'
    discount_value,          -- Value (50 for 50%, or dollar amount)
    max_uses,                -- Number of uses allowed (NULL = unlimited)
    valid_from,              -- Start date (NOW() for immediate)
    valid_until,             -- End date
    applicable_products,     -- ARRAY['premium_monthly','premium_yearly'] or NULL for all
    status,                  -- 'active' or 'inactive'
    created_by               -- Your identifier
) VALUES (
    'YOUR_CODE',
    'Your description',
    'percentage',
    25.00,
    10,
    NOW(),
    NOW() + INTERVAL '30 days',
    NULL,
    'active',
    'admin'
);
*/

-- ============================================================================
-- ANALYTICS: Most popular promo codes
-- ============================================================================
SELECT
    pc.code,
    pc.description,
    pc.discount_type,
    pc.discount_value,
    COUNT(pcr.id) as redemptions,
    AVG(pcr.discount_amount) as avg_discount,
    SUM(pcr.discount_amount) as total_discount_given
FROM public.promo_codes pc
LEFT JOIN public.promo_code_redemptions pcr ON pc.id = pcr.promo_code_id
GROUP BY pc.id, pc.code, pc.description, pc.discount_type, pc.discount_value
HAVING COUNT(pcr.id) > 0
ORDER BY redemptions DESC;

-- ============================================================================
-- MAINTENANCE: Clean up expired codes
-- ============================================================================
-- This will mark expired codes as inactive (run periodically)
UPDATE public.promo_codes
SET status = 'expired'
WHERE valid_until < NOW() AND status = 'active';
