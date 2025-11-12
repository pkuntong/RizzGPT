# Promo Code Quick Start Guide

## What's Been Added?

Your RizzGPT app now has a complete promo code system! Users can enter codes at checkout to get discounts on subscriptions.

## Step 1: Apply Database Changes (5 minutes)

1. Open your Supabase project: https://app.supabase.com
2. Click "SQL Editor" in the left sidebar
3. Click "New Query"
4. Copy the entire contents of `supabase/migrations/add_promo_codes.sql`
5. Paste and click "Run"
6. Wait for "Success" message

**That's it for the database!** ✅

## Step 2: Create Your First Promo Codes (2 minutes)

In the same SQL Editor, run these commands to create codes for family/friends:

### Family Code (50% off, unlimited uses)
```sql
INSERT INTO public.promo_codes (code, description, discount_type, discount_value, max_uses, valid_from, valid_until, status, created_by)
VALUES ('FAMILY50', 'Family discount - 50% off', 'percentage', 50.00, NULL, NOW(), NOW() + INTERVAL '1 year', 'active', 'admin');
```

### Friend Code ($10 off, 20 uses)
```sql
INSERT INTO public.promo_codes (code, description, discount_type, discount_value, max_uses, valid_from, valid_until, status, created_by)
VALUES ('FRIEND10', 'Friend special - $10 off', 'fixed_amount', 10.00, 20, NOW(), NOW() + INTERVAL '6 months', 'active', 'admin');
```

### Special Gift (100% off, 1 use)
```sql
INSERT INTO public.promo_codes (code, description, discount_type, discount_value, max_uses, valid_from, valid_until, status, created_by)
VALUES ('GIFT100', 'Special gift - free subscription', 'percentage', 100.00, 1, NOW(), NOW() + INTERVAL '30 days', 'active', 'admin');
```

**Run each one** and you'll have 3 promo codes ready to use! ✅

## Step 3: Test in Your App (1 minute)

1. Build and run your iOS app
2. Navigate to the Premium/Paywall screen
3. Click **"Have a promo code?"**
4. Enter **FAMILY50**
5. Click **"Apply"**
6. You should see:
   - ✅ Green checkmark
   - "50% off" message
   - Updated price with discount

**Success!** Your promo code system is working! 🎉

## How to Share Codes with Family/Friends

Simply tell them:
1. "Open RizzGPT app"
2. "Go to Premium/Subscribe"
3. "Click 'Have a promo code?'"
4. "Enter: FAMILY50" (or whatever code you created)
5. "Click Apply"
6. "Subscribe at discounted price!"

## Creating More Codes

Want to create more codes? Use this template in Supabase SQL Editor:

```sql
INSERT INTO public.promo_codes (
    code,              -- UPPERCASE code like 'SUMMER30'
    description,       -- Description for you to remember
    discount_type,     -- 'percentage', 'fixed_amount', or 'free_period'
    discount_value,    -- Number: 50 for 50%, or dollar amount
    max_uses,          -- Number of uses (NULL = unlimited)
    valid_from,        -- NOW() for immediate
    valid_until,       -- NOW() + INTERVAL '6 months'
    status,            -- 'active'
    created_by         -- 'admin' or your name
)
VALUES (
    'YOURCODEHERE',
    'Your description',
    'percentage',
    25.00,
    50,
    NOW(),
    NOW() + INTERVAL '3 months',
    'active',
    'admin'
);
```

## Checking Who Used Your Codes

Run this in SQL Editor:

```sql
SELECT
    u.email,
    pc.code,
    pcr.discount_amount,
    pcr.final_price,
    pcr.redeemed_at
FROM public.promo_code_redemptions pcr
JOIN public.users u ON pcr.user_id = u.id
JOIN public.promo_codes pc ON pcr.promo_code_id = pc.id
ORDER BY pcr.redeemed_at DESC;
```

## Discount Types Explained

1. **percentage** - X% off
   - `discount_value: 50.00` = 50% off
   - `discount_value: 25.00` = 25% off

2. **fixed_amount** - $X off
   - `discount_value: 10.00` = $10 off
   - `discount_value: 5.00` = $5 off

3. **free_period** - Free trial
   - `discount_value: 30.00` = 30 days free
   - Full price becomes $0

## Troubleshooting

### Code doesn't work?

**Check if it's active:**
```sql
SELECT * FROM public.promo_codes WHERE code = 'YOUR_CODE';
```

Make sure:
- `status` = 'active'
- `valid_until` is in the future
- `current_uses` < `max_uses` (or `max_uses` is NULL)

### Make code unlimited:
```sql
UPDATE public.promo_codes SET max_uses = NULL WHERE code = 'YOUR_CODE';
```

### Extend expiration:
```sql
UPDATE public.promo_codes SET valid_until = NOW() + INTERVAL '1 year' WHERE code = 'YOUR_CODE';
```

### Deactivate code:
```sql
UPDATE public.promo_codes SET status = 'inactive' WHERE code = 'YOUR_CODE';
```

## Files Reference

- **📖 Full Documentation:** `PROMO_CODE_SETUP.md`
- **🔧 Database Migration:** `supabase/migrations/add_promo_codes.sql`
- **⚙️ Admin Management:** `supabase/admin_promo_codes.sql`

## Security Notes

- Users can only see **active** codes they enter
- Users **cannot** create or modify codes
- Each user can use a code **only once**
- All redemptions are **tracked** in the database
- Expired codes are **automatically rejected**

## Questions?

1. Check `PROMO_CODE_SETUP.md` for detailed docs
2. Look at `admin_promo_codes.sql` for more examples
3. Review error messages in app for specific issues

---

**That's it!** Your promo code system is ready to use. Share codes with family and friends! 🎉
