# 🧪 TEST ANALYTICS END-TO-END

## Test Plan (5 minutes)

### Prerequisites:
✅ Analytics schema deployed to Supabase
✅ App builds successfully (already done!)
✅ Supabase credentials in SupabaseConfig.swift

---

## Test Scenarios

### Scenario 1: App Launch & Session Tracking
**Steps:**
1. Launch app in Simulator (Cmd+R in Xcode)
2. Wait for splash screen
3. Navigate to login/signup screen

**Expected Analytics Events:**
- ✅ `app_launched` (from RizzGPTApp.swift)
- ✅ New session created in `user_sessions` table
- ✅ Session ID generated and tracked

**Verify in Supabase:**
```sql
SELECT * FROM analytics_events
WHERE event_name = 'app_launched'
ORDER BY created_at DESC
LIMIT 5;

SELECT * FROM user_sessions
ORDER BY started_at DESC
LIMIT 5;
```

---

### Scenario 2: User Signup (Anonymous → Authenticated)
**Steps:**
1. Click "Create Account"
2. Enter: email, password, full name
3. Click "Sign Up"
4. Should log in automatically

**Expected Analytics Events:**
- ✅ `signup_started` (from AuthService)
- ✅ `signup_completed` (from AuthService)
- ✅ Anonymous events flushed to database
- ✅ Funnel step: "onboarding/signup_complete"

**Verify in Supabase:**
```sql
-- Check signup events
SELECT * FROM analytics_events
WHERE event_name IN ('signup_started', 'signup_completed')
ORDER BY created_at DESC;

-- Check funnel tracking
SELECT * FROM funnel_steps
WHERE funnel_name = 'onboarding'
ORDER BY created_at DESC;

-- Check user cohort created
SELECT * FROM user_cohorts
ORDER BY signup_date DESC
LIMIT 5;
```

---

### Scenario 3: AI Feature Usage (Conversation Starters)
**Steps:**
1. Navigate to Conversation Starters tab
2. Enter match name: "Sarah"
3. Add interest: "hiking"
4. Select attention grabber: "Shared interest"
5. Click "Generate Openers"
6. Wait for results

**Expected Analytics Events:**
- ✅ `screen_viewed` (ConversationStarter)
- ✅ `ai_request_started` (with properties: feature, attention_grabber, interests)
- ✅ `conversation_starter_generated` (with response time)
- ✅ `ai_request_completed` (performance metrics)

**Verify in Supabase:**
```sql
-- Check AI requests
SELECT
  event_name,
  properties->>'feature' as feature,
  properties->>'response_time_ms' as response_time,
  created_at
FROM analytics_events
WHERE event_name LIKE '%ai_request%'
ORDER BY created_at DESC;

-- Check screen views
SELECT
  properties->>'screen_name' as screen,
  COUNT(*) as views
FROM analytics_events
WHERE event_name = 'screen_viewed'
GROUP BY properties->>'screen_name';
```

---

### Scenario 4: Paywall Trigger (Hit Daily Limit)
**Steps:**
1. Use Conversation Starters 6+ times (more than daily limit)
2. Should see limit alert
3. Paywall should appear

**Expected Analytics Events:**
- ✅ `paywall_viewed` (with trigger: "conversation_starter_limit")
- ✅ Properties include: feature, trigger source

**Verify in Supabase:**
```sql
SELECT
  event_name,
  properties->>'trigger' as trigger,
  properties->>'feature' as feature,
  created_at
FROM analytics_events
WHERE event_name = 'paywall_viewed'
ORDER BY created_at DESC;
```

---

### Scenario 5: Success Tracking (Baseline Setup)
**Steps:**
1. Navigate to Success Tracker tab
2. Click "Set Up Baseline"
3. Enter current metrics:
   - Matches: 10
   - Responses: 5
   - Dates: 2
   - Conversations: 8
4. Click "Save Baseline"

**Expected Analytics Events:**
- ✅ `baseline_setup_started`
- ✅ `baseline_setup_completed`
- ✅ Funnel step: "success_tracking/baseline_complete"

**Verify in Supabase:**
```sql
-- Check baseline events
SELECT * FROM analytics_events
WHERE event_name LIKE '%baseline%'
ORDER BY created_at DESC;

-- Check success tracking funnel
SELECT * FROM funnel_steps
WHERE funnel_name = 'success_tracking'
ORDER BY created_at DESC;
```

---

### Scenario 6: Referral Link Sharing
**Steps:**
1. Navigate to Referral tab
2. Click "Copy Link" button
3. Click "Share" button (triggers system share sheet)

**Expected Analytics Events:**
- ✅ `referral_link_copied` (with referral code)
- ✅ `referral_link_shared` (with method: "system_share_sheet")

**Verify in Supabase:**
```sql
SELECT
  event_name,
  properties->>'code' as referral_code,
  properties->>'method' as share_method,
  created_at
FROM analytics_events
WHERE event_name LIKE '%referral%'
ORDER BY created_at DESC;
```

---

### Scenario 7: App Backgrounding (Session End)
**Steps:**
1. Press Cmd+Shift+H (home button) to background app
2. Wait 2 seconds

**Expected Analytics Events:**
- ✅ `app_backgrounded`
- ✅ Session updated with `ended_at` and `duration_seconds`

**Verify in Supabase:**
```sql
-- Check session duration
SELECT
  session_id,
  started_at,
  ended_at,
  duration_seconds,
  events_count
FROM user_sessions
WHERE ended_at IS NOT NULL
ORDER BY started_at DESC
LIMIT 5;
```

---

## 🎯 Success Criteria

All tests pass if:
- ✅ Events appear in `analytics_events` table within 1-2 seconds
- ✅ Session tracking works (start/end times recorded)
- ✅ Properties contain expected data (feature names, metrics, etc.)
- ✅ Funnel steps recorded correctly
- ✅ User cohort created on signup
- ✅ No console errors related to analytics

---

## 🐛 Common Issues & Fixes

**Issue: No events appearing in database**
- Check Xcode console for errors
- Verify Supabase URL/Key in SupabaseConfig.swift
- Check RLS policies allow inserts from authenticated users
- Try: `await analytics.track(.appLaunched, category: .userAction)` manually

**Issue: "User not authenticated" errors**
- Analytics works for anonymous users too (buffered in UserDefaults)
- After signup, anonymous events should flush
- Check: `UserDefaults.standard.array(forKey: "anonymousEvents")`

**Issue: Session not ending**
- Session end triggered by app backgrounding
- May need to wait 2-3 seconds for async call to complete
- Check Xcode console for "📊 Session ended" log

---

## 📊 Quick Health Check Query

Run this to see overall analytics health:

```sql
SELECT
  event_category,
  event_name,
  COUNT(*) as event_count,
  MAX(created_at) as last_seen
FROM analytics_events
GROUP BY event_category, event_name
ORDER BY event_category, event_count DESC;
```

Should show events from all categories:
- user_action
- onboarding
- feature_usage
- success_tracking
- viral_loop
- revenue

---

## ✅ Next Step

Once all tests pass, move to #3: Build Viral Metrics Dashboard!

We'll create SQL queries to visualize:
- K-factor (viral coefficient)
- Referral conversion rates
- Daily/Weekly/Monthly active users
- Cohort retention curves
- Feature usage heatmap
