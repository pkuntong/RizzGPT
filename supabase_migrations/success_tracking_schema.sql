-- =====================================================
-- RizzGPT: Success Tracking System Schema
-- =====================================================
-- This migration adds comprehensive success tracking
-- to measure user improvement in dating metrics
-- =====================================================

-- 1. Enhanced User Success Metrics Table
-- Tracks baseline and current values for different metrics
CREATE TABLE IF NOT EXISTS user_success_metrics (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  metric_type TEXT NOT NULL, -- 'matches', 'responses', 'dates', 'conversations'
  baseline_value INTEGER NOT NULL DEFAULT 0,
  current_value INTEGER NOT NULL DEFAULT 0,
  week_number INTEGER DEFAULT 1,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),

  -- Ensure one metric type per user (acts as upsert key)
  UNIQUE(user_id, metric_type)
);

-- 2. Success Milestones Table
-- Records achievement of significant improvements
CREATE TABLE IF NOT EXISTS success_milestones (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  milestone_type TEXT NOT NULL, -- 'first_match_improvement', '3x_matches', 'first_date', '5x_improvement'
  achieved_at TIMESTAMPTZ DEFAULT NOW(),
  improvement_percentage DECIMAL(10,2),
  baseline_value INTEGER,
  current_value INTEGER,
  celebration_shown BOOLEAN DEFAULT FALSE,

  -- Prevent duplicate milestones
  UNIQUE(user_id, milestone_type)
);

-- 3. Feature Usage Analytics Table
-- Tracks which features users engage with (for correlation analysis)
CREATE TABLE IF NOT EXISTS feature_usage_analytics (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  feature_name TEXT NOT NULL, -- 'profile_optimizer', 'chat_assistant', 'conversation_starters', 'dating_strategy'
  usage_count INTEGER DEFAULT 1,
  last_used_at TIMESTAMPTZ DEFAULT NOW(),
  created_at TIMESTAMPTZ DEFAULT NOW(),

  -- One row per user per feature
  UNIQUE(user_id, feature_name)
);

-- 4. Weekly Progress Snapshots Table
-- Stores weekly snapshots for trend analysis
CREATE TABLE IF NOT EXISTS weekly_progress_snapshots (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  week_number INTEGER NOT NULL,
  year INTEGER NOT NULL,
  matches_count INTEGER DEFAULT 0,
  responses_count INTEGER DEFAULT 0,
  dates_count INTEGER DEFAULT 0,
  conversations_count INTEGER DEFAULT 0,
  snapshot_date TIMESTAMPTZ DEFAULT NOW(),

  UNIQUE(user_id, year, week_number)
);

-- =====================================================
-- INDEXES for Performance
-- =====================================================

CREATE INDEX IF NOT EXISTS idx_user_metrics_user_id ON user_success_metrics(user_id);
CREATE INDEX IF NOT EXISTS idx_user_metrics_type ON user_success_metrics(user_id, metric_type);
CREATE INDEX IF NOT EXISTS idx_milestones_user_id ON success_milestones(user_id);
CREATE INDEX IF NOT EXISTS idx_milestones_type ON success_milestones(user_id, milestone_type);
CREATE INDEX IF NOT EXISTS idx_feature_usage_user_id ON feature_usage_analytics(user_id);
CREATE INDEX IF NOT EXISTS idx_feature_usage_feature ON feature_usage_analytics(user_id, feature_name);
CREATE INDEX IF NOT EXISTS idx_weekly_snapshots_user_id ON weekly_progress_snapshots(user_id);

-- =====================================================
-- TRIGGERS for Auto-Updates
-- =====================================================

-- Auto-update updated_at timestamp on user_success_metrics
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_user_metrics_updated_at
  BEFORE UPDATE ON user_success_metrics
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- =====================================================
-- FUNCTIONS for Business Logic
-- =====================================================

-- Function to increment feature usage count
CREATE OR REPLACE FUNCTION increment_feature_usage(
  p_user_id UUID,
  p_feature_name TEXT
)
RETURNS VOID AS $$
BEGIN
  INSERT INTO feature_usage_analytics (user_id, feature_name, usage_count, last_used_at)
  VALUES (p_user_id, p_feature_name, 1, NOW())
  ON CONFLICT (user_id, feature_name)
  DO UPDATE SET
    usage_count = feature_usage_analytics.usage_count + 1,
    last_used_at = NOW();
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to calculate improvement percentage
CREATE OR REPLACE FUNCTION calculate_improvement_percentage(
  p_user_id UUID,
  p_metric_type TEXT
)
RETURNS DECIMAL AS $$
DECLARE
  v_baseline INTEGER;
  v_current INTEGER;
  v_improvement DECIMAL;
BEGIN
  SELECT baseline_value, current_value
  INTO v_baseline, v_current
  FROM user_success_metrics
  WHERE user_id = p_user_id AND metric_type = p_metric_type;

  IF v_baseline = 0 OR v_baseline IS NULL THEN
    RETURN 0;
  END IF;

  v_improvement := ((v_current::DECIMAL - v_baseline::DECIMAL) / v_baseline::DECIMAL) * 100;
  RETURN ROUND(v_improvement, 2);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to check and award milestones
CREATE OR REPLACE FUNCTION check_and_award_milestones(
  p_user_id UUID
)
RETURNS TABLE(milestone_type TEXT, awarded BOOLEAN) AS $$
DECLARE
  v_total_improvement DECIMAL;
  v_matches_improvement DECIMAL;
BEGIN
  -- Calculate overall improvement across all metrics
  SELECT AVG(calculate_improvement_percentage(p_user_id, metric_type))
  INTO v_total_improvement
  FROM user_success_metrics
  WHERE user_id = p_user_id;

  -- Calculate matches improvement specifically
  v_matches_improvement := calculate_improvement_percentage(p_user_id, 'matches');

  -- Award 3x improvement milestone
  IF v_matches_improvement >= 300 THEN
    INSERT INTO success_milestones (user_id, milestone_type, improvement_percentage, achieved_at)
    VALUES (p_user_id, '3x_matches', v_matches_improvement, NOW())
    ON CONFLICT (user_id, milestone_type) DO NOTHING;

    RETURN QUERY SELECT '3x_matches'::TEXT, TRUE;
  END IF;

  -- Award first date milestone
  IF EXISTS (
    SELECT 1 FROM user_success_metrics
    WHERE user_id = p_user_id
      AND metric_type = 'dates'
      AND current_value > baseline_value
  ) THEN
    INSERT INTO success_milestones (user_id, milestone_type, achieved_at)
    VALUES (p_user_id, 'first_date', NOW())
    ON CONFLICT (user_id, milestone_type) DO NOTHING;

    RETURN QUERY SELECT 'first_date'::TEXT, TRUE;
  END IF;

  -- Award 5x improvement milestone (rare!)
  IF v_matches_improvement >= 500 THEN
    INSERT INTO success_milestones (user_id, milestone_type, improvement_percentage, achieved_at)
    VALUES (p_user_id, '5x_matches', v_matches_improvement, NOW())
    ON CONFLICT (user_id, milestone_type) DO NOTHING;

    RETURN QUERY SELECT '5x_matches'::TEXT, TRUE;
  END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to create weekly snapshot
CREATE OR REPLACE FUNCTION create_weekly_snapshot(
  p_user_id UUID
)
RETURNS VOID AS $$
DECLARE
  v_week INTEGER;
  v_year INTEGER;
BEGIN
  -- Get current week and year
  v_week := EXTRACT(WEEK FROM NOW());
  v_year := EXTRACT(YEAR FROM NOW());

  -- Insert or update snapshot
  INSERT INTO weekly_progress_snapshots (
    user_id,
    week_number,
    year,
    matches_count,
    responses_count,
    dates_count,
    conversations_count,
    snapshot_date
  )
  SELECT
    p_user_id,
    v_week,
    v_year,
    COALESCE((SELECT current_value FROM user_success_metrics WHERE user_id = p_user_id AND metric_type = 'matches'), 0),
    COALESCE((SELECT current_value FROM user_success_metrics WHERE user_id = p_user_id AND metric_type = 'responses'), 0),
    COALESCE((SELECT current_value FROM user_success_metrics WHERE user_id = p_user_id AND metric_type = 'dates'), 0),
    COALESCE((SELECT current_value FROM user_success_metrics WHERE user_id = p_user_id AND metric_type = 'conversations'), 0),
    NOW()
  ON CONFLICT (user_id, year, week_number)
  DO UPDATE SET
    matches_count = EXCLUDED.matches_count,
    responses_count = EXCLUDED.responses_count,
    dates_count = EXCLUDED.dates_count,
    conversations_count = EXCLUDED.conversations_count,
    snapshot_date = NOW();
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- =====================================================
-- ROW LEVEL SECURITY (RLS) Policies
-- =====================================================

-- Enable RLS on all tables
ALTER TABLE user_success_metrics ENABLE ROW LEVEL SECURITY;
ALTER TABLE success_milestones ENABLE ROW LEVEL SECURITY;
ALTER TABLE feature_usage_analytics ENABLE ROW LEVEL SECURITY;
ALTER TABLE weekly_progress_snapshots ENABLE ROW LEVEL SECURITY;

-- Policies: Users can only access their own data

-- user_success_metrics policies
CREATE POLICY "Users can view own metrics"
  ON user_success_metrics FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own metrics"
  ON user_success_metrics FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own metrics"
  ON user_success_metrics FOR UPDATE
  USING (auth.uid() = user_id);

-- success_milestones policies
CREATE POLICY "Users can view own milestones"
  ON success_milestones FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own milestones"
  ON success_milestones FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own milestones"
  ON success_milestones FOR UPDATE
  USING (auth.uid() = user_id);

-- feature_usage_analytics policies
CREATE POLICY "Users can view own usage"
  ON feature_usage_analytics FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own usage"
  ON feature_usage_analytics FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own usage"
  ON feature_usage_analytics FOR UPDATE
  USING (auth.uid() = user_id);

-- weekly_progress_snapshots policies
CREATE POLICY "Users can view own snapshots"
  ON weekly_progress_snapshots FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own snapshots"
  ON weekly_progress_snapshots FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- =====================================================
-- SAMPLE DATA for Testing (Optional - Remove for Production)
-- =====================================================

-- To create test data, first get your user ID:
-- SELECT id, email FROM auth.users WHERE email = 'your@email.com';

-- Then uncomment and replace YOUR_USER_ID_HERE with the actual UUID:
-- INSERT INTO user_success_metrics (user_id, metric_type, baseline_value, current_value, week_number)
-- VALUES
--   ('YOUR_USER_ID_HERE', 'matches', 2, 6, 2),
--   ('YOUR_USER_ID_HERE', 'responses', 1, 4, 2),
--   ('YOUR_USER_ID_HERE', 'dates', 0, 1, 2);

-- Example with real UUID (replace with your own):
-- INSERT INTO user_success_metrics (user_id, metric_type, baseline_value, current_value, week_number)
-- VALUES
--   ('a5fdce86-a2e7-47fe-9ce9-91ea1b560387', 'matches', 2, 6, 2),
--   ('a5fdce86-a2e7-47fe-9ce9-91ea1b560387', 'responses', 1, 4, 2),
--   ('a5fdce86-a2e7-47fe-9ce9-91ea1b560387', 'dates', 0, 1, 2);

-- =====================================================
-- MIGRATION COMPLETE
-- =====================================================

-- Grant execute permissions on functions
GRANT EXECUTE ON FUNCTION increment_feature_usage TO authenticated;
GRANT EXECUTE ON FUNCTION calculate_improvement_percentage TO authenticated;
GRANT EXECUTE ON FUNCTION check_and_award_milestones TO authenticated;
GRANT EXECUTE ON FUNCTION create_weekly_snapshot TO authenticated;

-- Success message
DO $$
BEGIN
  RAISE NOTICE 'Success tracking schema created successfully!';
  RAISE NOTICE 'Tables: user_success_metrics, success_milestones, feature_usage_analytics, weekly_progress_snapshots';
  RAISE NOTICE 'Functions: increment_feature_usage, calculate_improvement_percentage, check_and_award_milestones, create_weekly_snapshot';
END $$;
