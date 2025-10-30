# Response to Apple Review Team - IAP Access Issue

## Issue Addressed
We apologize for the confusion. The in-app purchases were implemented but not easily accessible in the previous build. We have now added prominent access points to the subscription screen.

---

## How to Locate In-App Purchases in the App

### Method 1: Crown Icon (Top-Left Corner)
1. Launch the app and sign in
2. On the **Home** screen, tap the **crown icon** in the top-left corner
3. This opens the Premium subscription screen

### Method 2: Upgrade Button (Free Users Only)
1. Launch the app and sign in with a free account
2. On the **Home** screen, you'll see a large **"Upgrade to Premium"** button with a gold gradient
3. Tap this button to view subscription options

### Method 3: Direct Access
1. The subscription screen displays:
   - **Two subscription options:**
     - RizzGPT Premium Monthly - $19.99/month
     - Premium Plan (Annual) - $199.99/year (if configured)
   - **Six premium features** with descriptions
   - **Subscribe Now** button (gold gradient)
   - **Restore Purchases** button

---

## In-App Purchase Product IDs

Our IAPs are configured with the following product IDs in App Store Connect:

- **Monthly Subscription:** `paukuntong.RizzGPT1.premium.monthly`
- **Annual Subscription:** `paukuntong.RizzGPT1.premium.yearly`

These IDs are hardcoded in [StoreManager.swift:21-22](apps/ios/RizzGPT/StoreManager.swift#L21-L22)

---

## Sandbox Testing Notes

✅ **Sandbox Ready:** All IAPs are configured to work in Apple's sandbox environment
✅ **No Restrictions:** There are no storefront or device restrictions on IAP access
✅ **StoreKit 2:** App uses StoreKit 2 for modern, reliable purchase handling

### For Sandbox Testing:
1. Use a sandbox test account (not your personal Apple ID)
2. Sign out of App Store on the test device
3. Launch RizzGPT
4. Tap crown icon or upgrade button
5. When prompted, sign in with sandbox account
6. Complete test purchase

---

## Paid Apps Agreement Status

⚠️ **Important:** If IAPs still don't load, please verify:
1. **App Store Connect** → **Agreements, Tax, and Banking**
2. Ensure **Paid Apps Agreement** is signed and active
3. Status must show **"Agreement active"**

Without an active Paid Apps Agreement, IAPs will not appear even in sandbox mode.

---

## Technical Implementation Details

### Files Modified in This Update:
- **[HomeView.swift](apps/ios/RizzGPT/HomeView.swift)** - Added crown button and upgrade card
- **[StoreManager.swift](apps/ios/RizzGPT/StoreManager.swift)** - Handles IAP logic
- **[PaywallView.swift](apps/ios/RizzGPT/PaywallView.swift)** - Subscription UI

### IAP Features:
- ✅ Product loading via StoreKit 2
- ✅ Purchase handling with receipt verification
- ✅ Subscription restoration
- ✅ Error handling and user feedback
- ✅ Auto-renewable subscriptions

---

## Build Information

**New Build Uploaded:** [Date/Build Number will be shown in App Store Connect]
**Archive Location:** `/tmp/RizzGPT.xcarchive`

---

## Additional Notes

If you continue to experience issues locating the IAPs, please reply to this message with:
1. The specific screen you're viewing when looking for IAPs
2. Whether you're seeing the crown icon in the top-left
3. Any error messages displayed

We're committed to resolving this promptly and appreciate your patience.

---

**Contact:**
- Email: support@rizzgpt.dev
- Developer: Pau Kuntong
