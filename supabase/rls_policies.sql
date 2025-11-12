-- RizzGPT Row Level Security (RLS) Policies
-- Ensures users can only access their own data
-- Created: 2025-10-13

-- ============================================================================
-- ENABLE RLS ON ALL TABLES
-- ============================================================================

ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.conversation_starters ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chat_responses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.dating_strategies ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.success_metrics ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.app_usage ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.feedback ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.referrals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.subscription_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.promo_codes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.promo_code_redemptions ENABLE ROW LEVEL SECURITY;

-- ============================================================================
-- USERS TABLE POLICIES
-- ============================================================================

-- Users can view their own profile
CREATE POLICY "Users can view own profile"
    ON public.users FOR SELECT
    USING (auth.uid() = id);

-- Users can insert their own profile (during sign up)
CREATE POLICY "Users can insert own profile"
    ON public.users FOR INSERT
    WITH CHECK (auth.uid() = id);

-- Users can update their own profile
CREATE POLICY "Users can update own profile"
    ON public.users FOR UPDATE
    USING (auth.uid() = id);

-- Users can delete their own account
CREATE POLICY "Users can delete own account"
    ON public.users FOR DELETE
    USING (auth.uid() = id);

-- Allow public to view user by referral code (for referral system)
CREATE POLICY "Anyone can view user by referral code"
    ON public.users FOR SELECT
    USING (referral_code IS NOT NULL);

-- Service role can do everything (for server-side operations)
CREATE POLICY "Service role has full access to users"
    ON public.users
    USING (auth.jwt()->>'role' = 'service_role');

-- ============================================================================
-- PROFILES TABLE POLICIES
-- ============================================================================

-- Users can view their own profile
CREATE POLICY "Users can view own profile data"
    ON public.profiles FOR SELECT
    USING (auth.uid() = user_id);

-- Users can insert their own profile
CREATE POLICY "Users can create own profile"
    ON public.profiles FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- Users can update their own profile
CREATE POLICY "Users can update own profile data"
    ON public.profiles FOR UPDATE
    USING (auth.uid() = user_id);

-- Users can delete their own profile
CREATE POLICY "Users can delete own profile"
    ON public.profiles FOR DELETE
    USING (auth.uid() = user_id);

-- ============================================================================
-- CONVERSATIONS TABLE POLICIES
-- ============================================================================

-- Users can view their own conversations
CREATE POLICY "Users can view own conversations"
    ON public.conversations FOR SELECT
    USING (auth.uid() = user_id);

-- Users can create their own conversations
CREATE POLICY "Users can create own conversations"
    ON public.conversations FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- Users can update their own conversations
CREATE POLICY "Users can update own conversations"
    ON public.conversations FOR UPDATE
    USING (auth.uid() = user_id);

-- Users can delete their own conversations
CREATE POLICY "Users can delete own conversations"
    ON public.conversations FOR DELETE
    USING (auth.uid() = user_id);

-- ============================================================================
-- CONVERSATION STARTERS TABLE POLICIES
-- ============================================================================

-- Users can view their own starters
CREATE POLICY "Users can view own starters"
    ON public.conversation_starters FOR SELECT
    USING (auth.uid() = user_id);

-- Users can create their own starters
CREATE POLICY "Users can create own starters"
    ON public.conversation_starters FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- Users can update their own starters
CREATE POLICY "Users can update own starters"
    ON public.conversation_starters FOR UPDATE
    USING (auth.uid() = user_id);

-- Users can delete their own starters
CREATE POLICY "Users can delete own starters"
    ON public.conversation_starters FOR DELETE
    USING (auth.uid() = user_id);

-- ============================================================================
-- CHAT RESPONSES TABLE POLICIES
-- ============================================================================

-- Users can view their own responses
CREATE POLICY "Users can view own chat responses"
    ON public.chat_responses FOR SELECT
    USING (auth.uid() = user_id);

-- Users can create their own responses
CREATE POLICY "Users can create own chat responses"
    ON public.chat_responses FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- Users can update their own responses
CREATE POLICY "Users can update own chat responses"
    ON public.chat_responses FOR UPDATE
    USING (auth.uid() = user_id);

-- Users can delete their own responses
CREATE POLICY "Users can delete own chat responses"
    ON public.chat_responses FOR DELETE
    USING (auth.uid() = user_id);

-- ============================================================================
-- DATING STRATEGIES TABLE POLICIES
-- ============================================================================

-- Users can view their own strategy
CREATE POLICY "Users can view own dating strategy"
    ON public.dating_strategies FOR SELECT
    USING (auth.uid() = user_id);

-- Users can create their own strategy
CREATE POLICY "Users can create own dating strategy"
    ON public.dating_strategies FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- Users can update their own strategy
CREATE POLICY "Users can update own dating strategy"
    ON public.dating_strategies FOR UPDATE
    USING (auth.uid() = user_id);

-- Users can delete their own strategy
CREATE POLICY "Users can delete own dating strategy"
    ON public.dating_strategies FOR DELETE
    USING (auth.uid() = user_id);

-- ============================================================================
-- SUCCESS METRICS TABLE POLICIES
-- ============================================================================

-- Users can view their own metrics
CREATE POLICY "Users can view own success metrics"
    ON public.success_metrics FOR SELECT
    USING (auth.uid() = user_id);

-- Users can create their own metrics
CREATE POLICY "Users can create own success metrics"
    ON public.success_metrics FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- Users can update their own metrics (rarely needed)
CREATE POLICY "Users can update own success metrics"
    ON public.success_metrics FOR UPDATE
    USING (auth.uid() = user_id);

-- ============================================================================
-- APP USAGE TABLE POLICIES
-- ============================================================================

-- Users can view their own usage data
CREATE POLICY "Users can view own app usage"
    ON public.app_usage FOR SELECT
    USING (auth.uid() = user_id);

-- Users can create their own usage events
CREATE POLICY "Users can create own app usage"
    ON public.app_usage FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- Service role can view all usage (for analytics)
CREATE POLICY "Service role has full access to usage"
    ON public.app_usage
    USING (auth.jwt()->>'role' = 'service_role');

-- ============================================================================
-- FEEDBACK TABLE POLICIES
-- ============================================================================

-- Users can view their own feedback
CREATE POLICY "Users can view own feedback"
    ON public.feedback FOR SELECT
    USING (auth.uid() = user_id);

-- Anyone authenticated can create feedback
CREATE POLICY "Authenticated users can create feedback"
    ON public.feedback FOR INSERT
    WITH CHECK (auth.uid() IS NOT NULL);

-- Users can update their own feedback (if not yet reviewed)
CREATE POLICY "Users can update own feedback"
    ON public.feedback FOR UPDATE
    USING (auth.uid() = user_id AND status = 'new');

-- ============================================================================
-- REFERRALS TABLE POLICIES
-- ============================================================================

-- Users can view their own referrals
CREATE POLICY "Users can view own referrals"
    ON public.referrals FOR SELECT
    USING (auth.uid() = referrer_id OR auth.uid() = referred_user_id);

-- Users can create referrals
CREATE POLICY "Users can create referrals"
    ON public.referrals FOR INSERT
    WITH CHECK (auth.uid() = referrer_id);

-- Service role can update referrals (for completion tracking)
CREATE POLICY "Service role can update referrals"
    ON public.referrals FOR UPDATE
    USING (auth.jwt()->>'role' = 'service_role');

-- ============================================================================
-- SUBSCRIPTION EVENTS TABLE POLICIES
-- ============================================================================

-- Users can view their own subscription events
CREATE POLICY "Users can view own subscription events"
    ON public.subscription_events FOR SELECT
    USING (auth.uid() = user_id);

-- Service role can create subscription events (from webhooks)
CREATE POLICY "Service role can create subscription events"
    ON public.subscription_events FOR INSERT
    WITH CHECK (auth.jwt()->>'role' = 'service_role');

-- Service role can update subscription events
CREATE POLICY "Service role can update subscription events"
    ON public.subscription_events FOR UPDATE
    USING (auth.jwt()->>'role' = 'service_role');

-- ============================================================================
-- PROMO CODES TABLE POLICIES
-- ============================================================================

-- Anyone authenticated can view active promo codes (for validation)
CREATE POLICY "Authenticated users can view active promo codes"
    ON public.promo_codes FOR SELECT
    USING (auth.uid() IS NOT NULL AND status = 'active');

-- Service role can create promo codes (admin function)
CREATE POLICY "Service role can create promo codes"
    ON public.promo_codes FOR INSERT
    WITH CHECK (auth.jwt()->>'role' = 'service_role');

-- Service role can update promo codes (admin function)
CREATE POLICY "Service role can update promo codes"
    ON public.promo_codes FOR UPDATE
    USING (auth.jwt()->>'role' = 'service_role');

-- Service role can delete promo codes (admin function)
CREATE POLICY "Service role can delete promo codes"
    ON public.promo_codes FOR DELETE
    USING (auth.jwt()->>'role' = 'service_role');

-- ============================================================================
-- PROMO CODE REDEMPTIONS TABLE POLICIES
-- ============================================================================

-- Users can view their own redemptions
CREATE POLICY "Users can view own promo redemptions"
    ON public.promo_code_redemptions FOR SELECT
    USING (auth.uid() = user_id);

-- Service role can create redemptions (during purchase flow)
CREATE POLICY "Service role can create promo redemptions"
    ON public.promo_code_redemptions FOR INSERT
    WITH CHECK (auth.jwt()->>'role' = 'service_role');

-- Service role can view all redemptions (for analytics)
CREATE POLICY "Service role can view all promo redemptions"
    ON public.promo_code_redemptions FOR SELECT
    USING (auth.jwt()->>'role' = 'service_role');

-- ============================================================================
-- HELPER FUNCTIONS FOR RLS
-- ============================================================================

-- Function to check if user is premium
CREATE OR REPLACE FUNCTION is_premium_user()
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM public.users
        WHERE id = auth.uid()
        AND subscription_status IN ('premium_monthly', 'premium_yearly', 'lifetime')
        AND (subscription_expires_at IS NULL OR subscription_expires_at > NOW())
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to check if user is within trial period
CREATE OR REPLACE FUNCTION is_trial_active()
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM public.users
        WHERE id = auth.uid()
        AND trial_ends_at IS NOT NULL
        AND trial_ends_at > NOW()
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get user's current subscription tier
CREATE OR REPLACE FUNCTION get_user_subscription_tier()
RETURNS TEXT AS $$
DECLARE
    tier TEXT;
BEGIN
    SELECT subscription_status INTO tier
    FROM public.users
    WHERE id = auth.uid();

    RETURN tier;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================================
-- POLICIES FOR PREMIUM FEATURE GATING
-- ============================================================================

-- Example: Limit non-premium users to X favorites
CREATE OR REPLACE FUNCTION can_add_favorite()
RETURNS BOOLEAN AS $$
DECLARE
    favorite_count INTEGER;
    is_premium BOOLEAN;
BEGIN
    SELECT is_premium_user() INTO is_premium;

    IF is_premium OR is_trial_active() THEN
        RETURN TRUE;
    END IF;

    -- Free users limited to 10 favorites
    SELECT COUNT(*) INTO favorite_count
    FROM public.conversation_starters
    WHERE user_id = auth.uid() AND is_favorite = true;

    RETURN favorite_count < 10;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================================
-- GDPR COMPLIANCE FUNCTIONS
-- ============================================================================

-- Function to export all user data (GDPR compliance)
CREATE OR REPLACE FUNCTION export_user_data(user_uuid UUID)
RETURNS JSONB AS $$
DECLARE
    user_data JSONB;
BEGIN
    -- Only allow users to export their own data
    IF auth.uid() != user_uuid THEN
        RAISE EXCEPTION 'Unauthorized';
    END IF;

    SELECT jsonb_build_object(
        'user', (SELECT row_to_json(users.*) FROM public.users WHERE id = user_uuid),
        'profile', (SELECT row_to_json(profiles.*) FROM public.profiles WHERE user_id = user_uuid),
        'conversations', (SELECT jsonb_agg(row_to_json(conversations.*)) FROM public.conversations WHERE user_id = user_uuid),
        'starters', (SELECT jsonb_agg(row_to_json(conversation_starters.*)) FROM public.conversation_starters WHERE user_id = user_uuid),
        'responses', (SELECT jsonb_agg(row_to_json(chat_responses.*)) FROM public.chat_responses WHERE user_id = user_uuid),
        'strategy', (SELECT row_to_json(dating_strategies.*) FROM public.dating_strategies WHERE user_id = user_uuid),
        'metrics', (SELECT jsonb_agg(row_to_json(success_metrics.*)) FROM public.success_metrics WHERE user_id = user_uuid),
        'usage', (SELECT jsonb_agg(row_to_json(app_usage.*)) FROM public.app_usage WHERE user_id = user_uuid)
    ) INTO user_data;

    RETURN user_data;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to delete all user data (Right to be forgotten)
CREATE OR REPLACE FUNCTION delete_user_data(user_uuid UUID)
RETURNS BOOLEAN AS $$
BEGIN
    -- Only allow users to delete their own data
    IF auth.uid() != user_uuid THEN
        RAISE EXCEPTION 'Unauthorized';
    END IF;

    -- Delete all related data (CASCADE handles most of this)
    DELETE FROM public.users WHERE id = user_uuid;

    RETURN TRUE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================================
-- AUDIT LOGGING (Optional but recommended)
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.audit_log (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
    action TEXT NOT NULL,
    table_name TEXT NOT NULL,
    record_id UUID,
    old_data JSONB,
    new_data JSONB,
    ip_address INET,
    user_agent TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_audit_log_user_id ON public.audit_log(user_id);
CREATE INDEX idx_audit_log_action ON public.audit_log(action);
CREATE INDEX idx_audit_log_created_at ON public.audit_log(created_at DESC);

-- Audit log RLS: users can only see their own logs
ALTER TABLE public.audit_log ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own audit logs"
    ON public.audit_log FOR SELECT
    USING (auth.uid() = user_id);

-- Service role can create audit logs
CREATE POLICY "Service role can create audit logs"
    ON public.audit_log FOR INSERT
    WITH CHECK (auth.jwt()->>'role' = 'service_role');

-- ============================================================================
-- TRIGGER FOR SENSITIVE DATA ACCESS LOGGING
-- ============================================================================

CREATE OR REPLACE FUNCTION log_profile_access()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.audit_log (user_id, action, table_name, record_id)
    VALUES (NEW.user_id, TG_OP, TG_TABLE_NAME, NEW.id);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply to sensitive tables
CREATE TRIGGER log_profile_updates
    AFTER UPDATE ON public.profiles
    FOR EACH ROW
    EXECUTE FUNCTION log_profile_access();

-- ============================================================================
-- RATE LIMITING (Using custom function)
-- ============================================================================

CREATE TABLE IF NOT EXISTS public.rate_limits (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    endpoint TEXT NOT NULL,
    request_count INTEGER DEFAULT 0,
    window_start TIMESTAMPTZ DEFAULT NOW(),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_rate_limits_user_endpoint ON public.rate_limits(user_id, endpoint);

ALTER TABLE public.rate_limits ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own rate limits"
    ON public.rate_limits FOR SELECT
    USING (auth.uid() = user_id);

-- Function to check and enforce rate limits
CREATE OR REPLACE FUNCTION check_rate_limit(
    endpoint_name TEXT,
    max_requests INTEGER DEFAULT 100,
    window_minutes INTEGER DEFAULT 60
)
RETURNS BOOLEAN AS $$
DECLARE
    current_count INTEGER;
    window_expired BOOLEAN;
BEGIN
    -- Get current rate limit record
    SELECT
        request_count,
        (NOW() - window_start) > (window_minutes || ' minutes')::INTERVAL
    INTO current_count, window_expired
    FROM public.rate_limits
    WHERE user_id = auth.uid() AND endpoint = endpoint_name;

    -- If no record exists or window expired, create/reset
    IF NOT FOUND OR window_expired THEN
        INSERT INTO public.rate_limits (user_id, endpoint, request_count, window_start)
        VALUES (auth.uid(), endpoint_name, 1, NOW())
        ON CONFLICT (user_id, endpoint)
        DO UPDATE SET request_count = 1, window_start = NOW();
        RETURN TRUE;
    END IF;

    -- Check if limit exceeded
    IF current_count >= max_requests THEN
        RETURN FALSE;
    END IF;

    -- Increment counter
    UPDATE public.rate_limits
    SET request_count = request_count + 1
    WHERE user_id = auth.uid() AND endpoint = endpoint_name;

    RETURN TRUE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Add unique constraint for rate limits
ALTER TABLE public.rate_limits
ADD CONSTRAINT unique_user_endpoint UNIQUE (user_id, endpoint);

COMMENT ON TABLE public.audit_log IS 'Audit trail for sensitive operations';
COMMENT ON TABLE public.rate_limits IS 'Rate limiting enforcement table';
