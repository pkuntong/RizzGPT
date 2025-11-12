# 📧 Fix Email Sign-Up Issues

## 🔴 **Problem: Not Receiving Confirmation Emails**

Two possible causes:
1. **Email confirmation is ENABLED** (waiting for email that never comes)
2. **Email confirmation is DISABLED but RLS policies are blocking**

---

## ✅ **Solution 1: Disable Email Confirmation (Recommended for Testing)**

### **In Supabase Dashboard:**

1. Go to **Authentication** → **Settings** (or **Email Auth** tab)
2. Find **"Confirm email"** setting
3. **Toggle OFF** ☐ Disable email confirmation
4. Click **"Save"**

### **Why?**
- ✅ Users can sign up instantly
- ✅ No email verification needed
- ✅ Faster testing and development
- ✅ Can enable later for production

---

## ✅ **Solution 2: Fix Email Delivery**

If you WANT email confirmation but emails aren't arriving:

### **A. Check Email Provider Settings**

1. Go to **Project Settings** → **Auth** → **SMTP Settings**
2. Two options:

   **Option A: Use Supabase's Email (Default)**
   - Emails come from: `noreply@mail.app.supabase.io`
   - Should work automatically
   - Sometimes filtered as spam

   **Option B: Use Your Own Email (Requires Pro Plan)**
   - Configure custom SMTP (e.g., Resend, SendGrid)
   - Emails from: `noreply@rizzgpt.dev`
   - Better deliverability

### **B. Check Spam Folder**
- Supabase emails might go to spam
- Check your spam/junk folder
- Mark as "Not Spam" if found

### **C. Check Email Template**
1. Go to **Authentication** → **Email Templates**
2. Click **"Confirm signup"**
3. Make sure:
   - Subject line is clear
   - Confirmation link is present: `{{ .ConfirmationURL }}`
   - Template is enabled

---

## 🔧 **Solution 3: Fix RLS Policies**

Even with email confirmation disabled, you need the right RLS policies.

### **Run This SQL:**

```sql
-- Clean slate: Drop existing policies
DROP POLICY IF EXISTS "users_select_own" ON public.users;
DROP POLICY IF EXISTS "users_insert_own" ON public.users;
DROP POLICY IF EXISTS "users_update_own" ON public.users;
DROP POLICY IF EXISTS "users_delete_own" ON public.users;
DROP POLICY IF EXISTS "profiles_select_own" ON public.profiles;
DROP POLICY IF EXISTS "profiles_insert_own" ON public.profiles;
DROP POLICY IF EXISTS "profiles_update_own" ON public.profiles;
DROP POLICY IF EXISTS "profiles_delete_own" ON public.profiles;

-- Create working policies for USERS
CREATE POLICY "users_select_own"
ON public.users FOR SELECT TO authenticated
USING (auth.uid() = id);

CREATE POLICY "users_insert_own"
ON public.users FOR INSERT TO authenticated
WITH CHECK (auth.uid() = id);

CREATE POLICY "users_update_own"
ON public.users FOR UPDATE TO authenticated
USING (auth.uid() = id);

CREATE POLICY "users_delete_own"
ON public.users FOR DELETE TO authenticated
USING (auth.uid() = id);

-- Create working policies for PROFILES
CREATE POLICY "profiles_select_own"
ON public.profiles FOR SELECT TO authenticated
USING (auth.uid() = user_id);

CREATE POLICY "profiles_insert_own"
ON public.profiles FOR INSERT TO authenticated
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "profiles_update_own"
ON public.profiles FOR UPDATE TO authenticated
USING (auth.uid() = user_id);

CREATE POLICY "profiles_delete_own"
ON public.profiles FOR DELETE TO authenticated
USING (auth.uid() = user_id);

-- Grant permissions
GRANT USAGE ON SCHEMA public TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.users TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.profiles TO authenticated;
```

---

## 🧪 **Test Email Sign-Up**

### **1. Clean Start**
- Delete test users from Supabase (Dashboard → Authentication → Users)
- Clear app data if needed

### **2. Test Sign-Up**
```
Email: test@yourdomain.com
Password: TestPass123!
Name: Test User
```

### **3. Expected Behavior**

**If Email Confirmation is DISABLED:**
```
[AuthService.swift] 📝 Starting sign up for: test@yourdomain.com
[AuthService.swift] ✅ All validations passed
[AuthService.swift] 📝 Creating user record for ID: [UUID]
[AuthService.swift] ✅ User record inserted successfully
[AuthService.swift] ✅ Sign up successful, user authenticated
```
→ **You're logged in immediately!** ✅

**If Email Confirmation is ENABLED:**
```
[AuthService.swift] 📝 Starting sign up for: test@yourdomain.com
[AuthService.swift] ✅ All validations passed
[AuthService.swift] 📧 Email confirmation required
[AuthService.swift] ℹ️ Check your email for confirmation link
```
→ **Check email for confirmation link**

---

## 🔍 **Troubleshooting**

### **Error: "Failed to load user data"**
→ Run the missing columns SQL from `supabase/fix_missing_columns.sql`

### **Error: "new row violates row-level security policy"**
→ Run the RLS policies SQL above

### **Error: "Email confirmation required" but no email**
→ Disable email confirmation in Supabase settings

### **Email goes to spam**
→ Check spam folder, or set up custom SMTP with your domain

---

## 📊 **Current Setup Checklist**

Check these in Supabase Dashboard:

### **Authentication Settings:**
- [ ] Email provider is enabled
- [ ] Email confirmation is **DISABLED** (for testing)
- [ ] Redirect URLs include your app scheme

### **Database:**
- [ ] `users` table has all required columns (run `fix_missing_columns.sql`)
- [ ] RLS policies exist for `users` table
- [ ] RLS policies exist for `profiles` table

### **Email Settings (if using confirmation):**
- [ ] SMTP is configured (or using Supabase default)
- [ ] Email templates are configured
- [ ] Confirmation link template has `{{ .ConfirmationURL }}`

---

## 🎯 **Recommended Flow**

### **For Development/Testing:**
1. ✅ **Disable email confirmation**
2. ✅ Users sign up instantly
3. ✅ No email dependency
4. ✅ Faster iteration

### **For Production:**
1. ✅ Keep email confirmation disabled (modern apps don't require it)
2. OR use custom SMTP with your domain (better deliverability)
3. ✅ Consider passwordless auth (magic links)

---

## 🚀 **Quick Fix (Do This Now)**

### **1. Disable Email Confirmation**
Dashboard → Authentication → Settings → Turn OFF "Confirm email"

### **2. Run Missing Columns SQL**
```sql
-- See supabase/fix_missing_columns.sql
ALTER TABLE public.users 
ADD COLUMN IF NOT EXISTS daily_ai_requests INTEGER DEFAULT 0,
-- ... (rest of columns)
```

### **3. Run RLS Policies SQL**
(SQL provided above)

### **4. Test Sign-Up Again**
- Delete old test users
- Sign up with new email
- Should work instantly! ✅

---

**Do these 3 things and email sign-up will work!** 🚀

