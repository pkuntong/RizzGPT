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

To test the success tracking with sample data for your own user account:

1. Get your user ID by running:
```sql
SELECT id, email FROM auth.users WHERE email = 'YOUR_EMAIL@example.com';
```

2. Insert baseline metrics:
```sql
-- Replace YOUR_USER_ID with the actual UUID from step 1
INSERT INTO user_success_metrics (user_id, metric_type, baseline_value, current_value, week_number)
VALUES
  ('YOUR_USER_ID', 'matches', 2, 6, 2),
  ('YOUR_USER_ID', 'responses', 1, 4, 2),
  ('YOUR_USER_ID', 'dates', 0, 1, 2),
  ('YOUR_USER_ID', 'conversations', 3, 10, 2);
```

3. Test milestone detection:
```sql
SELECT * FROM check_and_award_milestones('YOUR_USER_ID');
```

4. Verify milestones were created:
```sql
SELECT * FROM success_milestones WHERE user_id = 'YOUR_USER_ID';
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
