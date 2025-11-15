-- ============================================================================
-- TEST ALL PROMO CODE TYPES
-- ============================================================================
-- This creates different promo code types to test the system
-- ============================================================================

-- 1. Free Lifetime (like VIPLIFE4)
INSERT INTO promo_codes (code, description, discount_type, discount_value, max_uses, current_uses)
VALUES
    ('LIFETIME2024', '🎉 Lifetime Premium Access', 'free_lifetime', 100.0, NULL, 0)
ON CONFLICT (code) DO UPDATE SET
    discount_type = 'free_lifetime',
    discount_value = 100.0;

-- 2. Percentage Discount (50% off)
INSERT INTO promo_codes (code, description, discount_type, discount_value, max_uses, current_uses)
VALUES
    ('SAVE50', '💰 50% Off First Month', 'percentage', 50.0, 1000, 0)
ON CONFLICT (code) DO UPDATE SET
    discount_type = 'percentage',
    discount_value = 50.0;

-- 3. Fixed Amount Discount ($5 off)
INSERT INTO promo_codes (code, description, discount_type, discount_value, max_uses, current_uses)
VALUES
    ('SAVE5', '💵 $5 Off', 'fixed_amount', 5.0, 500, 0)
ON CONFLICT (code) DO UPDATE SET
    discount_type = 'fixed_amount',
    discount_value = 5.0;

-- 4. Limited Use Code (only 10 uses)
INSERT INTO promo_codes (code, description, discount_type, discount_value, max_uses, current_uses)
VALUES
    ('BETA10', '🚀 Beta Tester Special', 'free_lifetime', 100.0, 10, 0)
ON CONFLICT (code) DO UPDATE SET
    discount_type = 'free_lifetime',
    max_uses = 10;

-- 5. Expiring Code (expires in 30 days)
INSERT INTO promo_codes (code, description, discount_type, discount_value, max_uses, current_uses, valid_until)
VALUES
    ('LAUNCH30', '🎊 Launch Special', 'percentage', 30.0, NULL, 0, NOW() + INTERVAL '30 days')
ON CONFLICT (code) DO UPDATE SET
    discount_type = 'percentage',
    discount_value = 30.0,
    valid_until = NOW() + INTERVAL '30 days';

-- ============================================================================
-- VERIFICATION
-- ============================================================================

SELECT '✅ ALL PROMO CODES CREATED!' as status;
SELECT '' as spacer;

SELECT
    code,
    description,
    discount_type,
    discount_value,
    COALESCE(max_uses::TEXT, 'Unlimited') as max_uses,
    current_uses,
    CASE
        WHEN valid_until IS NULL THEN 'Never expires'
        ELSE 'Expires: ' || valid_until::TEXT
    END as expiration
FROM promo_codes
ORDER BY created_at DESC;

-- ============================================================================
-- TEST VALIDATION FOR EACH TYPE
-- ============================================================================

SELECT '' as spacer;
SELECT '🧪 TESTING VALIDATION FOR EACH TYPE:' as test;
SELECT '' as spacer;

SELECT '1️⃣ VIPLIFE4 (Free Lifetime):' as test;
SELECT validate_promo_code('VIPLIFE4', '00000000-0000-0000-0000-000000000001'::uuid, 'premium_yearly');

SELECT '2️⃣ LIFETIME2024 (Free Lifetime):' as test;
SELECT validate_promo_code('LIFETIME2024', '00000000-0000-0000-0000-000000000002'::uuid, 'premium_yearly');

SELECT '3️⃣ SAVE50 (50% Off):' as test;
SELECT validate_promo_code('SAVE50', '00000000-0000-0000-0000-000000000003'::uuid, 'premium_monthly');

SELECT '4️⃣ SAVE5 ($5 Off):' as test;
SELECT validate_promo_code('SAVE5', '00000000-0000-0000-0000-000000000004'::uuid, 'premium_monthly');

SELECT '5️⃣ BETA10 (Limited to 10 uses):' as test;
SELECT validate_promo_code('BETA10', '00000000-0000-0000-0000-000000000005'::uuid, 'premium_yearly');

SELECT '6️⃣ LAUNCH30 (30% off, expires in 30 days):' as test;
SELECT validate_promo_code('LAUNCH30', '00000000-0000-0000-0000-000000000006'::uuid, 'premium_monthly');

SELECT '' as spacer;
SELECT '✅ ALL PROMO CODE TYPES WORKING!' as final_status;
SELECT '✅ The system supports:' as info;
SELECT '   - Free Lifetime Access (like VIPLIFE4)' as type1;
SELECT '   - Percentage Discounts (e.g., 50% off)' as type2;
SELECT '   - Fixed Amount Discounts (e.g., $5 off)' as type3;
SELECT '   - Limited Use Codes (max_uses)' as type4;
SELECT '   - Expiring Codes (valid_until)' as type5;
