# 📊 Analytics Integration Guide - RizzGPT

## Overview

Complete analytics system built with:
- **Supabase** for raw data storage (you own 100% of the data)
- **PostHog** for visualization and session replay (optional but recommended)
- **AnalyticsService** for easy event tracking throughout the app

---

## ✅ What's Already Done

### 1. Database Schema ✅
**File**: `supabase_migrations/analytics_schema.sql`

**Tables Created:**
- `analytics_events` - Every user action
- `user_sessions` - Session tracking
- `user_cohorts` - Cohort analysis
- `daily_metrics` - Pre-aggregated metrics
- `funnel_steps` - Conversion funnels
- `feature_flags` - A/B testing
- `beta_feedback` - User feedback

### 2. AnalyticsService ✅
**File**: `apps/ios/RizzGPT/AnalyticsService.swift`

**Key Methods:**
```swift
await analytics.track(.eventName, category: .category, properties: [:])
await analytics.trackScreen("ScreenName")
await analytics.trackAIRequest(feature: "chat", success: true, responseTime: 1.5)
await analytics.trackMilestone(type: "2x_improvement", value: 200)
await analytics.trackReferralAction(action: "shared", code: "ABC123")
await analytics.trackPaywall(source: "onboarding")
await analytics.submitFeedback(type: "bug", title: "...", description: "...")
```

### 3. App Lifecycle Tracking ✅
**File**: `apps/ios/RizzGPT/RizzGPTApp.swift`

**Already Tracking:**
- App launch / background / foreground
- Session start / end
- Deep link opens (custom + universal)
- Referral code received
- Campaign attribution (UTM parameters)

---

## 🔧 Step-by-Step Integration

### Step 1: Deploy Analytics Schema to Supabase

```bash
# Navigate to your project
cd /Users/gnotnuk/Documents/RizzGPT

# Run the migration
# Option A: Via Supabase CLI
supabase db push

# Option B: Copy-paste SQL into Supabase Dashboard
# Go to https://app.supabase.com → SQL Editor
# Paste contents of: supabase_migrations/analytics_schema.sql
# Click "Run"
```

### Step 2: Add Analytics to Key Views

Add `@EnvironmentObject var analytics: AnalyticsService` to each view, then track events.

#### Example: ChatView

```swift
import SwiftUI

struct ChatView: View {
    @EnvironmentObject var analytics: AnalyticsService

    var body: some View {
        VStack {
            // ... your UI
        }
        .onAppear {
            Task {
                await analytics.trackScreen("Chat")
            }
        }
    }

    private func sendMessage() async {
        let startTime = Date()

        await analytics.track(.aiRequestStarted, category: .featureUsage, properties: [
            "feature": "chat",
            "prompt_length": userMessage.count
        ])

        do {
            let response = try await aiService.chat(userMessage)
            let responseTime = Date().timeIntervalSince(startTime)

            await analytics.trackAIRequest(
                feature: "chat",
                success: true,
                responseTime: responseTime
            )
        } catch {
            await analytics.trackAIRequest(
                feature: "chat",
                success: false,
                responseTime: 0
            )
        }
    }
}
```

#### Example: Success Tracker

```swift
struct SuccessTrackerView: View {
    @EnvironmentObject var analytics: AnalyticsService

    var body: some View {
        VStack {
            // ... your UI
        }
        .onAppear {
            Task {
                await analytics.trackScreen("SuccessTracker")
            }
        }
    }

    private func completeBaseline() async {
        await analytics.track(.baselineSetupCompleted, category: .success, properties: [
            "matches": baselineMatches,
            "responses": baselineResponses,
            "dates": baselineDates
        ])

        await analytics.trackFunnelStep(
            funnel: "onboarding",
            step: "baseline_complete",
            order: 2
        )
    }

    private func updateMetrics() async {
        await analytics.track(.metricsUpdated, category: .success, properties: [
            "improvement": improvementPercentage
        ])

        // Check for milestones
        if improvementPercentage >= 200 {
            await analytics.trackMilestone(type: "2x_improvement", value: 200)
        }
    }
}
```

#### Example: ReferralView

```swift
struct ReferralView: View {
    @EnvironmentObject var analytics: AnalyticsService

    var body: some View {
        VStack {
            // ... your UI
        }
        .onAppear {
            Task {
                await analytics.trackScreen("Referral")
            }
        }
    }

    private func copyReferralLink() {
        UIPasteboard.general.string = referralLink

        Task {
            await analytics.track(.referralLinkCopied, category: .viralLoop, properties: [
                "code": referralCode
            ])
        }
    }

    private func shareReferralLink() {
        // Show share sheet
        showShareSheet = true

        Task {
            await analytics.track(.referralLinkShared, category: .viralLoop, properties: [
                "code": referralCode,
                "method": "share_sheet"
            ])
        }
    }
}
```

#### Example: ShareSuccessView

```swift
struct ShareSuccessView: View {
    @EnvironmentObject var analytics: AnalyticsService

    private func shareImage() {
        Task {
            await analytics.track(.successCardShared, category: .viralLoop, properties: [
                "improvement": stats.improvementPercentage,
                "method": "instagram_story"
            ])
        }

        // ... share logic
    }
}
```

#### Example: PaywallView

```swift
struct PaywallView: View {
    @EnvironmentObject var analytics: AnalyticsService

    var body: some View {
        VStack {
            // ... your UI
        }
        .onAppear {
            Task {
                await analytics.trackPaywall(source: source)
            }
        }
    }

    private func subscribeToPlan(plan: String, price: Double) async {
        await analytics.track(.subscriptionStarted, category: .revenue, properties: [
            "plan": plan,
            "price": price
        ])

        do {
            try await revenueCatService.purchase(plan)

            await analytics.trackSubscription(
                action: "completed",
                plan: plan,
                price: price
            )

            await analytics.trackFunnelStep(
                funnel: "subscription",
                step: "purchase_complete",
                order: 3
            )
        } catch {
            // Track failure
        }
    }
}
```

---

## 📋 Complete Event Checklist

### Onboarding Events
- [x] `app_launched` - App opens (auto-tracked)
- [ ] `onboarding_started` - User sees welcome screen
- [ ] `onboarding_completed` - User finishes onboarding
- [ ] `signup_started` - User taps sign up
- [ ] `signup_completed` - Account created (add to AuthService)
- [ ] `login_completed` - User logs in (add to AuthService)

### Feature Usage
- [ ] `ai_request_started` - Any AI feature starts
- [ ] `ai_request_completed` - AI response received
- [ ] `conversation_starter_generated` - Opener created
- [ ] `profile_review_requested` - Profile analysis started
- [ ] `dating_strategy_viewed` - Strategy article opened

### Success Tracking
- [ ] `baseline_setup_started` - User begins baseline
- [ ] `baseline_setup_completed` - Baseline saved
- [ ] `metrics_updated` - User updates progress
- [ ] `milestone_reached` - 2x or 3x improvement
- [ ] `testimonial_prompt_shown` - Popup appears
- [ ] `testimonial_submitted` - User submits story

### Viral Loop
- [x] `referral_link_copied` - Link copied to clipboard
- [x] `referral_link_shared` - Share sheet opened
- [x] `success_card_shared` - Success image shared
- [x] `referral_code_received` - Deep link with ref code (auto-tracked)
- [ ] `referral_code_applied` - Code applied after signup (add to AuthService)
- [x] `deep_link_opened` - Any deep link (auto-tracked)

### Revenue
- [ ] `paywall_viewed` - Paywall screen shown
- [ ] `subscription_started` - User taps subscribe
- [ ] `subscription_completed` - Payment successful
- [ ] `subscription_cancelled` - User cancels
- [ ] `purchase_restored` - Restore purchases tapped

---

## 🎯 Priority Integration Order

**Week 1 (Critical):**
1. ✅ App lifecycle (done)
2. ✅ Deep links (done)
3. AuthService signup/login
4. AI request completion
5. Success tracking milestones

**Week 2 (High Priority):**
6. Referral actions (copy, share)
7. Paywall views and subscriptions
8. Screen views (all major screens)
9. Funnel tracking (onboarding, subscription)

**Week 3 (Nice to Have):**
10. Feature usage details
11. User properties
12. Beta feedback system

---

## 🚀 Quick Start: Add to AuthService

**File**: `apps/ios/RizzGPT/AuthService.swift`

Add these analytics calls:

```swift
func signUp(email: String, password: String, fullName: String) async throws -> SignUpResult {
    // Track signup started
    await AnalyticsService.shared.track(.signupStarted, category: .onboarding)

    // ... existing signup code ...

    // After successful signup:
    await AnalyticsService.shared.track(.signupCompleted, category: .onboarding, properties: [
        "email": email,
        "method": "email"
    ])

    // Flush anonymous events
    await AnalyticsService.shared.flushAnonymousEvents()

    // Track funnel
    await AnalyticsService.shared.trackFunnelStep(
        funnel: "onboarding",
        step: "signup_complete",
        order: 1
    )

    // Check for pending referral code and apply
    await applyPendingReferralCode()

    return .success
}

func signIn(email: String, password: String) async throws {
    // ... existing login code ...

    // After successful login:
    await AnalyticsService.shared.track(.loginCompleted, category: .onboarding, properties: [
        "method": "email"
    ])

    // Flush anonymous events
    await AnalyticsService.shared.flushAnonymousEvents()
}

private func applyPendingReferralCode() async {
    guard let referralCode = UserDefaults.standard.string(forKey: "pendingReferralCode") else {
        return
    }

    do {
        try await DatabaseService.shared.trackReferral(code: referralCode, source: "app_share")

        // Track referral applied
        await AnalyticsService.shared.track(.referralCodeApplied, category: .viralLoop, properties: [
            "code": referralCode
        ])

        UserDefaults.standard.removeObject(forKey: "pendingReferralCode")
    } catch {
        debugLog("⚠️ Failed to apply referral code: \(error)")
    }
}
```

---

## 📊 Analytics Dashboard Queries

Once data is flowing, use these queries in Supabase SQL Editor:

### Daily Active Users
```sql
SELECT
    date,
    daily_active_users,
    new_signups,
    k_factor
FROM daily_metrics
ORDER BY date DESC
LIMIT 30;
```

### Top Features by Usage
```sql
SELECT
    event_name,
    COUNT(*) as usage_count,
    COUNT(DISTINCT user_id) as unique_users
FROM analytics_events
WHERE event_category = 'feature_usage'
    AND created_at >= NOW() - INTERVAL '7 days'
GROUP BY event_name
ORDER BY usage_count DESC;
```

### Viral Loop Performance
```sql
SELECT
    DATE(created_at) as date,
    COUNT(*) FILTER (WHERE event_name = 'referral_link_shared') as shares,
    COUNT(*) FILTER (WHERE event_name = 'referral_code_received') as clicks,
    COUNT(*) FILTER (WHERE event_name = 'referral_code_applied') as conversions
FROM analytics_events
WHERE event_category = 'viral_loop'
    AND created_at >= NOW() - INTERVAL '30 days'
GROUP BY DATE(created_at)
ORDER BY date DESC;
```

### Funnel Conversion Rates
```sql
WITH funnel_data AS (
    SELECT
        funnel_name,
        step_name,
        step_order,
        COUNT(DISTINCT user_id) as users
    FROM funnel_steps
    WHERE created_at >= NOW() - INTERVAL '7 days'
    GROUP BY funnel_name, step_name, step_order
)
SELECT
    funnel_name,
    step_name,
    users,
    ROUND(100.0 * users / LAG(users) OVER (PARTITION BY funnel_name ORDER BY step_order), 2) as conversion_rate
FROM funnel_data
ORDER BY funnel_name, step_order;
```

### User Cohort Retention
```sql
SELECT
    signup_week,
    COUNT(*) as cohort_size,
    COUNT(*) FILTER (WHERE last_active >= NOW() - INTERVAL '7 days') as active_users,
    ROUND(100.0 * COUNT(*) FILTER (WHERE last_active >= NOW() - INTERVAL '7 days') / COUNT(*), 2) as retention_rate
FROM user_cohorts uc
JOIN (
    SELECT
        user_id,
        MAX(created_at) as last_active
    FROM analytics_events
    GROUP BY user_id
) ae ON uc.user_id = ae.user_id
WHERE signup_week >= NOW() - INTERVAL '12 weeks'
GROUP BY signup_week
ORDER BY signup_week DESC;
```

---

## 🔮 PostHog Integration (Optional but Recommended)

PostHog gives you session replay, heatmaps, and beautiful dashboards.

### Step 1: Create PostHog Account
1. Go to https://posthog.com
2. Sign up (free tier: 1M events/month)
3. Create project
4. Copy API key

### Step 2: Install PostHog SDK

**Add to Package.swift or Swift Package Manager:**
```
https://github.com/PostHog/posthog-ios
```

### Step 3: Initialize in RizzGPTApp.swift

```swift
import PostHog

@main
struct RizzGPTApp: App {
    init() {
        let config = PostHogConfig(apiKey: "YOUR_API_KEY")
        config.host = "https://app.posthog.com" // or your self-hosted URL
        PostHogSDK.shared.setup(config)

        // Start analytics session
        Task { @MainActor in
            AnalyticsService.shared.startNewSession()
        }
    }

    // ... rest of app
}
```

### Step 4: Sync Events to PostHog

**Modify AnalyticsService.swift** to also send to PostHog:

```swift
func track(_ event: AnalyticsEvent, category: AnalyticsCategory, properties: [String: Any] = [:]) async {
    // ... existing Supabase tracking ...

    // Also send to PostHog
    PostHogSDK.shared.capture(event.rawValue, properties: properties)
}
```

---

## 🎓 Best Practices

### 1. Track Everything (But Be Smart)
- Track user actions, not UI renders
- Include context: screen name, feature name, success/failure
- Add timing data: response time, duration, etc.

### 2. Use Properties Wisely
```swift
// ❌ Bad: No context
await analytics.track(.buttonTapped, category: .userAction)

// ✅ Good: Rich context
await analytics.track(.buttonTapped, category: .userAction, properties: [
    "button_name": "subscribe",
    "screen": "paywall",
    "source": "onboarding",
    "plan": "premium_monthly"
])
```

### 3. Track Failures Too
```swift
do {
    try await aiService.generateOpener()
    await analytics.trackAIRequest(feature: "opener", success: true, responseTime: 1.2)
} catch {
    await analytics.trackAIRequest(feature: "opener", success: false, responseTime: 0)
    await analytics.track(.aiRequestStarted, category: .featureUsage, properties: [
        "error": error.localizedDescription
    ])
}
```

### 4. Respect Privacy
- Never track passwords or sensitive data
- Anonymize email addresses in events
- Follow GDPR/CCPA guidelines

### 5. Test Your Analytics
```swift
#if DEBUG
// In development, also print events
debugLog("📊 Event: \(event.rawValue) - \(properties)")
#endif
```

---

## 📈 Success Metrics to Monitor

### Viral Loop Health
- **K-factor**: > 0.5 (good), > 1.0 (amazing)
- **Share rate**: % of users who share success cards or referral links
- **Referral conversion**: % of clicks that become signups

### Engagement
- **DAU/MAU ratio**: > 0.2 (20% of monthly users are daily)
- **Session duration**: > 5 minutes average
- **Feature usage**: Which features drive retention?

### Revenue
- **Free → Paid conversion**: > 5% (great), > 10% (exceptional)
- **Time to conversion**: How long until users subscribe?
- **Churn rate**: < 5% monthly is healthy

### Success Tracking
- **Baseline completion**: > 70% of signups
- **Time to 2x improvement**: Track median days
- **Testimonial rate**: > 10% of users who hit 2x

---

## 🐛 Troubleshooting

### Events Not Appearing?
1. Check Supabase logs for errors
2. Verify RLS policies allow inserts
3. Check user is authenticated
4. Look for console errors

### Session Not Tracking?
1. Verify app lifecycle handlers are called
2. Check NotificationCenter observers are active
3. Ensure session_id is generated

### Funnel Steps Missing?
1. Verify step order is sequential
2. Check user_id is correct
3. Ensure funnel_name matches across steps

---

## 🚀 Next Steps

1. **Deploy schema to Supabase** (5 minutes)
2. **Add analytics to AuthService** (15 minutes)
3. **Add screen tracking to top 5 views** (30 minutes)
4. **Test in simulator** - Check Supabase for events
5. **Add PostHog** (optional, 10 minutes)
6. **Create dashboard** - Build Supabase queries or use PostHog UI

---

## 📞 Quick Reference

```swift
// Import in any view
@EnvironmentObject var analytics: AnalyticsService

// Track screen view
.onAppear {
    await analytics.trackScreen("ScreenName")
}

// Track action
await analytics.track(.eventName, category: .category, properties: [:])

// Track AI request
await analytics.trackAIRequest(feature: "chat", success: true, responseTime: 1.5)

// Track milestone
await analytics.trackMilestone(type: "2x_improvement", value: 200)

// Track funnel
await analytics.trackFunnelStep(funnel: "onboarding", step: "step_name", order: 1)

// Submit feedback
try await analytics.submitFeedback(type: "bug", title: "Title", description: "...")
```

---

**You're now ready to track EVERYTHING and optimize for viral growth! 🚀**
