# 💳 Set Up In-App Purchases in App Store Connect

## ⚠️ CRITICAL: You MUST do this before TestFlight

Without IAP subscriptions configured, the app will crash when users try to subscribe!

---

## 📋 What You're Creating:

Two auto-renewable subscriptions:
1. **Monthly**: $9.99/month
2. **Yearly**: $99.99/year (best value - $8.33/month)

---

## 🔧 Step-by-Step Setup (15 minutes):

### Step 1: Open App Store Connect
1. Go to: https://appstoreconnect.apple.com
2. Click **My Apps**
3. Select **RizzGPT**

### Step 2: Go to In-App Purchases
1. Click **In-App Purchases** tab (in the left sidebar)
2. Click the **+** button to create a new in-app purchase

### Step 3: Select Subscription Type
1. Choose **Auto-Renewable Subscription**
2. Click **Create**

### Step 4: Create Subscription Group
1. **Subscription Group Reference Name**: `Premium`
2. Click **Create Group**

---

## 💳 SUBSCRIPTION 1: Monthly Premium

### Product Information:
- **Product ID**: `paukuntong.RizzGPT.premium_monthly`
  ⚠️ IMPORTANT: Copy this EXACTLY - it matches your Swift code!
- **Reference Name**: `RizzGPT Premium Monthly`
- **Subscription Group**: `Premium` (the one you just created)

### Subscription Duration:
- **Duration**: `1 month`

### Subscription Prices:
- **Price**: $9.99 USD
- Apple will auto-set prices for other countries

### Localizations (Required):
Click **Add Localization**

**English (U.S.)**
- **Subscription Display Name**: `Premium Monthly`
- **Description**: `Unlimited AI requests, advanced features, priority support, and no ads.`

### Subscription Review Information:
- **Screenshot**: Upload a screenshot of the paywall showing $9.99/month
  (You can skip this for now, add later if needed)

### App Store Promotion (Optional):
- **Promotional Image**: Can add later
- Leave blank for now

---

## 💎 SUBSCRIPTION 2: Yearly Premium (Best Value!)

Click **+** again to create another subscription

### Product Information:
- **Product ID**: `paukuntong.RizzGPT.premium_yearly`
  ⚠️ IMPORTANT: Copy this EXACTLY!
- **Reference Name**: `RizzGPT Premium Yearly`
- **Subscription Group**: `Premium` (same group)

### Subscription Duration:
- **Duration**: `1 year`

### Subscription Prices:
- **Price**: $99.99 USD
- Save $20/year vs monthly!

### Localizations:
**English (U.S.)**
- **Subscription Display Name**: `Premium Yearly`
- **Description**: `Unlimited AI requests, advanced features, priority support, and no ads. Best value - save $20/year!`

---

## 📄 Add Legal URLs (REQUIRED!)

For BOTH subscriptions, you need to add:

1. **Privacy Policy URL**: `https://rizzgpt.dev/privacy`
2. Click **Save**

Apple requires this before you can submit to TestFlight.

---

## ✅ Verify Product IDs Match Your Code

Your Swift code expects these EXACT product IDs:
```swift
"paukuntong.RizzGPT.premium_monthly"
"paukuntong.RizzGPT.premium_yearly"
```

If you typed them wrong, the app won't be able to fetch products!

---

## 🧪 Test Mode

Both subscriptions will be in **"Ready to Submit"** status.
- For TestFlight testing, they work immediately
- For App Store release, you need to submit them for review

---

## 📱 After Creating Subscriptions:

**In App Store Connect, you should see:**
```
Premium Group
  ├─ Premium Monthly ($9.99/month) - Ready to Submit
  └─ Premium Yearly ($99.99/year) - Ready to Submit
```

---

## 🎯 Next: Create Sandbox Tester Account

To test subscriptions in TestFlight, you need a sandbox account:

1. Go to **Users and Access** → **Sandbox** → **Testers**
2. Click **+** button
3. Create a test account:
   - Email: `rizzgpt.tester@gmail.com` (or any fake email)
   - Password: Choose a strong password
   - First Name: Test
   - Last Name: User
   - Country: United States

4. **On your iPhone:**
   - Settings → App Store → Sandbox Account
   - Sign in with the sandbox tester account
   - Now when you test subscriptions, Apple won't charge you!

---

## ⚠️ Common Mistakes to Avoid:

❌ **Wrong Product ID** - Must match exactly:
  - `paukuntong.RizzGPT.premium_monthly`
  - `paukuntong.RizzGPT.premium_yearly`

❌ **Forgetting Privacy Policy URL** - Required for submission

❌ **Testing with real Apple ID** - Use sandbox account to avoid charges!

❌ **Not creating Subscription Group** - Both subscriptions must be in same group

---

## ✅ Verification Checklist:

- [ ] Created "Premium" subscription group
- [ ] Created `paukuntong.RizzGPT.premium_monthly` at $9.99/month
- [ ] Created `paukuntong.RizzGPT.premium_yearly` at $99.99/year
- [ ] Added Privacy Policy URL to both: `https://rizzgpt.dev/privacy`
- [ ] Both show "Ready to Submit" status
- [ ] Created sandbox tester account
- [ ] Signed into sandbox account on iPhone

---

## 🚀 After Setup:

You're ready to:
1. Archive the app in Xcode
2. Upload to TestFlight
3. Test subscriptions with sandbox account
4. Give beta testers VIPLIFE4 code for free lifetime access!

Let me know when you're done and I'll help with the next step! 💪
