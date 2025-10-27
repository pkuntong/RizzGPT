# 🚀 RizzGPT - Complete App Store Submission Checklist

**Status:** Ready to Submit  
**Date:** October 26, 2025  
**Bundle ID:** `paukuntong.RizzGPT`  
**App Store Connect ID:** 6754087294

---

## ✅ PRE-SUBMISSION CHECKLIST (Complete These First)

### 1. Screenshots (You mentioned these are done ✅)
- [x] iPhone screenshots uploaded (6.7" display required)
- [x] iPad screenshots uploaded (optional but recommended)
- [ ] Verify screenshots show key features:
  - [ ] Home screen / Welcome
  - [ ] Profile Optimizer with photo upload
  - [ ] Conversation Starters
  - [ ] Chat Assistant
  - [ ] Dating Strategy dashboard
  - [ ] Premium features / Paywall

### 2. Build the App for Submission
Follow these steps to create an App Store build:

```bash
# 1. Open Xcode
cd apps/ios
open RizzGPT.xcodeproj

# 2. In Xcode:
# - Select "Any iOS Device" as the destination (not simulator)
# - Choose Product → Scheme → RizzGPT
# - Go to Product → Clean Build Folder (Cmd + Shift + K)
# - Go to Product → Archive (Cmd + B then Archive)
```

**Wait for archive to complete (5-10 minutes)**

### 3. Upload to App Store Connect
Once archive completes:

1. Xcode Organizer window opens automatically
2. Select your archive (most recent)
3. Click **"Distribute App"**
4. Choose **"App Store Connect"**
5. Click **"Upload"**
6. Select **Automatic signing**
7. Review summary and click **"Upload"**
8. Wait for upload (5-15 minutes)

**✅ Build Status:** You'll receive an email when build appears in App Store Connect (usually within 15-30 minutes)

---

## 📝 APP STORE CONNECT SETUP (Step-by-Step)

### Step 1: Access Your App

1. Go to https://appstoreconnect.apple.com
2. Click **"My Apps"**
3. Select **"RizzGPT"**
4. Your app is already created with ID: **6754087294**

---

### Step 2: App Information (General Tab)

1. Click **"App Information"** on the left sidebar
2. Verify these fields:

**Primary Language:** English (U.S.)  
**Bundle ID:** paukuntong.RizzGPT  
**SKU:** [Your chosen SKU]  
**User Access:** Full Access

3. Click **"Save"**

---

### Step 3: Pricing and Availability

1. Click **"Pricing and Availability"**
2. Set **Price:** FREE
3. Set **Availability:** All countries or selected countries
4. Click **"Save"**

---

### Step 购物 4: Prepare for Submission

Click **"Prepare for Submission"** or go to **"+ Version or Platform"** → **"iOS App"**

---

### Step 5: Version Information

**Version Number:** 1.0  
**Build:** Click **"Select a build before you submit"** → Choose your uploaded build

---

### Step 6: App Privacy

1. Click **"Edit"** next to App Privacy
2. Click **"Get Started"** under **"Privacy Practices"**
3. Answer these questions:

**Does your app collect any data from this app?** → **YES**

**What types of data does your app collect?**

For EACH type, specify:
- **Category:** (e.g., "Name" for profile info)
- **Used for:** Tracking / Not Linked to User / Linked to User Identity
- **Purpose:** (e.g., "App Functionality", "Account Management")

**Data Categories to Declare:**

1. **Name** (if you collect full name)
   - Purpose: Account Management, App Functionality
   - Linked to User: YES
   - Used for Tracking: NO

2. **Email Address**
   - Purpose: Account Management, App Functionality
   - Linked to User: YES
   - Used for Tracking: NO

3. **User Content** (Photos for profile optimization)
   - Purpose: App Functionality
   - Linked to User: YES
   - Used for Tracking: NO

4. **Product Interaction** (In-app purchases)
   - Purpose: App Functionality, Account Management
   - Linked to User: YES
   - Used for Tracking: NO

5. **Crash Data** (if you use analytics)
   - Purpose: Analytics
   - Linked to User: NO
   - Used for Tracking: NO

**When finished:** Click **"Next"** → **"Save"**

---

### Step 7: Age Rating

1. Click **"Edit"** next to Age Rating
2. Complete the questionnaire honestly:

**✅ Mature/Suggestive Themes:** INFREQUENT/MILD (dating context)  
**✅ Profanity or Crude Humor:** INFREQUENT/MILD (AI may generate)  
**✅ Sexual Content:** INFREQUENT/MILD (dating context)  
**✅ Unrestricted Web Access:** NO  
**✅ Violence:** NO  
**✅ Horror/Fear Themes:** NO  
**✅ Alcohol, Tobacco, Drugs:** NO  
**✅ Gambling:** NO  
**✅ Contests:** NO

**Expected Rating:** 17+

3. Click **"Save"**

---

### Step 8: App Review Information

**Sign-in required?** → YES

**Demo Account:**
- **Username/Email:** reviewer@rizzgpt.test
- **Password:** ReviewTest2025!

⚠️ **IMPORTANT:** Make sure this account exists in your Supabase database!

**Contact Information:**
- **First Name:** [Your First Name]
- **Last Name:** [Your Last Name]
- **Phone Number:** [Your phone with country code, e.g., +1 555-123-4567]
- **Email:** support@rizzgpt.dev

**Notes:**

```
RizzGPT is an AI-powered dating coach app that helps users improve their dating profiles and conversations.

KEY FEATURES TO TEST:
1. Sign up with provided demo account (or use Sign in with Apple)
2. Complete onboarding flow (5 screens)
3. Try "Profile Optimizer" - upload a sample photo for AI analysis
4. Try "Conversation Starters" - generate opening lines
5. Try "Chat Assistant" - get response suggestions
6. View "Dating Strategy" personalized dashboard
7. View paywall for premium features (please do not purchase)

PRIVACY & DATA:
- Photos are processed using OpenAI/Anthropic APIs for analysis
- We do NOT store photos permanently on our servers
- All data is encrypted and stored securely in Supabase
- No tracking or sharing of personal data

FREE vs PREMIUM:
- Free users get 3 conversation starters per session
- Premium unlocks unlimited generations and advanced AI features

AI CONTENT DISCLAIMER:
All suggestions are AI-generated and for entertainment/educational purposes only. We have content filters in place, but AI may occasionally produce imperfect content.

Contact: support@rizzgpt.dev for questions
```

Click **"Save"**

---

### Step 9: Version Information (continued)

**Keywords:** dating, relationship, chat, AI, profile, conversation, starter  
**Support URL:** https://www.rizzgpt.dev  
**Marketing URL:** (Optional) https://www.rizzgpt.dev

**Promotional Text (Optional):**
```
Transform your dating game with AI-powered conversation starters and profile optimization. Get personalized advice to make every message count.
```

**Description:**

```
Looking to upgrade your dating game? RizzGPT is your AI-powered dating coach that helps you craft the perfect first message, optimize your dating profile, and get personalized advice that actually works.

KEY FEATURES:

🎯 Profile Optimizer
Upload your dating profile photos and get AI-powered feedback on how to present yourself better. Our advanced analysis helps you stand out from the crowd.

💬 Conversation Starters
Generate unlimited opening lines tailored to any dating profile. Just share their profile, and let AI create attention-grabbing messages that get replies.

🤖 Chat Assistant
Stuck on a response? Get real-time suggestions for your conversations. Whether you need help responding to a message or planning your next move, RizzGPT has you covered.

📊 Dating Strategy
Track your progress with personalized insights and weekly goals. See what's working, learn from your matches, and improve your success rate.

✨ Premium Features
- Unlimited AI conversation starters
- Advanced profile analysis
- Priority AI support
- Personalized dating coaching
- Weekly progress reports

Whether you're on Tinder, Bumble, Hinge, or any other dating platform, RizzGPT helps you make a lasting impression. Download now and start getting more matches!

Privacy-focused, no data sharing, secure storage.
```

**What's New in This Version:**
```
Welcome to RizzGPT! 

Initial release featuring:
• AI-powered conversation starters
• Profile optimizer with photo analysis
• Real-time chat assistant
• Personalized dating strategy dashboard
• Secure authentication with Apple Sign-In
```

Click **"Save"**

---

### Step 10: Screenshots

Screenshots should already be uploaded. Verify:

- [ ] At least 3 screenshots for 6.7" display
- [ ] Screenshots are in order showing key features
- [ ] All screenshots display correctly

**To replace screenshots:**
- Click **"Edit"** next to Screenshots
- Drag and drop new images
- Click **"Save"**

---

### Step 11: App Icon

- [ ] App icon is uploaded (1024x1024px)
- [ ] Icon displays correctly

**To replace icon:**
- Click **"Edit"** next to App Icon
- Upload new icon
- Click **"Save"**

---

### Step 12: In-App Purchases

⚠️ **IMPORTANT:** Create these before submitting if not already done!

**Monthly Subscription:**
- Reference Name: RizzGPT Premium Monthly
- Product ID: paukuntong.RizzGPT.premium.monthly
- Price: $19.99 USD

**Yearly Subscription:**
- Reference Name: RizzGPT Premium Yearly
- Product ID: paukuntong.RizzGPT.premium.yearly
- Price: $199.99 USD

**Status:** Both should be "Ready to Submit"

---

### Step 13: Build Selection

1. Scroll to **"Build"** section
2. Click **"Select a build before you submit your app"**
3. Choose your uploaded build (should show build number and processing status)
4. Click **"Done"**

⚠️ If you don't see your build:
- Wait a few minutes (processing can take 5-30 minutes)
- Check your email for processing completion notification
- Refresh the page

---

### Step 14: Review and Submit

1. Scroll to bottom of page
2. Review all sections are complete (green checkmarks)
3. Click **"Submit for Review"**
4. Answer compliance questions:

**Does your app use encryption?** → YES (HTTPS for API calls)

**Does your app use the Advertising Identifier (IDFA)?** → NO

**Export Compliance:** Select "No" unless you have specific encryption export requirements

**Content Rights:** Confirm you own or have rights to all content

5. Click **"Submit"**

---

## 🎉 AFTER SUBMISSION

### Timeline:
- **Review typically takes:** 24-48 hours
- **You'll receive:** Email notifications at each status change

### Status Updates:
1. **Waiting for Review** (immediate)
2. **In Review** (usually 1-3 hours)
3. **Pending Developer Release** or **Ready for Sale** (approved!)

### If Rejected:
- You'll receive an email with rejection reasons
- Fix issues and resubmit
- Common reasons: missing demo account, privacy issues, crashes

---

## 🔑 IMPORTANT LINKS

**App Store Connect:** https://appstoreconnect.apple.com  
**Your App:** https://appstoreconnect.apple.com/apps/6754087294/distribution/ios

**Supabase Dashboard:** https://supabase.com/dashboard/project/sbhjbqbdtyyybiqsoxcr  
**Privacy Policy:** https://www.rizzgpt.dev/privacy  
**Terms:** https://www.rizzgpt.dev/terms

---

## 📞 SUPPORT

If you get stuck:
1. Check error messages in App Store Connect
2. Review Apple's App Review Guidelines
3. Contact Apple Developer Support

**Your Test Account:**
- Email: reviewer@rizzgpt.test
- Password: ReviewTest2025!

**Make sure this exists in Supabase before submitting!**

---

Good luck! 🚀 You've got this!

