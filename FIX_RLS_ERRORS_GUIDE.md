# 🔒 FIX RLS SECURITY ERRORS - DO THIS NOW

## ⚠️ The Problem

Your Supabase Security Advisor detected **4 critical security errors**:
- ❌ RLS Disabled on `public.daily_metrics`
- ❌ RLS Disabled on `public.feature_usage`
- ❌ RLS Disabled on `public.feature_flags`
- ❌ RLS Disabled on `public.user_feature_flags`

**What this means:** These tables are currently accessible without proper authentication checks, which is a security risk for production apps.

**What we're doing:** Enabling Row Level Security (RLS) and adding proper access policies.

---

## ✅ Quick 3-Minute Fix

### Step 1: Open Supabase Dashboard
1. Go to: https://supabase.com/dashboard
2. Login with your account
3. Select your **RizzGPT** project

### Step 2: Open SQL Editor
1. Click **"SQL Editor"** in the left sidebar
2. Click **"New query"** button (top right)

### Step 3: Copy & Paste the Fix
1. Open file: `/Users/gnotnuk/Documents/RizzGPT/supabase_migrations/FIX_RLS_ERRORS.sql`
2. Press `Cmd+A` to select all
3. Press `Cmd+C` to copy
4. Go back to Supabase SQL Editor
5. Press `Cmd+V` to paste

### Step 4: Run Migration
1. Click the **"Run"** button (or press `Cmd+Enter`)
2. Wait 5-10 seconds
3. You should see: **"Success"** ✅

### Step 5: Verify RLS is Enabled

Run this verification query in SQL Editor:

```sql
SELECT 
    schemaname,
    tablename,
    rowsecurity AS rls_enabled
FROM pg_tables
WHERE schemaname = 'public'
AND tablename IN ('daily_metrics', 'feature_flags', 'user_feature_flags', 'feature_usage')
ORDER BY tablename;
```

**Expected Result:** All tables should show `rls_enabled = true` ✅

### Step 6: Check Security Advisor

1. Go to **"Advisors"** → **"Security Advisor"** in left sidebar
2. Click **"Refresh"** button (top right)
3. The 4 RLS errors should now be **GONE** ✅

---

## 🎯 What Was Fixed

### 1. Daily Metrics Table
- **Enabled RLS:** ✅
- **Who can access:** Service role only (for analytics aggregation)
- **Why:** This table contains aggregated business metrics - only backend services should access it

### 2. Feature Flags Table
- **Enabled RLS:** ✅
- **Who can read:** All authenticated users (to check feature availability)
- **Who can write:** Service role only (admin operations)
- **Why:** Users need to read flags to enable/disable features, but only admins should modify them

### 3. User Feature Flags Table
- **Enabled RLS:** ✅
- **Who can access:** Users can see their own feature flag assignments
- **Who can write:** Service role (for A/B testing assignments)
- **Why:** Users should see which experiments they're in, but not modify assignments

### 4. Feature Usage Table (if exists)
- **Enabled RLS:** ✅
- **Who can access:** Users can see their own usage, service role can see all
- **Why:** Privacy - users should only see their own feature usage data

---

## 🔍 How to Use This in Your App

### Reading Feature Flags (Frontend)

```swift
// In your Swift app
func checkFeatureFlag(flagKey: String) async -> Bool {
    let response = await supabase
        .from("feature_flags")
        .select("is_enabled")
        .eq("flag_key", value: flagKey)
        .single()
        .execute()
    
    return response.value?.isEnabled ?? false
}

// Example usage
if await checkFeatureFlag("ai_avatars") {
    // Show AI avatar feature
}
```

### Checking User's A/B Test Variant

```swift
func getUserVariant(flagKey: String) async -> String? {
    let response = await supabase
        .from("user_feature_flags")
        .select("variant")
        .eq("flag_key", value: flagKey)
        // RLS automatically filters to current user
        .single()
        .execute()
    
    return response.value?.variant
}
```

---

## 🐛 Troubleshooting

### Error: "permission denied for table"
- **Cause:** The fix wasn't applied yet
- **Solution:** Make sure you ran the SQL migration in Step 4

### Error: "policy already exists"
- **Cause:** You ran the migration twice
- **Solution:** This is fine! The migration is idempotent (safe to run multiple times)

### Security Advisor still shows errors after refresh
- **Cause:** Cache delay
- **Solution:** Wait 30 seconds and refresh again. If still showing, re-run Step 6 verification query

### Can't read feature flags in app
- **Cause:** User isn't authenticated
- **Solution:** Make sure you're calling Supabase with authenticated session
```swift
// Ensure user is logged in first
guard supabase.auth.currentSession != nil else {
    print("User not authenticated")
    return
}
```

---

## ✅ After You're Done

Once the migration is complete:

1. ✅ All 4 RLS errors will be resolved
2. ✅ Your production app will be more secure
3. ✅ Feature flags system will work properly
4. ✅ Analytics data will be properly protected

**You're good to go!** 🚀

---

## 📚 Learn More About RLS

**What is Row Level Security (RLS)?**
- Database-level access control
- Ensures users can only access their own data
- Required for production apps to pass security audits

**Why is it important?**
- Prevents unauthorized data access
- GDPR/privacy compliance
- App Store security requirements

**Supabase RLS Docs:** https://supabase.com/docs/guides/auth/row-level-security
