-- 🔍 VERIFY ANALYTICS SCHEMA DEPLOYED SUCCESSFULLY

-- 1. Check all tables exist (should return 8 rows)
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
  AND (
    table_name = 'analytics_events'
    OR table_name = 'user_sessions'
    OR table_name = 'user_cohorts'
    OR table_name = 'daily_metrics'
    OR table_name = 'funnel_steps'
    OR table_name = 'feature_flags'
    OR table_name = 'user_feature_flags'
    OR table_name = 'beta_feedback'
  )
ORDER BY table_name;

-- 2. Check functions exist (should return 4 rows)
SELECT routine_name, routine_type
FROM information_schema.routines
WHERE routine_schema = 'public'
  AND (
    routine_name = 'track_event'
    OR routine_name = 'calculate_k_factor'
    OR routine_name = 'update_daily_metrics'
    OR routine_name = 'get_user_analytics_summary'
  )
ORDER BY routine_name;

-- 3. Check feature flags (should return 3 rows)
SELECT flag_key, flag_name, is_enabled
FROM feature_flags
ORDER BY flag_key;

-- 4. Test track_event function
SELECT track_event(
  '00000000-0000-0000-0000-000000000000'::uuid,
  'test_deployment',
  'user_action',
  '{"test": "successful"}'::jsonb,
  'test_session_123',
  'ios'
) as test_event_id;

-- 5. Verify test event was created
SELECT * FROM analytics_events
WHERE event_name = 'test_deployment'
ORDER BY created_at DESC
LIMIT 1;

-- ✅ If all queries succeed, your analytics is LIVE! 🚀
