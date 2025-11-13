# 🆔 How to Get Your User ID for Testing

When you see errors like `invalid input syntax for type uuid: "YOUR_USER_ID"`, it means you need to replace the placeholder with a real user ID.

---

## 🎯 Quick Steps

### **Step 1: Get Your User ID**

Run this in **Supabase SQL Editor**:

```sql
-- Find your user by email
SELECT 
    id as user_id,
    email,
    created_at
FROM auth.users
WHERE email = 'your@email.com';  -- Replace with YOUR email
```

**Result will look like:**
```
user_id: a5fdce86-a2e7-47fe-9ce9-91ea1b560387
email: your@email.com
created_at: 2025-11-13 02:00:00
```

### **Step 2: Copy the UUID**

Copy the `user_id` (the long string with dashes)

Example: `a5fdce86-a2e7-47fe-9ce9-91ea1b560387`

### **Step 3: Replace in Your SQL**

**Before:**
```sql
INSERT INTO user_success_metrics (user_id, metric_type, baseline_value, current_value)
VALUES
  ('YOUR_USER_ID', 'matches', 2, 6);
```

**After:**
```sql
INSERT INTO user_success_metrics (user_id, metric_type, baseline_value, current_value)
VALUES
  ('a5fdce86-a2e7-47fe-9ce9-91ea1b560387', 'matches', 2, 6);
```

### **Step 4: Run Your SQL**

Now it will work! ✅

---

## 📋 Quick Test Data (After Getting Your ID)

Replace `YOUR_USER_ID_HERE` with your actual UUID:

```sql
-- Test data for success tracking
INSERT INTO user_success_metrics (user_id, metric_type, baseline_value, current_value, week_number)
VALUES
  ('YOUR_USER_ID_HERE', 'matches', 2, 6, 2),
  ('YOUR_USER_ID_HERE', 'responses', 1, 4, 2),
  ('YOUR_USER_ID_HERE', 'dates', 0, 1, 2);

-- View your data
SELECT * FROM user_success_metrics WHERE user_id = 'YOUR_USER_ID_HERE';
```

---

## 🚀 Even Easier: Use Your Current Session

If you're logged into the app, you can use `auth.uid()`:

```sql
-- This automatically uses YOUR logged-in user ID
INSERT INTO user_success_metrics (user_id, metric_type, baseline_value, current_value, week_number)
VALUES
  (auth.uid(), 'matches', 2, 6, 2),
  (auth.uid(), 'responses', 1, 4, 2),
  (auth.uid(), 'dates', 0, 1, 2);
```

**BUT:** This only works if you're logged in and Supabase SQL Editor can see your session!

---

## ⚠️ Troubleshooting

### **"Function auth.uid() does not exist"**

You're not authenticated in SQL Editor. Use method 1 (get ID by email).

### **"No rows returned"**

The email doesn't exist. Check:
1. Are you using the correct email?
2. Have you created an account in the app yet?

### **Multiple users with same email?**

```sql
-- See all users
SELECT id, email, created_at 
FROM auth.users 
ORDER BY created_at DESC 
LIMIT 10;
```

Pick the most recent one!

---

## ✅ Done!

Now you know how to get your user ID for any testing! 🎉

