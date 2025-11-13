# 🎯 STEP-BY-STEP: Create Your Promo Codes

## ⚠️ IMPORTANT: Run Setup FIRST

Before creating codes, you MUST have the promo code tables set up!

### **STEP 1: Run the Setup SQL**

1. **Open Supabase Dashboard**
   - Go to: https://supabase.com/dashboard
   - Select your project: **RizzGPT** (cmwqzqxhyfqlpxnhszpo)

2. **Open SQL Editor**
   - Left sidebar → Click **"SQL Editor"** (icon looks like `</>`)
   - Click **"+ New query"** button

3. **Paste the SETUP SQL**
   - Open: `/Users/gnotnuk/Documents/RizzGPT/FIX_PROMO_CODES.sql`
   - Copy **ALL 199 lines**
   - Paste into Supabase SQL Editor
   - Click **"Run"** button (bottom right, or Cmd+Enter)

4. **✅ Success Message:**
   ```
   Success. No rows returned
   ```

---

## 🎁 STEP 2: Create Your Promo Codes

**NOW you can create codes!**

### **In the SAME SQL Editor:**

Paste this SQL and click **Run**:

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

✅ **Success:** `Successfully run. 14 rows affected.`

---

## 📋 STEP 3: View Your Codes

### **Option A: SQL Editor** (Quick View)

Paste and run:

```sql
SELECT 
    code,
    description,
    discount_value || '% off' as discount,
    COALESCE(product_type, 'All products') as applies_to,
    current_uses || ' / ' || max_uses as usage,
    CASE 
        WHEN is_active THEN '✅ Active'
        ELSE '❌ Disabled'
    END as status
FROM public.promo_codes
ORDER BY created_at DESC;
```

### **Option B: Table Editor** (Visual, No SQL! ⭐ EASIEST)

1. **Supabase Dashboard** → Left sidebar → **"Table Editor"**
2. Click **"promo_codes"** table
3. **See all your codes!** 🎉

You can:
- ✅ See all columns visually
- ✅ Click any row to edit
- ✅ Sort by clicking column headers
- ✅ Filter using search bar
- ✅ No SQL needed!

---

## 🔍 WHERE IS EVERYTHING?

### **Visual Map of Supabase Dashboard:**

```
┌─────────────────────────────────────────────┐
│  SUPABASE DASHBOARD                         │
│  https://supabase.com/dashboard             │
└─────────────────────────────────────────────┘
         │
         ├── 📊 HOME (Project Overview)
         │
         ├── 📋 TABLE EDITOR  ← ⭐ LOOK HERE!
         │   ├── promo_codes (your codes!)
         │   ├── promo_code_redemptions (usage history)
         │   └── users (see who redeemed)
         │
         ├── </> SQL EDITOR  ← ⭐ RUN SQL HERE!
         │   ├── + New query
         │   ├── Saved queries
         │   └── Query history
         │
         ├── 🔐 Authentication
         ├── 📦 Storage
         ├── 🔔 Realtime
         ├── 🔧 Database
         └── ⚙️ Settings
```

---

## 🎯 QUICK REFERENCE: Where to Do What

| **Task** | **Where to Go** | **How** |
|----------|----------------|---------|
| **View all codes** | Table Editor → `promo_codes` | Visual, no SQL! |
| **Create codes** | SQL Editor | Paste INSERT statement |
| **Edit a code** | Table Editor → Click row | Edit in modal |
| **See who redeemed** | Table Editor → `promo_code_redemptions` | Visual |
| **Run complex queries** | SQL Editor | Use `PROMO_ADMIN_QUERIES.sql` |
| **Disable a code** | Table Editor → Edit row → `is_active = false` | Click & edit |
| **Add more uses** | Table Editor → Edit row → Increase `max_uses` | Click & edit |

---

## 📸 SCREENSHOT GUIDE

### **1. How to Open SQL Editor:**

```
Supabase Dashboard
  ↓
Left Sidebar
  ↓
Click: </> SQL Editor
  ↓
Click: "+ New query" (top right, green button)
  ↓
Paste your SQL
  ↓
Click: "Run" (bottom right corner, or Cmd+Enter)
```

### **2. How to Open Table Editor:**

```
Supabase Dashboard
  ↓
Left Sidebar
  ↓
Click: 📋 Table Editor
  ↓
Click: "promo_codes" (in the table list)
  ↓
See all your codes! 🎉
```

---

## 🆘 TROUBLESHOOTING

### **❌ "relation 'public.promo_codes' does not exist"**

**Problem:** You haven't run the setup SQL yet!

**Solution:**
1. Open: `/Users/gnotnuk/Documents/RizzGPT/FIX_PROMO_CODES.sql`
2. Copy ALL 199 lines
3. Paste in SQL Editor
4. Run it
5. THEN create your codes

---

### **❌ "column 'is_active' does not exist"**

**Problem:** Old table structure

**Solution:**
The `FIX_PROMO_CODES.sql` script will DROP and recreate the table correctly. Run it!

---

### **❌ "I don't see promo_codes in Table Editor"**

**Problem:** Tables not created yet

**Solution:**
1. Run `FIX_PROMO_CODES.sql` first
2. Refresh the page (Cmd+R / Ctrl+R)
3. Check again

---

### **✅ "I see promo_codes but it's empty"**

**Good!** Table exists, now run the INSERT statements to create codes!

---

## 🎬 COMPLETE WORKFLOW (Start to Finish)

### **First Time Setup (Do Once):**

1. ✅ **Supabase** → **SQL Editor** → **New Query**
2. ✅ **Paste** `FIX_PROMO_CODES.sql` (all 199 lines)
3. ✅ **Run** → See "Success. No rows returned"
4. ✅ **Paste** the INSERT statements (create 14 codes)
5. ✅ **Run** → See "Successfully run. 14 rows affected"
6. ✅ **Done!** Tables and codes created! 🎉

### **Daily Management (Easy!):**

1. ✅ **Supabase** → **Table Editor** → **promo_codes**
2. ✅ **View** all codes visually
3. ✅ **Edit** any code by clicking it
4. ✅ **No SQL needed!**

---

## 🚀 YOU'RE READY!

After running the setup, you can manage everything visually in **Table Editor**!

**Need more codes?** Just run more INSERT statements in SQL Editor!

**Need to check usage?** Open Table Editor → `promo_code_redemptions`!

**No more searching for SQL!** Bookmark Table Editor! 🎯

