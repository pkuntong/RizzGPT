-- RizzGPT Supabase Database Schema
-- Production Database Setup
-- Created: 2025-10-13

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================================
-- USERS TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email TEXT UNIQUE NOT NULL,
    full_name TEXT,
    age INTEGER CHECK (age >= 18 AND age <= 100),
    dating_goals TEXT[] DEFAULT '{}',
    subscription_status TEXT DEFAULT 'free' CHECK (subscription_status IN ('free', 'premium_monthly', 'premium_yearly', 'lifetime')),
    subscription_expires_at TIMESTAMPTZ,
    trial_ends_at TIMESTAMPTZ,
    is_trial_used BOOLEAN DEFAULT false,
    total_ai_requests INTEGER DEFAULT 0,
    daily_ai_requests INTEGER DEFAULT 0,
    last_request_date DATE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    last_seen_at TIMESTAMPTZ DEFAULT NOW(),
    -- User preferences
    preferred_tone TEXT DEFAULT 'sincere',
    notification_enabled BOOLEAN DEFAULT true,
    dark_mode_enabled BOOLEAN DEFAULT false,
    -- Onboarding status
    onboarding_completed BOOLEAN DEFAULT false,
    onboarding_step INTEGER DEFAULT 0,
    -- Analytics
    referral_code TEXT UNIQUE,
    referred_by UUID REFERENCES public.users(id),
    referral_count INTEGER DEFAULT 0
);

-- Indexes for users table
CREATE INDEX idx_users_email ON public.users(email);
CREATE INDEX idx_users_subscription_status ON public.users(subscription_status);
CREATE INDEX idx_users_referral_code ON public.users(referral_code);
CREATE INDEX idx_users_created_at ON public.users(created_at DESC);

-- ============================================================================
-- PROFILES TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID UNIQUE NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    bio TEXT,
    bio_length INTEGER,
    photos_data JSONB DEFAULT '[]', -- Array of {url, order, score}
    photo_count INTEGER DEFAULT 0,
    profile_score DECIMAL(3,1) CHECK (profile_score >= 0 AND profile_score <= 10),
    last_analyzed_at TIMESTAMPTZ,
    improvement_suggestions JSONB DEFAULT '[]',
    -- Profile stats
    views_count INTEGER DEFAULT 0,
    optimization_count INTEGER DEFAULT 0,
    -- Metadata
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for profiles table
CREATE INDEX idx_profiles_user_id ON public.profiles(user_id);
CREATE INDEX idx_profiles_score ON public.profiles(profile_score DESC);

-- ============================================================================
-- CONVERSATIONS TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.conversations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    match_name TEXT NOT NULL,
    match_interests TEXT,
    context TEXT, -- 'tinder', 'bumble', 'hinge', etc.
    attention_grabber TEXT, -- 'photo', 'bio', 'interest', etc.
    status TEXT DEFAULT 'active' CHECK (status IN ('active', 'archived', 'success')),
    -- Conversation metadata
    messages_count INTEGER DEFAULT 0,
    last_message_at TIMESTAMPTZ,
    success_outcome TEXT, -- 'got_reply', 'got_date', 'got_number', etc.
    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for conversations table
CREATE INDEX idx_conversations_user_id ON public.conversations(user_id);
CREATE INDEX idx_conversations_status ON public.conversations(status);
CREATE INDEX idx_conversations_created_at ON public.conversations(created_at DESC);

-- ============================================================================
-- CONVERSATION STARTERS TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.conversation_starters (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    conversation_id UUID REFERENCES public.conversations(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    opener_text TEXT NOT NULL,
    explanation TEXT,
    category TEXT NOT NULL, -- 'photo', 'bio', 'interest', etc.
    success_rate DECIMAL(4,3) CHECK (success_rate >= 0 AND success_rate <= 1),
    is_favorite BOOLEAN DEFAULT false,
    used_count INTEGER DEFAULT 0,
    was_successful BOOLEAN,
    -- AI metadata
    ai_model TEXT,
    generation_time_ms INTEGER,
    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW(),
    last_used_at TIMESTAMPTZ
);

-- Indexes for conversation_starters table
CREATE INDEX idx_starters_user_id ON public.conversation_starters(user_id);
CREATE INDEX idx_starters_conversation_id ON public.conversation_starters(conversation_id);
CREATE INDEX idx_starters_is_favorite ON public.conversation_starters(is_favorite) WHERE is_favorite = true;
CREATE INDEX idx_starters_category ON public.conversation_starters(category);

-- ============================================================================
-- CHAT RESPONSES TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.chat_responses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    conversation_id UUID REFERENCES public.conversations(id) ON DELETE SET NULL,
    original_message TEXT NOT NULL,
    conversation_context TEXT, -- Full conversation history
    ai_suggestions JSONB NOT NULL, -- Array of {text, tone, success_probability}
    chosen_response TEXT,
    chosen_index INTEGER,
    tone TEXT NOT NULL, -- 'flirty', 'funny', 'sincere', 'thoughtful'
    context TEXT NOT NULL, -- 'first_message', 'ongoing', 'comeback', 'asking_out'
    was_successful BOOLEAN,
    user_feedback INTEGER CHECK (user_feedback >= 1 AND user_feedback <= 5),
    -- AI metadata
    ai_model TEXT,
    generation_time_ms INTEGER,
    tokens_used INTEGER,
    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW(),
    response_sent_at TIMESTAMPTZ
);

-- Indexes for chat_responses table
CREATE INDEX idx_chat_responses_user_id ON public.chat_responses(user_id);
CREATE INDEX idx_chat_responses_conversation_id ON public.chat_responses(conversation_id);
CREATE INDEX idx_chat_responses_tone ON public.chat_responses(tone);
CREATE INDEX idx_chat_responses_context ON public.chat_responses(context);
CREATE INDEX idx_chat_responses_created_at ON public.chat_responses(created_at DESC);

-- ============================================================================
-- DATING STRATEGIES TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.dating_strategies (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID UNIQUE NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    experience_level TEXT NOT NULL,
    challenges TEXT[],
    goals TEXT[],
    -- Strategy data
    weekly_goals JSONB DEFAULT '[]', -- Array of {title, description, target, progress}
    action_items JSONB DEFAULT '[]',
    achievements JSONB DEFAULT '[]', -- Array of {id, title, unlocked, unlocked_at}
    -- Progress tracking
    assessment_completed BOOLEAN DEFAULT false,
    assessment_score INTEGER,
    last_assessment_at TIMESTAMPTZ,
    progress_percentage INTEGER DEFAULT 0,
    success_score INTEGER DEFAULT 0,
    -- Timestamps
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for dating_strategies table
CREATE INDEX idx_strategies_user_id ON public.dating_strategies(user_id);
CREATE INDEX idx_strategies_assessment ON public.dating_strategies(assessment_completed);

-- ============================================================================
-- SUCCESS METRICS TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.success_metrics (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    metric_type TEXT NOT NULL, -- 'match', 'reply', 'date', 'profile_view', etc.
    metric_value INTEGER DEFAULT 1,
    -- Time periods
    date DATE NOT NULL DEFAULT CURRENT_DATE,
    week INTEGER,
    month INTEGER,
    year INTEGER,
    -- Metadata
    source TEXT, -- Which app/platform
    context JSONB, -- Additional data
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for success_metrics table
CREATE INDEX idx_metrics_user_id ON public.success_metrics(user_id);
CREATE INDEX idx_metrics_type ON public.success_metrics(metric_type);
CREATE INDEX idx_metrics_date ON public.success_metrics(date DESC);
CREATE INDEX idx_metrics_user_date ON public.success_metrics(user_id, date DESC);

-- ============================================================================
-- APP USAGE TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.app_usage (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    session_id UUID NOT NULL,
    feature_used TEXT NOT NULL, -- 'conversation_starter', 'profile_optimizer', etc.
    action TEXT, -- 'generate', 'save', 'share', etc.
    session_duration INTEGER, -- in seconds
    device_type TEXT,
    app_version TEXT,
    -- Timestamps
    timestamp TIMESTAMPTZ DEFAULT NOW(),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for app_usage table
CREATE INDEX idx_usage_user_id ON public.app_usage(user_id);
CREATE INDEX idx_usage_feature ON public.app_usage(feature_used);
CREATE INDEX idx_usage_timestamp ON public.app_usage(timestamp DESC);
CREATE INDEX idx_usage_session ON public.app_usage(session_id);

-- ============================================================================
-- FEEDBACK TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.feedback (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
    feedback_type TEXT NOT NULL, -- 'bug', 'feature_request', 'general'
    rating INTEGER CHECK (rating >= 1 AND rating <= 5),
    title TEXT,
    description TEXT NOT NULL,
    screenshot_url TEXT,
    status TEXT DEFAULT 'new' CHECK (status IN ('new', 'reviewing', 'planned', 'resolved', 'wont_fix')),
    device_info JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    resolved_at TIMESTAMPTZ
);

-- Indexes for feedback table
CREATE INDEX idx_feedback_user_id ON public.feedback(user_id);
CREATE INDEX idx_feedback_status ON public.feedback(status);
CREATE INDEX idx_feedback_created_at ON public.feedback(created_at DESC);

-- ============================================================================
-- REFERRALS TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.referrals (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    referrer_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    referred_user_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
    referral_code TEXT NOT NULL,
    status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'completed', 'rewarded')),
    reward_type TEXT, -- 'free_month', 'discount', etc.
    reward_applied BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    completed_at TIMESTAMPTZ
);

-- Indexes for referrals table
CREATE INDEX idx_referrals_referrer ON public.referrals(referrer_id);
CREATE INDEX idx_referrals_code ON public.referrals(referral_code);
CREATE INDEX idx_referrals_status ON public.referrals(status);

-- ============================================================================
-- SUBSCRIPTION EVENTS TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.subscription_events (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    event_type TEXT NOT NULL, -- 'trial_started', 'subscribed', 'renewed', 'cancelled', 'expired'
    subscription_type TEXT,
    transaction_id TEXT,
    receipt_data TEXT,
    expires_at TIMESTAMPTZ,
    is_trial BOOLEAN DEFAULT false,
    price_usd DECIMAL(10,2),
    promo_code_id UUID REFERENCES public.promo_codes(id),
    discount_applied DECIMAL(10,2),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for subscription_events table
CREATE INDEX idx_subscription_events_user_id ON public.subscription_events(user_id);
CREATE INDEX idx_subscription_events_type ON public.subscription_events(event_type);
CREATE INDEX idx_subscription_events_created_at ON public.subscription_events(created_at DESC);

-- ============================================================================
-- PROMO CODES TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.promo_codes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    code TEXT UNIQUE NOT NULL,
    description TEXT, -- 'Family discount', 'Friend special', etc.
    discount_type TEXT NOT NULL CHECK (discount_type IN ('percentage', 'fixed_amount', 'free_period')),
    discount_value DECIMAL(10,2) NOT NULL, -- 50 for 50%, or dollar amount, or number of days
    max_uses INTEGER, -- NULL means unlimited
    current_uses INTEGER DEFAULT 0,
    valid_from TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    valid_until TIMESTAMPTZ NOT NULL,
    applicable_products TEXT[], -- ['premium_monthly', 'premium_yearly'] or NULL for all
    status TEXT DEFAULT 'active' CHECK (status IN ('active', 'inactive', 'expired')),
    created_by TEXT, -- Admin identifier
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for promo_codes table
CREATE INDEX idx_promo_codes_code ON public.promo_codes(code);
CREATE INDEX idx_promo_codes_status ON public.promo_codes(status);
CREATE INDEX idx_promo_codes_valid_dates ON public.promo_codes(valid_from, valid_until);

-- ============================================================================
-- PROMO CODE REDEMPTIONS TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.promo_code_redemptions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    promo_code_id UUID NOT NULL REFERENCES public.promo_codes(id) ON DELETE CASCADE,
    subscription_event_id UUID REFERENCES public.subscription_events(id),
    discount_amount DECIMAL(10,2) NOT NULL,
    original_price DECIMAL(10,2),
    final_price DECIMAL(10,2),
    product_type TEXT, -- 'premium_monthly', 'premium_yearly'
    redeemed_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for promo_code_redemptions table
CREATE INDEX idx_promo_redemptions_user_id ON public.promo_code_redemptions(user_id);
CREATE INDEX idx_promo_redemptions_promo_code_id ON public.promo_code_redemptions(promo_code_id);
CREATE INDEX idx_promo_redemptions_redeemed_at ON public.promo_code_redemptions(redeemed_at DESC);

-- ============================================================================
-- TRIGGERS FOR UPDATED_AT
-- ============================================================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply triggers to relevant tables
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON public.users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_profiles_updated_at BEFORE UPDATE ON public.profiles
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_conversations_updated_at BEFORE UPDATE ON public.conversations
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_strategies_updated_at BEFORE UPDATE ON public.dating_strategies
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_promo_codes_updated_at BEFORE UPDATE ON public.promo_codes
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- TRIGGER FOR COMPLETE ACCOUNT DELETION
-- ============================================================================

-- Grant permission for trigger function to delete from auth.users
GRANT DELETE ON auth.users TO postgres;

-- Function to delete auth.user when public.users row is deleted
CREATE OR REPLACE FUNCTION delete_auth_user()
RETURNS TRIGGER
SECURITY DEFINER
SET search_path = public
LANGUAGE plpgsql
AS $$
BEGIN
    -- Delete the corresponding auth.users record
    -- This requires SECURITY DEFINER to bypass RLS on auth.users
    DELETE FROM auth.users WHERE id = OLD.id;

    RETURN OLD;
END;
$$;

-- Drop existing trigger if it exists
DROP TRIGGER IF EXISTS delete_auth_user_trigger ON public.users;

-- Create trigger to fire AFTER a user is deleted from public.users
CREATE TRIGGER delete_auth_user_trigger
    AFTER DELETE ON public.users
    FOR EACH ROW
    EXECUTE FUNCTION delete_auth_user();

-- ============================================================================
-- FUNCTION: Generate unique referral code
-- ============================================================================
CREATE OR REPLACE FUNCTION generate_referral_code()
RETURNS TEXT AS $$
DECLARE
    code TEXT;
    exists BOOLEAN;
BEGIN
    LOOP
        code := upper(substring(md5(random()::text) from 1 for 8));
        SELECT EXISTS(SELECT 1 FROM public.users WHERE referral_code = code) INTO exists;
        EXIT WHEN NOT exists;
    END LOOP;
    RETURN code;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- FUNCTION: Reset daily AI request counter
-- ============================================================================
CREATE OR REPLACE FUNCTION reset_daily_ai_requests()
RETURNS void AS $$
BEGIN
    UPDATE public.users
    SET daily_ai_requests = 0
    WHERE last_request_date < CURRENT_DATE;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- FUNCTION: Check AI request limit
-- ============================================================================
CREATE OR REPLACE FUNCTION can_make_ai_request(user_uuid UUID)
RETURNS BOOLEAN AS $$
DECLARE
    user_record RECORD;
    daily_limit INTEGER;
BEGIN
    SELECT * INTO user_record FROM public.users WHERE id = user_uuid;

    -- Premium users have unlimited requests
    IF user_record.subscription_status IN ('premium_monthly', 'premium_yearly', 'lifetime') THEN
        RETURN TRUE;
    END IF;

    -- Free users have 3 requests per day
    daily_limit := 3;

    -- Reset counter if it's a new day
    IF user_record.last_request_date < CURRENT_DATE THEN
        UPDATE public.users
        SET daily_ai_requests = 0, last_request_date = CURRENT_DATE
        WHERE id = user_uuid;
        RETURN TRUE;
    END IF;

    RETURN user_record.daily_ai_requests < daily_limit;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- FUNCTION: Increment AI request counter
-- ============================================================================
CREATE OR REPLACE FUNCTION increment_ai_requests(user_uuid UUID)
RETURNS void AS $$
BEGIN
    UPDATE public.users
    SET
        daily_ai_requests = daily_ai_requests + 1,
        total_ai_requests = total_ai_requests + 1,
        last_request_date = CURRENT_DATE
    WHERE id = user_uuid;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- FUNCTION: Calculate profile score
-- ============================================================================
CREATE OR REPLACE FUNCTION calculate_profile_score(profile_uuid UUID)
RETURNS DECIMAL AS $$
DECLARE
    profile_record RECORD;
    score DECIMAL := 0;
BEGIN
    SELECT * INTO profile_record FROM public.profiles WHERE id = profile_uuid;

    -- Photo score (0-4 points)
    IF profile_record.photo_count >= 6 THEN
        score := score + 4;
    ELSIF profile_record.photo_count >= 4 THEN
        score := score + 3;
    ELSIF profile_record.photo_count >= 2 THEN
        score := score + 2;
    ELSIF profile_record.photo_count = 1 THEN
        score := score + 1;
    END IF;

    -- Bio score (0-3 points)
    IF profile_record.bio_length >= 200 THEN
        score := score + 3;
    ELSIF profile_record.bio_length >= 100 THEN
        score := score + 2;
    ELSIF profile_record.bio_length >= 50 THEN
        score := score + 1;
    END IF;

    -- Base score (3 points)
    score := score + 3;

    RETURN score;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- FUNCTION: Track success metric
-- ============================================================================
CREATE OR REPLACE FUNCTION track_success_metric(
    user_uuid UUID,
    metric_type_param TEXT,
    metric_value_param INTEGER DEFAULT 1,
    source_param TEXT DEFAULT NULL,
    context_param JSONB DEFAULT NULL
)
RETURNS UUID AS $$
DECLARE
    metric_id UUID;
BEGIN
    INSERT INTO public.success_metrics (
        user_id,
        metric_type,
        metric_value,
        date,
        week,
        month,
        year,
        source,
        context
    ) VALUES (
        user_uuid,
        metric_type_param,
        metric_value_param,
        CURRENT_DATE,
        EXTRACT(WEEK FROM CURRENT_DATE),
        EXTRACT(MONTH FROM CURRENT_DATE),
        EXTRACT(YEAR FROM CURRENT_DATE),
        source_param,
        context_param
    ) RETURNING id INTO metric_id;

    RETURN metric_id;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- FUNCTION: Get user stats
-- ============================================================================
CREATE OR REPLACE FUNCTION get_user_stats(user_uuid UUID)
RETURNS JSONB AS $$
DECLARE
    stats JSONB;
BEGIN
    SELECT jsonb_build_object(
        'total_conversations', (SELECT COUNT(*) FROM public.conversations WHERE user_id = user_uuid),
        'favorite_starters', (SELECT COUNT(*) FROM public.conversation_starters WHERE user_id = user_uuid AND is_favorite = true),
        'total_ai_requests', (SELECT total_ai_requests FROM public.users WHERE id = user_uuid),
        'profile_score', (SELECT profile_score FROM public.profiles WHERE user_id = user_uuid),
        'success_count', (SELECT COUNT(*) FROM public.success_metrics WHERE user_id = user_uuid AND metric_type IN ('reply', 'date')),
        'streak_days', 0 -- TODO: Calculate streak
    ) INTO stats;

    RETURN stats;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- FUNCTION: Validate promo code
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
    result JSONB;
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

    -- Check if user has already used this code (one use per user)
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
-- FUNCTION: Apply promo code discount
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
        -- For free period, full discount (handled specially in app logic)
        discount_amount := original_price_param;
        final_price := 0;
    ELSE
        discount_amount := 0;
        final_price := original_price_param;
    END IF;

    -- Ensure final price is not negative
    final_price := GREATEST(final_price, 0);

    RETURN jsonb_build_object(
        'discount_amount', discount_amount,
        'final_price', final_price,
        'original_price', original_price_param
    );
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- FUNCTION: Redeem promo code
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
-- COMMENTS
-- ============================================================================

COMMENT ON TABLE public.users IS 'Main user accounts with authentication and subscription info';
COMMENT ON TABLE public.profiles IS 'User dating profiles with photos and optimization data';
COMMENT ON TABLE public.conversations IS 'Dating app conversations being managed';
COMMENT ON TABLE public.conversation_starters IS 'AI-generated conversation openers';
COMMENT ON TABLE public.chat_responses IS 'AI-generated response suggestions';
COMMENT ON TABLE public.dating_strategies IS 'Personalized dating strategies and goals';
COMMENT ON TABLE public.success_metrics IS 'User success tracking (matches, dates, etc)';
COMMENT ON TABLE public.app_usage IS 'App usage analytics and feature tracking';
COMMENT ON TABLE public.feedback IS 'User feedback and bug reports';
COMMENT ON TABLE public.referrals IS 'Referral program tracking';
COMMENT ON TABLE public.subscription_events IS 'Subscription lifecycle event log';
COMMENT ON TABLE public.promo_codes IS 'Promotional discount codes for subscriptions';
COMMENT ON TABLE public.promo_code_redemptions IS 'Tracking of promo code usage by users';
