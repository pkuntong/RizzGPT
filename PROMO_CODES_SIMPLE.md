# 🎯 SUPER SIMPLE: Create Promo Codes (5 Minutes)

## 📍 WHERE TO GO

1. **Open browser** → Go to: **https://supabase.com/dashboard**
2. **Click your project:** RizzGPT
3. **Left sidebar** → Click: **`</> SQL Editor`** (has a code bracket icon)
4. **Top right** → Click: **`+ New query`** (green button)

---

## 📋 STEP 1: Setup (Do This First!)

Copy and paste this entire file into SQL Editor:

**File:** `/Users/gnotnuk/Documents/RizzGPT/FIX_PROMO_CODES.sql`

1. Open `FIX_PROMO_CODES.sql` in your code editor
2. Select all (Cmd+A)
3. Copy (Cmd+C)
4. Paste in Supabase SQL Editor
5. Click **RUN** (or press Cmd+Enter)

✅ **You should see:** `Success. No rows returned`

---

## 🎁 STEP 2: Create Your 14 Promo Codes

In the **same SQL Editor**, clear it and paste this:

```sql
-- 1 Month FREE (5 codes, 5 uses each)
INSERT INTO public.promo_codes (code, discount_type, discount_value, product_type, description, max_uses)
VALUES 
('FREE1MONTH', 'percentage', 100, 'premium_monthly', '🎁 Free for 1 month!', 5),
('MONTH100', 'percentage', 100, 'premium_monthly', 'Free monthly subscription', 5),
('TRYME', 'percentage', 100, 'premium_monthly', 'Try it free for a month', 5),
('FIRSTFREE', 'percentage', 100, 'premium_monthly', 'First month on us!', 5),
('WELCOME1M', 'percentage', 100, 'premium_monthly', 'Welcome - Free month', 5);

-- 1 Year FREE (5 codes, 5 uses each)
INSERT INTO public.promo_codes (code, discount_type, discount_value, product_type, description, max_uses)
VALUES 
('FREE1YEAR', 'percentage', 100, 'premium_yearly', '🎁 Free for 1 year!', 5),
('YEAR100', 'percentage', 100, 'premium_yearly', 'Free yearly subscription', 5),
('BETATESTER', 'percentage', 100, 'premium_yearly', 'Beta tester reward', 5),
('INFLUENCER', 'percentage', 100, 'premium_yearly', 'Influencer access', 5),
('PRESSKIT', 'percentage', 100, 'premium_yearly', 'Press/Review access', 5);

-- Lifetime FREE (4 codes, 1 use each)
INSERT INTO public.promo_codes (code, discount_type, discount_value, description, max_uses)
VALUES 
('VIPLIFE1', 'percentage', 100, '👑 VIP Lifetime Access #1', 1),
('VIPLIFE2', 'percentage', 100, '👑 VIP Lifetime Access #2', 1),
('VIPLIFE3', 'percentage', 100, '👑 VIP Lifetime Access #3', 1),
('VIPLIFE4', 'percentage', 100, '👑 VIP Lifetime Access #4', 1);
```

Click **RUN**

✅ **You should see:** `Successfully run. 14 rows affected.`

---

## 👀 STEP 3: View Your Codes (No SQL!)

**Easiest way:**

1. **Supabase Dashboard** → Left sidebar
2. Click: **`📋 Table Editor`**
3. Click: **`promo_codes`** (in the list of tables)
4. **BOOM!** See all your codes! 🎉

You can:
- ✅ Sort by clicking column headers
- ✅ Edit any code by clicking the row
- ✅ Search/filter at the top
- ✅ See usage stats (`current_uses` / `max_uses`)

---

## 🎯 YOUR CODES

### **Give to Friends/Beta Testers (1 Month FREE):**
- `FREE1MONTH`
- `MONTH100`
- `TRYME`
- `FIRSTFREE`
- `WELCOME1M`

*Each code can be used 5 times*

### **Give to Influencers/Press (1 Year FREE):**
- `FREE1YEAR`
- `YEAR100`
- `BETATESTER`
- `INFLUENCER`
- `PRESSKIT`

*Each code can be used 5 times*

### **VIP Only (Lifetime FREE):**
- `VIPLIFE1`
- `VIPLIFE2`
- `VIPLIFE3`
- `VIPLIFE4`

*Each code can be used 1 time only*

**Note:** After someone uses a VIP code, you need to manually grant them lifetime status:

```sql
-- In SQL Editor, replace the email:
UPDATE public.users
SET 
    subscription_status = 'lifetime',
    subscription_expires_at = NULL
WHERE email = 'their@email.com';
```

---

## 📊 Quick Admin Tasks

### **See all codes:**
**Supabase** → **Table Editor** → **promo_codes**

### **See who redeemed codes:**
**Supabase** → **Table Editor** → **promo_code_redemptions**

### **Disable a code:**
1. **Table Editor** → **promo_codes**
2. Click the code's row
3. Change `is_active` to `false`
4. Click Save

### **Add more uses to a code:**
1. **Table Editor** → **promo_codes**
2. Click the code's row
3. Change `max_uses` to a higher number
4. Click Save

---

## ✅ DONE!

**That's it!** Your promo code system is live! 🚀

**Share codes with your users and watch them redeem in the app!**

---

## 🆘 STUCK?

**Can't find SQL Editor?**
- Left sidebar of Supabase Dashboard → Look for `</>` icon

**Don't see promo_codes table?**
- You need to run `FIX_PROMO_CODES.sql` first (Step 1)

**Error when creating codes?**
- Make sure you ran Step 1 first
- The table needs to exist before you can insert codes

**Need help?**
- Check: `STEP_BY_STEP_PROMO_SETUP.md` for detailed troubleshooting

