# 🚀 Phase 3: Virality Mechanisms (In Progress)

## Overview

Phase 3 focuses on building viral loops to drive organic growth through user sharing and referrals.

**Status**: ✅ ShareSuccessView complete, ✅ Referral system complete, ⏳ Deep links pending, ⏳ Watermarks pending

---

## What's Been Built So Far

### 1. ✅ Shareable Success Cards ([ShareSuccessView.swift](apps/ios/RizzGPT/ShareSuccessView.swift))

Beautiful Instagram Story-format images that users can share showing their improvement.

**Features**:
- 🎨 Professional gradient design (purple/pink brand colors)
- 📊 Shows +X% improvement prominently
- 💕 Before/after stats (matches, responses, dates)
- 🎉 Celebration emoji
- 🔗 RizzGPT branding + website URL
- 📱 Instagram Story dimensions (1080x1920, 9:16 ratio)
- 💾 Save to Photos or Share anywhere
- 🔗 Copy referral link option

**Share Options**:
1. **Share Everywhere**: Instagram, Twitter, Messages, etc.
2. **Save to Photos**: Save for later posting
3. **Copy Referral Link**: Get 1 month free per referral

**Image Rendering**:
- Uses `ImageRenderer` for high-quality export
- 3x scale for retina displays
- Generated on-demand when user hits milestones

**Integration**:
- Already integrated in `SuccessTrackerView`
- Shows when improvement ≥ 100%
- Triggered from "Share My Success Story" button

---

### 2. ✅ Referral System ([ReferralView.swift](apps/ios/RizzGPT/ReferralView.swift) + Database Schema)

Complete referral system with tracking, rewards, and analytics.

#### Database Schema ([referral_system_schema.sql](supabase_migrations/referral_system_schema.sql))

**Tables Created**:

1. **`referral_codes`**: Unique codes per user
   - Auto-generated 8-character alphanumeric codes
   - One-to-one with users
   - Indexed for fast lookups

2. **`referrals`**: Track who referred whom
   - Referrer + referred user IDs
   - Conversion status (signup → paying customer)
   - Attribution (source, platform, IP, user agent)
   - Timestamps for signup and conversion

3. **`referral_rewards`**: Earned rewards
   - Types: free_month, discount, credits, lifetime
   - Value in days/amount
   - Applied status and expiry
   - One reward per conversion

4. **`referral_analytics`**: Daily aggregated metrics
   - Total referrals, conversions, rewards
   - Breakdown by source (app, social, direct)
   - Viral coefficient (k-factor)
   - Used for optimization

**Functions**:

- `generate_referral_code(user_id)`: Creates unique code
- `track_referral(code, referred_user_id, source, platform)`: Records referral
- `mark_referral_converted(referral_id)`: Grants rewards to both users
- `get_referral_stats(user_id)`: Returns user's referral metrics
- `apply_referral_reward(reward_id)`: Marks reward as used

**Triggers**:
- Auto-generate referral code on user signup
- Update analytics when referrals are created
- Prevent self-referrals

**Security**:
- Row Level Security (RLS) enabled
- Users can only see their own data
- Functions use SECURITY DEFINER for controlled access

#### iOS Referral View

**Features**:

1. **Header Section**:
   - Gift icon with gradient background
   - "Give 1 Month, Get 1 Month" headline
   - Clear value proposition

2. **Referral Code Card**:
   - Large, monospaced code display
   - "Copy Link" button (copies full URL)
   - "Share" button (opens share sheet)
   - Haptic feedback on copy

3. **How It Works**:
   - 4-step visual guide
   - Icons for each step
   - Clear descriptions

4. **Stats Dashboard** (shows when user has referrals):
   - Total referrals
   - Converted referrals
   - Total free days earned

5. **Referral History**:
   - Recent referrals list
   - Status: Pending or Converted
   - Date of signup
   - Reward earned (+30 days)

6. **Pending Rewards**:
   - List of unapplied rewards
   - "Apply" button to extend subscription
   - Shows days remaining

**Share Text Template**:
```
Try RizzGPT - the AI dating coach that helped me 3x my matches! 🚀

Use my code ABC12345 and we'll both get 1 month of premium free!

https://www.rizzgpt.dev?ref=ABC12345
```

**View Model** (`ReferralViewModel`):
- Loads referral code, stats, history, rewards
- Handles reward application
- Generates share text and referral links
- Pull-to-refresh support

---

## Still To Build

### 3. ⏳ Watermarked Conversation Starters

Add subtle RizzGPT branding to conversation starters so they become viral attribution.

**Implementation Plan**:
```swift
// In ConversationStarterView.swift
private func generateWatermarkedText(_ text: String) -> String {
    """
    \(text)

    💬 Generated with RizzGPT
    """
}
```

**Features**:
- Optional watermark toggle in settings
- Only shown when user exports/copies text
- Subtle, doesn't interfere with conversation
- Can be removed by premium users (optional)

**Viral Mechanics**:
- When someone sees the watermark, they search for RizzGPT
- Increases brand awareness organically
- Works passively (no user action needed)

---

### 4. ⏳ Deep Link Handling

Handle `rizzgpt://` and `https://www.rizzgpt.dev?ref=CODE` links to attribute installs.

**Implementation**:

1. **URL Scheme Setup** (`Info.plist`):
```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>rizzgpt</string>
        </array>
    </dict>
</array>
```

2. **Universal Links** (`apple-app-site-association`):
```json
{
  "applinks": {
    "apps": [],
    "details": [{
      "appID": "TEAMID.com.paukuntong.RizzGPT",
      "paths": ["*"]
    }]
  }
}
```

3. **App Delegate** (`RizzGPTApp.swift`):
```swift
.onOpenURL { url in
    handleDeepLink(url)
}

func handleDeepLink(_ url: URL) {
    // Extract referral code from URL
    if let code = url.queryParameters["ref"] {
        // Store code in UserDefaults
        UserDefaults.standard.set(code, forKey: "pendingReferralCode")

        // Apply after user signs up
    }
}
```

**Flow**:
1. User clicks referral link
2. App opens (or App Store if not installed)
3. Referral code stored temporarily
4. When user signs up, code is applied
5. Both users get rewards

---

### 5. ⏳ Viral Loop Analytics

Track viral coefficient and optimize growth loops.

**Metrics to Track**:
- **K-Factor**: Average referrals per user × conversion rate
- **Viral Cycle Time**: Days from signup to first referral
- **Channel Performance**: Which share method works best
- **Reward Effectiveness**: Do rewards increase sharing?

**Implementation**:
```swift
// In DatabaseService.swift
func trackViralEvent(
    eventType: String, // 'share_initiated', 'referral_click', 'install_attributed'
    userId: UUID,
    metadata: [String: Any]
) async
```

**Dashboard** (Web analytics page):
- Daily/weekly/monthly growth charts
- Source breakdown (app share vs social vs direct)
- Conversion funnel (click → install → signup → paid)
- Top referrers leaderboard

---

## Integration Checklist

### Shareable Success Cards ✅
- [x] Create ShareSuccessView.swift
- [x] Integrate with SuccessTrackerView
- [x] Add share options (Instagram, Twitter, Photos)
- [x] Generate high-resolution images
- [x] Add referral link to share text

### Referral System ✅
- [x] Create database schema
- [x] Add RLS policies
- [x] Create auto-generation triggers
- [x] Build iOS ReferralView
- [x] Add share sheet integration
- [ ] Add DatabaseService methods (see below)
- [ ] Test end-to-end flow
- [ ] Integrate with RevenueCat for subscription extension

### Watermarked Content ⏳
- [ ] Add watermark to conversation starters
- [ ] Add toggle in settings
- [ ] Test in real conversations
- [ ] Track effectiveness

### Deep Links ⏳
- [ ] Add URL scheme to Info.plist
- [ ] Create universal links file
- [ ] Implement deep link handler
- [ ] Test referral attribution
- [ ] Handle edge cases (app not installed, etc.)

### Viral Analytics ⏳
- [ ] Add event tracking to all viral touchpoints
- [ ] Create analytics dashboard
- [ ] Calculate K-factor daily
- [ ] Build optimization reports

---

## Database Service Methods Needed

Add these methods to `DatabaseService.swift`:

```swift
// MARK: - Referral System

func fetchReferralStats() async throws -> ReferralStats {
    guard let userId = authService.currentUser?.id else {
        throw SupabaseError.notAuthenticated
    }

    let response = try await client
        .rpc("get_referral_stats", params: ["p_user_id": userId.uuidString])
        .execute()
        .value as [String: Any]

    return ReferralStats(
        code: response["referral_code"] as? String ?? "",
        totalReferrals: response["total_referrals"] as? Int ?? 0,
        convertedReferrals: response["converted_referrals"] as? Int ?? 0,
        pendingRewardDays: response["pending_reward_days"] as? Int ?? 0
    )
}

func fetchReferralHistory() async throws -> [ReferralItem] {
    guard let userId = authService.currentUser?.id else {
        throw SupabaseError.notAuthenticated
    }

    let response: [ReferralItemResponse] = try await client
        .from("referrals")
        .select()
        .eq("referrer_user_id", value: userId.uuidString)
        .order("signup_at", ascending: false)
        .limit(10)
        .execute()
        .value

    return response.map { ReferralItem(id: $0.id, signupAt: $0.signupAt, isConverted: $0.isConverted) }
}

func fetchPendingRewards() async throws -> [ReferralReward] {
    guard let userId = authService.currentUser?.id else {
        throw SupabaseError.notAuthenticated
    }

    let response: [ReferralRewardResponse] = try await client
        .from("referral_rewards")
        .select()
        .eq("user_id", value: userId.uuidString)
        .eq("reward_applied", value: false)
        .execute()
        .value

    return response.map { ReferralReward(id: $0.id, rewardType: $0.rewardType, rewardValue: $0.rewardValue, expiresAt: $0.expiresAt) }
}

func applyReferralReward(_ rewardId: UUID) async throws {
    try await client
        .rpc("apply_referral_reward", params: ["p_reward_id": rewardId.uuidString])
        .execute()

    // TODO: Integrate with RevenueCat to actually extend subscription
    // await revenuecat.extendSubscription(days: rewardValue)
}

func trackReferral(code: String) async throws {
    guard let userId = authService.currentUser?.id else {
        throw SupabaseError.notAuthenticated
    }

    try await client
        .rpc("track_referral", params: [
            "p_referral_code": code,
            "p_referred_user_id": userId.uuidString,
            "p_source": "app_share",
            "p_platform": "ios"
        ])
        .execute()
}
```

---

## Testing Guide

### Test Shareable Success Cards

1. Open app → Success tab
2. Set baseline metrics
3. Update with 3x improvement
4. Tap "Share My Success Story"
5. Verify:
   - Card displays correctly (9:16 ratio)
   - Stats are accurate
   - Branding is visible
   - Can save to Photos
   - Can share to social media

### Test Referral System

**Setup**:
1. Run `referral_system_schema.sql` in Supabase SQL editor
2. Verify tables created
3. Check that referral code auto-generated for your user

**User Flow**:
1. Open ReferralView
2. Verify code displays
3. Tap "Copy Link" → Check clipboard
4. Tap "Share" → Verify share sheet
5. Create second test account
6. Sign up with referral code (manually in DB for now)
7. Verify referral appears in history
8. Mark as converted in DB: `SELECT mark_referral_converted('referral-id');`
9. Verify reward appears in Pending Rewards
10. Tap "Apply" → Verify reward marked as applied

---

## Next Steps

### Option 1: Complete Phase 3
1. Add watermarks to conversation starters
2. Implement deep link handling
3. Build viral analytics dashboard

### Option 2: Move to Phase 4 (TestFlight Beta)
Since we already have:
- ✅ Success tracking (Phase 1)
- ✅ Social proof (Phase 2)
- ✅ Shareable content (Phase 3 partial)
- ✅ Referral system (Phase 3 partial)

We could launch beta now and add remaining viral features based on user feedback.

### Option 3: Build Alternative Beta Channels
Use the guides created in Phase 2 to recruit 50 beta testers:
- TikTok content strategy
- Indie Hackers post
- Twitter threads
- Product Hunt prep

---

## Key Decisions Needed

1. **Watermark Strategy**:
   - Always show watermark?
   - Toggle in settings?
   - Remove for premium users?

2. **Referral Rewards**:
   - Current: 1 month free each
   - Alternative: Tiered rewards (1st referral = 1 month, 5th = 3 months, etc.)
   - Unlimited or capped?

3. **Deep Link Attribution**:
   - Track installs via referral links?
   - Integrate with Branch.io or Firebase?
   - Build custom solution?

4. **Launch Priority**:
   - Complete all Phase 3 features first?
   - Or launch beta with current features?

Let me know which direction you want to go! 🚀
