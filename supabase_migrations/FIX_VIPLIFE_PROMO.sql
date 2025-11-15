-- ============================================================================
-- FIX VIPLIFE4 PROMO CODE - Works with existing table structure
-- ============================================================================
-- This updates the existing promo_codes table and adds VIPLIFE4
-- Run this in Supabase SQL Editor
-- ============================================================================

-- Step 1: Add missing columns if they don't exist
DO $$ 
BEGIN
    -- Add applicable_products column
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_schema = 'public' 
        AND table_name = 'promo_codes' 
        AND column_name = 'applicable_products'
    ) THEN
        ALTER TABLE promo_codes ADD COLUMN applicable_products TEXT[];
    END IF;

    -- Add is_active column
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_schema = 'public' 
        AND table_name = 'promo_codes' 
        AND column_name = 'is_active'
    ) THEN
        ALTER TABLE promo_codes ADD COLUMN is_active BOOLEAN DEFAULT TRUE;
    END IF;

    -- Add updated_at column
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_schema = 'public' 
        AND table_name = 'promo_codes' 
        AND column_name = 'updated_at'
    ) THEN
        ALTER TABLE promo_codes ADD COLUMN updated_at TIMESTAMPTZ DEFAULT NOW();
    END IF;
END $$;

-- Step 2: Update discount_type to support free_lifetime
DO $$
BEGIN
    -- Drop existing constraint if it exists
    ALTER TABLE promo_codes DROP CONSTRAINT IF EXISTS promo_codes_discount_type_check;
    
    -- Add new constraint with free_lifetime
    ALTER TABLE promo_codes 
    ADD CONSTRAINT promo_codes_discount_type_check 
    CHECK (discount_type IN ('percentage', 'fixed', 'free_lifetime'));
END $$;

-- Step 3: Insert or update VIPLIFE4 promo code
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
    NULL,  -- Unlimited uses
    0,
    NULL,  -- Never expires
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

-- Step 4: Update validation function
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
    -- Find the promo code
    SELECT * INTO promo_record
    FROM promo_codes
    WHERE UPPER(code) = UPPER(promo_code_text)
      AND (is_active IS NULL OR is_active = TRUE)
      AND (valid_until IS NULL OR valid_until > NOW());

    -- If not found or inactive
    IF NOT FOUND THEN
        RETURN json_build_object(
            'valid', FALSE,
            'message', 'Invalid or expired promo code'
        );
    END IF;

    -- Check if already redeemed by this user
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

    -- Check max uses
    IF promo_record.max_uses IS NOT NULL 
       AND promo_record.current_uses >= promo_record.max_uses THEN
        RETURN json_build_object(
            'valid', FALSE,
            'message', 'This promo code has reached its usage limit'
        );
    END IF;

    -- Valid promo code!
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

-- Step 5: Update redemption function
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

    -- If this is a free_lifetime promo, grant lifetime access
    IF promo_record.discount_type = 'free_lifetime' THEN
        UPDATE public.users
        SET 
            subscription_status = 'lifetime',
            subscription_expires_at = NULL,
            updated_at = NOW()
        WHERE id = user_uuid;
    END IF;

    -- Increment usage count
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

SELECT '✅ VIPLIFE4 promo code setup complete!' as status;

SELECT 
    'Promo Code: ' || code as info,
    description,
    discount_type,
    'Max Uses: ' || COALESCE(max_uses::TEXT, 'Unlimited') as max_uses,
    'Current Uses: ' || current_uses as current_uses,
    CASE 
        WHEN is_active THEN '✅ Active'
        WHEN is_active IS NULL THEN '⚠️ No is_active column'
        ELSE '❌ Inactive'
    END as status
FROM promo_codes
WHERE code = 'VIPLIFE4';

