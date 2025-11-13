# URL Scheme Configuration for RizzGPT

## Overview

To enable custom URL scheme support (`rizzgpt://`), you need to configure the URL scheme in Xcode.

## Option 1: Via Xcode UI (Recommended)

### Steps:

1. Open `RizzGPT.xcodeproj` in Xcode
2. Select the **RizzGPT** target in the project navigator
3. Go to the **Info** tab
4. Scroll down to **URL Types** section
5. Click the **+** button to add a new URL Type
6. Configure as follows:
   - **Identifier**: `paukuntong.RizzGPT`
   - **URL Schemes**: `rizzgpt`
   - **Role**: `Editor`

### Screenshot Guide:

```
┌─────────────────────────────────────────────────┐
│ URL Types                                        │
├─────────────────────────────────────────────────┤
│ Identifier: paukuntong.RizzGPT                  │
│ URL Schemes: rizzgpt                            │
│ Icon:                                            │
│ Role: Editor                                     │
└─────────────────────────────────────────────────┘
```

## Option 2: Via Info.plist File

If you prefer to edit the `Info.plist` file directly:

### Location:
`apps/ios/RizzGPT/Info.plist`

### Add This XML:

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleTypeRole</key>
        <string>Editor</string>
        <key>CFBundleURLName</key>
        <string>paukuntong.RizzGPT</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>rizzgpt</string>
        </array>
    </dict>
</array>
```

## Testing the URL Scheme

### Test from Terminal (Simulator):

```bash
# Navigate to Success tab
xcrun simctl openurl booted "rizzgpt://success"

# Navigate to Referral view
xcrun simctl openurl booted "rizzgpt://referral"

# Navigate to Profile
xcrun simctl openurl booted "rizzgpt://profile"

# Go to home/chat
xcrun simctl openurl booted "rizzgpt://home"
```

### Test from Safari (Real Device):

1. Open Safari
2. Type in address bar: `rizzgpt://success`
3. Tap Go
4. Should show prompt: "Open in RizzGPT?"
5. Tap Open
6. App should open and navigate to Success tab

### Test from Another App:

```swift
if let url = URL(string: "rizzgpt://success") {
    UIApplication.shared.open(url)
}
```

## Verification

To verify the URL scheme is registered:

### Method 1: Build and Run
- Build and run the app
- Try opening a `rizzgpt://` URL
- App should open if configured correctly

### Method 2: Check Build Settings
1. Open Xcode
2. Select target → Build Settings
3. Search for "URL Types"
4. Verify `rizzgpt` appears in the list

### Method 3: Check Capabilities
1. Open Xcode
2. Select target → Signing & Capabilities
3. Associated Domains should show: `applinks:www.rizzgpt.dev`

## Universal Links Configuration

For universal links (`https://www.rizzgpt.dev?ref=CODE`), you also need:

### 1. Add Associated Domains Capability

**Via Xcode:**
1. Select RizzGPT target
2. Go to "Signing & Capabilities" tab
3. Click "+ Capability"
4. Add "Associated Domains"
5. Add domain: `applinks:www.rizzgpt.dev`

**Or create entitlements file:**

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

### 2. Update apple-app-site-association File

**File**: `apps/web/public/.well-known/apple-app-site-association` (already created)

⚠️ **IMPORTANT**: Replace `TEAM_ID` with your actual Apple Developer Team ID

**How to find Team ID:**
1. Go to https://developer.apple.com/account
2. Click "Membership" in sidebar
3. Copy "Team ID" (10-character alphanumeric)

**Update the file:**
```json
{
  "applinks": {
    "apps": [],
    "details": [
      {
        "appID": "YOUR_TEAM_ID.paukuntong.RizzGPT",
        "paths": ["*", "/ref/*", "/referral", "/success", "/"]
      }
    ]
  },
  "webcredentials": {
    "apps": ["YOUR_TEAM_ID.paukuntong.RizzGPT"]
  }
}
```

### 3. Deploy Web App

The `apple-app-site-association` file must be:
- Accessible at: `https://www.rizzgpt.dev/.well-known/apple-app-site-association`
- Served with `Content-Type: application/json`
- Returns HTTP 200 status
- Accessible via HTTPS (not HTTP)

**Verify:**
```bash
curl -I https://www.rizzgpt.dev/.well-known/apple-app-site-association
```

Should return:
```
HTTP/2 200
Content-Type: application/json
```

**Apple's Validator:**
https://search.developer.apple.com/appsearch-validation-tool/

## Complete Testing Checklist

- [ ] Custom URL scheme configured in Xcode
- [ ] Build and run app successfully
- [ ] Test `rizzgpt://success` from Terminal (simulator)
- [ ] Test `rizzgpt://referral` from Terminal (simulator)
- [ ] Associated Domains capability added
- [ ] Team ID updated in apple-app-site-association
- [ ] Web app deployed with apple-app-site-association file
- [ ] File accessible via curl
- [ ] Validated with Apple's tool
- [ ] Test universal link on real device
- [ ] Test referral flow: `https://www.rizzgpt.dev?ref=TEST123`
- [ ] Verify referral banner appears for non-authenticated users
- [ ] Verify referral code applied after signup

## Troubleshooting

### Custom URL Scheme Issues

**Problem**: `rizzgpt://` links don't open app

**Solutions**:
1. Verify URL scheme is registered in Info tab
2. Clean and rebuild project (Cmd+Shift+K, then Cmd+B)
3. Delete app from simulator/device and reinstall
4. Check for typos in scheme name

### Universal Links Issues

**Problem**: Universal links open Safari instead of app

**Solutions**:
1. Verify apple-app-site-association file is accessible
2. Check Team ID matches your Apple Developer account
3. Delete app and reinstall (universal links only work after fresh install)
4. Test on real device (simulator support is inconsistent)
5. Long-press link and select "Open in RizzGPT"
6. Check if link was opened via long-press in Safari (use direct Messages instead)

### Referral Code Not Applied

**Problem**: Referral code stored but not applied after signup

**Solutions**:
1. Check console logs for "Applying pending referral code"
2. Verify DatabaseService.trackReferral() is working
3. Check Supabase referral tables have proper permissions
4. Verify user is authenticated before applying code

## Next Steps

After configuring URL schemes:

1. **Build and Test**: Run the app and test all deep link flows
2. **Deploy Web App**: Ensure apple-app-site-association is live
3. **Test End-to-End**: Complete referral flow from link click to signup to reward
4. **Monitor Analytics**: Track deep link attribution in referral_analytics table

## Support Links

- [Apple Universal Links Documentation](https://developer.apple.com/ios/universal-links/)
- [Apple App Search Validation Tool](https://search.developer.apple.com/appsearch-validation-tool/)
- [Custom URL Schemes Guide](https://developer.apple.com/documentation/xcode/defining-a-custom-url-scheme-for-your-app)
