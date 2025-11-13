-- ============================================================================
-- REFERRAL SYSTEM SCHEMA
-- ============================================================================
-- This schema implements a complete referral system with tracking and rewards
--
-- Features:
-- - Unique referral codes per user
-- - Track referrals and conversions
-- - Automated reward distribution
-- - Analytics for viral loop optimization
-- ============================================================================

-- Enable UUID extension if not already enabled
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================================
-- TABLE: referral_codes
-- Stores unique referral codes for each user
-- ============================================================================

CREATE TABLE IF NOT EXISTS referral_codes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    code TEXT NOT NULL UNIQUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),

    -- Constraints
    CONSTRAINT valid_code_format CHECK (code ~ '^[A-Z0-9]{6,10}$')
);

-- Index for fast lookups
CREATE INDEX IF NOT EXISTS idx_referral_codes_user_id ON referral_codes(user_id);
CREATE INDEX IF NOT EXISTS idx_referral_codes_code ON referral_codes(code);

-- ============================================================================
-- TABLE: referrals
-- Tracks who referred whom and conversion status
-- ============================================================================

CREATE TABLE IF NOT EXISTS referrals (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    referrer_user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    referred_user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
    referral_code TEXT NOT NULL REFERENCES referral_codes(code) ON DELETE CASCADE,

    -- Conversion tracking
    signup_at TIMESTAMPTZ DEFAULT NOW(),
    converted_at TIMESTAMPTZ, -- When they became paying customer
    is_converted BOOLEAN DEFAULT FALSE,

    -- Attribution
    source TEXT, -- 'app_share', 'social_media', 'direct_link', etc.
    platform TEXT, -- 'ios', 'android', 'web'

    -- Metadata
    ip_address INET,
    user_agent TEXT,

    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for analytics and lookups
CREATE INDEX IF NOT EXISTS idx_referrals_referrer ON referrals(referrer_user_id);
CREATE INDEX IF NOT EXISTS idx_referrals_referred ON referrals(referred_user_id);
CREATE INDEX IF NOT EXISTS idx_referrals_code ON referrals(referral_code);
CREATE INDEX IF NOT EXISTS idx_referrals_is_converted ON referrals(is_converted);
CREATE INDEX IF NOT EXISTS idx_referrals_signup_at ON referrals(signup_at DESC);

-- ============================================================================
-- TABLE: referral_rewards
-- Tracks rewards earned through referrals
-- ============================================================================

CREATE TABLE IF NOT EXISTS referral_rewards (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    referral_id UUID NOT NULL REFERENCES referrals(id) ON DELETE CASCADE,

    -- Reward details
    reward_type TEXT NOT NULL, -- 'free_month', 'discount', 'credits'
    reward_value INTEGER NOT NULL, -- Days of premium, discount amount, etc.
    reward_applied BOOLEAN DEFAULT FALSE,
    applied_at TIMESTAMPTZ,

    -- Expiry
    expires_at TIMESTAMPTZ,
    is_expired BOOLEAN DEFAULT FALSE,

    created_at TIMESTAMPTZ DEFAULT NOW(),

    -- Constraints
    CONSTRAINT valid_reward_type CHECK (reward_type IN ('free_month', 'discount', 'credits', 'lifetime'))
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_referral_rewards_user_id ON referral_rewards(user_id);
CREATE INDEX IF NOT EXISTS idx_referral_rewards_referral_id ON referral_rewards(referral_id);
CREATE INDEX IF NOT EXISTS idx_referral_rewards_applied ON referral_rewards(reward_applied);

-- ============================================================================
-- TABLE: referral_analytics
-- Aggregated analytics for viral loop optimization
-- ============================================================================

CREATE TABLE IF NOT EXISTS referral_analytics (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    date DATE NOT NULL,

    -- Daily metrics
    total_referrals INTEGER DEFAULT 0,
    total_conversions INTEGER DEFAULT 0,
    total_rewards_given INTEGER DEFAULT 0,

    -- By source
    app_share_referrals INTEGER DEFAULT 0,
    social_media_referrals INTEGER DEFAULT 0,
    direct_link_referrals INTEGER DEFAULT 0,

    -- Viral coefficient (k-factor)
    viral_coefficient DECIMAL(10, 4),

    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),

    -- One record per day
    UNIQUE(date)
);

CREATE INDEX IF NOT EXISTS idx_referral_analytics_date ON referral_analytics(date DESC);

-- ============================================================================
-- FUNCTIONS
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Function: generate_referral_code
-- Generates a unique 8-character referral code for a user
-- ----------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION generate_referral_code(p_user_id UUID)
RETURNS TEXT AS $$
DECLARE
    v_code TEXT;
    v_attempts INTEGER := 0;
    v_max_attempts INTEGER := 10;
BEGIN
    LOOP
        -- Generate random 8-character alphanumeric code
        v_code := UPPER(SUBSTRING(MD5(RANDOM()::TEXT || p_user_id::TEXT || CLOCK_TIMESTAMP()::TEXT) FROM 1 FOR 8));

        -- Check if code already exists
        IF NOT EXISTS (SELECT 1 FROM referral_codes WHERE code = v_code) THEN
            -- Insert the code
            INSERT INTO referral_codes (user_id, code)
            VALUES (p_user_id, v_code);

            RETURN v_code;
        END IF;

        v_attempts := v_attempts + 1;
        IF v_attempts >= v_max_attempts THEN
            RAISE EXCEPTION 'Failed to generate unique referral code after % attempts', v_max_attempts;
        END IF;
    END LOOP;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ----------------------------------------------------------------------------
-- Function: track_referral
-- Tracks a new referral when someone signs up using a referral code
-- ----------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION track_referral(
    p_referral_code TEXT,
    p_referred_user_id UUID,
    p_source TEXT DEFAULT 'direct_link',
    p_platform TEXT DEFAULT 'ios'
)
RETURNS UUID AS $$
DECLARE
    v_referrer_user_id UUID;
    v_referral_id UUID;
BEGIN
    -- Get referrer user ID from code
    SELECT user_id INTO v_referrer_user_id
    FROM referral_codes
    WHERE code = p_referral_code;

    IF v_referrer_user_id IS NULL THEN
        RAISE EXCEPTION 'Invalid referral code: %', p_referral_code;
    END IF;

    -- Don't allow self-referrals
    IF v_referrer_user_id = p_referred_user_id THEN
        RAISE EXCEPTION 'Cannot refer yourself';
    END IF;

    -- Create referral record
    INSERT INTO referrals (referrer_user_id, referred_user_id, referral_code, source, platform)
    VALUES (v_referrer_user_id, p_referred_user_id, p_referral_code, p_source, p_platform)
    RETURNING id INTO v_referral_id;

    RETURN v_referral_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ----------------------------------------------------------------------------
-- Function: mark_referral_converted
-- Marks a referral as converted and grants rewards to both users
-- ----------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION mark_referral_converted(p_referral_id UUID)
RETURNS VOID AS $$
DECLARE
    v_referrer_user_id UUID;
    v_referred_user_id UUID;
    v_reward_days INTEGER := 30; -- 1 month free
BEGIN
    -- Get user IDs
    SELECT referrer_user_id, referred_user_id
    INTO v_referrer_user_id, v_referred_user_id
    FROM referrals
    WHERE id = p_referral_id AND is_converted = FALSE;

    IF v_referrer_user_id IS NULL THEN
        RETURN; -- Already converted or doesn't exist
    END IF;

    -- Mark referral as converted
    UPDATE referrals
    SET is_converted = TRUE,
        converted_at = NOW()
    WHERE id = p_referral_id;

    -- Grant reward to referrer (1 month free)
    INSERT INTO referral_rewards (user_id, referral_id, reward_type, reward_value, expires_at)
    VALUES (v_referrer_user_id, p_referral_id, 'free_month', v_reward_days, NOW() + INTERVAL '1 year');

    -- Grant reward to referred user (1 month free)
    INSERT INTO referral_rewards (user_id, referral_id, reward_type, reward_value, expires_at)
    VALUES (v_referred_user_id, p_referral_id, 'free_month', v_reward_days, NOW() + INTERVAL '1 year');

    -- Update analytics
    INSERT INTO referral_analytics (date, total_conversions)
    VALUES (CURRENT_DATE, 1)
    ON CONFLICT (date) DO UPDATE
    SET total_conversions = referral_analytics.total_conversions + 1,
        updated_at = NOW();
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ----------------------------------------------------------------------------
-- Function: get_referral_stats
-- Gets referral statistics for a user
-- ----------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION get_referral_stats(p_user_id UUID)
RETURNS JSON AS $$
DECLARE
    v_result JSON;
BEGIN
    SELECT json_build_object(
        'referral_code', (SELECT code FROM referral_codes WHERE user_id = p_user_id),
        'total_referrals', COUNT(*),
        'converted_referrals', COUNT(*) FILTER (WHERE is_converted = TRUE),
        'pending_referrals', COUNT(*) FILTER (WHERE is_converted = FALSE),
        'total_rewards', (
            SELECT COUNT(*)
            FROM referral_rewards
            WHERE user_id = p_user_id AND reward_applied = FALSE
        ),
        'pending_reward_days', (
            SELECT COALESCE(SUM(reward_value), 0)
            FROM referral_rewards
            WHERE user_id = p_user_id AND reward_applied = FALSE AND reward_type = 'free_month'
        )
    )
    INTO v_result
    FROM referrals
    WHERE referrer_user_id = p_user_id;

    RETURN v_result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ----------------------------------------------------------------------------
-- Function: apply_referral_reward
-- Applies a pending referral reward to extend user's subscription
-- ----------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION apply_referral_reward(p_reward_id UUID)
RETURNS VOID AS $$
BEGIN
    UPDATE referral_rewards
    SET reward_applied = TRUE,
        applied_at = NOW()
    WHERE id = p_reward_id AND reward_applied = FALSE;

    -- Note: Actual subscription extension should be handled by RevenueCat
    -- This just marks the reward as applied
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================================================

-- Enable RLS on all tables
ALTER TABLE referral_codes ENABLE ROW LEVEL SECURITY;
ALTER TABLE referrals ENABLE ROW LEVEL SECURITY;
ALTER TABLE referral_rewards ENABLE ROW LEVEL SECURITY;
ALTER TABLE referral_analytics ENABLE ROW LEVEL SECURITY;

-- Policies for referral_codes
CREATE POLICY "Users can view own referral code"
    ON referral_codes FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own referral code"
    ON referral_codes FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- Policies for referrals
CREATE POLICY "Users can view referrals they made"
    ON referrals FOR SELECT
    USING (auth.uid() = referrer_user_id);

CREATE POLICY "Users can view referrals they were referred by"
    ON referrals FOR SELECT
    USING (auth.uid() = referred_user_id);

-- Policies for referral_rewards
CREATE POLICY "Users can view own rewards"
    ON referral_rewards FOR SELECT
    USING (auth.uid() = user_id);

-- Policies for referral_analytics (read-only for authenticated users)
CREATE POLICY "Authenticated users can view analytics"
    ON referral_analytics FOR SELECT
    TO authenticated
    USING (true);

-- ============================================================================
-- TRIGGERS
-- ============================================================================

-- Auto-generate referral code when user signs up
CREATE OR REPLACE FUNCTION auto_generate_referral_code()
RETURNS TRIGGER AS $$
BEGIN
    PERFORM generate_referral_code(NEW.id);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW
    EXECUTE FUNCTION auto_generate_referral_code();

-- Update referral_analytics when new referral is created
CREATE OR REPLACE FUNCTION update_referral_analytics()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO referral_analytics (date, total_referrals)
    VALUES (CURRENT_DATE, 1)
    ON CONFLICT (date) DO UPDATE
    SET total_referrals = referral_analytics.total_referrals + 1,
        updated_at = NOW();

    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_referral_created
    AFTER INSERT ON referrals
    FOR EACH ROW
    EXECUTE FUNCTION update_referral_analytics();

-- ============================================================================
-- INITIAL DATA / TESTING
-- ============================================================================

-- No initial data needed - referral codes are auto-generated on user creation

-- ============================================================================
-- VERIFICATION QUERIES
-- ============================================================================

-- Uncomment to verify schema creation:

-- SELECT table_name FROM information_schema.tables WHERE table_schema = 'public' AND table_name LIKE 'referral%';
-- SELECT * FROM referral_codes LIMIT 5;
-- SELECT * FROM referrals LIMIT 5;
-- SELECT * FROM referral_rewards LIMIT 5;
-- SELECT * FROM referral_analytics ORDER BY date DESC LIMIT 30;

-- ============================================================================
-- END OF SCHEMA
-- ============================================================================
