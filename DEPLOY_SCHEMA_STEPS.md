# 🚀 DEPLOY ANALYTICS SCHEMA - DO THIS NOW

## Quick 2-Minute Deploy

### Step 1: Open Supabase Dashboard
1. Go to: https://supabase.com/dashboard
2. Login with your account
3. Select your **RizzGPT** project

### Step 2: Open SQL Editor
1. Click **"SQL Editor"** in the left sidebar
2. Click **"New query"** button (top right)

### Step 3: Copy & Paste SQL
1. Open file: `/Users/gnotnuk/Documents/RizzGPT/supabase_migrations/analytics_schema.sql`
2. Press `Cmd+A` to select all
3. Press `Cmd+C` to copy
4. Go back to Supabase SQL Editor
5. Press `Cmd+V` to paste

### Step 4: Run Migration
1. Click the **"Run"** button (or press `Cmd+Enter`)
2. Wait 5-10 seconds
3. You should see: **"Success. No rows returned"** ✅

### Step 5: Verify Tables Created
1. Click **"Table Editor"** in left sidebar
2. You should see these NEW tables:
   - ✅ `analytics_events`
   - ✅ `user_sessions`
   - ✅ `user_cohorts`
   - ✅ `daily_metrics`
   - ✅ `funnel_steps`
   - ✅ `feature_flags`
   - ✅ `user_feature_flags`
   - ✅ `beta_feedback`

### Step 6: Test It Works

Go back to SQL Editor and run this test:

```sql
-- Test: Insert a test event
SELECT track_event(
  '00000000-0000-0000-0000-000000000000'::uuid,
  'test_event',
  'user_action',
  '{"test": true}'::jsonb
);
```

Should return a UUID (the event ID) ✅

```sql
-- Test: Check the event was saved
SELECT * FROM analytics_events
WHERE event_name = 'test_event'
ORDER BY created_at DESC
LIMIT 1;
```

Should show your test event ✅

---

## ✅ DONE!

Your analytics infrastructure is live!

The app will now automatically:
- Track every user action
- Calculate K-factor daily
- Store session data
- Enable viral metrics dashboard

---

## 🐛 Troubleshooting

**Error: "permission denied"**
- Make sure you're logged in as the project owner
- Or the migration will fail on RLS policies

**Error: "function already exists"**
- Good news! Schema was already deployed
- You can skip to testing the app

**Nothing happens when clicking Run**
- Make sure you pasted the entire SQL file
- Should be 401 lines

---

## Next: Run the App!

Once schema is deployed, the app is ready to track analytics:

```bash
# In Xcode
Cmd+R to run in simulator

# Test these actions:
1. Sign up / Login
2. Generate conversation starters
3. Set up success baseline
4. Copy referral link

# Then check Supabase Table Editor:
- analytics_events should have new rows
- user_sessions should show your session
```

Let's see that data flow! 📊
