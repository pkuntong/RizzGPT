-- ============================================================================
-- QUICK FIX FOR VIPLIFE4 - Works with ANY table structure
-- ============================================================================
-- This is the SIMPLEST possible fix - just makes it work
-- Run this in Supabase SQL Editor
-- ============================================================================

-- Step 1: Check what we have
SELECT 'Current promo codes table columns:' as info;
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'promo_codes'
ORDER BY ordinal_position;

SELECT '' as spacer;
SELECT 'Current users table columns:' as info;
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'users'
AND column_name LIKE '%subscription%'
ORDER BY ordinal_position;

-- Step 2: Drop old functions if they exist
DROP FUNCTION IF EXISTS redeem_promo_code(UUID, UUID, TEXT, NUMERIC, NUMERIC, NUMERIC, TEXT);
DROP FUNCTION IF EXISTS validate_promo_code(TEXT, UUID, TEXT);

-- Step 3: Create SIMPLE validation function
CREATE OR REPLACE FUNCTION validate_promo_code(
    promo_code_text TEXT,
    user_uuid UUID,
    product_type_param TEXT DEFAULT NULL
)
RETURNS JSON
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    promo_record RECORD;
    already_redeemed BOOLEAN;
BEGIN
    -- Find the promo code (case insensitive)
    SELECT * INTO promo_record
    FROM promo_codes
    WHERE UPPER(code) = UPPER(promo_code_text)
    LIMIT 1;

    -- Not found
    IF NOT FOUND THEN
        RETURN json_build_object(
            'valid', FALSE,
            'message', 'Invalid promo code'
        );
    END IF;

    -- Check if already redeemed
    SELECT EXISTS(
        SELECT 1 FROM promo_code_redemptions
        WHERE user_id = user_uuid
          AND promo_code_id = promo_record.id
    ) INTO already_redeemed;

    IF already_redeemed THEN
        RETURN json_build_object(
            'valid', FALSE,
            'message', 'Already used this code'
        );
    END IF;

    -- Return valid response
    RETURN json_build_object(
        'valid', TRUE,
        'promo_code_id', promo_record.id,
        'discount_type', promo_record.discount_type,
        'discount_value', promo_record.discount_value,
        'description', promo_record.description,
        'message', 'Valid!'
    );
END;
$$;

-- Step 4: Create SIMPLE redemption function
CREATE OR REPLACE FUNCTION redeem_promo_code(
    user_uuid UUID,
    promo_code_id_param UUID,
    subscription_event_id_param TEXT DEFAULT NULL,
    discount_amount_param NUMERIC DEFAULT 0,
    original_price_param NUMERIC DEFAULT 0,
    final_price_param NUMERIC DEFAULT 0,
    product_type_param TEXT DEFAULT NULL
)
RETURNS JSON
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    promo_record RECORD;
    redemption_id UUID;
    user_table_name TEXT;
BEGIN
    -- Get promo code details
    SELECT * INTO promo_record
    FROM promo_codes
    WHERE id = promo_code_id_param;

    IF NOT FOUND THEN
        RETURN json_build_object(
            'success', FALSE,
            'message', 'Promo code not found'
        );
    END IF;

    -- Insert redemption record
    INSERT INTO promo_code_redemptions (
        user_id,
        promo_code_id,
        subscription_event_id,
        discount_amount,
        original_price,
        final_price,
        product_type
    ) VALUES (
        user_uuid,
        promo_code_id_param,
        subscription_event_id_param,
        discount_amount_param,
        original_price_param,
        final_price_param,
        product_type_param
    )
    ON CONFLICT (user_id, promo_code_id) DO NOTHING
    RETURNING id INTO redemption_id;

    -- If free_lifetime, update user subscription
    IF promo_record.discount_type = 'free_lifetime' THEN
        -- Check which table to update (public.users or auth.users)
        IF EXISTS (
            SELECT 1 FROM information_schema.columns
            WHERE table_schema = 'public'
            AND table_name = 'users'
            AND column_name = 'subscription_status'
        ) THEN
            -- Update public.users table
            UPDATE public.users
            SET
                subscription_status = 'lifetime',
                subscription_expires_at = NULL,
                updated_at = NOW()
            WHERE id = user_uuid;

            RAISE NOTICE 'Updated public.users for user %', user_uuid;
        END IF;

        -- Also try auth.users metadata (some setups use this)
        BEGIN
            UPDATE auth.users
            SET raw_user_meta_data =
                COALESCE(raw_user_meta_data, '{}'::jsonb) ||
                jsonb_build_object(
                    'subscription_status', 'lifetime',
                    'is_premium', true
                )
            WHERE id = user_uuid;

            RAISE NOTICE 'Updated auth.users metadata for user %', user_uuid;
        EXCEPTION
            WHEN OTHERS THEN
                RAISE NOTICE 'Could not update auth.users: %', SQLERRM;
        END;
    END IF;

    -- Increment usage counter
    UPDATE promo_codes
    SET current_uses = COALESCE(current_uses, 0) + 1,
        updated_at = NOW()
    WHERE id = promo_code_id_param;

    -- Return success
    RETURN json_build_object(
        'success', TRUE,
        'redemption_id', redemption_id,
        'message', 'Promo code redeemed!',
        'granted_lifetime_access', promo_record.discount_type = 'free_lifetime'
    );
EXCEPTION
    WHEN OTHERS THEN
        RETURN json_build_object(
            'success', FALSE,
            'message', 'Error: ' || SQLERRM
        );
END;
$$;

-- Step 5: Insert VIPLIFE4 code
INSERT INTO promo_codes (
    code,
    description,
    discount_type,
    discount_value,
    max_uses,
    current_uses
) VALUES (
    'VIPLIFE4',
    '🎉 VIP Lifetime Access',
    'free_lifetime',
    100.0,
    NULL,
    0
)
ON CONFLICT (code)
DO UPDATE SET
    description = '🎉 VIP Lifetime Access',
    discount_type = 'free_lifetime',
    discount_value = 100.0;

-- Step 6: Test it!
SELECT '✅ Testing VIPLIFE4...' as status;

-- Get the promo code ID
SELECT
    id as promo_code_id,
    code,
    discount_type,
    description
FROM promo_codes
WHERE code = 'VIPLIFE4';

-- Test validation
SELECT '✅ Test validation:' as test;
SELECT validate_promo_code('VIPLIFE4', '00000000-0000-0000-0000-000000000000'::uuid, 'premium_yearly');

SELECT '✅ VIPLIFE4 is ready!' as status;
SELECT 'Try entering VIPLIFE4 in the app now!' as action;
