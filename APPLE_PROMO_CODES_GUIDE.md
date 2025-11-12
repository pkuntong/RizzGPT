# 🎁 Apple Promo Codes Guide

## ✅ **What Changed**

Removed the custom promo code system in favor of Apple's built-in promo codes for in-app purchases.

---

## 🎯 **How Apple Promo Codes Work**

### **For You (Developer)**

1. **Generate Codes** in App Store Connect
   - Go to: https://appstoreconnect.apple.com/apps/6754542069/distribution/promo_codes/generate
   - Select the subscription you want to give away
   - Generate up to 100 codes at a time
   - Download the codes as a .txt file

2. **Distribute Codes**
   - Email to influencers, press, beta testers
   - Post on social media for giveaways
   - Include in marketing campaigns
   - Add to promotional materials

### **For Users**

1. **Receive Promo Code**
   - User gets code from you (e.g., `XJKL3-MNPQR-STUVW`)

2. **Redeem Code**
   - Open **App Store** app
   - Tap profile icon (top right)
   - Tap **"Redeem Gift Card or Code"**
   - Enter the promo code
   - Tap **"Redeem"**

3. **Automatic Activation**
   - Subscription activates immediately
   - Your app automatically sees them as subscribed
   - StoreKit handles everything

---

## 📱 **In-App Experience**

### **What Users See in Your App**

When they tap "Subscribe" on the paywall, they'll see a helpful message:

> **Have a promo code?**
> 
> Redeem promo codes in the App Store app under your account settings.

This guides users to redeem codes the correct way (in App Store, not in your app).

---

## 🎁 **Types of Promo Codes You Can Generate**

### **1. Free Subscription Codes**
- Give users full access for free
- Can be for any duration (monthly, yearly)
- Code redeems one subscription period
- **Use for**: Press reviews, influencers, giveaways

### **2. Offer Codes** (Requires App Store setup)
- Discount codes (e.g., 50% off first month)
- Free trial extensions
- Introductory pricing
- **Use for**: Promotional campaigns, limited-time offers

---

## 🔐 **Security & Limitations**

### **Per App/Product Limits**
- **100 codes per version** per subscription product
- Codes are unique and single-use
- Codes expire after 4 weeks if not redeemed
- Codes are valid worldwide

### **Who Can Use Codes**
- ✅ Anyone can redeem (don't need to be existing customers)
- ✅ Works in any country
- ✅ Can be used with new or existing Apple ID
- ❌ One code per Apple ID per subscription product

---

## 📊 **How to Generate Promo Codes**

### **Step-by-Step**

1. **Go to App Store Connect**
   - https://appstoreconnect.apple.com

2. **Select Your App**
   - Click "RizzGPT"

3. **Navigate to Promo Codes**
   - Left sidebar: **Features** → **Promo Codes**
   - Or direct link: https://appstoreconnect.apple.com/apps/6754542069/distribution/promo_codes/generate

4. **Select Product**
   - Choose: Premium Monthly or Premium Yearly
   - Select how many codes (max 100)

5. **Generate**
   - Click "Generate"
   - Download the .txt file
   - Codes look like: `XJKL3MNPQR` (10 characters, no dashes)

6. **Distribute**
   - Share codes via email, social media, etc.
   - Track usage in App Store Connect

---

## 📈 **Tracking Promo Code Usage**

### **In App Store Connect**

1. Go to **Analytics** → **App Analytics**
2. Select **In-App Purchases**
3. Filter by **Promo Codes**
4. See:
   - How many codes were redeemed
   - Which products they were used for
   - When they were redeemed

---

## ✅ **Benefits of Apple Promo Codes**

1. **No Backend Required**
   - Apple handles validation
   - No database needed
   - No API calls

2. **Secure**
   - Apple verifies each code
   - Single-use only
   - Can't be duplicated or hacked

3. **Automatic Sync**
   - Your app automatically sees subscription via StoreKit
   - No manual activation needed
   - Works offline (redeems when online)

4. **Global**
   - Works in all countries
   - Handles all currencies
   - Apple handles taxes and pricing

5. **Simple for Users**
   - Familiar App Store redemption flow
   - Same as gift cards
   - No in-app confusion

---

## 🎯 **Marketing Use Cases**

### **1. Influencer Marketing**
```
"Hey @influencer! 

Try RizzGPT Premium for free! 

Redeem code: XJKL3MNPQR
(Redeem in App Store → Profile → Redeem Gift Card or Code)

Let me know what you think!"
```

### **2. Social Media Giveaway**
```
🎁 GIVEAWAY! 🎁

Win 1 year of RizzGPT Premium!

To enter:
1. Follow @RizzGPT
2. Like & Retweet
3. Tag 2 friends

Winner announced Friday!
```

### **3. Press/Review Codes**
```
Hi [Journalist],

We'd love for you to review RizzGPT!

Here's a Premium code for full access:
Code: XJKL3MNPQR

Redeem in App Store → Profile → Redeem Code

Best,
[Your Name]
```

### **4. Beta Tester Rewards**
```
Thank you for beta testing!

Here's free Premium for 1 year:
Code: XJKL3MNPQR

Redeem in App Store settings.

We appreciate your feedback!
```

---

## 🔄 **What We Removed**

### **Old System (Custom Promo Codes)**
- ❌ Required Supabase database table
- ❌ Required API validation
- ❌ Could have fraud/security issues
- ❌ Needed admin panel to create codes
- ❌ Only worked for discounts (not free access)

### **New System (Apple Promo Codes)**
- ✅ No backend needed
- ✅ Apple handles everything
- ✅ Secure and validated by Apple
- ✅ Create codes in App Store Connect
- ✅ Works for free subscriptions

---

## 📝 **Code Changes Made**

### **Removed from PaywallView.swift**
- ❌ `@State private var promoCode`
- ❌ `@State private var showPromoInput`
- ❌ `PromoCodeSection` component
- ❌ Promo code validation logic
- ❌ Discounted price display

### **Added to PaywallView.swift**
- ✅ Info card about App Store promo codes
- ✅ Instructions for users

### **Removed from StoreManager.swift** (Optional - see below)
- Can keep promo code properties for future use
- Not currently used, but harmless to keep

---

## 🚀 **Next Steps**

### **1. Generate Your First Promo Codes**
Go to: https://appstoreconnect.apple.com/apps/6754542069/distribution/promo_codes/generate

### **2. Test Redemption**
- Generate 1-2 test codes
- Redeem on a test device
- Verify subscription activates in your app

### **3. Marketing Campaign**
- Decide who gets codes (press, influencers, giveaways)
- Generate appropriate number of codes
- Track redemptions in App Store Connect

---

## 💡 **Tips**

1. **Generate in Batches**
   - Don't generate all 100 at once
   - Generate as needed for specific campaigns
   - Easier to track which campaign used which codes

2. **Track Distribution**
   - Keep a spreadsheet of who you sent codes to
   - Note when codes were sent
   - Follow up if not redeemed after 1 week

3. **Expiration**
   - Codes expire 4 weeks after generation
   - Mention expiration when distributing
   - Generate new batch if codes expire

4. **Different Products**
   - Generate separate codes for Monthly vs Yearly
   - Yearly is better value for influencers/press
   - Monthly is good for short trials

---

## 📱 **User Instructions (Copy-Paste)**

When giving codes to users, include these instructions:

```
How to Redeem Your RizzGPT Premium Code:

1. Open the App Store app on your iPhone
2. Tap your profile icon (top right)
3. Tap "Redeem Gift Card or Code"
4. Enter code: [YOUR-CODE-HERE]
5. Tap "Redeem"
6. Open RizzGPT - you now have Premium! ✨

Code expires: [DATE]
```

---

## ❓ **FAQ**

### **Q: Can users redeem codes inside the RizzGPT app?**
A: No, codes must be redeemed in the App Store app. This is Apple's requirement.

### **Q: How many codes can I generate?**
A: 100 codes per app version per subscription product.

### **Q: Do codes expire?**
A: Yes, 4 weeks after generation if not redeemed.

### **Q: Can I create discount codes (50% off)?**
A: Yes, but you need to set up Offer Codes in App Store Connect first. Regular promo codes are always 100% off (free).

### **Q: Can the same person use multiple codes?**
A: No, one code per Apple ID per subscription product.

### **Q: Do I pay for redeemed codes?**
A: No, redeemed codes are free. Apple doesn't charge you for promo code redemptions.

---

## 🎉 **Summary**

✅ **Removed**: Custom promo code system
✅ **Using**: Apple's built-in promo codes
✅ **Benefit**: Simpler, more secure, no backend needed
✅ **Action**: Generate codes at https://appstoreconnect.apple.com

**Your app is now ready for Apple promo code distribution!** 🚀

