# 🚀 TestFlight Beta Distribution Setup

## Overview
Get RizzGPT ready for beta testing with real users!

---

## Step 1: Prepare Build for TestFlight

### 1.1 Update Build Number (Auto-increment)

Add this script to Xcode to auto-increment build number on each archive:

**Xcode → Target Settings → Build Phases → + → New Run Script Phase**

```bash
# Auto-increment build number
buildNumber=$(/usr/libexec/PlistBuddy -c "Print CFBundleVersion" "${PROJECT_DIR}/${INFOPLIST_FILE}")
buildNumber=$(($buildNumber + 1))
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion $buildNumber" "${PROJECT_DIR}/${INFOPLIST_FILE}"
```

**Name this phase**: "Auto-Increment Build Number"
**Move it BEFORE**: "Compile Sources"

### 1.2 Verify Info.plist Settings

```xml
<key>CFBundleShortVersionString</key>
<string>1.0</string>   <!-- Marketing version -->

<key>CFBundleVersion</key>
<string>1</string>      <!-- Build number - will auto-increment -->

<key>ITSAppUsesNonExemptEncryption</key>
<false/>                <!-- Required for export compliance -->
```

### 1.3 Create Archive

```bash
# In Xcode
1. Select "Any iOS Device (arm64)" as destination
2. Product → Archive
3. Wait 2-5 minutes for build
4. Organizer window will open
```

---

## Step 2: Upload to App Store Connect

### 2.1 Distribute App

In Xcode Organizer:
1. Select your archive
2. Click "Distribute App"
3. Choose: **App Store Connect**
4. Click "Upload"
5. Select: **Upload** (not Export)
6. **Automatically manage signing** ✓
7. Review content:
   - App thinning: All compatible device variants ✓
   - Rebuild from Bitcode: Yes ✓
   - Include symbols: Yes ✓
8. Click "Upload"

### 2.2 Wait for Processing

- Upload takes: 2-10 minutes
- Processing takes: 10-60 minutes
- You'll get email when ready: "Your build is ready for testing"

Check status: https://appstoreconnect.apple.com → TestFlight → Builds

---

## Step 3: Configure TestFlight Settings

### 3.1 Add Test Information

**Go to**: App Store Connect → TestFlight → Test Information

**What to Test** (shown to testers):
```
🎯 FOCUS AREAS FOR THIS BUILD:

1. Analytics Tracking
   - Sign up and complete onboarding
   - Use conversation starters 3+ times
   - Set up success tracker baseline
   - Share referral link

2. Core Features
   - AI conversation starters (try all attention grabbers!)
   - Chat assistant (test different contexts/tones)
   - Success tracking (enter weekly metrics)
   - Referral program (copy & share link)

3. Performance
   - App launch time
   - AI response speed
   - Any crashes or freezes

🐛 KNOWN ISSUES:
- None yet! You're the first to test!

💬 HOW TO GIVE FEEDBACK:
- Tap the orange "Beta" button (bottom right)
- Or email: feedback@rizzgpt.app

Thank you for being an early tester! 🙏
```

**Beta App Description** (optional):
```
RizzGPT is your AI dating coach. Get conversation starters, response suggestions, and track your success metrics.

This is an early beta - expect bugs and rough edges. Your feedback shapes the final product!
```

### 3.2 Set Up Privacy Policy URL

**Required for TestFlight!**

Temporary option (until you host it):
```
Use GitHub Pages:
1. Create a new repository: "rizzgpt-legal"
2. Upload PRIVACY_POLICY.md and TERMS_OF_SERVICE.md
3. Enable GitHub Pages in Settings
4. URL will be: https://yourusername.github.io/rizzgpt-legal/privacy-policy.html
```

Quick hosting options:
- **GitHub Pages** (free, 5 min setup)
- **Netlify** (free, drag & drop)
- **Vercel** (free, instant)
- **Your own domain** (recommended for launch)

Add URL to: App Store Connect → App Information → Privacy Policy URL

---

## Step 4: Add Beta Testers

### 4.1 Internal Testing (Your Team)

**Go to**: TestFlight → Internal Testing

1. Click "+"
2. Name group: "Core Team"
3. Add testers:
   - Add by email (must have App Store Connect access)
   - Or add by Apple ID

Testers get instant access (no review needed!)

### 4.2 External Testing (Public Beta)

**Go to**: TestFlight → External Testing

**IMPORTANT**: First external build requires **Beta App Review** (1-2 days)

1. Click "Add Group"
2. Name: "Beta Users"
3. Enable: "Public Link" ✓
4. Add build
5. Submit for Beta Review

**Beta Review Checklist**:
- ✅ Privacy policy URL added
- ✅ Export compliance set (ITSAppUsesNonExemptEncryption = false)
- ✅ Test Information filled out
- ✅ App doesn't crash on launch
- ✅ Core features work

After approval, share public link: https://testflight.apple.com/join/YOUR_CODE

---

## Step 5: Promote Beta on Social Media

### Tweet Template:
```
🚀 RizzGPT Beta is LIVE!

Be among the first to try our AI dating coach:
✨ Conversation starters
💬 Response suggestions
📊 Success tracking
🔗 Referral rewards

Join the beta: [TestFlight Link]

Limited spots available! RT to spread the word 🙏
```

### TikTok Script:
```
"I just launched the beta of my AI dating app and need testers!

If you've ever struggled with what to say on dating apps, this is for you.

Link in bio to join the beta - only 10,000 spots!"
```

### Instagram Story:
```
Swipe up to test my new app! 👆

Need honest feedback before launch. You'll get:
- Early access
- Free premium features during beta
- Your name in credits

Who's in? 🙋‍♂️
```

---

## Step 6: Monitor Beta Feedback

### Real-time Feedback Dashboard

**In-app feedback** (via BetaFeedbackView):
```sql
-- Check latest feedback
SELECT
  feedback_type,
  priority,
  title,
  description,
  screen_name,
  created_at
FROM beta_feedback
ORDER BY created_at DESC
LIMIT 20;
```

**TestFlight feedback** (App Store Connect):
- Go to: TestFlight → Feedback
- See crash reports, screenshots, logs

**Analytics dashboard** (Supabase):
- Use VIRAL_METRICS_DASHBOARD.sql queries
- Track K-factor, retention, feature usage

### Weekly Beta Check-in

Every Friday, run this analysis:

```sql
-- Weekly Beta Health Report
SELECT
  'Total Beta Users' as metric,
  COUNT(DISTINCT user_id) as value
FROM analytics_events
WHERE created_at > NOW() - INTERVAL '7 days'

UNION ALL

SELECT
  'Active Beta Users (7d)',
  COUNT(DISTINCT user_id)
FROM analytics_events
WHERE created_at > NOW() - INTERVAL '7 days'
  AND event_name != 'app_launched'

UNION ALL

SELECT
  'Avg Sessions per User',
  ROUND(COUNT(*)::numeric / COUNT(DISTINCT user_id), 2)
FROM user_sessions
WHERE started_at > NOW() - INTERVAL '7 days'

UNION ALL

SELECT
  'Feedback Submitted',
  COUNT(*)
FROM beta_feedback
WHERE created_at > NOW() - INTERVAL '7 days'

UNION ALL

SELECT
  'Crashes Reported',
  COUNT(*)
FROM beta_feedback
WHERE feedback_type = 'bug'
  AND priority IN ('high', 'critical')
  AND created_at > NOW() - INTERVAL '7 days';
```

---

## Step 7: Iterate Based on Feedback

### Red Flags (Fix ASAP):
- 🔴 Crash rate > 1%
- 🔴 Session duration < 2 minutes average
- 🔴 0% conversion on referral funnel
- 🔴 Multiple "hard to use" feedback

### Yellow Flags (Improve soon):
- 🟡 AI response time > 3 seconds
- 🟡 Paywall conversion < 5%
- 🟡 Day 7 retention < 30%

### Green Flags (You're doing great!):
- 🟢 K-factor > 0.5
- 🟢 Day 1 retention > 60%
- 🟢 Average session > 5 minutes
- 🟢 Multiple "love it" feedback

---

## Step 8: Build → Test → Iterate Cycle

**Week 1**: Launch beta, gather feedback
**Week 2**: Fix critical bugs, improve onboarding
**Week 3**: Optimize viral loop, add requested features
**Week 4**: Polish UI, prepare for App Store submission

**Each cycle**:
1. Increment version (1.0 → 1.1 → 1.2)
2. Archive & upload new build
3. Add to external testing group
4. Notify testers of changes
5. Monitor analytics & feedback
6. Repeat!

---

## Beta Success Metrics

**Ready for App Store when**:
- ✅ Crash-free rate > 99%
- ✅ Day 1 retention > 40%
- ✅ Average rating > 4.0 stars (from beta feedback)
- ✅ K-factor > 0.3 (shows organic growth potential)
- ✅ At least 50 beta testers
- ✅ All P0/P1 bugs fixed
- ✅ Privacy policy & terms hosted
- ✅ IAP working end-to-end

---

## Troubleshooting

**Build stuck in "Processing"?**
- Wait 2 hours, then contact App Store Connect support
- Check for email about export compliance

**Beta Review rejected?**
- Most common: Missing privacy policy URL
- Or: App crashes on launch
- Or: Core features don't work
- Fix issue, re-submit (usually approved in 24hrs)

**Testers can't install?**
- Make sure TestFlight app is installed
- Check iOS version compatibility (iOS 17+)
- Verify email matches Apple ID

**No feedback coming in?**
- Prompt users in-app: "Tap Beta button to share thoughts!"
- Send weekly reminder: "How's the beta going?"
- Offer incentive: "Beta feedback = free Premium for life!"

---

## Next Steps After Beta

1. **Gather testimonials** from happy beta users
2. **Create App Store screenshots** from beta success stories
3. **Refine ASO** (app title, keywords, description)
4. **Prepare launch marketing** (TikTok, Twitter, Product Hunt)
5. **Submit to App Store** for review (2-3 days)
6. **Launch!** 🚀

Let's get those beta testers! 💪
