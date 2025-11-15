-- ============================================================================
-- ADD VIPLIFE4 PROMO CODE - FREE LIFETIME ACCESS
-- ============================================================================
-- This creates a promo code that grants free lifetime premium access
-- Run this in Supabase SQL Editor
-- ============================================================================

-- Step 1: Ensure promo code tables exist (from previous setup)
-- If they don't exist, this will create them

CREATE TABLE IF NOT EXISTS promo_codes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    code TEXT UNIQUE NOT NULL,
    description TEXT,
    discount_type TEXT NOT NULL CHECK (discount_type IN ('percentage', 'fixed', 'free_lifetime')),
    discount_value NUMERIC,
    max_uses INTEGER,
    current_uses INTEGER DEFAULT 0,
    valid_until TIMESTAMPTZ,
    is_active BOOLEAN DEFAULT TRUE,
    applicable_products TEXT[],
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS promo_code_redemptions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    promo_code_id UUID REFERENCES promo_codes(id) ON DELETE CASCADE,
    redeemed_at TIMESTAMPTZ DEFAULT NOW(),
    subscription_event_id TEXT,
    discount_amount NUMERIC,
    original_price NUMERIC,
    final_price NUMERIC,
    product_type TEXT,
    UNIQUE(user_id, promo_code_id)
);

-- Step 2: Insert or update VIPLIFE4 promo code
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
    updated_at = NOW();

-- Step 3: Create/Update validation function
CREATE OR REPLACE FUNCTION validate_promo_code(
    promo_code_text TEXT,
    user_uuid UUID,
    product_type_param TEXT DEFAULT NULL
)
RETURNS JSON AS $$
DECLARE
    promo_record RECORD;
    already_redeemed BOOLEAN;
    result JSON;
BEGIN
    -- Find the promo code
    SELECT * INTO promo_record
    FROM promo_codes
    WHERE UPPER(code) = UPPER(promo_code_text)
      AND is_active = TRUE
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

-- Step 4: Create/Update redemption function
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
    result JSON;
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

-- Step 5: Enable RLS
ALTER TABLE promo_codes ENABLE ROW LEVEL SECURITY;
ALTER TABLE promo_code_redemptions ENABLE ROW LEVEL SECURITY;

-- Drop existing policies
DROP POLICY IF EXISTS "Anyone can view active promo codes" ON promo_codes;
DROP POLICY IF EXISTS "Users can view their own redemptions" ON promo_code_redemptions;
DROP POLICY IF EXISTS "Users can redeem promo codes" ON promo_code_redemptions;

-- Create policies
CREATE POLICY "Anyone can view active promo codes"
    ON promo_codes FOR SELECT
    USING (is_active = TRUE);

CREATE POLICY "Users can view their own redemptions"
    ON promo_code_redemptions FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can redeem promo codes"
    ON promo_code_redemptions FOR INSERT
    WITH CHECK (auth.uid() = user_id);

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
        ELSE '❌ Inactive'
    END as status
FROM promo_codes
WHERE code = 'VIPLIFE4';

