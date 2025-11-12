# In-App Promo Codes - Quick Setup Guide

Your RizzGPT app now has **in-app promo codes** that users can enter during checkout!

## ✅ What's Ready:

- **UI Added:** "Have a promo code?" section in PaywallView
- **Real-time Validation:** Codes validated as users type
- **Discount Display:** Prices update with strikethrough + green color
- **API Integration:** Connected to Supabase validation functions
- **State Management:** All promo code logic in StoreManager

## 🚀 Setup (3 Steps):

### Step 1: Apply Database Migration (2 minutes)

1. Open Supabase Dashboard: https://app.supabase.com
2. Go to **SQL Editor**
3. Copy and paste this entire file: `supabase/migrations/add_promo_codes.sql`
4. Click **Run**
5. Wait for "Success" ✅

### Step 2: Create Your First Promo Codes (1 minute)

In the same SQL Editor, run these to create codes:

```sql
-- 50% off for family (unlimited uses, 1 year)
INSERT INTO public.promo_codes (code, description, discount_type, discount_value, max_uses, valid_from, valid_until, status, created_by)
VALUES ('FAMILY50', 'Family discount', 'percentage', 50.00, NULL, NOW(), NOW() + INTERVAL '1 year', 'active', 'admin');

-- $10 off for friends (20 uses, 6 months)
INSERT INTO public.promo_codes (code, description, discount_type, discount_value, max_uses, valid_from, valid_until, status, created_by)
VALUES ('FRIEND10', 'Friend discount', 'fixed_amount', 10.00, 20, NOW(), NOW() + INTERVAL '6 months', 'active', 'admin');

-- 100% off birthday gift (1 use)
INSERT INTO public.promo_codes (code, description, discount_type, discount_value, max_uses, valid_from, valid_until, status, created_by)
VALUES ('GIFT100', 'Birthday gift', 'percentage', 100.00, 1, NOW(), NOW() + INTERVAL '30 days', 'active', 'admin');
```

### Step 3: Test in Your App

1. Build and run RizzGPT
2. Navigate to **Premium/Paywall** screen
3. Click **"Have a promo code?"**
4. Enter **FAMILY50**
5. Click **"Apply"**
6. You should see:
   - ✅ Green checkmark
   - "50% off" message
   - Price updated with strikethrough

**Done!** 🎉

## How Users Apply Codes:

1. User opens Premium/Paywall
2. Clicks **"Have a promo code?"** (expands input)
3. Types code (auto-uppercased)
4. Clicks **"Apply"**
5. Sees validation:
   - ✅ **Valid:** Green success + discount shown
   - ❌ **Invalid:** Red error with reason
6. Price updates with discount
7. Proceeds to purchase at discounted price

## Creating More Codes:

Use this template in Supabase SQL Editor:

```sql
INSERT INTO public.promo_codes (
    code,              -- UPPERCASE code (e.g., 'SUMMER30')
    description,       -- Your description
    discount_type,     -- 'percentage' | 'fixed_amount' | 'free_period'
    discount_value,    -- 50 for 50%, or dollar amount
    max_uses,          -- Number (or NULL for unlimited)
    valid_from,        -- NOW() for immediate
    valid_until,       -- NOW() + INTERVAL '6 months'
    status,            -- 'active'
    created_by         -- 'admin'
)
VALUES (
    'YOUR_CODE',
    'Your description',
    'percentage',
    25.00,
    100,
    NOW(),
    NOW() + INTERVAL '3 months',
    'active',
    'admin'
);
```

## Discount Types:

1. **percentage** - X% off
   - `discount_value: 50` = 50% off
   - `discount_value: 25` = 25% off

2. **fixed_amount** - $X off
   - `discount_value: 10` = $10 off
   - `discount_value: 5` = $5 off

3. **free_period** - 100% off
   - `discount_value: 30` = 30 days free
   - `discount_value: 90` = 90 days free

## Managing Codes:

**View all active codes:**
```sql
SELECT code, description, discount_type, discount_value, current_uses, max_uses, valid_until
FROM public.promo_codes
WHERE status = 'active'
ORDER BY created_at DESC;
```

**See who used codes:**
```sql
SELECT u.email, pc.code, pcr.discount_amount, pcr.final_price, pcr.redeemed_at
FROM promo_code_redemptions pcr
JOIN users u ON pcr.user_id = u.id
JOIN promo_codes pc ON pcr.promo_code_id = pc.id
ORDER BY pcr.redeemed_at DESC
LIMIT 50;
```

**Deactivate a code:**
```sql
UPDATE promo_codes SET status = 'inactive' WHERE code = 'OLDCODE';
```

**Extend expiration:**
```sql
UPDATE promo_codes SET valid_until = NOW() + INTERVAL '6 months' WHERE code = 'EXTEND_ME';
```

## Security Features:

- ✅ **One use per user** - Can't use same code twice
- ✅ **Expiration checking** - Automatic date validation
- ✅ **Max uses limit** - Prevents overuse
- ✅ **Product restrictions** - Can limit to monthly/yearly
- ✅ **Complete audit trail** - All redemptions tracked
- ✅ **RLS enabled** - Users can't see all codes

## Files Added/Modified:

### iOS App:
- ✅ [PaywallView.swift](apps/ios/RizzGPT/PaywallView.swift) - Added promo code UI
- ✅ [StoreManager.swift](apps/ios/RizzGPT/StoreManager.swift) - Added validation logic
- ✅ [RizzGPTAPI.swift](apps/ios/RizzGPT/RizzGPTAPI.swift) - API client

### Database:
- ✅ [schema.sql](supabase/schema.sql) - Tables and functions
- ✅ [rls_policies.sql](supabase/rls_policies.sql) - Security policies
- ✅ [migrations/add_promo_codes.sql](supabase/migrations/add_promo_codes.sql) - Migration script

### API:
- ✅ [shared-api/src/index.ts](packages/shared-api/src/index.ts) - Web API methods

### Documentation:
- ✅ [PROMO_CODE_SETUP.md](PROMO_CODE_SETUP.md) - Complete docs
- ✅ [PROMO_CODE_QUICK_START.md](PROMO_CODE_QUICK_START.md) - Quick guide
- ✅ [admin_promo_codes.sql](supabase/admin_promo_codes.sql) - Admin examples

## Troubleshooting:

**Code not working?**

1. Check if active:
```sql
SELECT * FROM promo_codes WHERE code = 'YOUR_CODE';
```

2. Verify:
   - `status = 'active'`
   - `valid_until` is in the future
   - `current_uses < max_uses` (or max_uses is NULL)

**User already used code:**
```sql
-- Check if user redeemed before
SELECT * FROM promo_code_redemptions
WHERE user_id = 'USER_UUID'
AND promo_code_id = (SELECT id FROM promo_codes WHERE code = 'CODE');
```

**Reset uses to allow more:**
```sql
UPDATE promo_codes SET max_uses = NULL WHERE code = 'YOUR_CODE';
```

## Next Steps:

1. ✅ **Run migration** - Apply database changes
2. ✅ **Create codes** - Add FAMILY50, FRIEND10, etc.
3. ✅ **Test in app** - Verify codes work
4. ✅ **Share codes** - Give to family/friends!

---

**Questions?** Check [PROMO_CODE_SETUP.md](PROMO_CODE_SETUP.md) for detailed documentation.

**Created:** 2025-11-12
**Status:** ✅ Production Ready
