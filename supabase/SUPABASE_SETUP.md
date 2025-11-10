# Supabase Backend Setup for RizzGPT

## 🎯 Overview

Complete production-ready Supabase backend with:
- ✅ 11 database tables with proper relationships
- ✅ Row Level Security (RLS) on all tables
- ✅ Helper functions for business logic
- ✅ Triggers for auto-updates
- ✅ GDPR compliance functions
- ✅ Rate limiting system
- ✅ Audit logging

## 📋 Your Supabase Project Details

**Project URL**: `https://sbhjbqbdtyyybiqsoxcr.supabase.co`

**Anon Key** (Public - safe to use in iOS app):
```
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InNiaGpicWJkdHl5eWJpcXNveGNyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjAzNTU1NzYsImV4cCI6MjA3NTkzMTU3Nn0.9mZKtBtY_89QmFyekEjjjCPkgVjFrwXFQ28RWphm3vI
```

## 🚀 Quick Setup (5 Minutes)

### Step 1: Apply Database Schema

1. Go to https://supabase.com/dashboard/project/sbhjbqbdtyyybiqsoxcr
2. Click **SQL Editor** in left sidebar
3. Click **+ New Query**
4. Copy entire contents of `schema.sql`
5. Paste and click **Run**
6. Wait for "Success" message (~30 seconds)

### Step 2: Apply RLS Policies

1. In SQL Editor, click **+ New Query** again
2. Copy entire contents of `rls_policies.sql`
3. Paste and click **Run**
4. Wait for "Success" message (~20 seconds)

### Step 3: Verify Setup

Run this query to verify tables were created:
```sql
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;
```

You should see:
- app_usage
- audit_log
- chat_responses
- conversation_starters
- conversations
- dating_strategies
- feedback
- profiles
- rate_limits
- referrals
- subscription_events
- success_metrics
- users

### Step 4: Enable Authentication Providers

#### Email Authentication (Required)

1. Go to **Authentication** → **Providers**
2. Enable **Email** provider
3. Configure settings:
   - ✅ Enable email confirmations (recommended)
   - ✅ Enable email change confirmations
   - ✅ Secure email change
4. Click **Save**

#### Apple Sign In (Recommended)

**⚠️ IMPORTANT:** Apple Sign In is currently disabled in your project. You must enable it:

1. In **Authentication** → **Providers**
2. Find **Apple** in the list
3. Click the **toggle switch** to enable it
4. Click **Save**

**That's it!** The default configuration works for iOS apps.

**Note:** For production, you may want to configure custom Apple credentials in Apple Developer Console, but it's not required for basic functionality.

#### Google Sign In (Optional)

1. Enable **Google** provider if you want Google Sign In
2. You'll need to configure OAuth credentials

### Step 5: Configure Email Templates

1. Go to **Authentication** → **Email Templates**
2. Customize:
   - **Confirm signup** - Welcome message
   - **Magic link** - Passwordless login
   - **Change email** - Confirmation
   - **Reset password** - Password recovery

## 📱 iOS Integration

### Install Supabase Swift SDK

Add to your `Package.swift` or via Xcode SPM:

```
https://github.com/supabase-community/supabase-swift
```

Version: `2.0.0` or later

### Configuration

Your iOS app will use these constants:

```swift
// SupabaseConfig.swift
enum SupabaseConfig {
    static let url = "https://sbhjbqbdtyyybiqsoxcr.supabase.co"
    static let anonKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InNiaGpicWJkdHl5eWJpcXNveGNyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjAzNTU1NzYsImV4cCI6MjA3NTkzMTU3Nn0.9mZKtBtY_89QmFyekEjjjCPkgVjFrwXFQ28RWphm3vI"
}
```

## 🗄️ Database Schema Overview

### Core Tables

**users** - Main user accounts
- Email/password authentication
- Subscription status tracking
- Daily AI request limits
- Referral system

**profiles** - Dating profile data
- Bio and photos
- Profile scoring (0-10)
- Optimization suggestions
- Analysis history

**conversations** - Dating conversations
- Match information
- Conversation context
- Success tracking

**conversation_starters** - AI openers
- Generated starters
- Success rates
- Favorites system
- Usage tracking

**chat_responses** - AI responses
- Original messages
- AI suggestions
- Chosen responses
- Tone and context

**dating_strategies** - Personalized strategies
- Assessment results
- Weekly goals
- Action items
- Achievements

### Analytics Tables

**success_metrics** - User outcomes
- Matches, replies, dates
- Time-based aggregation
- Source tracking

**app_usage** - Feature usage
- Session tracking
- Feature analytics
- Device information

**subscription_events** - Payment history
- Trial starts
- Subscriptions
- Renewals
- Cancellations

### Support Tables

**feedback** - User feedback
- Bug reports
- Feature requests
- Ratings

**referrals** - Referral tracking
- Referral codes
- Reward status
- Conversion tracking

**audit_log** - Security audit trail
- Sensitive data access
- User actions
- Compliance

**rate_limits** - API protection
- Per-user limits
- Endpoint tracking
- Time windows

## 🔐 Security Features

### Row Level Security (RLS)

All tables have RLS enabled. Users can only:
- ✅ View their own data
- ✅ Create their own records
- ✅ Update their own records
- ✅ Delete their own records

Service role (backend) can access all data for:
- Analytics
- Subscription webhooks
- Admin operations

### Rate Limiting

Built-in rate limiting function:
```sql
SELECT check_rate_limit('api_endpoint', 100, 60);
-- Returns true if under limit, false if exceeded
-- 100 requests per 60 minutes by default
```

### GDPR Compliance

**Data Export**:
```sql
SELECT export_user_data(auth.uid());
-- Returns all user data as JSON
```

**Data Deletion**:
```sql
SELECT delete_user_data(auth.uid());
-- Deletes all user data permanently
```

## 🔧 Useful Database Functions

### Check AI Request Limit
```sql
SELECT can_make_ai_request(auth.uid());
-- Returns true if user can make another AI request
```

### Increment AI Counter
```sql
SELECT increment_ai_requests(auth.uid());
-- Increments daily and total AI request counters
```

### Track Success Metric
```sql
SELECT track_success_metric(
    auth.uid(),
    'reply',  -- metric_type
    1,        -- metric_value
    'tinder', -- source (optional)
    '{"message_id": "123"}'::jsonb  -- context (optional)
);
```

### Calculate Profile Score
```sql
SELECT calculate_profile_score(profile_id);
-- Returns score 0-10 based on photos and bio
```

### Get User Stats
```sql
SELECT get_user_stats(auth.uid());
-- Returns comprehensive user statistics as JSON
```

### Check Premium Status
```sql
SELECT is_premium_user();
-- Returns true if user has active premium subscription
```

### Check Trial Status
```sql
SELECT is_trial_active();
-- Returns true if user is in trial period
```

## 📊 Example Queries

### Get Recent Conversations
```sql
SELECT * FROM conversations
WHERE user_id = auth.uid()
ORDER BY created_at DESC
LIMIT 10;
```

### Get Favorite Starters
```sql
SELECT * FROM conversation_starters
WHERE user_id = auth.uid()
AND is_favorite = true
ORDER BY created_at DESC;
```

### Get Success Metrics (Last 30 Days)
```sql
SELECT
    metric_type,
    SUM(metric_value) as total,
    COUNT(*) as count
FROM success_metrics
WHERE user_id = auth.uid()
AND date >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY metric_type;
```

### Get Weekly AI Usage
```sql
SELECT
    DATE_TRUNC('week', created_at) as week,
    COUNT(*) as requests
FROM chat_responses
WHERE user_id = auth.uid()
GROUP BY week
ORDER BY week DESC
LIMIT 12;
```

## 🔄 Real-time Subscriptions

Enable real-time updates in iOS app:

```swift
// Subscribe to profile changes
let subscription = supabase
    .from("profiles")
    .on(.update) { payload in
        print("Profile updated: \(payload)")
    }
    .subscribe()

// Subscribe to new conversation starters
let startersSubscription = supabase
    .from("conversation_starters")
    .on(.insert) { payload in
        print("New starter: \(payload)")
    }
    .subscribe()
```

## 📈 Analytics Dashboard Queries

### Daily Active Users
```sql
SELECT
    DATE(last_seen_at) as date,
    COUNT(DISTINCT id) as dau
FROM users
WHERE last_seen_at >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY date
ORDER BY date DESC;
```

### Subscription Revenue (MRR)
```sql
SELECT
    subscription_status,
    COUNT(*) as subscribers,
    CASE
        WHEN subscription_status = 'premium_monthly' THEN COUNT(*) * 19.99
        WHEN subscription_status = 'premium_yearly' THEN COUNT(*) * 199.99 / 12
        ELSE 0
    END as mrr
FROM users
WHERE subscription_status IN ('premium_monthly', 'premium_yearly')
AND (subscription_expires_at IS NULL OR subscription_expires_at > NOW())
GROUP BY subscription_status;
```

### Feature Usage Breakdown
```sql
SELECT
    feature_used,
    COUNT(*) as usage_count,
    COUNT(DISTINCT user_id) as unique_users
FROM app_usage
WHERE timestamp >= CURRENT_DATE - INTERVAL '7 days'
GROUP BY feature_used
ORDER BY usage_count DESC;
```

### Conversion Funnel
```sql
SELECT
    'Total Users' as stage,
    COUNT(*) as count,
    100.0 as percentage
FROM users
UNION ALL
SELECT
    'Completed Onboarding' as stage,
    COUNT(*) as count,
    COUNT(*) * 100.0 / (SELECT COUNT(*) FROM users) as percentage
FROM users WHERE onboarding_completed = true
UNION ALL
SELECT
    'Made AI Request' as stage,
    COUNT(*) as count,
    COUNT(*) * 100.0 / (SELECT COUNT(*) FROM users) as percentage
FROM users WHERE total_ai_requests > 0
UNION ALL
SELECT
    'Premium Subscribers' as stage,
    COUNT(*) as count,
    COUNT(*) * 100.0 / (SELECT COUNT(*) FROM users) as percentage
FROM users WHERE subscription_status LIKE 'premium%';
```

## 🚨 Monitoring & Alerts

### Set Up Alerts in Supabase

1. Go to **Database** → **Replication**
2. Set up webhooks for critical events:
   - New user signups
   - Subscription changes
   - High error rates
   - Database size warnings

### Error Tracking Query
```sql
SELECT
    DATE_TRUNC('hour', created_at) as hour,
    COUNT(*) as error_count
FROM audit_log
WHERE action = 'ERROR'
AND created_at >= NOW() - INTERVAL '24 hours'
GROUP BY hour
ORDER BY hour DESC;
```

## 🔧 Maintenance Tasks

### Daily: Reset AI Request Counters
```sql
SELECT reset_daily_ai_requests();
```

*Schedule this with Supabase Edge Functions or cron job*

### Weekly: Clean Old Usage Data
```sql
DELETE FROM app_usage
WHERE timestamp < NOW() - INTERVAL '90 days';
```

### Monthly: Archive Old Metrics
```sql
-- Move to cold storage or aggregate
SELECT * FROM success_metrics
WHERE date < CURRENT_DATE - INTERVAL '365 days';
```

## 🛠️ Troubleshooting

### Issue: RLS Blocking Queries

**Problem**: Queries return empty even though data exists

**Solution**: Check if user is authenticated:
```sql
SELECT auth.uid();  -- Should return user UUID
```

### Issue: Function Not Found

**Problem**: `ERROR: function does not exist`

**Solution**: Re-run `schema.sql` to create functions

### Issue: Rate Limit Errors

**Problem**: Users hitting rate limits

**Solution**: Adjust limits in `check_rate_limit()` function or grant premium status

### Issue: Subscription Not Updating

**Problem**: Premium features not unlocking

**Solution**: Verify subscription_events table and check `subscription_expires_at`:
```sql
SELECT * FROM users WHERE id = 'user-uuid';
```

## 📚 Next Steps

1. ✅ Apply schema and RLS policies (you just did this!)
2. ⏭️ Install Supabase Swift SDK in Xcode
3. ⏭️ Create AuthService and DatabaseService (see iOS integration files)
4. ⏭️ Test authentication flow
5. ⏭️ Implement real-time sync
6. ⏭️ Set up Edge Functions for webhooks
7. ⏭️ Configure monitoring and alerts

## 🔗 Resources

- **Supabase Docs**: https://supabase.com/docs
- **Swift Client**: https://github.com/supabase-community/supabase-swift
- **Dashboard**: https://supabase.com/dashboard/project/sbhjbqbdtyyybiqsoxcr
- **API Docs**: https://sbhjbqbdtyyybiqsoxcr.supabase.co/rest/v1/

---

**Your backend is production-ready!** 🎉

All tables, security policies, and functions are configured. You can now start building the iOS integration.
