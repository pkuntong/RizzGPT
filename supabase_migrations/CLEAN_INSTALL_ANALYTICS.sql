-- ============================================================================
-- CLEAN INSTALL - ANALYTICS SCHEMA FOR RIZZGPT
-- ============================================================================
-- This version safely drops existing policies before recreating them
-- ============================================================================

-- Enable UUID extension if not already enabled
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================================
-- TABLE: analytics_events
-- ============================================================================

CREATE TABLE IF NOT EXISTS analytics_events (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    event_name TEXT NOT NULL,
    event_category TEXT NOT NULL,
    properties JSONB DEFAULT '{}'::jsonb,
    session_id TEXT,
    platform TEXT,
    app_version TEXT,
    os_version TEXT,
    device_model TEXT,
    utm_source TEXT,
    utm_medium TEXT,
    utm_campaign TEXT,
    referrer TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_analytics_events_user_id ON analytics_events(user_id);
CREATE INDEX IF NOT EXISTS idx_analytics_events_event_name ON analytics_events(event_name);
CREATE INDEX IF NOT EXISTS idx_analytics_events_category ON analytics_events(event_category);
CREATE INDEX IF NOT EXISTS idx_analytics_events_created_at ON analytics_events(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_analytics_events_session_id ON analytics_events(session_id);
CREATE INDEX IF NOT EXISTS idx_analytics_events_properties ON analytics_events USING GIN (properties);

-- ============================================================================
-- TABLE: user_sessions
-- ============================================================================

CREATE TABLE IF NOT EXISTS user_sessions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    session_id TEXT NOT NULL UNIQUE,
    started_at TIMESTAMPTZ DEFAULT NOW(),
    ended_at TIMESTAMPTZ,
    duration_seconds INTEGER,
    events_count INTEGER DEFAULT 0,
    screens_viewed TEXT[],
    platform TEXT,
    app_version TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_user_sessions_user_id ON user_sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_user_sessions_started_at ON user_sessions(started_at DESC);

-- ============================================================================
-- TABLE: user_cohorts
-- ============================================================================

CREATE TABLE IF NOT EXISTS user_cohorts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    signup_date DATE NOT NULL,
    signup_week DATE NOT NULL,
    signup_month DATE NOT NULL,
    acquisition_channel TEXT,
    utm_source TEXT,
    utm_campaign TEXT,
    is_premium BOOLEAN DEFAULT FALSE,
    referred_by UUID REFERENCES auth.users(id),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(user_id)
);

CREATE INDEX IF NOT EXISTS idx_user_cohorts_signup_date ON user_cohorts(signup_date);
CREATE INDEX IF NOT EXISTS idx_user_cohorts_signup_week ON user_cohorts(signup_week);
CREATE INDEX IF NOT EXISTS idx_user_cohorts_channel ON user_cohorts(acquisition_channel);

-- ============================================================================
-- TABLE: daily_metrics
-- ============================================================================

CREATE TABLE IF NOT EXISTS daily_metrics (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    date DATE NOT NULL,
    new_signups INTEGER DEFAULT 0,
    daily_active_users INTEGER DEFAULT 0,
    weekly_active_users INTEGER DEFAULT 0,
    monthly_active_users INTEGER DEFAULT 0,
    avg_session_duration_seconds DECIMAL(10, 2),
    avg_sessions_per_user DECIMAL(10, 2),
    total_events INTEGER DEFAULT 0,
    ai_requests_count INTEGER DEFAULT 0,
    conversation_starters_generated INTEGER DEFAULT 0,
    profile_reviews_count INTEGER DEFAULT 0,
    baseline_setups_completed INTEGER DEFAULT 0,
    metrics_updated_count INTEGER DEFAULT 0,
    users_reached_2x INTEGER DEFAULT 0,
    users_reached_3x INTEGER DEFAULT 0,
    referral_links_shared INTEGER DEFAULT 0,
    success_cards_shared INTEGER DEFAULT 0,
    referral_signups INTEGER DEFAULT 0,
    referral_conversions INTEGER DEFAULT 0,
    k_factor DECIMAL(10, 4),
    new_subscriptions INTEGER DEFAULT 0,
    subscription_cancellations INTEGER DEFAULT 0,
    mrr DECIMAL(10, 2),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(date)
);

CREATE INDEX IF NOT EXISTS idx_daily_metrics_date ON daily_metrics(date DESC);

-- ============================================================================
-- TABLE: funnel_steps
-- ============================================================================

CREATE TABLE IF NOT EXISTS funnel_steps (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    funnel_name TEXT NOT NULL,
    step_name TEXT NOT NULL,
    step_order INTEGER NOT NULL,
    completed_at TIMESTAMPTZ DEFAULT NOW(),
    time_from_start_seconds INTEGER,
    time_from_previous_step_seconds INTEGER,
    properties JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_funnel_steps_user_id ON funnel_steps(user_id);
CREATE INDEX IF NOT EXISTS idx_funnel_steps_funnel_name ON funnel_steps(funnel_name);
CREATE INDEX IF NOT EXISTS idx_funnel_steps_completed_at ON funnel_steps(completed_at DESC);

-- ============================================================================
-- TABLE: feature_flags
-- ============================================================================

CREATE TABLE IF NOT EXISTS feature_flags (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    flag_key TEXT NOT NULL UNIQUE,
    flag_name TEXT NOT NULL,
    description TEXT,
    is_enabled BOOLEAN DEFAULT FALSE,
    rollout_percentage INTEGER DEFAULT 0,
    target_platforms TEXT[],
    target_user_segments TEXT[],
    is_experiment BOOLEAN DEFAULT FALSE,
    experiment_variants JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_feature_flags_key ON feature_flags(flag_key);
CREATE INDEX IF NOT EXISTS idx_feature_flags_enabled ON feature_flags(is_enabled);

-- ============================================================================
-- TABLE: user_feature_flags
-- ============================================================================

CREATE TABLE IF NOT EXISTS user_feature_flags (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    flag_key TEXT NOT NULL REFERENCES feature_flags(flag_key) ON DELETE CASCADE,
    variant TEXT,
    assigned_at TIMESTAMPTZ DEFAULT NOW(),
    converted BOOLEAN DEFAULT FALSE,
    converted_at TIMESTAMPTZ,
    UNIQUE(user_id, flag_key)
);

CREATE INDEX IF NOT EXISTS idx_user_feature_flags_user_id ON user_feature_flags(user_id);
CREATE INDEX IF NOT EXISTS idx_user_feature_flags_flag_key ON user_feature_flags(flag_key);

-- ============================================================================
-- TABLE: beta_feedback
-- ============================================================================

CREATE TABLE IF NOT EXISTS beta_feedback (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
    feedback_type TEXT NOT NULL,
    priority TEXT DEFAULT 'medium',
    title TEXT NOT NULL,
    description TEXT,
    screenshot_url TEXT,
    screen_name TEXT,
    app_version TEXT,
    os_version TEXT,
    device_model TEXT,
    status TEXT DEFAULT 'new',
    resolved_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_beta_feedback_user_id ON beta_feedback(user_id);
CREATE INDEX IF NOT EXISTS idx_beta_feedback_type ON beta_feedback(feedback_type);
CREATE INDEX IF NOT EXISTS idx_beta_feedback_status ON beta_feedback(status);
CREATE INDEX IF NOT EXISTS idx_beta_feedback_priority ON beta_feedback(priority);
CREATE INDEX IF NOT EXISTS idx_beta_feedback_created_at ON beta_feedback(created_at DESC);

-- ============================================================================
-- FUNCTIONS
-- ============================================================================

CREATE OR REPLACE FUNCTION track_event(
    p_user_id UUID,
    p_event_name TEXT,
    p_event_category TEXT,
    p_properties JSONB DEFAULT '{}'::jsonb,
    p_session_id TEXT DEFAULT NULL,
    p_platform TEXT DEFAULT 'ios'
)
RETURNS UUID AS $$
DECLARE
    v_event_id UUID;
BEGIN
    INSERT INTO analytics_events (
        user_id,
        event_name,
        event_category,
        properties,
        session_id,
        platform
    ) VALUES (
        p_user_id,
        p_event_name,
        p_event_category,
        p_properties,
        p_session_id,
        p_platform
    )
    RETURNING id INTO v_event_id;

    RETURN v_event_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE FUNCTION calculate_k_factor(p_date DATE)
RETURNS DECIMAL(10, 4) AS $$
DECLARE
    v_k_factor DECIMAL(10, 4);
    v_invites_per_user DECIMAL(10, 4);
    v_conversion_rate DECIMAL(10, 4);
BEGIN
    SELECT COALESCE(
        COUNT(DISTINCT r.id)::DECIMAL / NULLIF(COUNT(DISTINCT r.referrer_user_id), 0),
        0
    )
    INTO v_invites_per_user
    FROM referrals r
    WHERE DATE(r.created_at) = p_date;

    SELECT COALESCE(
        COUNT(*) FILTER (WHERE is_converted = TRUE)::DECIMAL / NULLIF(COUNT(*), 0),
        0
    )
    INTO v_conversion_rate
    FROM referrals
    WHERE DATE(signup_at) = p_date;

    v_k_factor := v_invites_per_user * v_conversion_rate;

    RETURN v_k_factor;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE FUNCTION update_daily_metrics(p_date DATE)
RETURNS VOID AS $$
BEGIN
    INSERT INTO daily_metrics (
        date,
        new_signups,
        daily_active_users,
        total_events,
        ai_requests_count,
        k_factor
    )
    VALUES (
        p_date,
        (SELECT COUNT(*) FROM auth.users WHERE DATE(created_at) = p_date),
        (SELECT COUNT(DISTINCT user_id) FROM analytics_events WHERE DATE(created_at) = p_date),
        (SELECT COUNT(*) FROM analytics_events WHERE DATE(created_at) = p_date),
        (SELECT COUNT(*) FROM analytics_events
         WHERE DATE(created_at) = p_date AND event_name = 'ai_request_completed'),
        calculate_k_factor(p_date)
    )
    ON CONFLICT (date) DO UPDATE SET
        new_signups = EXCLUDED.new_signups,
        daily_active_users = EXCLUDED.daily_active_users,
        total_events = EXCLUDED.total_events,
        ai_requests_count = EXCLUDED.ai_requests_count,
        k_factor = EXCLUDED.k_factor,
        updated_at = NOW();
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE FUNCTION get_user_analytics_summary(p_user_id UUID)
RETURNS JSON AS $$
DECLARE
    v_result JSON;
BEGIN
    SELECT json_build_object(
        'total_events', COUNT(*),
        'total_sessions', (SELECT COUNT(*) FROM user_sessions WHERE user_id = p_user_id),
        'avg_session_duration', (
            SELECT AVG(duration_seconds)
            FROM user_sessions
            WHERE user_id = p_user_id AND duration_seconds IS NOT NULL
        ),
        'days_active', (
            SELECT COUNT(DISTINCT DATE(created_at))
            FROM analytics_events
            WHERE user_id = p_user_id
        ),
        'favorite_features', (
            SELECT json_agg(feature_usage)
            FROM (
                SELECT event_name, COUNT(*) as usage_count
                FROM analytics_events
                WHERE user_id = p_user_id AND event_category = 'feature_usage'
                GROUP BY event_name
                ORDER BY usage_count DESC
                LIMIT 5
            ) feature_usage
        )
    )
    INTO v_result
    FROM analytics_events
    WHERE user_id = p_user_id;

    RETURN v_result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================================
-- ROW LEVEL SECURITY - DROP EXISTING POLICIES FIRST
-- ============================================================================

-- Enable RLS
ALTER TABLE analytics_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_cohorts ENABLE ROW LEVEL SECURITY;
ALTER TABLE funnel_steps ENABLE ROW LEVEL SECURITY;
ALTER TABLE beta_feedback ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Users can view own analytics events" ON analytics_events;
DROP POLICY IF EXISTS "Users can insert own analytics events" ON analytics_events;
DROP POLICY IF EXISTS "Users can view own sessions" ON user_sessions;
DROP POLICY IF EXISTS "Users can view own cohort" ON user_cohorts;
DROP POLICY IF EXISTS "Users can view own funnel steps" ON funnel_steps;
DROP POLICY IF EXISTS "Users can view own feedback" ON beta_feedback;
DROP POLICY IF EXISTS "Users can create feedback" ON beta_feedback;

-- Create new policies
CREATE POLICY "Users can view own analytics events"
    ON analytics_events FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own analytics events"
    ON analytics_events FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can view own sessions"
    ON user_sessions FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can view own cohort"
    ON user_cohorts FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can view own funnel steps"
    ON funnel_steps FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can view own feedback"
    ON beta_feedback FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can create feedback"
    ON beta_feedback FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- ============================================================================
-- TRIGGERS
-- ============================================================================

-- Drop existing trigger if it exists
DROP TRIGGER IF EXISTS on_user_created_cohort ON auth.users;

-- Create user cohort trigger
CREATE OR REPLACE FUNCTION create_user_cohort()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO user_cohorts (
        user_id,
        signup_date,
        signup_week,
        signup_month
    ) VALUES (
        NEW.id,
        DATE(NEW.created_at),
        DATE_TRUNC('week', NEW.created_at)::DATE,
        DATE_TRUNC('month', NEW.created_at)::DATE
    )
    ON CONFLICT (user_id) DO NOTHING;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_user_created_cohort
    AFTER INSERT ON auth.users
    FOR EACH ROW
    EXECUTE FUNCTION create_user_cohort();

-- ============================================================================
-- INITIAL DATA
-- ============================================================================

INSERT INTO feature_flags (flag_key, flag_name, description, is_enabled) VALUES
('beta_testing', 'Beta Testing Mode', 'Enable beta testing features', TRUE),
('ai_avatars', 'AI Avatar Generator', 'Generate AI dating profile avatars', FALSE),
('voice_coach', 'Voice Coaching', 'AI voice coaching for phone calls', FALSE)
ON CONFLICT (flag_key) DO NOTHING;

-- ============================================================================
-- VERIFICATION
-- ============================================================================

-- Check tables created
SELECT 'Analytics tables created:' as status;
SELECT table_name FROM information_schema.tables
WHERE table_schema = 'public' 
AND table_name IN (
    'analytics_events',
    'user_sessions',
    'user_cohorts',
    'daily_metrics',
    'funnel_steps',
    'feature_flags',
    'user_feature_flags',
    'beta_feedback'
)
ORDER BY table_name;

-- Check functions created
SELECT 'Analytics functions created:' as status;
SELECT routine_name FROM information_schema.routines
WHERE routine_schema = 'public'
AND routine_name IN (
    'track_event',
    'calculate_k_factor',
    'update_daily_metrics',
    'get_user_analytics_summary',
    'create_user_cohort'
)
ORDER BY routine_name;

-- ============================================================================
-- SUCCESS!
-- ============================================================================
SELECT '✅ Analytics schema installed successfully!' as status;

