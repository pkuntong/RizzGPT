# 🎁 DEPLOY VIPLIFE4 PROMO CODE - 2 MINUTES

## What This Does:
Creates `VIPLIFE4` promo code that grants **FREE LIFETIME PREMIUM** to beta testers!

---

## Steps:

### 1. Open Supabase SQL Editor
- Go to: https://supabase.com/dashboard
- Select your RizzGPT project
- Click **SQL Editor** → **New query**

### 2. Copy & Paste This SQL
- Open: `/Users/gnotnuk/Documents/RizzGPT/supabase_migrations/SIMPLE_VIPLIFE_FIX.sql`
- Select all (Cmd+A)
- Copy (Cmd+C)
- Paste into SQL Editor (Cmd+V)

### 3. Run It
- Click **Run** (or Cmd+Enter)
- Should see: `✅ VIPLIFE4 setup complete!`

### 4. Verify It Worked
The script will show:
```
code: VIPLIFE4
description: 🎉 VIP Lifetime Access - Free Premium Forever!
discount_type: free_lifetime
status: ✅ Active
```

---

## 🎉 Now Beta Testers Can Use VIPLIFE4!

**How it works:**
1. User enters `VIPLIFE4` in promo code field
2. Validates successfully
3. Grants `subscription_status = 'lifetime'`
4. User gets **Premium forever** for free!

**Share with beta testers:**
```
🎁 EXCLUSIVE BETA TESTER REWARD!

Use promo code: VIPLIFE4

Get FREE PREMIUM FOR LIFE as a thank you for testing! 🚀

Limited to first 100 beta testers.
```

---

## ✅ Done!

After deploying:
1. Test it yourself in the app
2. Share with beta testers
3. Track redemptions in Supabase:

```sql
-- See who redeemed VIPLIFE4
SELECT
    u.email,
    pcr.redeemed_at,
    u.subscription_status
FROM promo_code_redemptions pcr
JOIN public.users u ON u.id = pcr.user_id
JOIN promo_codes pc ON pc.id = pcr.promo_code_id
WHERE pc.code = 'VIPLIFE4'
ORDER BY pcr.redeemed_at DESC;
```

Let's reward those beta testers! 🎉
