---
description: Fix RLS Security Errors in Supabase
---

# Fix RLS Security Errors

This workflow fixes the 4 Row Level Security (RLS) errors shown in Supabase Security Advisor.

## Prerequisites
- Access to Supabase Dashboard
- Project: RizzGPT

## Steps

### 1. Open Supabase Dashboard
Navigate to https://supabase.com/dashboard and select your RizzGPT project.

### 2. Access SQL Editor
Click **"SQL Editor"** in the left sidebar, then click **"New query"** in the top right.

### 3. Copy the Migration File
Open the file: `/Users/gnotnuk/Documents/RizzGPT/supabase_migrations/FIX_RLS_ERRORS.sql`

Press `Cmd+A` to select all, then `Cmd+C` to copy.

### 4. Paste and Run
In the Supabase SQL Editor:
- Press `Cmd+V` to paste the migration SQL
- Press `Cmd+Enter` (or click "Run" button)
- Wait 5-10 seconds for completion

### 5. Verify the Fix
Run this verification query in SQL Editor:

```sql
SELECT 
    tablename,
    rowsecurity AS rls_enabled
FROM pg_tables
WHERE schemaname = 'public'
AND tablename IN ('daily_metrics', 'feature_flags', 'user_feature_flags', 'feature_usage')
ORDER BY tablename;
```

Expected result: All tables should show `rls_enabled = true` ✅

### 6. Refresh Security Advisor
Go to **"Advisors"** → **"Security Advisor"** and click **"Refresh"**.

The 4 RLS errors should now be **resolved** ✅

## Expected Outcome
- ✅ All 4 security errors resolved
- ✅ Tables properly protected with Row Level Security
- ✅ Production-ready security posture

## Troubleshooting
- If you see "policy already exists" - this is fine, migration was run before
- If you see "permission denied" - ensure you're logged in as project owner
- If errors persist after refresh - wait 30 seconds and try again

## Related Files
- Migration: `supabase_migrations/FIX_RLS_ERRORS.sql`
- Quick Reference: `QUICK_RLS_FIX.sql`
- Full Guide: `FIX_RLS_ERRORS_GUIDE.md`
- Summary: `RLS_FIX_SUMMARY.md`
