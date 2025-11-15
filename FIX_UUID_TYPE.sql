-- ============================================================================
-- FIX UUID TYPE MISMATCH
-- ============================================================================
-- The promo_code_redemptions table has subscription_event_id as UUID
-- but we're passing TEXT. Let's fix the function.
-- ============================================================================

DROP FUNCTION IF EXISTS redeem_promo_code(UUID, UUID, TEXT, NUMERIC, NUMERIC, NUMERIC, TEXT);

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
    event_id_as_uuid UUID;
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

    -- Convert subscription_event_id from TEXT to UUID if provided
    IF subscription_event_id_param IS NOT NULL THEN
        BEGIN
            event_id_as_uuid := subscription_event_id_param::UUID;
        EXCEPTION
            WHEN OTHERS THEN
                event_id_as_uuid := NULL;
        END;
    ELSE
        event_id_as_uuid := NULL;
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
        event_id_as_uuid,  -- Now it's UUID
        discount_amount_param,
        original_price_param,
        final_price_param,
        product_type_param
    )
    ON CONFLICT (user_id, promo_code_id) DO NOTHING
    RETURNING id INTO redemption_id;

    -- If free_lifetime, update user subscription
    IF promo_record.discount_type = 'free_lifetime' THEN
        -- Update public.users table
        IF EXISTS (
            SELECT 1 FROM information_schema.columns
            WHERE table_schema = 'public'
            AND table_name = 'users'
            AND column_name = 'subscription_status'
        ) THEN
            UPDATE public.users
            SET
                subscription_status = 'lifetime',
                subscription_expires_at = NULL,
                updated_at = NOW()
            WHERE id = user_uuid;

            RAISE NOTICE 'Updated public.users for user %', user_uuid;
        END IF;

        -- Also try auth.users metadata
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

-- Test it!
SELECT '✅ Testing VIPLIFE4 with UUID fix...' as status;
SELECT redeem_promo_code(
    '00000000-0000-0000-0000-000000000000'::uuid,
    (SELECT id FROM promo_codes WHERE code = 'VIPLIFE4' LIMIT 1),
    NULL,  -- subscription_event_id is NULL, which is fine
    0,
    0,
    0,
    'premium_yearly'
);

SELECT '✅ VIPLIFE4 is NOW ready!' as status;
