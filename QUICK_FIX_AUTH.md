# 🚨 Quick Fix for Authentication Issues

**Your RizzGPT app can't sign up or log in? Follow these steps to fix it.**

---

## ⚡ Quick Fix (5 Minutes)

### Step 1: Apply Database Schema

1. Open [Your Supabase Dashboard](https://supabase.com/dashboard/project/sbhjbqbdtyyybiqsoxcr)
2. Click **SQL Editor** in left sidebar
3. Copy the contents of **`supabase/fix_authentication_complete.sql`**
4. Paste in SQL Editor and click **Run**
5. Wait for success message (look for ✅ checkmarks in output)

### Step 2: Disable Email Confirmation

1. In Supabase Dashboard, go to **Authentication** → **Providers**
2. Click on **Email** provider
3. **UNCHECK** "Enable email confirmations"
4. Click **Save**

### Step 3: Test Authentication

1. Build and run your iOS app in Xcode
2. Try signing up with a test account:
   - Full Name: Test User
   - Email: test@example.com
   - Password: Test1234 (must have uppercase, lowercase, number)
3. **Watch the Xcode console** for DEBUG messages

---

## 📋 What to Look For

### ✅ Success Messages (in Xcode Console)
```
🔐 DEBUG: Starting sign up for email: test@example.com
✅ DEBUG: Auth sign up successful, user ID: xxx-xxx-xxx
✅ DEBUG: Got session immediately (email confirmation disabled)
📝 DEBUG: Creating user record in database...
✅ DEBUG: User record inserted successfully
✅ DEBUG: Profile record inserted successfully
✅ DEBUG: Sign up complete! User authenticated: test@example.com
```

### ❌ Error Messages & Solutions

**Error: "Failed to insert user record" + "RLS policies"**
- **Cause**: RLS policies blocking insertion
- **Fix**: Make sure you ran `fix_authentication_complete.sql` successfully

**Error: "Please check your email to confirm your account"**
- **Cause**: Email confirmation is enabled
- **Fix**: Go to Step 2 above and disable email confirmations

**Error: "Network error" / "Failed to connect"**
- **Cause**: No internet or wrong Supabase credentials
- **Fix**:
  - Check internet connection
  - Verify `SupabaseConfig.swift` has correct URL and anon key
  - Check if Supabase project is active (not paused)

**Error: "users table does not exist"**
- **Cause**: Database schema not applied
- **Fix**: First run `supabase/schema.sql`, then run `fix_authentication_complete.sql`

---

## 🔍 Debugging Checklist

Run these checks in Supabase SQL Editor:

### 1. Check if tables exist
```sql
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
AND table_name IN ('users', 'profiles');
```
**Expected**: Should show `users` and `profiles`

### 2. Check authentication status
```sql
SELECT * FROM debug_auth_status;
```
**Expected**: All rows should show ✅ status

### 3. Check if you can test user insertion
```sql
SELECT * FROM test_user_insert();
```
**Expected**: All tests should PASS

### 4. Check recent auth users
```sql
SELECT id, email, created_at, email_confirmed_at
FROM auth.users
ORDER BY created_at DESC
LIMIT 5;
```
**Expected**: Should show any users you attempted to create

---

## 🎯 Still Not Working?

### Option 1: Check Detailed Logs

1. **Xcode Console**: Look for all lines starting with `DEBUG:`
2. **Supabase Logs**:
   - Go to Supabase Dashboard → **Logs** → **Postgres Logs**
   - Look for errors during signup/login attempts

### Option 2: Manual User Creation Test

Try creating a user manually in Supabase:

1. Go to **Authentication** → **Users**
2. Click **Add user**
3. Enter email and password
4. Check **Auto Confirm User**
5. Click **Create user**
6. Try logging in with that user in the app

### Option 3: Fresh Start

If nothing works, reset everything:

1. Delete all users:
   ```sql
   -- ⚠️ WARNING: This deletes ALL data!
   DELETE FROM public.users;
   DELETE FROM auth.users;
   ```

2. Re-run setup:
   ```sql
   -- Run these in order:
   -- 1. schema.sql
   -- 2. rls_policies.sql
   -- 3. fix_authentication_complete.sql
   ```

3. Disable email confirmation (Step 2 above)

4. Try signing up again

---

## 📚 Additional Resources

- **Full Debug Guide**: See `supabase/AUTHENTICATION_FIX.md`
- **Database Schema**: See `supabase/schema.sql`
- **RLS Policies**: See `supabase/rls_policies.sql`
- **Supabase Docs**: https://supabase.com/docs/guides/auth

---

## 🆘 What's Been Fixed

This update includes:

1. ✅ **Enhanced error logging** - See exactly where authentication fails
2. ✅ **Improved RLS policies** - Better UUID type handling
3. ✅ **Debug tools** - SQL functions to test authentication
4. ✅ **Comprehensive fix script** - `fix_authentication_complete.sql`
5. ✅ **Better error messages** - Clear indication of what's wrong

---

**Need more help?** Check the Xcode console DEBUG messages - they'll tell you exactly what's happening!

Good luck! 🚀
