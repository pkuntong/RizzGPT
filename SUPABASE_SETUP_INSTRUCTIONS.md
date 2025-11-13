# Supabase Success Tracking Setup

## Step 1: Run the Database Migration

1. Go to your Supabase Dashboard: https://app.supabase.com
2. Select your RizzGPT project
3. Click on **SQL Editor** in the left sidebar
4. Click **New Query**
5. Copy the entire contents of `supabase_migrations/success_tracking_schema.sql`
6. Paste it into the SQL editor
7. Click **Run** or press `Cmd + Enter`

You should see:
```
Success tracking schema created successfully!
Tables: user_success_metrics, success_milestones, feature_usage_analytics, weekly_progress_snapshots
Functions: increment_feature_usage, calculate_improvement_percentage, check_and_award_milestones, create_weekly_snapshot
```

## Step 2: Verify Tables Were Created

In SQL Editor, run:

```sql
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_name IN (
    'user_success_metrics',
    'success_milestones',
    'feature_usage_analytics',
    'weekly_progress_snapshots'
  );
```

You should see all 4 tables listed.

## Step 3: Test with Sample Data (Optional)

⚠️ **This step is OPTIONAL!** The app will work without test data. Skip to "Next Steps" if you don't need to test.

To test the success tracking with sample data for your own user account:

### **Step 3A: Get Your User ID**

Run this (replace with your actual email):
```sql
SELECT id, email FROM auth.users WHERE email = 'paudcin@gmail.com';
```

Copy the `id` (UUID) from the results. Example: `a5fdce86-a2e7-47fe-9ce9-91ea1b560387`

### **Step 3B: Insert Test Metrics**

**Replace BOTH instances of `YOUR_USER_ID` below with your actual UUID:**

```sql
-- Example: Replace YOUR_USER_ID with your UUID from Step 3A
INSERT INTO user_success_metrics (user_id, metric_type, baseline_value, current_value, week_number)
VALUES
  ('a5fdce86-a2e7-47fe-9ce9-91ea1b560387', 'matches', 2, 6, 2),
  ('a5fdce86-a2e7-47fe-9ce9-91ea1b560387', 'responses', 1, 4, 2),
  ('a5fdce86-a2e7-47fe-9ce9-91ea1b560387', 'dates', 0, 1, 2),
  ('a5fdce86-a2e7-47fe-9ce9-91ea1b560387', 'conversations', 3, 10, 2);
```

### **Step 3C: Test Milestone Detection**

**Replace `YOUR_USER_ID` with your actual UUID:**

```sql
-- Example with your UUID
SELECT * FROM check_and_award_milestones('a5fdce86-a2e7-47fe-9ce9-91ea1b560387');
```

### **Step 3D: Verify Milestones**

**Replace `YOUR_USER_ID` with your actual UUID:**

```sql
-- Example with your UUID
SELECT * FROM success_milestones WHERE user_id = 'a5fdce86-a2e7-47fe-9ce9-91ea1b560387';
```

### **Alternative: Use auth.uid() Function**

If you're logged into Supabase with the same account as in your app, you can use:

```sql
-- This automatically uses your logged-in user ID
INSERT INTO user_success_metrics (user_id, metric_type, baseline_value, current_value, week_number)
VALUES
  (auth.uid(), 'matches', 2, 6, 2),
  (auth.uid(), 'responses', 1, 4, 2),
  (auth.uid(), 'dates', 0, 1, 2),
  (auth.uid(), 'conversations', 3, 10, 2);

-- Test milestones
SELECT * FROM check_and_award_milestones(auth.uid());

-- View milestones
SELECT * FROM success_milestones WHERE user_id = auth.uid();
```

## What Was Created

### Tables

1. **user_success_metrics**: Stores baseline and current values for matches, responses, dates, conversations
2. **success_milestones**: Records achievements like "3x improvement" or "first date"
3. **feature_usage_analytics**: Tracks which app features users engage with
4. **weekly_progress_snapshots**: Stores weekly snapshots for trend visualization

### Functions

1. **increment_feature_usage()**: Automatically tracks feature usage
2. **calculate_improvement_percentage()**: Calculates % improvement for any metric
3. **check_and_award_milestones()**: Detects and awards achievement milestones
4. **create_weekly_snapshot()**: Creates weekly progress snapshots

### Security

- Row Level Security (RLS) enabled on all tables
- Users can only access their own data
- Functions run with SECURITY DEFINER for safe execution

## Next Steps

Once the schema is created, the iOS app will automatically:
- Prompt users to set baseline metrics on first launch
- Track weekly progress
- Award milestones when users achieve 3x improvement
- Generate shareable success cards

## Troubleshooting

**Error: "permission denied for table"**
- Make sure you're logged into the correct Supabase project
- Check that RLS policies were created successfully

**Error: "relation already exists"**
- Tables may already exist from a previous migration
- Safe to ignore, or drop tables first: `DROP TABLE IF EXISTS user_success_metrics CASCADE;`

**Can't see data in tables**
- Verify you're using the correct user_id (UUID from auth.users)
- Check RLS policies are allowing access: `SELECT * FROM user_success_metrics;`
