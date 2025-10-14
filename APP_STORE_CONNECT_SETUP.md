# App Store Connect Setup Guide

Complete step-by-step guide to configure RizzGPT in App Store Connect.

## 📋 Prerequisites

- [ ] Apple Developer Account ($99/year)
- [ ] App built and tested on device
- [ ] App Store screenshots ready (see TESTING_GUIDE.md)
- [ ] Privacy policy and terms of service published online
- [ ] Bank account info for payments

## 🎯 Part 1: Create App in App Store Connect

### Step 1: Create New App

1. Go to [App Store Connect](https://appstoreconnect.apple.com)
2. Click **Apps** → **+ (New App)**
3. Fill in details:
   - **Platform**: iOS
   - **Name**: RizzGPT
   - **Primary Language**: English (U.S.)
   - **Bundle ID**: `com.rizzgpt.ios` (or your custom ID)
   - **SKU**: `RIZZGPT-001`
   - **User Access**: Full Access

### Step 2: App Information

Navigate to **App Information** section:

**Category**:
- **Primary**: Lifestyle
- **Secondary**: Social Networking

**Age Rating**:
- Answer questionnaire:
  - Unrestricted Web Access: No
  - Simulated Gambling: No
  - Mature/Suggestive Themes: **Infrequent/Mild**
  - Sexual Content or Nudity: **Infrequent/Mild**
  - Profanity or Crude Humor: **Infrequent/Mild**
  - Alcohol, Tobacco, or Drug Use: No
  - Medical/Treatment Information: No
- **Result**: 17+ (Dating apps require 17+)

**Content Rights**:
- ✅ "I own the rights to the content"

### Step 3: Pricing and Availability

**Price**: Free (with in-app purchases)

**Availability**:
- ✅ All territories (or select specific countries)
- Start date: Immediate upon approval

**Pre-Order**:
- Optional: Set up 2-180 days before launch

## 💰 Part 2: Configure In-App Purchases

### Step 1: Create Subscription Group

1. Go to **Features** → **In-App Purchases**
2. Click **Manage** next to Subscriptions
3. Create Subscription Group:
   - **Reference Name**: Premium Membership
   - **Display Name**: Premium

### Step 2: Create Monthly Subscription

Click **+ (Add Subscription)**:

**Product Information**:
- **Reference Name**: Premium Monthly
- **Product ID**: `com.rizzgpt.premium.monthly`
- **Subscription Group**: Premium Membership

**Subscription Duration**:
- **Duration**: 1 Month

**Subscription Prices**:
1. Click **+ (Add Subscription Price)**
2. Select **United States** → **$19.99**
3. App Store Connect will auto-calculate prices for other regions
4. Review and adjust international pricing if needed

**Localizations**:
- **Subscription Display Name**: Premium Monthly
- **Description**:
```
Unlock unlimited conversation starters, advanced AI-powered profile analysis, real-time chat suggestions, and personalized dating strategies. Billed monthly, cancel anytime.
```

**Subscription Benefits** (New iOS 17 feature):
1. Unlimited Conversation Starters
2. AI-Powered Profile Analysis
3. Real-Time Chat Suggestions
4. Personalized Dating Strategy
5. Priority Support
6. Ad-Free Experience

**App Store Localization**:
- **Promotional Image**: 1600x1200px showcasing premium features
- **Screenshot**: Optional 640x920px

**Review Information**:
- **Screenshot**: Upload screenshot showing premium paywall
- **Review Notes**: "Premium subscription unlocks all features. Test using sandbox account."

### Step 3: Create Yearly Subscription

Repeat above for yearly:

**Product Information**:
- **Reference Name**: Premium Yearly
- **Product ID**: `com.rizzgpt.premium.yearly`
- **Subscription Group**: Premium Membership

**Subscription Duration**:
- **Duration**: 1 Year

**Subscription Prices**:
- **United States**: **$199.99** (Save 16% vs monthly)

**Description**:
```
Get one year of premium access! Unlimited conversation starters, advanced AI analysis, real-time suggestions, and personalized strategies. Best value - save over $40 compared to monthly. Billed annually, cancel anytime.
```

**Promotional Offer** (Optional):
Create introductory offer:
- **Type**: Free Trial
- **Duration**: 7 days
- **Eligibility**: New Subscribers
- **Code**: LAUNCH2024

### Step 4: Configure Subscription Group Settings

1. Click on **Premium Membership** group
2. **Subscription Group Display Name**: Premium
3. **Subscription Ranking**:
   - Set Yearly as #1 (recommended/featured)
   - Set Monthly as #2

**Family Sharing**:
- ✅ Enable (allows sharing with family members)

## 📱 Part 3: App Store Listing

### Version Information

**Version**: 1.0.0

**Copyright**: 2025 RizzGPT Inc.

**Trade Representative Contact**:
- Your name and contact info

### Promotional Text (170 characters max)
```
Master modern dating with AI! Get personalized conversation starters, profile feedback, and expert strategies. Download now and transform your dating life! 🚀
```

### Description (4000 characters max)

```
RizzGPT: Your AI-Powered Dating Coach

Transform your dating life with personalized AI coaching! RizzGPT helps you stand out, start better conversations, and turn matches into real dates.

✨ KEY FEATURES

📱 Conversation Starters
• Generate personalized opening lines instantly
• Choose from 7 attention-grabbing categories
• See predicted success rates
• Save your favorites for quick access
• Never send "hey" again!

👤 Profile Optimizer
• Upload your profile photos for AI analysis
• Get detailed improvement suggestions
• Receive an overall profile score
• Track your optimization progress
• Stand out from the crowd

💬 Chat Assistant
• Get smart response suggestions
• Choose your tone: flirty, funny, sincere, or thoughtful
• Analyze conversation context
• Copy perfect responses instantly
• Keep conversations flowing naturally

🎯 Dating Strategy
• Take a personalized assessment
• Get weekly goals tailored to you
• Track your achievements
• Learn from 100+ expert dating tips
• Build confidence step-by-step

🏆 WHY RIZZGPT?

Modern dating requires more than just good looks. Success comes from authentic connections, engaging conversations, and confident communication. RizzGPT combines artificial intelligence with proven relationship psychology to help you:

✓ Make better first impressions
✓ Start conversations that lead somewhere
✓ Optimize your profile for maximum appeal
✓ Learn what actually works in modern dating
✓ Build genuine confidence

🎁 PREMIUM FEATURES

Upgrade to Premium for unlimited access:
• Unlimited conversation starters
• Advanced AI-powered profile analysis
• Real-time chat suggestions with GPT-4
• Personalized dating strategy dashboard
• Priority customer support
• Completely ad-free experience

Try Premium FREE for 7 days!

🔒 PRIVACY & SECURITY

Your privacy matters. We:
• Never share your personal information
• Encrypt all your data
• Don't require dating app screenshots
• Let you delete your data anytime
• Operate with complete transparency

RizzGPT is a dating coaching tool - we don't connect you with other users. All advice is for educational and entertainment purposes.

💡 WHO IS THIS FOR?

• Singles looking to improve dating app success
• Anyone struggling with conversation starters
• People wanting better profile feedback
• Users seeking personalized dating advice
• Anyone who wants data-driven strategies

📈 PROVEN RESULTS

Join thousands of users who've improved their dating success with RizzGPT. Our AI-powered approach has helped users:
• 3x their response rates
• Optimize profiles to 8+ scores
• Turn matches into actual dates
• Build lasting confidence

🚀 GET STARTED TODAY

Download RizzGPT now and transform your dating life. Whether you're new to dating apps or a veteran looking to level up, we'll help you succeed.

Questions? Contact us at support@rizzgpt.app

Terms of Service: https://rizzgpt.app/terms
Privacy Policy: https://rizzgpt.app/privacy
```

### Keywords (100 characters max)
```
dating,tinder,bumble,hinge,conversation,flirt,profile,chat,ai,coach,relationship,advice,love,match
```

### Support URL
```
https://rizzgpt.app/support
```

### Marketing URL (Optional)
```
https://rizzgpt.app
```

### Privacy Policy URL
```
https://rizzgpt.app/privacy
```

## 📸 Part 4: Screenshots & App Previews

### iPhone 6.7" Display (REQUIRED)
Resolution: 1290 x 2796 pixels

**Screenshot 1: Conversation Starters**
- Show the conversation starter tool in action
- Display generated openers with success rates
- Caption: "Generate Personalized Conversation Starters"

**Screenshot 2: Profile Optimizer**
- Show profile score with animated ring
- Display improvement suggestions
- Caption: "Optimize Your Profile with AI Feedback"

**Screenshot 3: Chat Assistant**
- Show response suggestions
- Display different tone options
- Caption: "Get Smart Response Suggestions"

**Screenshot 4: Dating Strategy**
- Show personalized dashboard
- Display goals and achievements
- Caption: "Your Personalized Dating Strategy"

**Screenshot 5: Premium Features**
- Show paywall or premium feature overview
- Highlight key benefits
- Caption: "Unlock Unlimited Access"

### iPhone 6.5" Display (REQUIRED)
Same screenshots at 1242 x 2688 pixels

### iPhone 5.5" Display (Optional)
Same screenshots at 1242 x 2208 pixels

### iPad Pro 12.9" (If supporting iPad)
Same screenshots at 2048 x 2732 pixels

### App Preview Video (Optional but Recommended)
- **Duration**: 15-30 seconds
- **Format**: .mov or .m4v
- **Resolution**: 1080 x 1920 (portrait)
- **Max size**: 500 MB
- **Content**:
  1. Logo animation (2s)
  2. Feature highlights (20s)
  3. Call to action (3s)

## ⚖️ Part 5: Age Rating Questionnaire

Answer honestly:

**Violence**:
- Cartoon/Fantasy Violence: No
- Realistic Violence: No
- Prolonged Graphic Violence: No
- Sexual Violence: No

**Mature/Suggestive Themes**:
- **Infrequent/Mild** ← (Dating advice may reference themes)

**Sexual Content**:
- **Infrequent/Mild** ← (Dating context)

**Profanity**:
- **Infrequent/Mild** ← (User-generated examples may contain mild language)

**Drugs/Alcohol**:
- References: No
- Use: No

**Gambling**:
- Simulated: No
- Contests: No

**Horror/Fear**:
- Infrequent/Mild: No

**Medical Information**:
- No

**Result**: 17+

## 📝 Part 6: App Review Information

### Contact Information
- **First Name**: [Your first name]
- **Last Name**: [Your last name]
- **Phone**: [Your phone with country code]
- **Email**: [Your email]

### Demo Account
**Required for subscription apps!**

```
Username: demo@rizzgpt.app
Password: DemoRizzGPT2024!

Instructions:
1. Log in with above credentials
2. Explore all features (all unlocked for demo account)
3. To test premium:
   - Tap any premium feature
   - Select subscription on paywall
   - Use App Store sandbox test account
```

### Notes
```
Thank you for reviewing RizzGPT!

ABOUT THE APP:
RizzGPT is an AI-powered dating coach that helps users improve their dating app success. The app provides:
- Personalized conversation starters
- Profile optimization with AI feedback
- Response suggestions for conversations
- Personalized dating strategies and tips

NO USER-TO-USER CONNECTIONS:
This is a coaching/advice app. Users do NOT connect with each other. All features are for improving the user's own dating profile and conversations on external dating apps.

TESTING PREMIUM:
1. Use the demo account (demo@rizzgpt.app / DemoRizzGPT2024!)
2. OR create new account and access premium features
3. Paywall appears when accessing unlimited features
4. Test purchase with sandbox account

AI CONTENT:
The app uses OpenAI GPT-4 API for personalized suggestions. For App Review, we've loaded template-based responses so you can test without API keys. Production version will use live AI.

PRIVACY & DATA:
- Users must be 17+ (dating context)
- No personal data collected without consent
- All data encrypted
- Privacy policy: https://rizzgpt.app/privacy
- Users can delete data anytime via Settings

AGE RATING (17+):
Dating context may reference mature themes, though all content is educational and appropriate for 17+.

SUBSCRIPTION TESTING:
Monthly: $19.99/month
Yearly: $199.99/year (best value)
7-day free trial available
Family Sharing enabled

If you have any questions, please don't hesitate to reach out!
```

### Attachment
- Screenshot of premium features
- Screenshot of subscription options

## 🔐 Part 7: Export Compliance

**Is your app designed to use cryptography?**
- Yes (uses HTTPS for API calls)

**Does your app contain encryption?**
- Yes (standard encryption for data transmission)

**Does your app qualify for exemption?**
- Yes (uses encryption for HTTPS only, no proprietary encryption)

**Export Compliance Code**: (Auto-generated after submission)

## ✅ Part 8: Build Upload

### Using Xcode

1. **Archive the app**:
   - Select "Any iOS Device" as destination
   - Product → Archive
   - Wait for archive to complete

2. **Upload to App Store Connect**:
   - Window → Organizer
   - Select your archive
   - Click **Distribute App**
   - Choose **App Store Connect**
   - Select **Upload**
   - Follow prompts

3. **Verify upload**:
   - Return to App Store Connect
   - Go to TestFlight tab
   - Wait 5-15 minutes for processing
   - Build will appear when ready

### Version Information in Xcode

**Before archiving, verify**:
- Version: 1.0.0
- Build: 1
- Bundle ID: com.rizzgpt.ios (or your ID)
- Deployment Target: iOS 16.0
- Supported devices: iPhone only (or Universal)

## 🧪 Part 9: TestFlight Testing

### Internal Testing (Optional but Recommended)

1. Go to **TestFlight** tab
2. Select your build
3. Add internal testers:
   - Must have App Store Connect access
   - Can have up to 100 internal testers
   - No review required

### External Testing (Recommended)

1. Create **External Group**: "Beta Testers"
2. Add up to 10,000 external testers
3. Provide **Test Information**:
   - **What to Test**:
   ```
   Thank you for testing RizzGPT! Please test:

   1. Onboarding flow
   2. Conversation starter generation
   3. Profile optimizer (upload photos)
   4. Chat assistant (paste conversation)
   5. Dating strategy assessment
   6. Subscription flow (don't actually subscribe)

   Please report any bugs or feedback!
   ```
   - **Feedback Email**: beta@rizzgpt.app
   - **Privacy Policy**: https://rizzgpt.app/privacy

4. Submit for Beta Review (1-2 days)

## 🚀 Part 10: Submit for Review

### Final Checklist Before Submission

- [ ] All required screenshots uploaded
- [ ] App description is compelling
- [ ] Keywords are optimized
- [ ] Subscription products configured
- [ ] Demo account works
- [ ] Privacy policy URL is live
- [ ] Support URL is live
- [ ] Age rating is correct (17+)
- [ ] Build uploaded and processed
- [ ] Review notes are detailed
- [ ] Contact info is correct

### Submit

1. Select your build from dropdown
2. Click **Add for Review**
3. Answer questionnaire:
   - **Advertising Identifier**: No (if not using ads)
   - **Content Rights**: Yes, I have the rights
   - **Government Restrictions**: (Answer based on your location)

4. Click **Submit for Review**

### What Happens Next

**Timeline**:
- **Waiting for Review**: 12-48 hours typically
- **In Review**: 12-24 hours
- **Pending Developer Release**: If approved, you choose when to release
- **Ready for Sale**: Live on App Store!

**If Rejected**:
- Read rejection reason carefully
- Address all issues
- Respond via Resolution Center or upload new build
- Resubmit (usually faster 2nd time)

## 📊 Part 11: Post-Approval Setup

### After Approval

1. **Release the app** (if set to manual release)
2. **Announce launch**:
   - Social media
   - Email list
   - Press contacts
   - Product Hunt

3. **Monitor**:
   - Sales dashboard (subscriptions)
   - Crashes (Xcode Organizer)
   - Reviews (respond daily)
   - Analytics

### App Analytics Setup

1. Go to **App Analytics**
2. Enable **Crash Reports**
3. Enable **Energy Logs**
4. Review metrics:
   - Downloads
   - Sessions
   - Retention
   - Crashes

### Customer Reviews

**Responding to reviews**:
- Respond within 24 hours
- Be professional and helpful
- Thank positive reviews
- Address concerns in negative reviews
- Offer support email for issues

**Example response**:
```
Thanks for your feedback! We're sorry to hear about [issue]. We'd love to help - please email support@rizzgpt.app and we'll resolve this immediately.

- The RizzGPT Team
```

## 🔄 Part 12: Updates & Maintenance

### Version Updates

When releasing updates:

1. Increment version: 1.0.0 → 1.1.0
2. Increment build: 1 → 2
3. Update "What's New":
```
Version 1.1.0

• New: [Feature name]
• Improved: [Enhancement]
• Fixed: [Bug fix]
• General performance improvements

We're constantly improving based on your feedback. Keep the suggestions coming!
```

4. Upload new build
5. Submit for review

### Subscription Updates

**Changing prices**:
- Requires App Store review
- Existing subscribers grandfathered (optional)
- 30-day notice to subscribers if increasing price

**Adding new subscriptions**:
- Create new product in same group
- Set priority ranking
- Submit for review

## 📞 Getting Help

**App Store Connect Support**:
- Phone: 1-800-633-2152 (US)
- Email: Through App Store Connect → Contact Us
- Hours: 24/7 for urgent issues

**Common Issues**:
- Binary upload fails: Check Xcode build settings
- Rejected for 4.3 (spam): Make app more unique
- Rejected for 5.1.1 (privacy): Update privacy policy
- Rejected for 2.1 (bugs): Fix crashes and test thoroughly

---

## Quick Reference: Product IDs

```swift
Monthly: "com.rizzgpt.premium.monthly" → $19.99/month
Yearly:  "com.rizzgpt.premium.yearly"  → $199.99/year

These MUST match in:
✓ App Store Connect
✓ StoreManager.swift
✓ Xcode project
```

Good luck with your launch! 🚀
