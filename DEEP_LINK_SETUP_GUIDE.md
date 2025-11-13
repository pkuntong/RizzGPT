# 🔗 Deep Link Setup Guide for RizzGPT

## Overview

This guide walks you through setting up deep links to track referral attributions and enable seamless app-to-app/web-to-app navigation.

**Deep Link Types**:
1. **Custom URL Scheme**: `rizzgpt://` (for app-to-app)
2. **Universal Links**: `https://www.rizzgpt.dev/*` (for web-to-app)

**Use Cases**:
- Referral tracking: `https://www.rizzgpt.dev?ref=ABC12345`
- Direct navigation: `rizzgpt://success` → Opens Success tab
- Campaign attribution: `https://www.rizzgpt.dev?utm_source=tiktok`

---

## Part 1: Custom URL Scheme Setup

### Step 1: Add URL Scheme to Info.plist

**File**: `apps/ios/RizzGPT/Info.plist`

Add this configuration:

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleTypeRole</key>
        <string>Editor</string>
        <key>CFBundleURLName</key>
        <string>com.paukuntong.RizzGPT</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>rizzgpt</string>
        </array>
    </dict>
</array>
```

### Step 2: Test Custom URL Scheme

Once added, you can test with:
- Safari: Type `rizzgpt://success` in address bar
- Terminal: `xcrun simctl openurl booted "rizzgpt://success"`
- Another app: `UIApplication.shared.open(URL(string: "rizzgpt://success")!)`

---

## Part 2: Universal Links Setup

Universal Links allow `https://www.rizzgpt.dev` links to open your app instead of Safari.

### Step 1: Create apple-app-site-association File

**File**: `apps/web/public/.well-known/apple-app-site-association`

```json
{
  "applinks": {
    "apps": [],
    "details": [
      {
        "appID": "TEAM_ID.com.paukuntong.RizzGPT",
        "paths": [
          "*",
          "/ref/*",
          "/"
        ]
      }
    ]
  },
  "webcredentials": {
    "apps": [
      "TEAM_ID.com.paukuntong.RizzGPT"
    ]
  }
}
```

**Important**: Replace `TEAM_ID` with your actual Apple Developer Team ID.

**How to find Team ID**:
1. Go to https://developer.apple.com/account
2. Click "Membership" in sidebar
3. Copy "Team ID" (10-character alphanumeric)

### Step 2: Host the File

The file MUST be:
- At: `https://www.rizzgpt.dev/.well-known/apple-app-site-association`
- No file extension
- Served with `Content-Type: application/json`
- Accessible via HTTPS (not HTTP)
- Returns 200 status code

**For Next.js** (already in your project):
```bash
# File is already in correct location:
# apps/web/public/.well-known/apple-app-site-association

# Next.js automatically serves files from /public
# File will be available at:
# https://www.rizzgpt.dev/.well-known/apple-app-site-association
```

### Step 3: Verify File is Accessible

```bash
curl -I https://www.rizzgpt.dev/.well-known/apple-app-site-association

# Should return:
# HTTP/2 200
# Content-Type: application/json
```

**Apple's Validator**: https://search.developer.apple.com/appsearch-validation-tool/

### Step 4: Add Associated Domains to Xcode

1. Open `RizzGPT.xcodeproj` in Xcode
2. Select your app target
3. Go to "Signing & Capabilities" tab
4. Click "+ Capability"
5. Add "Associated Domains"
6. Add domain: `applinks:www.rizzgpt.dev`

**Or add to entitlements file**:

**File**: `apps/ios/RizzGPT/RizzGPT.entitlements`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>com.apple.developer.associated-domains</key>
    <array>
        <string>applinks:www.rizzgpt.dev</string>
    </array>
</dict>
</plist>
```

---

## Part 3: Deep Link Handler Implementation

### File to Modify: `apps/ios/RizzGPT/RizzGPTApp.swift`

Add this code to your main App struct:

```swift
import SwiftUI

@main
struct RizzGPTApp: App {
    @StateObject private var authService = AuthService.shared
    @StateObject private var databaseService = DatabaseService.shared
    @StateObject private var realtimeService = RealtimeService.shared
    @State private var pendingDeepLink: DeepLinkAction?

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authService)
                .environmentObject(databaseService)
                .environmentObject(realtimeService)
                .onOpenURL { url in
                    handleDeepLink(url)
                }
                .onContinueUserActivity(NSUserActivityTypeBrowsingWeb) { userActivity in
                    guard let url = userActivity.webpageURL else { return }
                    handleDeepLink(url)
                }
        }
    }

    // MARK: - Deep Link Handling

    private func handleDeepLink(_ url: URL) {
        print("📱 Deep link received: \(url)")

        // Parse the URL
        if url.scheme == "rizzgpt" {
            handleCustomScheme(url)
        } else if url.host == "www.rizzgpt.dev" || url.host == "rizzgpt.dev" {
            handleUniversalLink(url)
        }
    }

    private func handleCustomScheme(_ url: URL) {
        // Custom scheme: rizzgpt://action
        let action = url.host ?? ""

        switch action {
        case "success":
            // Navigate to Success tab
            NotificationCenter.default.post(name: .navigateToTab, object: 4)

        case "referral":
            // Open referral view
            NotificationCenter.default.post(name: .openReferral, object: nil)

        case "profile":
            // Navigate to Profile tab
            NotificationCenter.default.post(name: .navigateToTab, object: 1)

        default:
            print("Unknown deep link action: \(action)")
        }
    }

    private func handleUniversalLink(_ url: URL) {
        // Universal link: https://www.rizzgpt.dev?ref=ABC123

        // Extract query parameters
        let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        let queryItems = components?.queryItems

        // Check for referral code
        if let refCode = queryItems?.first(where: { $0.name == "ref" })?.value {
            handleReferralCode(refCode)
        }

        // Check for UTM parameters (analytics)
        if let utmSource = queryItems?.first(where: { $0.name == "utm_source" })?.value {
            trackCampaignSource(utmSource)
        }

        // Handle path-based navigation
        switch url.path {
        case "/success-stories":
            // Could open success stories in-app (if you add a WebView)
            break

        case "/referral":
            NotificationCenter.default.post(name: .openReferral, object: nil)

        default:
            break
        }
    }

    private func handleReferralCode(_ code: String) {
        print("🎁 Referral code detected: \(code)")

        // Store code for later (after user signs up)
        UserDefaults.standard.set(code, forKey: "pendingReferralCode")
        UserDefaults.standard.set(Date(), forKey: "referralCodeReceivedAt")

        // If user is not authenticated, show referral banner
        if authService.currentUser == nil {
            NotificationCenter.default.post(
                name: .showReferralBanner,
                object: code
            )
        } else {
            // User is already logged in, apply referral now
            Task {
                do {
                    try await databaseService.trackReferral(code: code)
                    print("✅ Referral tracked successfully")

                    // Clear pending code
                    UserDefaults.standard.removeObject(forKey: "pendingReferralCode")
                } catch {
                    print("⚠️ Failed to track referral: \(error)")
                }
            }
        }
    }

    private func trackCampaignSource(_ source: String) {
        // Track marketing campaign attribution
        print("📊 Campaign source: \(source)")

        UserDefaults.standard.set(source, forKey: "campaignSource")
        UserDefaults.standard.set(Date(), forKey: "campaignSourceReceivedAt")

        // TODO: Send to analytics service
        // await analytics.track("campaign_click", properties: ["source": source])
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let navigateToTab = Notification.Name("navigateToTab")
    static let openReferral = Notification.Name("openReferral")
    static let showReferralBanner = Notification.Name("showReferralBanner")
}

// MARK: - Deep Link Action

enum DeepLinkAction {
    case referralCode(String)
    case navigateToTab(Int)
    case openReferral
}
```

---

## Part 4: Apply Pending Referral Code After Signup

### File to Modify: `apps/ios/RizzGPT/AuthService.swift`

Add this after successful signup:

```swift
func signUp(email: String, password: String) async throws {
    do {
        let response = try await client.auth.signUp(
            email: email,
            password: password
        )

        // Success!
        await MainActor.run {
            self.currentUser = response.user
        }

        // Check for pending referral code
        if let referralCode = UserDefaults.standard.string(forKey: "pendingReferralCode") {
            try await DatabaseService.shared.trackReferral(code: referralCode)
            UserDefaults.standard.removeObject(forKey: "pendingReferralCode")
            print("✅ Referral code applied: \(referralCode)")
        }

    } catch {
        throw error
    }
}
```

---

## Part 5: Referral Banner for New Users

### File to Create: `apps/ios/RizzGPT/ReferralBannerView.swift`

```swift
import SwiftUI

struct ReferralBannerView: View {
    let referralCode: String
    @Binding var isPresented: Bool

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: "gift.fill")
                    .font(.title2)
                    .foregroundColor(.green)

                VStack(alignment: .leading, spacing: 4) {
                    Text("You've been referred!")
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text("Sign up to get 1 month free")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Spacer()

                Button(action: {
                    isPresented = false
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(Color.green.opacity(0.1))
            .cornerRadius(12)
        }
        .padding()
        .transition(.move(edge: .top).combined(with: .opacity))
        .animation(.spring(), value: isPresented)
    }
}
```

---

## Part 6: Testing Deep Links

### Test Custom URL Scheme

**From Terminal**:
```bash
# Navigate to Success tab
xcrun simctl openurl booted "rizzgpt://success"

# Open Referral view
xcrun simctl openurl booted "rizzgpt://referral"

# Open Profile tab
xcrun simctl openurl booted "rizzgpt://profile"
```

**From Code** (e.g., in another app or test):
```swift
if let url = URL(string: "rizzgpt://success") {
    UIApplication.shared.open(url)
}
```

### Test Universal Links

**From Safari** (on device, not simulator):
1. Go to https://www.rizzgpt.dev?ref=TEST123
2. Should open app automatically

**From Messages**:
1. Send link to yourself: https://www.rizzgpt.dev?ref=TEST123
2. Tap link
3. Should show banner "Open in RizzGPT" → Tap
4. App opens with referral code

**From Terminal** (simulator):
```bash
xcrun simctl openurl booted "https://www.rizzgpt.dev?ref=TEST123"
```

### Debugging Universal Links

**Check if file is accessible**:
```bash
curl https://www.rizzgpt.dev/.well-known/apple-app-site-association
```

**Validate with Apple's tool**:
https://search.developer.apple.com/appsearch-validation-tool/

**Common Issues**:
1. ❌ File not at exact path `/.well-known/apple-app-site-association`
2. ❌ File has `.json` extension (should have NO extension)
3. ❌ Not served over HTTPS
4. ❌ Wrong Team ID in file
5. ❌ Associated Domain not added in Xcode capabilities

---

## Part 7: Referral Link Generation

### In ReferralView, users can copy their link:

```swift
var referralLink: String {
    guard let code = referralCode else { return "https://www.rizzgpt.dev" }
    return "https://www.rizzgpt.dev?ref=\(code)"
}

Button(action: {
    UIPasteboard.general.string = referralLink
}) {
    Text("Copy Link")
}
```

### When user shares:

```swift
let shareText = """
Try RizzGPT! 🚀

Use my code and we'll both get 1 month free!

\(referralLink)
"""

let activityVC = UIActivityViewController(
    activityItems: [shareText],
    applicationActivities: nil
)
present(activityVC, animated: true)
```

---

## Part 8: Analytics & Tracking

### Track Deep Link Events

```swift
private func handleReferralCode(_ code: String) {
    // Track the event
    Task {
        await DatabaseService.shared.trackViralEvent(
            eventType: "referral_link_clicked",
            userId: authService.currentUser?.id,
            metadata: [
                "referral_code": code,
                "timestamp": ISO8601DateFormatter().string(from: Date())
            ]
        )
    }

    // ... rest of referral handling
}
```

### Metrics to Track:

1. **Referral Link Clicks**: How many people clicked the link
2. **App Opens from Link**: How many opened the app
3. **Signups from Referral**: Conversion to signup
4. **Paid Conversions**: Referral → Paid subscriber

---

## Part 9: Troubleshooting

### Universal Links Not Working?

**Check 1: File Accessibility**
```bash
curl -I https://www.rizzgpt.dev/.well-known/apple-app-site-association
# Should return 200 and Content-Type: application/json
```

**Check 2: Team ID Correct**
- Go to https://developer.apple.com/account
- Verify Team ID matches what's in the file

**Check 3: Associated Domain in Xcode**
- Open project in Xcode
- Target → Signing & Capabilities
- Verify "applinks:www.rizzgpt.dev" is listed

**Check 4: App Reinstalled**
- Universal links only work after fresh install
- Delete app completely
- Reinstall from Xcode

**Check 5: Not Testing in Simulator**
- Universal links work inconsistently in simulator
- Test on real device

### Custom URL Scheme Not Working?

**Check 1: Info.plist**
```bash
# Verify URL scheme is registered
plutil -p apps/ios/RizzGPT/Info.plist | grep -A 10 CFBundleURLTypes
```

**Check 2: App Installed**
- URL schemes only work if app is installed
- Build and run from Xcode first

---

## Part 10: Production Checklist

Before launching:

- [ ] Custom URL scheme added to Info.plist
- [ ] apple-app-site-association file created
- [ ] File hosted at `/.well-known/apple-app-site-association`
- [ ] File accessible via HTTPS (200 status)
- [ ] Team ID updated in file (not placeholder)
- [ ] Associated Domain added in Xcode
- [ ] Deep link handler implemented in App file
- [ ] Referral code tracking works
- [ ] Tested custom URL scheme
- [ ] Tested universal links on real device
- [ ] Analytics tracking implemented
- [ ] Pending referral code applied after signup
- [ ] Share text includes referral link

---

## Summary

You now have:
- ✅ Custom URL scheme: `rizzgpt://`
- ✅ Universal Links: `https://www.rizzgpt.dev?ref=CODE`
- ✅ Referral tracking on app open
- ✅ Campaign attribution (UTM parameters)
- ✅ In-app navigation from deep links
- ✅ Pending code application after signup

**Next**: Deploy your Next.js site with the apple-app-site-association file, then test on a real device!
