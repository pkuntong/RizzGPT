# 🔧 Fix Login Error - Missing Columns

## ❌ **The Error**

```
Could not find the 'daily_ai_requests' column of 'users' in the schema cache
```

**Cause**: Your Supabase `users` table is missing required columns.

---

## ✅ **The Fix**

### **Run This SQL in Supabase** 🔐

1. Go to **Supabase Dashboard** → **SQL Editor**
2. Click **"New Query"**
3. **Copy the entire SQL** from `supabase/fix_missing_columns.sql`
4. Click **"RUN"**

Or paste this directly:

```sql
-- Add missing columns to users table (if they don't exist)
ALTER TABLE public.users 
ADD COLUMN IF NOT EXISTS daily_ai_requests INTEGER DEFAULT 0,
ADD COLUMN IF NOT EXISTS total_ai_requests INTEGER DEFAULT 0,
ADD COLUMN IF NOT EXISTS last_request_date DATE,
ADD COLUMN IF NOT EXISTS subscription_status TEXT DEFAULT 'free',
ADD COLUMN IF NOT EXISTS subscription_expires_at TIMESTAMPTZ,
ADD COLUMN IF NOT EXISTS trial_ends_at TIMESTAMPTZ,
ADD COLUMN IF NOT EXISTS onboarding_completed BOOLEAN DEFAULT false,
ADD COLUMN IF NOT EXISTS onboarding_step INTEGER DEFAULT 0,
ADD COLUMN IF NOT EXISTS last_seen_at TIMESTAMPTZ DEFAULT NOW(),
ADD COLUMN IF NOT EXISTS is_trial_used BOOLEAN DEFAULT false,
ADD COLUMN IF NOT EXISTS preferred_tone TEXT DEFAULT 'sincere',
ADD COLUMN IF NOT EXISTS notification_enabled BOOLEAN DEFAULT true,
ADD COLUMN IF NOT EXISTS dark_mode_enabled BOOLEAN DEFAULT false,
ADD COLUMN IF NOT EXISTS referral_code TEXT UNIQUE,
ADD COLUMN IF NOT EXISTS referred_by UUID REFERENCES public.users(id),
ADD COLUMN IF NOT EXISTS referral_count INTEGER DEFAULT 0;

-- Add constraints if they don't exist
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.table_constraints 
        WHERE constraint_name = 'users_age_check' 
        AND table_name = 'users'
    ) THEN
        ALTER TABLE public.users 
        ADD CONSTRAINT users_age_check CHECK (age >= 18 AND age <= 100);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM information_schema.table_constraints 
        WHERE constraint_name = 'users_subscription_status_check' 
        AND table_name = 'users'
    ) THEN
        ALTER TABLE public.users 
        ADD CONSTRAINT users_subscription_status_check 
        CHECK (subscription_status IN ('free', 'premium_monthly', 'premium_yearly', 'lifetime'));
    END IF;
END $$;

-- Create indexes if they don't exist
CREATE INDEX IF NOT EXISTS idx_users_email ON public.users(email);
CREATE INDEX IF NOT EXISTS idx_users_subscription_status ON public.users(subscription_status);
CREATE INDEX IF NOT EXISTS idx_users_referral_code ON public.users(referral_code);
CREATE INDEX IF NOT EXISTS idx_users_created_at ON public.users(created_at DESC);
```

---

## 🧪 **After Running SQL**

### **Test Login Again**

1. **Delete your test user** from Supabase (if exists):
   - Dashboard → Authentication → Users
   - Find `paudcin@gmail.com`
   - Click **...** → Delete user

2. **Rebuild the app**:
   ```
   Cmd+Shift+K  (Clean)
   Cmd+R        (Run)
   ```

3. **Sign in again** with `paudcin@gmail.com`

### **Expected Result** ✅

```
[AuthService.swift:111] 🔍 Checking current session...
[AuthService.swift:118] ✅ Session found for user: paudcin@gmail.com
[AuthService.swift:907] 🔍 Fetching user data for ID: ...
[AuthService.swift:956] 🔄 Attempting to insert user into database...
[AuthService.swift:961] ✅ User record inserted successfully
[AuthService.swift:969] ✅ Profile record inserted successfully
[AuthService.swift:473] ✅ Found existing user record
[AuthService.swift:562] ✅ Sign-In successful
```

**You should be logged in!** 🎉

---

## 📊 **What This SQL Does**

### **Adds Columns:**
- ✅ `daily_ai_requests` - Track daily usage
- ✅ `total_ai_requests` - Total usage counter
- ✅ `last_request_date` - Last API request date
- ✅ `subscription_status` - Premium status
- ✅ `subscription_expires_at` - Expiration date
- ✅ `trial_ends_at` - Trial expiration
- ✅ `onboarding_completed` - Onboarding status
- ✅ `onboarding_step` - Current onboarding step
- ✅ `last_seen_at` - Last activity
- ✅ `is_trial_used` - Trial usage flag
- ✅ And more...

### **Adds Constraints:**
- ✅ Age must be 18-100
- ✅ Subscription status must be valid

### **Adds Indexes:**
- ✅ Fast email lookup
- ✅ Fast subscription queries
- ✅ Efficient sorting by creation date

---

## 🎁 **Bonus: Premium Status**

After login, your **Apple promo code subscription** should show:
- ✅ **"Premium" badge** on home screen
- ✅ **Yellow crown icon** (filled)
- ✅ **No request limits**
- ✅ **Unlimited AI features**

---

## 🔄 **If You Still Get Errors**

### **Check Column Names**
Run this SQL to see all columns:
```sql
SELECT column_name, data_type 
FROM information_schema.columns
WHERE table_schema = 'public' 
AND table_name = 'users'
ORDER BY ordinal_position;
```

Should show all the columns listed above.

### **Refresh Schema Cache**
Sometimes Supabase needs a cache refresh:
1. Go to **Project Settings** → **API**
2. Click **"Restart Project"** (bottom right)
3. Wait 1-2 minutes
4. Try again

---

## ❓ **Why Did This Happen?**

Your `users` table was created with basic columns only (id, email, full_name, etc.), but the app expects additional columns for:
- AI request tracking
- Subscription management
- Onboarding flow
- User preferences

This SQL adds all missing columns safely (won't fail if they already exist).

---

**Run the SQL now and try logging in again!** 🚀

