# 📅 Add Yearly Subscription to App Store Connect

## 🎯 Current Issue

Only monthly subscription ($9.99/month) is showing in the app. The yearly subscription needs to be created in App Store Connect.

---

## ✅ **What You Need to Create**

### **Product Details:**

**Product ID:** `paukuntong.RizzGPT1.premium.yearly`  
**Reference Name:** RizzGPT Premium - Yearly  
**Price:** $99.99/year  
**Subscription Duration:** 1 year  
**Type:** Auto-Renewable Subscription

---

## 📋 **Step-by-Step: Create Yearly Subscription**

### **Step 1: Go to App Store Connect**

1. **Login:** https://appstoreconnect.apple.com
2. **My Apps** → **RizzGPT**
3. **In-App Purchases** (left sidebar)
4. Click **"+"** or **"Create"** button

---

### **Step 2: Choose Subscription Type**

1. Select **"Auto-Renewable Subscription"**
2. Click **Continue**

---

### **Step 3: Create Subscription Group (If Not Already Done)**

If you don't have a subscription group yet:

1. Click **"Create a New Subscription Group"**
2. **Reference Name:** `RizzGPT Premium`
3. Click **Create**

**If you already have a subscription group:** Select it and continue.

---

### **Step 4: Configure Product**

#### **Product ID Section:**

| Field | Value |
|-------|-------|
| **Reference Name** | `RizzGPT Premium - Yearly` |
| **Product ID** | `paukuntong.RizzGPT1.premium.yearly` |

⚠️ **IMPORTANT:** Product ID must be **EXACT** - copy from above!

---

#### **Subscription Duration:**

- Select: **1 year**

---

#### **Subscription Prices:**

1. Click **"Add Pricing"**
2. Select all countries (or your target countries)
3. **Price:** `$99.99` (USD)
4. Apple will automatically convert for other currencies
5. Click **Next**

---

### **Step 5: Add Localizations**

#### **English (U.S.):**

| Field | Content |
|-------|---------|
| **Display Name** | `Premium - Yearly` |
| **Description** | `Get unlimited access to all premium features for 1 year. Best value!` |

Click **Save**

---

### **Step 6: App Store Information**

#### **Promotional Image (Optional):**
- You can skip this for now
- Or upload a 1024x1024px image showing yearly subscription

#### **Review Information:**
- **Screenshot:** Upload a screenshot of the paywall showing yearly option
- **Review Notes:** "Yearly subscription - best value option"

---

### **Step 7: Submit for Review**

1. Click **"Submit for Review"** (or **"Ready to Submit"**)
2. Wait for Apple approval (usually 1-2 days)

---

## 🔍 **Verify Your Configuration**

### **Check Existing Products:**

Go to: **App Store Connect** → **In-App Purchases**

You should see:

| Product ID | Reference Name | Type | Status |
|------------|---------------|------|--------|
| `paukuntong.RizzGPT1.premium.monthly` | RizzGPT Premium - Monthly | Auto-Renewable | ✅ Approved |
| `paukuntong.RizzGPT1.premium.yearly` | RizzGPT Premium - Yearly | Auto-Renewable | ⏳ Waiting/🟢 Ready |

---

## 🧪 **Testing in Simulator**

### **Before Approval (Simulator won't work!):**

⚠️ **Yearly subscription won't show in Simulator until it's approved!**

**Why?**
- Simulator uses **Sandbox environment**
- Sandbox only loads **approved** IAP products
- New products show as "not available" until approved

---

### **After Approval:**

1. ✅ Build and run app in Simulator
2. ✅ Go to Paywall
3. ✅ See both Monthly ($9.99) and Yearly ($99.99) options

---

## 🎯 **Quick Summary**

**Why you only see monthly:**
- ✅ Monthly product exists and is approved
- ❌ Yearly product doesn't exist yet (needs to be created)

**What to do:**
1. Create yearly subscription in App Store Connect
2. Use Product ID: `paukuntong.RizzGPT1.premium.yearly`
3. Set price: $99.99/year
4. Submit for review
5. Wait for approval (1-2 days)
6. Yearly will appear automatically in app!

---

## 📱 **Alternative: Test with StoreKit Configuration File**

If you want to test **before** App Store approval:

### **Create StoreKit Configuration:**

1. **Xcode** → **File** → **New** → **File**
2. Search: **"StoreKit Configuration File"**
3. Name it: `RizzGPT.storekit`
4. Click **Create**

### **Add Products:**

```json
{
  "identifier": "paukuntong.RizzGPT1.premium.monthly",
  "type": "auto-renewable",
  "displayName": "Premium Monthly",
  "description": "Monthly subscription",
  "price": "9.99",
  "familyShareable": false,
  "duration": "P1M",
  "subscriptionGroupIdentifier": "premium"
}

{
  "identifier": "paukuntong.RizzGPT1.premium.yearly",
  "type": "auto-renewable",
  "displayName": "Premium Yearly",
  "description": "Yearly subscription - Best Value!",
  "price": "99.99",
  "familyShareable": false,
  "duration": "P1Y",
  "subscriptionGroupIdentifier": "premium"
}
```

### **Use in Simulator:**

1. **Xcode** → **Product** → **Scheme** → **Edit Scheme**
2. **Run** → **Options**
3. **StoreKit Configuration:** Select `RizzGPT.storekit`
4. Run app in Simulator
5. Both products will show!

---

## ✅ **Checklist**

- [ ] Go to App Store Connect
- [ ] Navigate to In-App Purchases
- [ ] Create new Auto-Renewable Subscription
- [ ] Use Product ID: `paukuntong.RizzGPT1.premium.yearly`
- [ ] Set duration: 1 year
- [ ] Set price: $99.99
- [ ] Add localization (Display Name + Description)
- [ ] Submit for review
- [ ] Wait for approval
- [ ] Test in Simulator after approval

---

## 🆘 **Troubleshooting**

### **"Product not available" in Simulator**

**Solution:** Product not approved yet. Use StoreKit Configuration file for local testing.

### **"Invalid Product ID"**

**Solution:** Make sure Product ID in App Store Connect **exactly matches** `paukuntong.RizzGPT1.premium.yearly`

### **Products not loading**

**Solution:** 
1. Check internet connection
2. Wait 15-30 minutes after creating product
3. Kill and restart app
4. Clear derived data in Xcode

---

## 🎉 **Once Done**

After yearly subscription is approved, users will see:

```
┌─────────────────────────────────────┐
│ Choose Your Plan                    │
├─────────────────────────────────────┤
│                                     │
│  ┌─────────────────────────────┐   │
│  │ Monthly                      │   │
│  │ $9.99/month                  │   │
│  └─────────────────────────────┘   │
│                                     │
│  ┌─────────────────────────────┐   │
│  │ Yearly         🔥 POPULAR    │   │
│  │ $99.99/year                  │   │
│  │ Save $20/year!               │   │
│  └─────────────────────────────┘   │
│                                     │
└─────────────────────────────────────┘
```

**Your app is ready for both subscription options!** 🚀

