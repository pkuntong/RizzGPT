-- ============================================================================
-- MIGRATION: Add Promo Code System to RizzGPT
-- ============================================================================
-- This migration adds promo code functionality to the RizzGPT database
-- Run this in Supabase SQL Editor or via CLI
-- Date: 2025-11-11

-- ============================================================================
-- STEP 1: Update subscription_events table to track promo codes
-- ============================================================================

ALTER TABLE public.subscription_events
ADD COLUMN IF NOT EXISTS promo_code_id UUID,
ADD COLUMN IF NOT EXISTS discount_applied DECIMAL(10,2);

-- ============================================================================
-- STEP 2: Create promo_codes table
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.promo_codes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    code TEXT UNIQUE NOT NULL,
    description TEXT,
    discount_type TEXT NOT NULL CHECK (discount_type IN ('percentage', 'fixed_amount', 'free_period')),
    discount_value DECIMAL(10,2) NOT NULL,
    max_uses INTEGER,
    current_uses INTEGER DEFAULT 0,
    valid_from TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    valid_until TIMESTAMPTZ NOT NULL,
    applicable_products TEXT[],
    status TEXT DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'expired')),
    created_by TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- STEP 3: Create promo_code_redemptions table
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.promo_code_redemptions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    promo_code_id UUID NOT NULL REFERENCES public.promo_codes(id) ON DELETE CASCADE,
    subscription_event_id UUID REFERENCES public.subscription_events(id),
    discount_amount DECIMAL(10,2) NOT NULL,
    original_price DECIMAL(10,2),
    final_price DECIMAL(10,2),
    product_type TEXT,
    redeemed_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================================
-- STEP 4: Create indexes
-- ============================================================================

CREATE INDEX IF NOT EXISTS idx_promo_codes_code ON public.promo_codes(code);
CREATE INDEX IF NOT EXISTS idx_promo_codes_status ON public.promo_codes(status);
CREATE INDEX IF NOT EXISTS idx_promo_codes_valid_dates ON public.promo_codes(valid_from, valid_until);
CREATE INDEX IF NOT EXISTS idx_promo_redemptions_user_id ON public.promo_code_redemptions(user_id);
CREATE INDEX IF NOT EXISTS idx_promo_redemptions_promo_code_id ON public.promo_code_redemptions(promo_code_id);
CREATE INDEX IF NOT EXISTS idx_promo_redemptions_redeemed_at ON public.promo_code_redemptions(redeemed_at DESC);

-- ============================================================================
-- STEP 5: Add foreign key for subscription_events
-- ============================================================================

ALTER TABLE public.subscription_events
ADD CONSTRAINT fk_subscription_events_promo_code
FOREIGN KEY (promo_code_id) REFERENCES public.promo_codes(id);

-- ============================================================================
-- STEP 6: Enable RLS on new tables
-- ============================================================================

ALTER TABLE public.promo_codes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.promo_code_redemptions ENABLE ROW LEVEL SECURITY;

-- ============================================================================
-- STEP 7: Create RLS policies
-- ============================================================================

-- Promo codes: authenticated users can view active codes
CREATE POLICY "Authenticated users can view active promo codes"
    ON public.promo_codes FOR SELECT
    USING (auth.uid() IS NOT NULL AND status = 'active');

-- Promo codes: service role can manage
CREATE POLICY "Service role can create promo codes"
    ON public.promo_codes FOR INSERT
    WITH CHECK (auth.jwt()->>'role' = 'service_role');

CREATE POLICY "Service role can update promo codes"
    ON public.promo_codes FOR UPDATE
    USING (auth.jwt()->>'role' = 'service_role');

CREATE POLICY "Service role can delete promo codes"
    ON public.promo_codes FOR DELETE
    USING (auth.jwt()->>'role' = 'service_role');

-- Redemptions: users can view their own
CREATE POLICY "Users can view own promo redemptions"
    ON public.promo_code_redemptions FOR SELECT
    USING (auth.uid() = user_id);

-- Redemptions: service role can create
CREATE POLICY "Service role can create promo redemptions"
    ON public.promo_code_redemptions FOR INSERT
    WITH CHECK (auth.jwt()->>'role' = 'service_role');

-- Redemptions: service role can view all
CREATE POLICY "Service role can view all promo redemptions"
    ON public.promo_code_redemptions FOR SELECT
    USING (auth.jwt()->>'role' = 'service_role');

-- ============================================================================
-- STEP 8: Create validation function
-- ============================================================================

CREATE OR REPLACE FUNCTION validate_promo_code(
    promo_code_text TEXT,
    user_uuid UUID,
    product_type_param TEXT DEFAULT NULL
)
RETURNS JSONB AS $$
DECLARE
    promo_record RECORD;
    user_redemptions_count INTEGER;
BEGIN
    -- Find the promo code
    SELECT * INTO promo_record
    FROM public.promo_codes
    WHERE code = UPPER(promo_code_text)
    AND status = 'active';

    -- Check if code exists
    IF NOT FOUND THEN
        RETURN jsonb_build_object(
            'valid', false,
            'error', 'invalid_code',
            'message', 'This promo code is not valid'
        );
    END IF;

    -- Check if code is expired
    IF NOW() < promo_record.valid_from OR NOW() > promo_record.valid_until THEN
        RETURN jsonb_build_object(
            'valid', false,
            'error', 'expired',
            'message', 'This promo code has expired'
        );
    END IF;

    -- Check if max uses reached
    IF promo_record.max_uses IS NOT NULL AND promo_record.current_uses >= promo_record.max_uses THEN
        RETURN jsonb_build_object(
            'valid', false,
            'error', 'max_uses_reached',
            'message', 'This promo code has reached its maximum number of uses'
        );
    END IF;

    -- Check if product type is applicable
    IF promo_record.applicable_products IS NOT NULL AND product_type_param IS NOT NULL THEN
        IF NOT (product_type_param = ANY(promo_record.applicable_products)) THEN
            RETURN jsonb_build_object(
                'valid', false,
                'error', 'not_applicable',
                'message', 'This promo code is not valid for the selected subscription'
            );
        END IF;
    END IF;

    -- Check if user has already used this code
    SELECT COUNT(*) INTO user_redemptions_count
    FROM public.promo_code_redemptions
    WHERE user_id = user_uuid AND promo_code_id = promo_record.id;

    IF user_redemptions_count > 0 THEN
        RETURN jsonb_build_object(
            'valid', false,
            'error', 'already_used',
            'message', 'You have already used this promo code'
        );
    END IF;

    -- Code is valid
    RETURN jsonb_build_object(
        'valid', true,
        'promo_code_id', promo_record.id,
        'discount_type', promo_record.discount_type,
        'discount_value', promo_record.discount_value,
        'description', promo_record.description
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================================
-- STEP 9: Create discount calculation function
-- ============================================================================

CREATE OR REPLACE FUNCTION apply_promo_code_discount(
    original_price_param DECIMAL(10,2),
    discount_type_param TEXT,
    discount_value_param DECIMAL(10,2)
)
RETURNS JSONB AS $$
DECLARE
    discount_amount DECIMAL(10,2);
    final_price DECIMAL(10,2);
BEGIN
    IF discount_type_param = 'percentage' THEN
        discount_amount := original_price_param * (discount_value_param / 100);
        final_price := original_price_param - discount_amount;
    ELSIF discount_type_param = 'fixed_amount' THEN
        discount_amount := LEAST(discount_value_param, original_price_param);
        final_price := original_price_param - discount_amount;
    ELSIF discount_type_param = 'free_period' THEN
        discount_amount := original_price_param;
        final_price := 0;
    ELSE
        discount_amount := 0;
        final_price := original_price_param;
    END IF;

    final_price := GREATEST(final_price, 0);

    RETURN jsonb_build_object(
        'discount_amount', discount_amount,
        'final_price', final_price,
        'original_price', original_price_param
    );
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- STEP 10: Create redemption function
-- ============================================================================

CREATE OR REPLACE FUNCTION redeem_promo_code(
    user_uuid UUID,
    promo_code_id_param UUID,
    subscription_event_id_param UUID,
    discount_amount_param DECIMAL(10,2),
    original_price_param DECIMAL(10,2),
    final_price_param DECIMAL(10,2),
    product_type_param TEXT
)
RETURNS UUID AS $$
DECLARE
    redemption_id UUID;
BEGIN
    -- Create redemption record
    INSERT INTO public.promo_code_redemptions (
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
    ) RETURNING id INTO redemption_id;

    -- Increment usage count
    UPDATE public.promo_codes
    SET current_uses = current_uses + 1
    WHERE id = promo_code_id_param;

    RETURN redemption_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================================
-- STEP 11: Add updated_at trigger for promo_codes
-- ============================================================================

CREATE TRIGGER update_promo_codes_updated_at
    BEFORE UPDATE ON public.promo_codes
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- STEP 12: Add table comments
-- ============================================================================

COMMENT ON TABLE public.promo_codes IS 'Promotional discount codes for subscriptions';
COMMENT ON TABLE public.promo_code_redemptions IS 'Tracking of promo code usage by users';

-- ============================================================================
-- MIGRATION COMPLETE
-- ============================================================================

-- Verify installation
DO $$
BEGIN
    RAISE NOTICE 'Promo code system migration completed successfully!';
    RAISE NOTICE 'Tables created: promo_codes, promo_code_redemptions';
    RAISE NOTICE 'Functions created: validate_promo_code, apply_promo_code_discount, redeem_promo_code';
    RAISE NOTICE 'RLS policies applied';
    RAISE NOTICE '';
    RAISE NOTICE 'Next steps:';
    RAISE NOTICE '1. Create promo codes using admin_promo_codes.sql';
    RAISE NOTICE '2. Test validation in iOS app';
    RAISE NOTICE '3. Monitor redemptions';
END $$;
