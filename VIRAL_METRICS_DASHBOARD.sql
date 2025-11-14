-- 📊 VIRAL METRICS DASHBOARD - RizzGPT
-- Copy these queries into Supabase SQL Editor to analyze viral growth

-- ============================================================================
-- 1. K-FACTOR (VIRAL COEFFICIENT)
-- ============================================================================
-- How many new users does each user bring? K > 1 = viral growth!

SELECT
  date,
  k_factor,
  CASE
    WHEN k_factor > 1 THEN '🚀 VIRAL! (Growing exponentially)'
    WHEN k_factor > 0.5 THEN '📈 Good (Growing with paid ads)'
    WHEN k_factor > 0.2 THEN '⚠️ Needs work'
    ELSE '❌ Not viral'
  END as status
FROM daily_metrics
ORDER BY date DESC
LIMIT 30;

-- ============================================================================
-- 2. REFERRAL FUNNEL ANALYSIS
-- ============================================================================
-- How many referrals convert to signups?

WITH referral_stats AS (
  SELECT
    DATE(created_at) as date,
    COUNT(*) FILTER (WHERE event_name = 'referral_link_shared') as links_shared,
    COUNT(*) FILTER (WHERE event_name = 'referral_code_received') as codes_received,
    COUNT(*) FILTER (WHERE event_name = 'referral_code_applied') as codes_applied,
    COUNT(*) FILTER (WHERE event_name = 'signup_completed') as signups_after_referral
  FROM analytics_events
  WHERE event_category = 'viral_loop' OR event_name = 'signup_completed'
  GROUP BY DATE(created_at)
)
SELECT
  date,
  links_shared,
  codes_received,
  codes_applied,
  signups_after_referral,
  ROUND(100.0 * codes_received / NULLIF(links_shared, 0), 2) as click_through_rate,
  ROUND(100.0 * codes_applied / NULLIF(codes_received, 0), 2) as application_rate,
  ROUND(100.0 * signups_after_referral / NULLIF(codes_applied, 0), 2) as conversion_rate
FROM referral_stats
ORDER BY date DESC
LIMIT 30;

-- ============================================================================
-- 3. DAILY ACTIVE USERS (DAU) & GROWTH
-- ============================================================================

SELECT
  DATE(created_at) as date,
  COUNT(DISTINCT user_id) as daily_active_users,
  COUNT(DISTINCT user_id) - LAG(COUNT(DISTINCT user_id)) OVER (ORDER BY DATE(created_at)) as growth_vs_yesterday,
  ROUND(
    100.0 * (COUNT(DISTINCT user_id) - LAG(COUNT(DISTINCT user_id)) OVER (ORDER BY DATE(created_at)))
    / NULLIF(LAG(COUNT(DISTINCT user_id)) OVER (ORDER BY DATE(created_at)), 0),
    2
  ) as growth_percent
FROM analytics_events
WHERE user_id IS NOT NULL
GROUP BY DATE(created_at)
ORDER BY date DESC
LIMIT 30;

-- ============================================================================
-- 4. COHORT RETENTION BY SIGNUP WEEK
-- ============================================================================
-- What % of users from each signup week are still active?

WITH user_activity AS (
  SELECT
    c.signup_week,
    c.user_id,
    DATE(e.created_at) as activity_date,
    DATE_PART('day', e.created_at - c.signup_date) as days_since_signup
  FROM user_cohorts c
  LEFT JOIN analytics_events e ON c.user_id = e.user_id
  WHERE e.created_at >= c.signup_date
)
SELECT
  signup_week,
  COUNT(DISTINCT user_id) as cohort_size,
  COUNT(DISTINCT user_id) FILTER (WHERE days_since_signup <= 1) as day_1_active,
  COUNT(DISTINCT user_id) FILTER (WHERE days_since_signup <= 7) as week_1_active,
  COUNT(DISTINCT user_id) FILTER (WHERE days_since_signup <= 30) as month_1_active,
  ROUND(100.0 * COUNT(DISTINCT user_id) FILTER (WHERE days_since_signup <= 1) / COUNT(DISTINCT user_id), 2) as day_1_retention,
  ROUND(100.0 * COUNT(DISTINCT user_id) FILTER (WHERE days_since_signup <= 7) / COUNT(DISTINCT user_id), 2) as week_1_retention,
  ROUND(100.0 * COUNT(DISTINCT user_id) FILTER (WHERE days_since_signup <= 30) / COUNT(DISTINCT user_id), 2) as month_1_retention
FROM user_activity
GROUP BY signup_week
ORDER BY signup_week DESC
LIMIT 12;

-- ============================================================================
-- 5. FEATURE USAGE HEATMAP
-- ============================================================================
-- Which features are most used? Prioritize improvements here!

SELECT
  properties->>'feature' as feature_name,
  COUNT(*) as usage_count,
  COUNT(DISTINCT user_id) as unique_users,
  ROUND(AVG((properties->>'response_time_ms')::numeric), 0) as avg_response_time_ms,
  COUNT(*) FILTER (WHERE properties->>'success' = 'true') as successful_requests,
  ROUND(100.0 * COUNT(*) FILTER (WHERE properties->>'success' = 'true') / COUNT(*), 2) as success_rate
FROM analytics_events
WHERE event_name = 'ai_request_completed'
  AND properties->>'feature' IS NOT NULL
GROUP BY properties->>'feature'
ORDER BY usage_count DESC;

-- ============================================================================
-- 6. PAYWALL CONVERSION FUNNEL
-- ============================================================================
-- How many users see paywall → start subscription → complete purchase?

WITH subscription_funnel AS (
  SELECT
    user_id,
    MAX(CASE WHEN event_name = 'paywall_viewed' THEN 1 ELSE 0 END) as saw_paywall,
    MAX(CASE WHEN event_name = 'subscription_started' THEN 1 ELSE 0 END) as started_subscription,
    MAX(CASE WHEN event_name = 'subscription_completed' THEN 1 ELSE 0 END) as completed_subscription
  FROM analytics_events
  WHERE event_category = 'revenue'
  GROUP BY user_id
)
SELECT
  COUNT(*) as total_users,
  SUM(saw_paywall) as paywall_views,
  SUM(started_subscription) as subscription_starts,
  SUM(completed_subscription) as completed_purchases,
  ROUND(100.0 * SUM(started_subscription) / NULLIF(SUM(saw_paywall), 0), 2) as paywall_to_start_rate,
  ROUND(100.0 * SUM(completed_subscription) / NULLIF(SUM(started_subscription), 0), 2) as start_to_complete_rate,
  ROUND(100.0 * SUM(completed_subscription) / NULLIF(SUM(saw_paywall), 0), 2) as overall_conversion_rate
FROM subscription_funnel;

-- ============================================================================
-- 7. SUCCESS TRACKING IMPACT
-- ============================================================================
-- Do users who track success use the app more?

WITH user_segments AS (
  SELECT
    user_id,
    MAX(CASE WHEN event_name = 'baseline_setup_completed' THEN 1 ELSE 0 END) as has_baseline,
    COUNT(*) as total_events,
    COUNT(DISTINCT DATE(created_at)) as days_active,
    MAX(CASE WHEN event_name = 'milestone_reached' THEN 1 ELSE 0 END) as reached_milestone
  FROM analytics_events
  GROUP BY user_id
)
SELECT
  CASE
    WHEN has_baseline = 1 AND reached_milestone = 1 THEN '🏆 Engaged (baseline + milestone)'
    WHEN has_baseline = 1 THEN '✅ Tracking (has baseline)'
    ELSE '❌ Not tracking'
  END as user_segment,
  COUNT(*) as user_count,
  ROUND(AVG(total_events), 2) as avg_events_per_user,
  ROUND(AVG(days_active), 2) as avg_days_active,
  ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) as percent_of_users
FROM user_segments
GROUP BY
  CASE
    WHEN has_baseline = 1 AND reached_milestone = 1 THEN '🏆 Engaged (baseline + milestone)'
    WHEN has_baseline = 1 THEN '✅ Tracking (has baseline)'
    ELSE '❌ Not tracking'
  END
ORDER BY avg_events_per_user DESC;

-- ============================================================================
-- 8. VIRAL LOOP TIMING
-- ============================================================================
-- How long from signup to first share?

WITH first_share AS (
  SELECT
    user_id,
    MIN(created_at) FILTER (WHERE event_name = 'signup_completed') as signup_time,
    MIN(created_at) FILTER (WHERE event_name = 'referral_link_shared') as first_share_time
  FROM analytics_events
  GROUP BY user_id
  HAVING MIN(created_at) FILTER (WHERE event_name = 'signup_completed') IS NOT NULL
)
SELECT
  CASE
    WHEN EXTRACT(EPOCH FROM (first_share_time - signup_time))/3600 < 1 THEN '< 1 hour'
    WHEN EXTRACT(EPOCH FROM (first_share_time - signup_time))/3600 < 24 THEN '1-24 hours'
    WHEN EXTRACT(EPOCH FROM (first_share_time - signup_time))/3600 < 168 THEN '1-7 days'
    WHEN EXTRACT(EPOCH FROM (first_share_time - signup_time))/3600 < 720 THEN '1-4 weeks'
    WHEN first_share_time IS NULL THEN 'Never shared'
    ELSE '> 4 weeks'
  END as time_to_first_share,
  COUNT(*) as user_count,
  ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) as percent
FROM first_share
GROUP BY
  CASE
    WHEN EXTRACT(EPOCH FROM (first_share_time - signup_time))/3600 < 1 THEN '< 1 hour'
    WHEN EXTRACT(EPOCH FROM (first_share_time - signup_time))/3600 < 24 THEN '1-24 hours'
    WHEN EXTRACT(EPOCH FROM (first_share_time - signup_time))/3600 < 168 THEN '1-7 days'
    WHEN EXTRACT(EPOCH FROM (first_share_time - signup_time))/3600 < 720 THEN '1-4 weeks'
    WHEN first_share_time IS NULL THEN 'Never shared'
    ELSE '> 4 weeks'
  END
ORDER BY
  CASE time_to_first_share
    WHEN '< 1 hour' THEN 1
    WHEN '1-24 hours' THEN 2
    WHEN '1-7 days' THEN 3
    WHEN '1-4 weeks' THEN 4
    WHEN '> 4 weeks' THEN 5
    WHEN 'Never shared' THEN 6
  END;

-- ============================================================================
-- 9. SESSION QUALITY
-- ============================================================================
-- How engaged are users during sessions?

SELECT
  CASE
    WHEN duration_seconds < 60 THEN '< 1 min (bounced)'
    WHEN duration_seconds < 300 THEN '1-5 min'
    WHEN duration_seconds < 600 THEN '5-10 min'
    WHEN duration_seconds < 1800 THEN '10-30 min'
    ELSE '> 30 min (super engaged)'
  END as session_length,
  COUNT(*) as session_count,
  ROUND(AVG(events_count), 2) as avg_events_per_session,
  ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) as percent_of_sessions
FROM user_sessions
WHERE duration_seconds IS NOT NULL
GROUP BY
  CASE
    WHEN duration_seconds < 60 THEN '< 1 min (bounced)'
    WHEN duration_seconds < 300 THEN '1-5 min'
    WHEN duration_seconds < 600 THEN '5-10 min'
    WHEN duration_seconds < 1800 THEN '10-30 min'
    ELSE '> 30 min (super engaged)'
  END
ORDER BY
  CASE session_length
    WHEN '< 1 min (bounced)' THEN 1
    WHEN '1-5 min' THEN 2
    WHEN '5-10 min' THEN 3
    WHEN '10-30 min' THEN 4
    WHEN '> 30 min (super engaged)' THEN 5
  END;

-- ============================================================================
-- 10. REAL-TIME DASHBOARD (Run every minute)
-- ============================================================================
-- What's happening RIGHT NOW?

SELECT
  'Last Hour Activity' as metric,
  COUNT(DISTINCT user_id) as active_users,
  COUNT(*) as total_events,
  COUNT(*) FILTER (WHERE event_name = 'ai_request_completed') as ai_requests,
  COUNT(*) FILTER (WHERE event_name = 'referral_link_shared') as shares,
  COUNT(*) FILTER (WHERE event_name = 'subscription_completed') as purchases
FROM analytics_events
WHERE created_at > NOW() - INTERVAL '1 hour';

-- ============================================================================
-- BONUS: Calculate K-Factor for Today
-- ============================================================================

SELECT calculate_k_factor(CURRENT_DATE) as todays_k_factor;

-- If K > 1, you're going VIRAL! 🚀
-- If K > 0.5, you're growing sustainably 📈
-- If K < 0.2, need to improve viral mechanics ⚠️
