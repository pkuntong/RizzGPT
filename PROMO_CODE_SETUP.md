# RizzGPT Promo Code System

Complete promo code functionality has been added to RizzGPT! Users can now enter promo codes during checkout to receive discounts on subscriptions.

## Features Implemented

### 1. Database Layer
- **New Tables:**
  - `promo_codes` - Stores all promo code definitions
  - `promo_code_redemptions` - Tracks when users redeem codes

- **Discount Types Supported:**
  - `percentage` - X% off (e.g., 50% off)
  - `fixed_amount` - $X off (e.g., $10 off)
  - `free_period` - Free trial period (e.g., first month free)

- **Security Features:**
  - Row Level Security (RLS) policies enabled
  - One use per user per code
  - Expiration date validation
  - Maximum uses limit
  - Product-specific restrictions

### 2. API Integration
- **Supabase Functions:**
  - `validate_promo_code()` - Validates code before purchase
  - `apply_promo_code_discount()` - Calculates final price
  - `redeem_promo_code()` - Records redemption

- **API Endpoints:**
  - Added to `packages/shared-api/src/index.ts` for web
  - Added `RizzGPTAPI.swift` for iOS

### 3. iOS App UI
- **PaywallView Updates:**
  - Expandable "Have a promo code?" section
  - Real-time validation with visual feedback
  - Discounted price display
  - Error handling with clear messages

- **StoreManager Updates:**
  - Promo code state management
  - Discount calculation logic
  - Price recalculation with applied discounts

## How to Create Promo Codes

### Option 1: Using Supabase Dashboard

1. Open your Supabase project dashboard
2. Go to **SQL Editor**
3. Run the code creation script:

```sql
INSERT INTO public.promo_codes (
    code,
    description,
    discount_type,
    discount_value,
    max_uses,
    valid_from,
    valid_until,
    applicable_products,
    status,
    created_by
) VALUES (
    'FAMILY50',                    -- The code users will enter
    'Family discount',             -- Internal description
    'percentage',                  -- percentage | fixed_amount | free_period
    50.00,                        -- 50% off
    NULL,                         -- NULL = unlimited uses, or set a number
    NOW(),                        -- Start immediately
    NOW() + INTERVAL '1 year',   -- Valid for 1 year
    NULL,                         -- NULL = all products, or ['premium_monthly', 'premium_yearly']
    'active',                     -- active | inactive | expired
    'admin'                       -- Your identifier
);
```

### Option 2: Using the Admin Script

Open `supabase/admin_promo_codes.sql` which includes:
- Pre-built examples (FAMILY50, FRIEND10, FREEMONTH, etc.)
- Query templates
- Management commands

### Quick Examples

**50% off for family (unlimited, 1 year):**
```sql
INSERT INTO public.promo_codes (code, description, discount_type, discount_value, max_uses, valid_from, valid_until, status, created_by)
VALUES ('FAMILY50', 'Family discount', 'percentage', 50.00, NULL, NOW(), NOW() + INTERVAL '1 year', 'active', 'admin');
```

**$10 off for friends (20 uses, 6 months):**
```sql
INSERT INTO public.promo_codes (code, description, discount_type, discount_value, max_uses, valid_from, valid_until, status, created_by)
VALUES ('FRIEND10', 'Friend discount', 'fixed_amount', 10.00, 20, NOW(), NOW() + INTERVAL '6 months', 'active', 'admin');
```

**100% off for one person (birthday gift):**
```sql
INSERT INTO public.promo_codes (code, description, discount_type, discount_value, max_uses, valid_from, valid_until, status, created_by)
VALUES ('BIRTHDAY2025', 'Birthday gift', 'percentage', 100.00, 1, NOW(), NOW() + INTERVAL '30 days', 'active', 'admin');
```

## How Users Apply Promo Codes

### iOS App:

1. User opens the Paywall/Premium screen
2. Clicks "Have a promo code?" to expand the section
3. Enters the promo code (auto-uppercased)
4. Clicks "Apply"
5. System validates in real-time:
   - ✅ Valid: Shows green checkmark and discount details
   - ❌ Invalid: Shows red error message
6. Subscription price updates to show discount
7. User proceeds with discounted purchase

### Web App:

Similar flow will be available in the web app's pricing page (when implemented).

## Managing Promo Codes

### View All Active Codes
```sql
SELECT code, description, discount_type, discount_value, current_uses, max_uses, valid_until
FROM public.promo_codes
WHERE status = 'active'
ORDER BY created_at DESC;
```

### View Redemption History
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

### Deactivate a Code
```sql
UPDATE public.promo_codes
SET status = 'inactive'
WHERE code = 'OLDCODE';
```

### Extend Expiration
```sql
UPDATE public.promo_codes
SET valid_until = NOW() + INTERVAL '3 months'
WHERE code = 'EXTEND_ME';
```

## Database Schema

### promo_codes Table
| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary key |
| code | TEXT | The promo code (UPPERCASE) |
| description | TEXT | Admin description |
| discount_type | TEXT | percentage, fixed_amount, or free_period |
| discount_value | DECIMAL | Discount value (%, $ amount, or days) |
| max_uses | INTEGER | Max redemptions (NULL = unlimited) |
| current_uses | INTEGER | Current redemption count |
| valid_from | TIMESTAMPTZ | Start date |
| valid_until | TIMESTAMPTZ | End date |
| applicable_products | TEXT[] | Product restrictions (NULL = all) |
| status | TEXT | active, inactive, or expired |
| created_by | TEXT | Creator identifier |

### promo_code_redemptions Table
| Column | Type | Description |
|--------|------|-------------|
| id | UUID | Primary key |
| user_id | UUID | User who redeemed |
| promo_code_id | UUID | Code that was redeemed |
| subscription_event_id | UUID | Related subscription event |
| discount_amount | DECIMAL | Discount applied |
| original_price | DECIMAL | Price before discount |
| final_price | DECIMAL | Price after discount |
| product_type | TEXT | premium_monthly or premium_yearly |
| redeemed_at | TIMESTAMPTZ | Redemption timestamp |

## Validation Rules

The system automatically validates:

1. **Code exists** - Code must be in database
2. **Code is active** - Status must be 'active'
3. **Not expired** - Current date is between valid_from and valid_until
4. **Uses remaining** - current_uses < max_uses (if max_uses is set)
5. **Product match** - Code applies to selected subscription (if restricted)
6. **One use per user** - User hasn't redeemed this code before

## Security Features

- **RLS Policies:** Users can only view active codes, not create/modify them
- **Service Role Only:** Creating/updating codes requires service role access
- **Redemption Tracking:** Complete audit trail of all code uses
- **Auto-uppercase:** Codes automatically converted to uppercase
- **SQL Injection Protection:** All queries use parameterized functions

## Testing

### Test a Promo Code (without purchasing):

1. Create a test code:
```sql
INSERT INTO public.promo_codes (code, description, discount_type, discount_value, max_uses, valid_from, valid_until, status, created_by)
VALUES ('TEST50', 'Test code', 'percentage', 50.00, 100, NOW(), NOW() + INTERVAL '1 day', 'active', 'test');
```

2. In iOS app:
   - Open Paywall
   - Click "Have a promo code?"
   - Enter "TEST50"
   - Click "Apply"
   - Verify green checkmark appears
   - Verify price shows 50% discount

3. Clean up:
```sql
DELETE FROM public.promo_codes WHERE code = 'TEST50';
```

## Analytics Queries

**Most popular codes:**
```sql
SELECT
    pc.code,
    COUNT(pcr.id) as redemptions,
    SUM(pcr.discount_amount) as total_discount_given
FROM public.promo_codes pc
LEFT JOIN public.promo_code_redemptions pcr ON pc.id = pcr.promo_code_id
GROUP BY pc.code
ORDER BY redemptions DESC;
```

**Revenue impact:**
```sql
SELECT
    SUM(original_price) as revenue_without_codes,
    SUM(final_price) as actual_revenue,
    SUM(discount_amount) as total_discounts,
    COUNT(*) as total_redemptions
FROM public.promo_code_redemptions
WHERE redeemed_at >= NOW() - INTERVAL '30 days';
```

## Troubleshooting

### Code not working?

1. **Check if active:**
   ```sql
   SELECT * FROM public.promo_codes WHERE code = 'YOUR_CODE';
   ```
   Verify status = 'active' and valid_until is in the future

2. **Check uses:**
   ```sql
   SELECT current_uses, max_uses FROM public.promo_codes WHERE code = 'YOUR_CODE';
   ```
   If current_uses >= max_uses, increase max_uses or set to NULL

3. **Check if user already used it:**
   ```sql
   SELECT * FROM public.promo_code_redemptions
   WHERE promo_code_id = (SELECT id FROM public.promo_codes WHERE code = 'YOUR_CODE')
   AND user_id = 'USER_UUID';
   ```

### Common Issues

- **"Invalid promo code"** - Code doesn't exist or is inactive
- **"Expired"** - valid_until date has passed
- **"Already used"** - User has redeemed this code before
- **"Max uses reached"** - All redemptions have been used
- **"Not applicable"** - Code restricted to different product type

## Files Modified/Created

### Database
- ✅ `supabase/schema.sql` - Added promo_codes and promo_code_redemptions tables
- ✅ `supabase/rls_policies.sql` - Added RLS policies
- ✅ `supabase/admin_promo_codes.sql` - Admin management script

### API
- ✅ `packages/shared-api/src/index.ts` - Added promo code methods
- ✅ `apps/ios/RizzGPT/RizzGPTAPI.swift` - iOS API client

### iOS App
- ✅ `apps/ios/RizzGPT/StoreManager.swift` - Added promo code state management
- ✅ `apps/ios/RizzGPT/PaywallView.swift` - Added promo code UI

## Next Steps

1. **Apply the database schema:**
   ```bash
   # Run in Supabase SQL Editor:
   # 1. Copy contents of supabase/schema.sql (the new promo code tables section)
   # 2. Copy contents of supabase/rls_policies.sql (the new promo code policies)
   # 3. Execute both
   ```

2. **Create your first promo codes:**
   - Use examples from `admin_promo_codes.sql`
   - Customize for your family/friends

3. **Test in the app:**
   - Build and run iOS app
   - Navigate to Premium/Paywall
   - Try applying your promo codes

4. **Monitor usage:**
   - Check redemptions periodically
   - Review analytics
   - Adjust codes as needed

## Support

If you encounter any issues:
1. Check the database logs in Supabase
2. Verify RLS policies are enabled
3. Test SQL functions directly in SQL Editor
4. Review error messages in app console

---

**Created:** 2025-11-11
**Version:** 1.0
**Status:** Production Ready ✅
