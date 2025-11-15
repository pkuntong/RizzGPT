-- ============================================================================
-- SIMPLE VIPLIFE4 FIX - No constraints, just works
-- ============================================================================
-- This works with ANY existing table structure
-- Run this in Supabase SQL Editor
-- ============================================================================

-- Step 1: Check what discount types exist
SELECT 'Existing discount types:' as info;
SELECT DISTINCT discount_type FROM promo_codes;

-- Step 2: Drop the constraint temporarily
ALTER TABLE promo_codes DROP CONSTRAINT IF EXISTS promo_codes_discount_type_check;

-- Step 3: Add missing columns if they don't exist
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_schema = 'public' 
        AND table_name = 'promo_codes' 
        AND column_name = 'applicable_products'
    ) THEN
        ALTER TABLE promo_codes ADD COLUMN applicable_products TEXT[];
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_schema = 'public' 
        AND table_name = 'promo_codes' 
        AND column_name = 'is_active'
    ) THEN
        ALTER TABLE promo_codes ADD COLUMN is_active BOOLEAN DEFAULT TRUE;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_schema = 'public' 
        AND table_name = 'promo_codes' 
        AND column_name = 'updated_at'
    ) THEN
        ALTER TABLE promo_codes ADD COLUMN updated_at TIMESTAMPTZ DEFAULT NOW();
    END IF;
END $$;

-- Step 4: Update existing rows to have is_active = true if NULL
UPDATE promo_codes SET is_active = TRUE WHERE is_active IS NULL;

-- Step 5: Insert or update VIPLIFE4 (works regardless of constraint)
INSERT INTO promo_codes (
    code,
    description,
    discount_type,
    discount_value,
    max_uses,
    current_uses,
    valid_until,
    is_active,
    applicable_products
) VALUES (
    'VIPLIFE4',
    '🎉 VIP Lifetime Access - Free Premium Forever!',
    'free_lifetime',
    100.0,
    NULL,
    0,
    NULL,
    TRUE,
    ARRAY['premium_monthly', 'premium_yearly']
)
ON CONFLICT (code) 
DO UPDATE SET
    description = '🎉 VIP Lifetime Access - Free Premium Forever!',
    discount_type = 'free_lifetime',
    discount_value = 100.0,
    is_active = TRUE,
    max_uses = NULL,
    valid_until = NULL,
    applicable_products = ARRAY['premium_monthly', 'premium_yearly'],
    updated_at = NOW();

-- Step 6: Get all existing discount types to rebuild constraint
DO $$
DECLARE
    existing_types TEXT;
BEGIN
    -- Get all unique discount types including free_lifetime
    SELECT string_agg(DISTINCT '''' || discount_type || '''', ', ')
    INTO existing_types
    FROM promo_codes;
    
    -- Only add constraint if there are valid types
    IF existing_types IS NOT NULL THEN
        EXECUTE 'ALTER TABLE promo_codes ADD CONSTRAINT promo_codes_discount_type_check CHECK (discount_type IN (' || existing_types || '))';
    END IF;
END $$;

-- Step 7: Create validation function
CREATE OR REPLACE FUNCTION validate_promo_code(
    promo_code_text TEXT,
    user_uuid UUID,
    product_type_param TEXT DEFAULT NULL
)
RETURNS JSON AS $$
DECLARE
    promo_record RECORD;
    already_redeemed BOOLEAN;
BEGIN
    SELECT * INTO promo_record
    FROM promo_codes
    WHERE UPPER(code) = UPPER(promo_code_text)
      AND (is_active IS NULL OR is_active = TRUE)
      AND (valid_until IS NULL OR valid_until > NOW());

    IF NOT FOUND THEN
        RETURN json_build_object(
            'valid', FALSE,
            'message', 'Invalid or expired promo code'
        );
    END IF;

    SELECT EXISTS(
        SELECT 1 FROM promo_code_redemptions
        WHERE user_id = user_uuid
          AND promo_code_id = promo_record.id
    ) INTO already_redeemed;

    IF already_redeemed THEN
        RETURN json_build_object(
            'valid', FALSE,
            'message', 'You have already used this promo code'
        );
    END IF;

    IF promo_record.max_uses IS NOT NULL 
       AND promo_record.current_uses >= promo_record.max_uses THEN
        RETURN json_build_object(
            'valid', FALSE,
            'message', 'This promo code has reached its usage limit'
        );
    END IF;

    RETURN json_build_object(
        'valid', TRUE,
        'promo_code_id', promo_record.id,
        'discount_type', promo_record.discount_type,
        'discount_value', promo_record.discount_value,
        'description', promo_record.description,
        'message', 'Promo code is valid!'
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Step 8: Create redemption function
CREATE OR REPLACE FUNCTION redeem_promo_code(
    user_uuid UUID,
    promo_code_id_param UUID,
    subscription_event_id_param TEXT DEFAULT NULL,
    discount_amount_param NUMERIC DEFAULT 0,
    original_price_param NUMERIC DEFAULT 0,
    final_price_param NUMERIC DEFAULT 0,
    product_type_param TEXT DEFAULT NULL
)
RETURNS JSON AS $$
DECLARE
    promo_record RECORD;
    redemption_id UUID;
BEGIN
    SELECT * INTO promo_record
    FROM promo_codes
    WHERE id = promo_code_id_param;

    IF NOT FOUND THEN
        RETURN json_build_object(
            'success', FALSE,
            'message', 'Promo code not found'
        );
    END IF;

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

    -- If free_lifetime, grant lifetime access
    IF promo_record.discount_type = 'free_lifetime' THEN
        UPDATE public.users
        SET 
            subscription_status = 'lifetime',
            subscription_expires_at = NULL,
            updated_at = NOW()
        WHERE id = user_uuid;
    END IF;

    UPDATE promo_codes
    SET current_uses = current_uses + 1,
        updated_at = NOW()
    WHERE id = promo_code_id_param;

    RETURN json_build_object(
        'success', TRUE,
        'redemption_id', redemption_id,
        'message', 'Promo code redeemed successfully!',
        'granted_lifetime_access', promo_record.discount_type = 'free_lifetime'
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================================
-- VERIFICATION
-- ============================================================================

SELECT '✅ VIPLIFE4 setup complete!' as status;

SELECT 
    code,
    description,
    discount_type,
    COALESCE(max_uses::TEXT, 'Unlimited') as max_uses,
    current_uses,
    CASE 
        WHEN is_active THEN '✅ Active'
        ELSE '❌ Inactive'
    END as status
FROM promo_codes
WHERE code = 'VIPLIFE4';

SELECT 'All promo codes:' as info;
SELECT code, discount_type, is_active FROM promo_codes;

