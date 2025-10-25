# RizzGPT - Complete App Store Submission Guide

This guide walks you through every step needed to submit RizzGPT to the App Store.

## ✅ Completed Items

1. ✅ **Build Fixed** - PhotoPicker import issue resolved
2. ✅ **Privacy Description Added** - Photo library usage description added to project
3. ✅ **Bundle IDs Aligned** - All bundle IDs now use `paukuntong.RizzGPT`
4. ✅ **IAP Product IDs Updated** - Product IDs match bundle identifier
5. ✅ **Privacy Policy Created** - See `PRIVACY_POLICY.md`
6. ✅ **Terms of Service Created** - See `TERMS_OF_SERVICE.md`
7. ✅ **App Icon** - 1024x1024px icon ready

## 📱 Step 1: Required Screenshot Sizes

You mentioned screenshots are uploaded. Verify you have these sizes:

### iPhone Screenshots (REQUIRED)
- **6.7" Display (iPhone 16 Pro Max, 15 Pro Max, 14 Pro Max):**
  - Resolution: 1320 x 2868 pixels
  - Required: 3-10 screenshots

- **6.5" Display (iPhone 15 Plus, 14 Plus, 13 Pro Max, 12 Pro Max, 11 Pro Max, XS Max):**
  - Resolution: 1284 x 2778 pixels
  - Required: 3-10 screenshots

### iPad Screenshots (Optional but Recommended)
- **12.9" iPad Pro (6th/5th/4th/3rd gen):**
  - Resolution: 2048 x 2732 pixels
  - Required: 3-10 screenshots

### Screenshot Tips:
1. Show key features in order:
   - Home screen / Onboarding
   - Profile Optimizer with photo upload
   - Conversation Starters
   - Chat Assistant
   - Dating Strategy dashboard
   - Paywall / Premium features

2. Use your marketing captions from [AppStoreAssets.swift:128-135](RizzGPT/AppStoreAssets.swift#L128-L135)

## 💳 Step 2: Set Up In-App Purchases

### A. Create Subscription Group

1. Go to [App Store Connect](https://appstoreconnect.apple.com/apps/6754087294/distribution/ios/version/inflight)
2. Navigate to **Features** → **In-App Purchases**
3. Click the **+** button
4. Select **Auto-Renewable Subscription**
5. Create a **Subscription Group** named "RizzGPT Premium"

### B. Create Monthly Subscription

1. Click **Create Subscription** in your new group
2. Enter details:
   - **Reference Name:** RizzGPT Premium Monthly
   - **Product ID:** `paukuntong.RizzGPT.premium.monthly`
   - **Subscription Duration:** 1 Month

3. Set Pricing:
   - **Price:** $19.99 USD (Tier 40)
   - Check "Available in all territories"

4. Add Localization (English - U.S.):
   - **Display Name:** RizzGPT Premium
   - **Description:** Unlock unlimited AI-powered conversation starters, advanced profile analysis, personalized dating strategy, and priority support. Transform your dating success with premium features.

5. Review Information:
   - **Screenshot:** Optional - Upload paywall screenshot
   - Save

### C. Create Yearly Subscription

1. Click **Create Subscription** in the same group
2. Enter details:
   - **Reference Name:** RizzGPT Premium Yearly
   - **Product ID:** `paukuntong.RizzGPT.premium.yearly`
   - **Subscription Duration:** 1 Year

3. Set Pricing:
   - **Price:** $199.99 USD (Tier 400)
   - Check "Available in all territories"

4. Add Localization (English - U.S.):
   - **Display Name:** RizzGPT Premium (Annual)
   - **Description:** Best value! Get 12 months of unlimited AI-powered conversation starters, advanced profile analysis, personalized dating strategy, and priority support. Save 17% compared to monthly billing.

5. Save

### D. Submit Subscriptions for Review

1. Make sure both subscriptions are in "Ready to Submit" status
2. They will be reviewed alongside your app

## 🌐 Step 3: Publish Privacy Policy & Terms

You need to host these documents publicly. Here are your options:

### Option A: GitHub Pages (Free, Quick)
```bash
# 1. Create a new repository called "rizzgpt-legal"
# 2. Upload PRIVACY_POLICY.md and TERMS_OF_SERVICE.md
# 3. Enable GitHub Pages in Settings
# 4. Your URLs will be:
#    https://[yourusername].github.io/rizzgpt-legal/PRIVACY_POLICY.html
#    https://[yourusername].github.io/rizzgpt-legal/TERMS_OF_SERVICE.html
```

### Option B: Buy Domain & Use Netlify/Vercel (Recommended for Production)
```bash
# 1. Buy rizzgpt.app domain (~$12/year)
# 2. Create simple HTML site with:
#    - /privacy (Privacy Policy)
#    - /terms (Terms of Service)
# 3. Deploy to Netlify/Vercel (free)
```

### Option C: Temporary Solution (For Now)
Use a free service like:
- **Termly.io** - Generate privacy policy & terms
- **iubenda.com** - Legal documents hosting

**IMPORTANT:** Update [AppStoreAssets.swift:300-301](RizzGPT/AppStoreAssets.swift#L300-L301) with your actual URLs before building for App Store.

## 📝 Step 4: Complete App Store Connect Metadata

### A. App Information
1. Go to **App Information** section
2. Fill in:
   - **Name:** RizzGPT
   - **Subtitle:** Your AI Dating Coach (max 30 chars)
   - **Category:**
     - Primary: Lifestyle
     - Secondary: Social Networking
   - **Content Rights:** You own all content

### B. Pricing and Availability
1. Set **Price:** Free (with in-app purchases)
2. **Availability:** All territories (or select specific countries)

### C. App Privacy
This is CRITICAL and will cause rejection if incomplete.

1. Click **Get Started** under App Privacy
2. Answer these questions:

**Data Collection:**

| Data Type | Collected? | Purpose | Linked to User? | Used for Tracking? |
|-----------|-----------|---------|----------------|-------------------|
| Contact Info - Email | YES | App Functionality, Account Management | YES | NO |
| Contact Info - Name | YES | App Functionality | YES | NO |
| User Content - Photos | YES | App Functionality (Profile Optimization) | YES | NO |
| User Content - Other User Content | YES | App Functionality (Conversation starters, chat inputs) | YES | NO |
| Identifiers - User ID | YES | App Functionality, Analytics | YES | NO |
| Usage Data | YES | Analytics, Product Personalization | YES | NO |
| Diagnostics - Crash Data | YES | App Functionality | NO | NO |
| Purchases - Purchase History | YES | App Functionality, Account Management | YES | NO |

3. Confirm you have a privacy policy URL

### D. Age Rating
1. Complete questionnaire honestly:
   - **Unrestricted Web Access:** NO
   - **Simulated Gambling:** NO
   - **Contests:** NO
   - **Mature/Suggestive Themes:** INFREQUENT/MILD
   - **Profanity or Crude Humor:** INFREQUENT/MILD (AI may generate)
   - **Sexual Content:** INFREQUENT/MILD (dating context)
   - **Violence:** NO
   - **Horror/Fear Themes:** NO
   - **Medical/Treatment Info:** NO
   - **Alcohol, Tobacco, Drugs:** NO
   - **Gambling:** NO

Expected Rating: **17+**

### E. App Review Information
Provide this info for the review team:

**Demo Account:**
If your app requires sign-in to review features, create a test account:
- Email: `reviewer@rizzgpt.test` (create in Supabase)
- Password: `ReviewTest2025!`
- Include in "Notes" field

**Notes for Reviewer:**
```
RizzGPT is an AI-powered dating coach app that helps users improve their dating profiles and conversations.

KEY FEATURES TO TEST:
1. Sign up with provided demo account (or use Sign in with Apple)
2. Complete onboarding flow (5 screens)
3. Try "Profile Optimizer" - upload a sample photo for AI analysis
4. Try "Conversation Starters" - generate opening lines
5. Try "Chat Assistant" - get response suggestions
6. View "Dating Strategy" personalized dashboard
7. View paywall for premium features (don't purchase)

PRIVACY:
- Photos are processed using OpenAI/Anthropic APIs for analysis
- We do not store photos permanently
- All data is encrypted and stored in Supabase

FREE vs PREMIUM:
- Free users get 3 conversation starters per session
- Premium unlocks unlimited generations and advanced AI features

AI CONTENT DISCLAIMER:
All suggestions are AI-generated and for entertainment/educational purposes.
We have content filters in place, but AI may occasionally produce imperfect content.

Contact: support@rizzgpt.app for questions
```

**Contact Information:**
- Phone: [Your phone number]
- Email: support@rizzgpt.app

## 🚀 Step 5: Build and Upload to App Store Connect

### A. Archive the App

1. Open Xcode
2. Select **Any iOS Device** as the build target (not simulator)
3. Go to **Product** → **Archive**
4. Wait for build to complete (may take 5-10 minutes)

### B. Distribute to App Store

1. When archive succeeds, Xcode Organizer opens
2. Select your archive
3. Click **Distribute App**
4. Choose **App Store Connect**
5. Click **Upload**
6. Select signing options:
   - Automatically manage signing: YES
   - Upload symbols: YES
   - Manage Version and Build Number: YES
7. Click **Upload**
8. Wait for upload to complete

### C. Wait for Processing

1. Build will appear in App Store Connect in 5-30 minutes
2. You'll receive an email when processing completes
3. Status will change from "Processing" to "Ready to Submit"

## 📋 Step 6: Submit for Review

1. Go back to your app's version page
2. Verify all sections have checkmarks:
   - ✅ App Information
   - ✅ Pricing and Availability
   - ✅ App Privacy
   - ✅ Screenshots uploaded
   - ✅ Description and keywords
   - ✅ Build selected
   - ✅ Age rating
   - ✅ App Review Information

3. Click **Add for Review**
4. Answer pre-submission questions:
   - **Advertising Identifier (IDFA):** NO (unless you use ads)
   - **Export Compliance:** NO (no encryption beyond standard HTTPS)
   - **Content Rights:** You own all rights

5. Click **Submit for Review**

## ⏰ Step 7: Review Timeline

- **Initial Review:** 24-48 hours typically
- **If Approved:** Your app goes live immediately (or on scheduled date)
- **If Rejected:** You'll get detailed feedback on what to fix

### Common Rejection Reasons to Avoid:
- ❌ Missing privacy policy URL
- ❌ In-app purchases not set up correctly
- ❌ Demo account doesn't work
- ❌ App crashes during review
- ❌ Privacy questions answered incorrectly
- ❌ Age rating doesn't match content

## 🔧 Troubleshooting

### Build Upload Fails
- Check your Apple Developer membership is active
- Verify bundle ID matches App Store Connect
- Ensure all required capabilities are enabled
- Check App-Specific Password if using Xcode 14+

### "Binary Rejected" Status
- Check email for specific issue
- Common: Missing Info.plist keys (we added NSPhotoLibraryUsageDescription ✅)
- Fix issue, archive again, re-upload

### Subscription Products Not Working in TestFlight
- Products must be "Ready to Submit" status
- Use Sandbox tester accounts (create in Users and Access)
- Clear TestFlight app data and reinstall

## 📱 TestFlight Beta Testing (Optional but Recommended)

Before public release, test with real users:

1. In App Store Connect, go to **TestFlight** tab
2. Add Internal Testers:
   - Add email addresses (up to 100 users)
   - They'll get TestFlight invite

3. Set up External Testing (optional):
   - Create a test group
   - Add up to 10,000 external testers
   - Requires Beta App Review (1-2 days)

4. Collect Feedback:
   - Fix critical bugs
   - Improve UX based on tester feedback
   - Submit new builds as needed

## 📞 Support & Next Steps

### After Approval:
1. ✅ Monitor App Store Connect for reviews and ratings
2. ✅ Track analytics in App Store Connect Analytics
3. ✅ Respond to user reviews (shows you care)
4. ✅ Plan version 1.1 based on user feedback

### Marketing Launch:
1. Post on social media
2. Submit to app review sites (Product Hunt, TechCrunch)
3. Create TikTok videos using scripts in codebase
4. Run Apple Search Ads campaign
5. Optimize App Store listing based on conversion data

### Monitoring:
- Set up Crashlytics/Firebase for crash reporting
- Monitor subscription conversion rates
- Track user retention and engagement
- Watch for App Store Connect notifications

---

## 🎯 Final Checklist Before Submission

- [ ] App icon (1024x1024px) added to Assets ✅ (you confirmed)
- [ ] Screenshots uploaded for all required sizes
- [ ] Privacy policy URL is live and accessible
- [ ] Terms of service URL is live and accessible
- [ ] Both IAP subscriptions created and "Ready to Submit"
- [ ] App Store Connect metadata 100% complete
- [ ] App Privacy questions answered
- [ ] Age rating questionnaire completed
- [ ] Demo account created and tested
- [ ] Build uploaded and processing complete
- [ ] All checkmarks green in version page
- [ ] Tested app on physical device (not just simulator)

## 🆘 Need Help?

- **Apple Developer Forums:** https://developer.apple.com/forums/
- **App Store Connect Help:** https://developer.apple.com/help/app-store-connect/
- **Contact Apple Developer Support:** https://developer.apple.com/contact/

---

**You're almost there! Follow this guide step-by-step and your app will be live soon. Good luck! 🚀**
