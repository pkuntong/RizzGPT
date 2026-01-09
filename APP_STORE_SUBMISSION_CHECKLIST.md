# App Store Submission Checklist

## 📱 App Information
- **Bundle ID**: `paukuntong.RizzGPT1`
- **Team ID**: `FQR3RAH9NH`
- **Product IDs**:
  - Monthly: `paukuntong.RizzGPT1.premium.monthly`
  - Yearly: `paukuntong.RizzGPT1.premium.annual`
- **RevenueCat API Key**: `appl_ixvOtPkZMCAqPBQRdtHrqSOXcYa`

---

## ✅ Pre-Submission Checklist

### 1. RevenueCat Dashboard Configuration

#### Products Setup
- [ ] Log into [RevenueCat Dashboard](https://app.revenuecat.com)
- [ ] Go to **Products** section
- [ ] Verify these products exist with exact IDs:
  - `paukuntong.RizzGPT1.premium.monthly`
  - `paukuntong.RizzGPT1.premium.annual`
- [ ] If products don't exist, create them:
  - Click "Add Product"
  - Enter product ID exactly as shown above
  - Select "Subscription" type
  - Link to your App Store Connect products

#### Offerings Setup
- [ ] Go to **Offerings** section
- [ ] Check your **"default"** offering (or create one if missing)
- [ ] Ensure both products are added to the offering:
  - Monthly subscription
  - Annual subscription
- [ ] Set the offering as **"Current"** if you have multiple offerings
- [ ] Verify the offering status shows as "Active"

#### Entitlements Setup
- [ ] Go to **Entitlements** section
- [ ] Verify you have an entitlement named exactly: **`premium`**
  - Your code checks: `customerInfo.entitlements["premium"]?.isActive`
- [ ] Link both subscription products to the `premium` entitlement
- [ ] Verify entitlement is active and properly configured

#### App Store Connect Link
- [ ] In RevenueCat, go to **Settings** → **App Store Connect**
- [ ] Verify your App Store Connect API key is configured
- [ ] Test the connection if needed

---

### 2. App Store Connect Configuration

#### App Information
- [ ] Log into [App Store Connect](https://appstoreconnect.apple.com)
- [ ] Navigate to your app: **RizzGPT**
- [ ] Verify app status and metadata

#### In-App Purchases
- [ ] Go to **Features** → **In-App Purchases**
- [ ] Verify both subscription products exist:
  - **Monthly**: `paukuntong.RizzGPT1.premium.monthly`
  - **Annual**: `paukuntong.RizzGPT1.premium.annual`
- [ ] Check subscription status:
  - Status should be **"Ready to Submit"** or **"Approved"**
  - Review status must be complete
- [ ] Verify subscription group is set up correctly
- [ ] Check pricing for both tiers
- [ ] Verify subscription periods match:
  - Monthly: 1 month
  - Annual: 12 months

#### Subscription Group
- [ ] Ensure both subscriptions are in the same subscription group
- [ ] Set annual as "higher tier" than monthly
- [ ] Configure introductory offers if desired

---

### 3. Xcode Build Preparation

#### Version & Build Number
- [ ] Open Xcode
- [ ] Select your project: **RizzGPT**
- [ ] Go to **General** tab
- [ ] Update **Version** if needed (e.g., 1.0.1)
- [ ] Update **Build** number (increment from previous submission)
- [ ] Ensure both match App Store Connect expectations

#### Signing & Capabilities
- [ ] Verify **Signing & Capabilities**:
  - Team: Your team (FQR3RAH9NH)
  - Bundle Identifier: `paukuntong.RizzGPT1`
  - Provisioning Profile is valid
- [ ] Check **In-App Purchase** capability is enabled

#### Build Settings
- [ ] Set build configuration to **Release**
- [ ] Verify **Any iOS Device** or specific device is selected
- [ ] Clean build folder: **Product** → **Clean Build Folder** (Shift+Cmd+K)

---

### 4. Testing Before Submission

#### Test RevenueCat Integration
- [ ] Run app on device or simulator
- [ ] Check console logs for:
  - ✅ RevenueCat offering loads successfully
  - ✅ Products appear in PaywallView
  - ✅ No configuration errors
- [ ] Test subscription flow:
  - Open PaywallView
  - Verify both monthly and annual options appear
  - Test purchase flow (use Sandbox account)
  - Verify premium status updates correctly

#### Test with Sandbox Account
- [ ] Create Sandbox tester account in App Store Connect
- [ ] Sign out of regular Apple ID on test device
- [ ] Test purchase with Sandbox account
- [ ] Verify subscription activates correctly
- [ ] Verify premium features unlock

#### Edge Cases
- [ ] Test app behavior when offerings aren't loaded (should show friendly message)
- [ ] Test with no internet connection
- [ ] Test restore purchases functionality
- [ ] Verify promo code functionality (if applicable)

---

### 5. Archive & Upload

#### Create Archive
- [ ] Select **Any iOS Device** in Xcode
- [ ] Go to **Product** → **Archive**
- [ ] Wait for archive to complete
- [ ] Organizer window should open automatically

#### Validate Archive
- [ ] In Organizer, click **Validate App**
- [ ] Follow validation steps:
  - Select distribution method: **App Store Connect**
  - Select team
  - Review app information
  - Wait for validation to complete
- [ ] Fix any validation errors if they appear

#### Distribute to App Store Connect
- [ ] Click **Distribute App**
- [ ] Select **App Store Connect**
- [ ] Choose distribution options:
  - Upload your app's symbols (recommended)
  - Manage version and build number (if needed)
- [ ] Select signing options:
  - Automatically manage signing (recommended)
- [ ] Review and upload
- [ ] Wait for upload to complete

---

### 6. App Store Connect Submission

#### Build Processing
- [ ] Go to App Store Connect
- [ ] Navigate to **TestFlight** → **iOS Builds**
- [ ] Wait for build to process (can take 10-30 minutes)
- [ ] Verify build appears in **TestFlight** tab

#### Prepare for Review
- [ ] Go to **App Store** → **iOS App** tab
- [ ] Click **+ Version or Platform** if creating new version
- [ ] Fill out required information:
  - What's New in This Version
  - Screenshots (if updated)
  - App Preview (if updated)
  - Description
  - Keywords
  - Support URL
  - Marketing URL
- [ ] Select the new build from dropdown
- [ ] Complete App Review Information:
  - Contact information
  - Demo account (if needed)
  - Notes for reviewer (mention RevenueCat integration)

#### Submit for Review
- [ ] Review all information
- [ ] Ensure **In-App Purchases** are included in submission
- [ ] Click **Submit for Review**
- [ ] Wait for App Review (typically 24-48 hours)

---

## 🔍 Post-Submission Monitoring

### Check Status
- [ ] Monitor submission status in App Store Connect
- [ ] Respond to any review feedback promptly
- [ ] Test on TestFlight if approved

### Monitor RevenueCat
- [ ] Check RevenueCat dashboard for any errors
- [ ] Verify webhook integrations are working
- [ ] Monitor subscription events

---

## 🚨 Common Issues & Solutions

### Issue: "No packages found for offering"
**Solution**: Ensure products are added to your offering in RevenueCat dashboard

### Issue: Products not appearing in app
**Solution**: 
- Verify product IDs match exactly (case-sensitive)
- Check products are in the "Current" offering
- Ensure products are approved in App Store Connect

### Issue: Subscription not activating
**Solution**:
- Verify entitlement is named "premium" exactly
- Check entitlement is linked to subscription products
- Verify webhooks are configured correctly

### Issue: Build validation fails
**Solution**:
- Check signing certificates are valid
- Ensure bundle ID matches App Store Connect
- Verify all required capabilities are enabled

---

## 📝 Quick Reference

### RevenueCat Dashboard
- Products: https://app.revenuecat.com/products
- Offerings: https://app.revenuecat.com/offerings
- Entitlements: https://app.revenuecat.com/entitlements

### App Store Connect
- App: https://appstoreconnect.apple.com/apps
- In-App Purchases: https://appstoreconnect.apple.com/features/in-app-purchases
- TestFlight: https://appstoreconnect.apple.com/testflight

### Documentation
- RevenueCat Setup: https://rev.cat/how-to-configure-offerings
- Apple In-App Purchase Guide: https://developer.apple.com/in-app-purchase/

---

## ✅ Final Checklist Before Submission

- [ ] RevenueCat products configured and active
- [ ] RevenueCat offering has both products attached
- [ ] RevenueCat entitlement "premium" is configured
- [ ] App Store Connect products are "Ready to Submit"
- [ ] Both products are in same subscription group
- [ ] Xcode version and build numbers updated
- [ ] Archive created and validated successfully
- [ ] Build uploaded to App Store Connect
- [ ] Build processed in TestFlight
- [ ] All submission information filled out
- [ ] Ready to submit for review

---

**Good luck with your submission! 🚀**
