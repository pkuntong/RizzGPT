# 🚀 DEPLOY ANALYTICS SCHEMA NOW

## Quick Deploy Steps:

### Option 1: Supabase Dashboard (EASIEST - 2 minutes)

1. **Open Supabase Dashboard**
   - Go to: https://supabase.com/dashboard
   - Select your RizzGPT project

2. **Open SQL Editor**
   - Click "SQL Editor" in left sidebar
   - Click "New query"

3. **Copy & Paste SQL**
   - Open file: `supabase_migrations/analytics_schema.sql`
   - Copy ALL contents (401 lines)
   - Paste into SQL Editor

4. **Run Migration**
   - Click "Run" button (or Cmd+Enter)
   - Wait 5-10 seconds for completion
   - Should see: "Success. No rows returned"

5. **Verify Tables Created**
   - Click "Table Editor" in left sidebar
   - You should see these new tables:
     - ✅ analytics_events
     - ✅ user_sessions
     - ✅ user_cohorts
     - ✅ daily_metrics
     - ✅ funnel_steps
     - ✅ feature_flags
     - ✅ user_feature_flags
     - ✅ beta_feedback

---

### Option 2: Supabase CLI (If you have it installed)

```bash
cd /Users/gnotnuk/Documents/RizzGPT

# Link to your project (first time only)
supabase link --project-ref YOUR_PROJECT_REF

# Push migration
supabase db push

# Or run specific file
supabase db execute --file supabase_migrations/analytics_schema.sql
```

---

## ✅ Verification Checklist

After running the migration, verify:

1. **Tables exist** (8 tables)
   - Go to Table Editor → see all 8 tables listed

2. **RPC functions exist** (4 functions)
   ```sql
   -- Test in SQL Editor:
   SELECT routine_name
   FROM information_schema.routines
   WHERE routine_schema = 'public'
   AND routine_name LIKE 'track%' OR routine_name LIKE 'calculate%';
   ```

   Should return:
   - track_event
   - calculate_k_factor
   - get_user_analytics_summary
   - aggregate_daily_metrics

3. **Test insert event**
   ```sql
   -- Test in SQL Editor:
   SELECT track_event(
     '00000000-0000-0000-0000-000000000000'::uuid,
     'test_event',
     'user_action',
     '{"test": true}'::jsonb
   );
   ```

   Should return a UUID (event ID)

4. **Check RLS policies**
   ```sql
   -- Verify RLS is enabled:
   SELECT tablename, rowsecurity
   FROM pg_tables
   WHERE schemaname = 'public'
   AND tablename LIKE '%analytics%';
   ```

   All should show: rowsecurity = true

---

## 🐛 Troubleshooting

**Error: "permission denied for schema public"**
- Solution: Make sure you're logged in as project owner
- Or add: `GRANT ALL ON SCHEMA public TO authenticated;`

**Error: "function already exists"**
- Solution: The schema was already deployed, you're good!
- Or run: `DROP FUNCTION IF EXISTS track_event CASCADE;` first

**Error: "uuid_generate_v4 does not exist"**
- Solution: Enable uuid extension:
  ```sql
  CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
  ```

---

## 📊 Next: Test Analytics

Once deployed, move to step 2: Test analytics end-to-end!

The app is already instrumented and ready to send events. Just need to:
1. Launch app in simulator
2. Sign up / log in
3. Use features (conversation starters, success tracker, etc.)
4. Check Supabase → analytics_events table for data!

---

## 🎯 You're Deploying:

- **8 tables** for comprehensive analytics
- **4 SQL functions** for data processing
- **RLS policies** for data security
- **Indexes** for query performance
- **K-factor calculation** for viral metrics
- **Cohort tracking** for retention analysis

Let's make this data-driven! 🚀
