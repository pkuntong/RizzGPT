# RizzGPT Authentication Debug & Fix Guide

## Issues Identified

After analyzing your codebase, here are the potential issues blocking sign up and login:

### 1. **Database Schema Not Applied** ⚠️ MOST LIKELY ISSUE
The database tables and RLS policies may not have been applied to your Supabase project yet.

**Solution**: Apply the schema and RLS policies

### 2. **Email Confirmation Enabled in Supabase** ⚠️ LIKELY ISSUE
If email confirmation is enabled, users must verify their email before they can sign in.

**Solution**: Disable email confirmation (for development) or implement proper email flow

### 3. **Row Level Security (RLS) Policy Issues**
The RLS policies might be blocking user insertions during signup.

**Solution**: Update RLS policies to properly handle user creation

### 4. **UUID Type Handling**
The Swift code sends UUID as a string, which should work but might cause issues.

**Solution**: Ensure proper UUID encoding in Swift

## Step-by-Step Fix

### ✅ Step 1: Check if Database Schema is Applied

1. Go to https://supabase.com/dashboard/project/sbhjbqbdtyyybiqsoxcr
2. Click **SQL Editor** in left sidebar
3. Run this query to check if tables exist:

```sql
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
AND table_name IN ('users', 'profiles', 'conversations')
ORDER BY table_name;
```

**Expected Result**: You should see at least `users` and `profiles` tables.

**If you don't see any tables**, apply the schema:
1. Open `supabase/schema.sql`
2. Copy the entire contents
3. Paste in SQL Editor and click **Run**
4. Wait for "Success" message

### ✅ Step 2: Apply RLS Policies

1. In SQL Editor, click **+ New Query**
2. Open `supabase/rls_policies.sql`
3. Copy the entire contents
4. Paste and click **Run**
5. Wait for "Success" message

### ✅ Step 3: Disable Email Confirmation (For Testing)

1. Go to **Authentication** → **Providers** in Supabase Dashboard
2. Click on **Email** provider
3. **UNCHECK** "Enable email confirmations"
4. Click **Save**

This allows users to sign up without confirming their email (good for development).

### ✅ Step 4: Fix RLS Policy for User Insertion

There's a potential issue with the INSERT policy. Run this SQL to fix it:

```sql
-- Drop and recreate the users INSERT policy to handle UUID properly
DROP POLICY IF EXISTS "Users can insert own profile" ON public.users;

-- Allow users to insert their own profile with proper UUID handling
CREATE POLICY "Users can insert own profile"
    ON public.users FOR INSERT
    WITH CHECK (auth.uid() = id::uuid);

-- Also ensure profiles INSERT policy is correct
DROP POLICY IF EXISTS "Users can create own profile" ON public.profiles;

CREATE POLICY "Users can create own profile"
    ON public.profiles FOR INSERT
    WITH CHECK (auth.uid() = user_id::uuid);
```

### ✅ Step 5: Verify Authentication Settings

1. Go to **Authentication** → **Providers**
2. Make sure **Email** provider is **ENABLED** ✅
3. Check if **Apple Sign In** is enabled (if you want to use it)

### ✅ Step 6: Test the Authentication Flow

Try signing up with a new account:
1. Open the iOS app
2. Tap "Sign Up"
3. Enter:
   - Full Name: Test User
   - Email: test@example.com
   - Password: Test123456 (must meet requirements)
4. Tap "Sign Up"

**Monitor the Xcode console for any DEBUG messages** that show what's happening.

## Common Error Messages & Solutions

### Error: "No rows returned"
**Cause**: User record not created in database
**Fix**: Check if RLS policies are blocking the insert. Run the RLS fix in Step 4.

### Error: "Please check your email to confirm your account"
**Cause**: Email confirmation is enabled
**Fix**: Disable email confirmation (Step 3) OR implement proper email verification flow

### Error: "Invalid email address" or password validation errors
**Cause**: Client-side validation failing
**Fix**: These are expected - just use valid credentials

### Error: "Network error" / "Failed to connect"
**Cause**:
- No internet connection
- Supabase project URL/key incorrect
- Supabase project paused/deleted

**Fix**:
1. Check internet connection
2. Verify `SupabaseConfig.swift` has correct URL and key
3. Check if Supabase project is active

### Error: "Policy violation" or "Permission denied"
**Cause**: RLS policies blocking the operation
**Fix**: Run the RLS fix SQL from Step 4

## Debugging Commands

Run these in Supabase SQL Editor to debug:

### Check if a user exists in auth.users
```sql
SELECT id, email, created_at, email_confirmed_at, last_sign_in_at
FROM auth.users
ORDER BY created_at DESC
LIMIT 10;
```

### Check if user exists in public.users
```sql
SELECT id, email, full_name, subscription_status, created_at
FROM public.users
ORDER BY created_at DESC
LIMIT 10;
```

### Check RLS policies on users table
```sql
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual, with_check
FROM pg_policies
WHERE tablename = 'users'
ORDER BY policyname;
```

### Manually test user insertion (as authenticated user)
```sql
-- This should work if RLS is configured correctly
-- Replace the UUID with an actual auth user ID
INSERT INTO public.users (
    id, email, full_name, subscription_status, referral_code
)
VALUES (
    auth.uid(), -- Current authenticated user
    'test@example.com',
    'Test User',
    'free',
    'TEST1234'
);
```

## Quick Fix SQL Script

Run this if you want to apply all fixes at once:

```sql
-- 1. Ensure email confirmation is disabled programmatically (if possible)
-- This needs to be done via Dashboard

-- 2. Fix INSERT policies for UUID handling
DROP POLICY IF EXISTS "Users can insert own profile" ON public.users;
CREATE POLICY "Users can insert own profile"
    ON public.users FOR INSERT
    WITH CHECK (auth.uid() = id::uuid);

DROP POLICY IF EXISTS "Users can create own profile" ON public.profiles;
CREATE POLICY "Users can create own profile"
    ON public.profiles FOR INSERT
    WITH CHECK (auth.uid() = user_id::uuid);

-- 3. Verify policies are active
SELECT tablename, policyname, cmd
FROM pg_policies
WHERE tablename IN ('users', 'profiles')
AND cmd = 'INSERT';
```

## If Still Not Working

1. **Enable detailed logging in iOS app**:
   - Add print statements in `AuthService.swift`
   - Check Xcode console for errors

2. **Test authentication directly via Supabase Dashboard**:
   - Go to **Authentication** → **Users**
   - Click **Add user**
   - Create a test user manually
   - Try signing in with that user in the app

3. **Check Supabase logs**:
   - Go to **Logs** → **Postgres Logs**
   - Look for any errors during signup/login attempts

4. **Verify network requests**:
   - Use Charles Proxy or Xcode Network Inspector
   - Check if requests are reaching Supabase
   - Look at response status codes and error messages

## Contact & Support

If you've tried all the above and still have issues, check:
- Supabase project status (not paused/deleted)
- API keys are correct
- Internet connectivity is stable
- iOS app has network permissions

Good luck! 🚀
