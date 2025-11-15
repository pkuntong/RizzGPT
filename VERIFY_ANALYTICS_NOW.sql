-- ============================================================================
-- VERIFY ANALYTICS IS WORKING
-- ============================================================================
-- Run this in Supabase SQL Editor to check if events are being tracked
-- ============================================================================

SELECT '📊 ANALYTICS VERIFICATION' as status;
SELECT '=================================' as divider;

-- 1. Check if analytics tables exist
SELECT '' as step;
SELECT '1️⃣ Analytics Tables:' as info;
SELECT
    table_name,
    (SELECT COUNT(*) FROM information_schema.columns
     WHERE table_schema = 'public' AND t.table_name = information_schema.columns.table_name) as column_count
FROM information_schema.tables t
WHERE table_schema = 'public'
  AND table_name IN ('analytics_events', 'user_sessions', 'user_cohorts',
                     'daily_metrics', 'funnel_steps', 'beta_feedback')
ORDER BY table_name;

-- 2. Count total events
SELECT '' as step;
SELECT '2️⃣ Total Events Tracked:' as info;
SELECT
    COUNT(*) as total_events,
    COUNT(DISTINCT user_id) as unique_users,
    COUNT(DISTINCT session_id) as unique_sessions,
    MIN(created_at) as first_event,
    MAX(created_at) as last_event
FROM analytics_events;

-- 3. Recent events (last 20)
SELECT '' as step;
SELECT '3️⃣ Recent Events (last 20):' as info;
SELECT
    event_name,
    event_category,
    TO_CHAR(created_at, 'YYYY-MM-DD HH24:MI:SS') as timestamp,
    SUBSTRING(session_id, 1, 8) as session_short
FROM analytics_events
ORDER BY created_at DESC
LIMIT 20;

-- 4. Events by category
SELECT '' as step;
SELECT '4️⃣ Events by Category:' as info;
SELECT
    event_category,
    COUNT(*) as event_count,
    COUNT(DISTINCT user_id) as unique_users,
    COUNT(DISTINCT DATE(created_at)) as days_active
FROM analytics_events
GROUP BY event_category
ORDER BY event_count DESC;

-- 5. Top event types
SELECT '' as step;
SELECT '5️⃣ Top Event Types:' as info;
SELECT
    event_name,
    event_category,
    COUNT(*) as count
FROM analytics_events
GROUP BY event_name, event_category
ORDER BY count DESC
LIMIT 15;

-- 6. Active sessions
SELECT '' as step;
SELECT '6️⃣ Session Summary:' as info;
SELECT
    COUNT(*) as total_sessions,
    COUNT(*) FILTER (WHERE ended_at IS NULL) as active_sessions,
    COUNT(*) FILTER (WHERE ended_at IS NOT NULL) as completed_sessions,
    ROUND(AVG(duration_seconds)) as avg_duration_sec,
    ROUND(AVG(events_count)) as avg_events_per_session
FROM user_sessions;

-- 7. Check if VIPLIFE4 redemptions are tracked
SELECT '' as step;
SELECT '7️⃣ Promo Code Redemptions:' as info;
SELECT
    pc.code,
    pc.discount_type,
    COUNT(pcr.id) as total_redemptions,
    pc.current_uses as recorded_uses
FROM promo_codes pc
LEFT JOIN promo_code_redemptions pcr ON pc.id = pcr.promo_code_id
WHERE pc.code = 'VIPLIFE4'
GROUP BY pc.id, pc.code, pc.discount_type, pc.current_uses;

-- 8. User cohorts
SELECT '' as step;
SELECT '8️⃣ User Cohorts:' as info;
SELECT
    signup_date,
    COUNT(*) as users,
    acquisition_channel
FROM user_cohorts
GROUP BY signup_date, acquisition_channel
ORDER BY signup_date DESC
LIMIT 10;

-- ============================================================================
-- FINAL STATUS
-- ============================================================================

SELECT '' as step;
SELECT CASE
    WHEN (SELECT COUNT(*) FROM analytics_events) > 0
    THEN '✅ ANALYTICS IS WORKING!'
    ELSE '❌ No events found - analytics may not be tracking'
END as final_status;

SELECT CASE
    WHEN (SELECT COUNT(*) FROM analytics_events) > 0
    THEN 'Events are being tracked! Check the results above for details.'
    ELSE 'No events found. Make sure the app is running and you''ve used features.'
END as message;
