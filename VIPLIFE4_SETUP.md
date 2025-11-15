# 🎉 VIPLIFE4 Promo Code Setup

## Problem
When you entered `VIPLIFE4`, it validated but didn't grant premium access.

## Solution
The code now **automatically redeems** and grants **lifetime premium access** when applied!

---

## 🎯 Setup Steps

### **Step 1: Run SQL in Supabase**

1. Open Supabase SQL Editor
2. Open file: `/Users/gnotnuk/Documents/RizzGPT/supabase_migrations/ADD_VIPLIFE_PROMO.sql`
3. Copy ALL content
4. Paste and Run

**This creates:**
- ✅ `VIPLIFE4` promo code in database
- ✅ `validate_promo_code()` function
- ✅ `redeem_promo_code()` function  
- ✅ Auto-grants `lifetime` subscription status

### **Step 2: Rebuild iOS App**

The app code is already updated! Just:
1. Open Xcode
2. Clean Build Folder (⌘+Shift+K)
3. Run the app (⌘+R)

---

## ✅ How It Works Now

### **Before (Broken):**
1. Enter `VIPLIFE4`
2. Click "Apply"
3. ✅ Shows "Valid"
4. ❌ But doesn't grant premium

### **After (Fixed):**
1. Enter `VIPLIFE4`
2. Click "Apply"
3. ✅ Validates code
4. ✅ **Auto-redeems immediately**
5. ✅ **Updates database** to `subscription_status = 'lifetime'`
6. ✅ **Grants premium access instantly**
7. ✅ **No purchase needed!**

---

## 🔧 What Changed

### **Database:**
- ✅ Created `promo_codes` table with `discount_type = 'free_lifetime'`
- ✅ `redeem_promo_code()` function now updates user's subscription_status
- ✅ `VIPLIFE4` code has unlimited uses, never expires

### **iOS App (`StoreManager.swift`):**
```swift
// After validation, auto-redeem free_lifetime codes
if discountType == "free_lifetime" {
    await redeemLifetimePromoCode(...)
}
```

New function:
```swift
func redeemLifetimePromoCode() {
    - Calls redeem_promo_code API
    - Sets isPremium = true
    - User gets instant access
}
```

---

## 🎁 VIPLIFE4 Details

| Property | Value |
|----------|-------|
| Code | `VIPLIFE4` |
| Type | Free Lifetime Access |
| Max Uses | Unlimited |
| Expires | Never |
| Grants | `subscription_status = 'lifetime'` |
| Works on | Monthly & Yearly plans |

---

## 🧪 Testing

### **Test Current User:**

1. **In Supabase SQL Editor, run:**
```sql
-- Check your current status
SELECT id, email, subscription_status 
FROM public.users 
WHERE email = 'YOUR_EMAIL@gmail.com';

-- Manually grant lifetime (for testing)
UPDATE public.users 
SET subscription_status = 'lifetime' 
WHERE email = 'YOUR_EMAIL@gmail.com';
```

2. **Force-quit and reopen the app**

3. **You should see Premium features unlocked**

### **Test Fresh User:**

1. Sign up with new email
2. Go to Paywall
3. Enter `VIPLIFE4`
4. Click "Apply"
5. Should see "Promo code applied!"
6. Close paywall
7. **Premium features should be unlocked!**

---

## 🐛 Troubleshooting

### **"Already used this code"**
- Each user can only redeem once
- Solution: Use different email OR manually delete from `promo_code_redemptions` table

### **Still shows "Free Plan"**
1. Check database:
```sql
SELECT id, email, subscription_status 
FROM public.users 
WHERE email = 'YOUR_EMAIL';
```

2. If status is `lifetime`, but app shows free:
   - Force quit app
   - Reopen
   - Should fetch fresh status from database

### **Code validation fails**
1. Ensure SQL was run: `SELECT * FROM promo_codes WHERE code = 'VIPLIFE4';`
2. Check if active: `is_active` should be `TRUE`

---

## 📊 Admin Queries

```sql
-- See all promo codes
SELECT * FROM promo_codes;

-- See who redeemed VIPLIFE4
SELECT 
    u.email,
    r.redeemed_at
FROM promo_code_redemptions r
JOIN public.users u ON r.user_id = u.id
JOIN promo_codes p ON r.promo_code_id = p.id
WHERE p.code = 'VIPLIFE4'
ORDER BY r.redeemed_at DESC;

-- Grant lifetime to specific user
UPDATE public.users 
SET subscription_status = 'lifetime' 
WHERE email = 'user@example.com';

-- Remove redemption (allow re-use)
DELETE FROM promo_code_redemptions 
WHERE user_id = (SELECT id FROM auth.users WHERE email = 'user@example.com')
AND promo_code_id = (SELECT id FROM promo_codes WHERE code = 'VIPLIFE4');
```

---

## ✅ Summary

**Run the SQL, rebuild the app, and VIPLIFE4 will grant instant lifetime access!** 🎉

