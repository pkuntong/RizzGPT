-- Fix Missing Columns in Users Table
-- Run this in Supabase SQL Editor

-- Add missing columns to users table (if they don't exist)
ALTER TABLE public.users 
ADD COLUMN IF NOT EXISTS daily_ai_requests INTEGER DEFAULT 0,
ADD COLUMN IF NOT EXISTS total_ai_requests INTEGER DEFAULT 0,
ADD COLUMN IF NOT EXISTS last_request_date DATE,
ADD COLUMN IF NOT EXISTS subscription_status TEXT DEFAULT 'free',
ADD COLUMN IF NOT EXISTS subscription_expires_at TIMESTAMPTZ,
ADD COLUMN IF NOT EXISTS trial_ends_at TIMESTAMPTZ,
ADD COLUMN IF NOT EXISTS onboarding_completed BOOLEAN DEFAULT false,
ADD COLUMN IF NOT EXISTS onboarding_step INTEGER DEFAULT 0,
ADD COLUMN IF NOT EXISTS last_seen_at TIMESTAMPTZ DEFAULT NOW(),
ADD COLUMN IF NOT EXISTS is_trial_used BOOLEAN DEFAULT false,
ADD COLUMN IF NOT EXISTS preferred_tone TEXT DEFAULT 'sincere',
ADD COLUMN IF NOT EXISTS notification_enabled BOOLEAN DEFAULT true,
ADD COLUMN IF NOT EXISTS dark_mode_enabled BOOLEAN DEFAULT false,
ADD COLUMN IF NOT EXISTS referral_code TEXT UNIQUE,
ADD COLUMN IF NOT EXISTS referred_by UUID REFERENCES public.users(id),
ADD COLUMN IF NOT EXISTS referral_count INTEGER DEFAULT 0;

-- Add constraints if they don't exist
DO $$ 
BEGIN
    -- Add age constraint
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.table_constraints 
        WHERE constraint_name = 'users_age_check' 
        AND table_name = 'users'
    ) THEN
        ALTER TABLE public.users 
        ADD CONSTRAINT users_age_check CHECK (age >= 18 AND age <= 100);
    END IF;

    -- Add subscription_status constraint
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.table_constraints 
        WHERE constraint_name = 'users_subscription_status_check' 
        AND table_name = 'users'
    ) THEN
        ALTER TABLE public.users 
        ADD CONSTRAINT users_subscription_status_check 
        CHECK (subscription_status IN ('free', 'premium_monthly', 'premium_yearly', 'lifetime'));
    END IF;
END $$;

-- Create indexes if they don't exist
CREATE INDEX IF NOT EXISTS idx_users_email ON public.users(email);
CREATE INDEX IF NOT EXISTS idx_users_subscription_status ON public.users(subscription_status);
CREATE INDEX IF NOT EXISTS idx_users_referral_code ON public.users(referral_code);
CREATE INDEX IF NOT EXISTS idx_users_created_at ON public.users(created_at DESC);

-- Verify the columns were added
SELECT column_name, data_type, column_default
FROM information_schema.columns
WHERE table_schema = 'public' 
AND table_name = 'users'
ORDER BY ordinal_position;

