-- Fix Promo Codes Setup
-- Run this in Supabase SQL Editor

-- First, check what columns exist
SELECT column_name, data_type, is_nullable, column_default
FROM information_schema.columns
WHERE table_name = 'promo_codes' 
AND table_schema = 'public'
ORDER BY ordinal_position;

-- Drop and recreate the table properly
DROP TABLE IF EXISTS public.promo_code_redemptions CASCADE;
DROP TABLE IF EXISTS public.promo_codes CASCADE;

-- Create promo_codes table (correct structure)
CREATE TABLE public.promo_codes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code TEXT UNIQUE NOT NULL,
    discount_type TEXT NOT NULL CHECK (discount_type IN ('percentage', 'fixed_amount', 'free_period')),
    discount_value NUMERIC NOT NULL,
    product_type TEXT, -- 'premium_monthly', 'premium_yearly', or NULL for all
    description TEXT,
    max_uses INTEGER,
    current_uses INTEGER DEFAULT 0,
    valid_from TIMESTAMPTZ DEFAULT NOW(),
    valid_until TIMESTAMPTZ, -- NULL means no expiration
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create promo_code_redemptions table
CREATE TABLE public.promo_code_redemptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    promo_code_id UUID REFERENCES public.promo_codes(id) ON DELETE CASCADE,
    user_id UUID REFERENCES public.users(id) ON DELETE CASCADE,
    subscription_event_id UUID,
    discount_amount NUMERIC NOT NULL,
    original_price NUMERIC NOT NULL,
    final_price NUMERIC NOT NULL,
    product_type TEXT NOT NULL,
    redeemed_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(promo_code_id, user_id)
);

-- Enable RLS
ALTER TABLE public.promo_codes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.promo_code_redemptions ENABLE ROW LEVEL SECURITY;

-- RLS Policies for promo_codes
CREATE POLICY "Anyone can view active promo codes"
ON public.promo_codes FOR SELECT
TO authenticated
USING (is_active = true AND (valid_until IS NULL OR valid_until > NOW()));

-- RLS Policies for redemptions
CREATE POLICY "Users can view own redemptions"
ON public.promo_code_redemptions FOR SELECT
TO authenticated
USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own redemptions"
ON public.promo_code_redemptions FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = user_id);

-- Function to validate promo code
CREATE OR REPLACE FUNCTION public.validate_promo_code(
    promo_code_text TEXT,
    user_uuid UUID,
    product_type_param TEXT DEFAULT NULL
)
RETURNS JSON AS $$
DECLARE
    promo_record RECORD;
BEGIN
    -- Find the promo code
    SELECT * INTO promo_record
    FROM public.promo_codes
    WHERE UPPER(code) = UPPER(promo_code_text)
    AND is_active = true
    AND (valid_from IS NULL OR valid_from <= NOW())
    AND (valid_until IS NULL OR valid_until > NOW())
    AND (product_type IS NULL OR product_type = product_type_param)
    LIMIT 1;

    -- Check if promo code exists
    IF NOT FOUND THEN
        RETURN json_build_object(
            'valid', false,
            'error', 'Invalid or expired promo code'
        );
    END IF;

    -- Check if user already redeemed
    IF EXISTS (
        SELECT 1 FROM public.promo_code_redemptions
        WHERE promo_code_id = promo_record.id
        AND user_id = user_uuid
    ) THEN
        RETURN json_build_object(
            'valid', false,
            'error', 'Promo code already used'
        );
    END IF;

    -- Check max uses
    IF promo_record.max_uses IS NOT NULL AND promo_record.current_uses >= promo_record.max_uses THEN
        RETURN json_build_object(
            'valid', false,
            'error', 'Promo code has reached maximum uses'
        );
    END IF;

    -- Return valid promo code
    RETURN json_build_object(
        'valid', true,
        'promo_code_id', promo_record.id,
        'discount_type', promo_record.discount_type,
        'discount_value', promo_record.discount_value,
        'description', promo_record.description
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to redeem promo code
CREATE OR REPLACE FUNCTION public.redeem_promo_code(
    user_uuid UUID,
    promo_code_id_param UUID,
    subscription_event_id_param UUID,
    discount_amount_param NUMERIC,
    original_price_param NUMERIC,
    final_price_param NUMERIC,
    product_type_param TEXT
)
RETURNS UUID AS $$
DECLARE
    redemption_id UUID;
BEGIN
    -- Insert redemption
    INSERT INTO public.promo_code_redemptions (
        promo_code_id,
        user_id,
        subscription_event_id,
        discount_amount,
        original_price,
        final_price,
        product_type
    ) VALUES (
        promo_code_id_param,
        user_uuid,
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

-- Grant permissions
GRANT USAGE ON SCHEMA public TO authenticated;
GRANT SELECT ON public.promo_codes TO authenticated;
GRANT SELECT, INSERT ON public.promo_code_redemptions TO authenticated;
GRANT EXECUTE ON FUNCTION public.validate_promo_code TO authenticated;
GRANT EXECUTE ON FUNCTION public.redeem_promo_code TO authenticated;

-- Insert test promo codes
INSERT INTO public.promo_codes (code, discount_type, discount_value, description, max_uses, valid_until)
VALUES 
('WELCOME20', 'percentage', 20, 'Welcome discount - 20% off', 100, NULL),
('SAVE5', 'fixed_amount', 5, 'Save $5 on your subscription', 50, NULL),
('YEAR50', 'percentage', 50, 'Half off yearly subscription!', 25, NULL),
('MONTH10', 'percentage', 10, '10% off monthly plan', 100, NULL),
('LIMITED30', 'percentage', 30, 'Limited time - 30% off!', 10, NOW() + INTERVAL '7 days');

-- Update product_type for specific codes
UPDATE public.promo_codes SET product_type = 'premium_yearly' WHERE code = 'YEAR50';
UPDATE public.promo_codes SET product_type = 'premium_monthly' WHERE code = 'MONTH10';

-- Verify everything was created
SELECT 'Tables created:' as status;
SELECT table_name FROM information_schema.tables 
WHERE table_schema = 'public' 
AND table_name IN ('promo_codes', 'promo_code_redemptions');

SELECT 'Promo codes created:' as status;
SELECT code, discount_type, discount_value, description, max_uses, is_active 
FROM public.promo_codes 
ORDER BY created_at;

