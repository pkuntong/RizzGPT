# RizzGPT Development Setup Guide

## Quick Start (5 minutes)

### 1. Prerequisites
- Xcode 15.0+ (iOS 16+ target)
- OpenAI API key ([Get one here](https://platform.openai.com/api-keys))
- Supabase project ([Create free project](https://supabase.com))
- Apple Developer Account (for device testing)

### 2. Clone & Open Project
```bash
git clone https://github.com/pkuntong/RizzGPT.git
cd RizzGPT
open RizzGPT.xcodeproj
```

### 3. Configure Supabase (Already Done! ✅)
The project already has Supabase configured in `SupabaseConfig.swift`. If you need to use your own Supabase project:

1. Go to [Supabase Dashboard](https://app.supabase.com)
2. Copy your project URL and ANON_KEY
3. Update `SupabaseConfig.swift`:
```swift
private static let supabaseURL = "YOUR_PROJECT_URL"
private static let supabaseAnonKey = "YOUR_ANON_KEY"
```

### 4. Add OpenAI API Key

#### Option A: Environment Variables (Recommended for Development)
1. In Xcode, click on the scheme dropdown (next to device selector)
2. Select "Edit Scheme..."
3. Go to "Run" → "Arguments" → "Environment Variables"
4. Click "+" and add:
   - **Name:** `OPENAI_API_KEY`
   - **Value:** `sk-proj-...` (your actual API key)
5. Click "Close"

#### Option B: Hardcode for Testing (Not Recommended)
In `APIService.swift`, temporarily replace:
```swift
private var apiKey: String {
    return ProcessInfo.processInfo.environment["OPENAI_API_KEY"] ?? ""
}
```
With:
```swift
private var apiKey: String {
    return "sk-proj-..." // Your API key
}
```

**⚠️ Important:** Never commit API keys to git! Add them to `.gitignore`.

### 5. Build & Run
1. Select iPhone 15 simulator (or any iOS 16+ device)
2. Press **Cmd+R** to build and run
3. App should launch! 🎉

---

## Testing the App

### Create Test Account
1. Launch app on simulator
2. Click "Sign Up"
3. Enter test email: `test@rizzgpt.com`
4. Password: `TestPass123!`
5. Full name: `Test User`
6. Complete onboarding

### Test AI Features

#### 1. Profile Analysis
```
Path: Home → Profile Tab
Actions:
1. Add bio text (e.g., "Love hiking and coffee")
2. Upload 2-3 photos from simulator
3. Tap "Analyze Profile"
4. Verify AI feedback appears with scores

Expected: Overall score, feedback items, improvements
```

#### 2. Conversation Starters
```
Path: Home → Starters Tab
Actions:
1. Enter match name: "Alex"
2. Interests: "hiking, photography"
3. Select "Shared interest"
4. Tap "Generate Openers"

Expected: 3 personalized openers with success rates
```

#### 3. Chat Assistant
```
Path: Home → Chat Tab
Actions:
1. Paste conversation:
   "Them: I love traveling!
    You: Oh cool, where have you been?"
2. Select tone: "Flirty"
3. Tap "Get Suggestions"

Expected: 3 response suggestions matching flirty tone
```

#### 4. Dating Strategy
```
Path: Home → Strategy Tab
Actions:
1. Complete 3-question assessment
2. Tap "Create My Strategy"

Expected: Personalized action items and weekly goals
```

### Test Error Handling
- **Airplane Mode:** Turn on airplane mode → try any AI feature
  - Expected: Network error screen with retry button
- **No API Key:** Remove API key → try AI feature
  - Expected: Falls back to mock data or shows error
- **Invalid Credentials:** Try login with wrong password
  - Expected: "Invalid credentials" error message

---

## Project Structure

```
RizzGPT/
├── RizzGPT/
│   ├── RizzGPTApp.swift          # App entry point
│   ├── ContentView.swift         # Main tab navigation
│   │
│   ├── Views/
│   │   ├── LoginView.swift                      # Auth UI
│   │   ├── OnboardingFlow.swift                 # 5-page onboarding
│   │   ├── HomeView.swift                       # Dashboard
│   │   ├── EnhancedProfileOptimizerView.swift   # Photo upload + AI analysis
│   │   ├── EnhancedChatAssistantView.swift      # Response suggestions
│   │   ├── ConversationStarterView.swift        # Opener generation
│   │   ├── DatingStrategyView.swift             # Strategy dashboard
│   │   ├── PaywallView.swift                    # Subscription UI
│   │   ├── ErrorView.swift                      # Error states
│   │   └── LaunchScreen.swift                   # Splash screen
│   │
│   ├── Services/
│   │   ├── AuthService.swift         # Supabase auth
│   │   ├── DatabaseService.swift     # Supabase database CRUD
│   │   ├── APIService.swift          # OpenAI + Claude integration
│   │   ├── StoreManager.swift        # In-app purchases
│   │   └── RealtimeService.swift     # Real-time updates (disabled)
│   │
│   ├── Models/
│   │   ├── Models.swift              # UI models
│   │   └── SupabaseConfig.swift      # Database models + client
│   │
│   ├── Components/
│   │   ├── PhotoPicker.swift         # Photo selection
│   │   ├── ColorExtensions.swift     # Gradient colors
│   │   └── AppStoreAssets.swift      # Metadata
│   │
│   └── Assets.xcassets/
│       ├── AppIcon.appiconset/       # App icons (TODO)
│       └── AccentColor.colorset/     # Brand colors
│
└── Documentation/
    ├── SHIPPING_CHECKLIST.md         # Pre-launch tasks
    ├── SETUP_GUIDE.md                # This file
    └── BUILD_SUCCESS.md              # Implementation history
```

---

## Architecture Overview

### Design Pattern: MVVM + Services

```
┌─────────────────────────────────────┐
│         RizzGPTApp.swift            │  Entry Point
│   @StateObject AuthService          │  ← Dependency Injection
│   @StateObject DatabaseService      │
└─────────────────────────────────────┘
                 ↓
┌─────────────────────────────────────┐
│         ContentView.swift           │  Navigation
│   TabView: Home, Profile, Chat...   │  ← Environment Objects
└─────────────────────────────────────┘
                 ↓
┌─────────────────────────────────────┐
│      EnhancedProfileView.swift      │  Feature Views
│   @EnvironmentObject databaseService│  ← Consume Services
│   async/await for AI calls          │
└─────────────────────────────────────┘
                 ↓
┌─────────────────────────────────────┐
│        DatabaseService.swift        │  Service Layer
│   fetchProfile(), uploadPhoto()...  │  ← Business Logic
└─────────────────────────────────────┘
                 ↓
        ┌───────┴───────┐
        ↓               ↓
┌────────────────┐  ┌────────────────┐
│ Supabase Client│  │  APIService    │  External Services
│ PostgreSQL +   │  │  OpenAI GPT-4  │  ← API Calls
│ Storage        │  │  Vision API    │
└────────────────┘  └────────────────┘
```

### Data Flow Example: Upload Photo

1. **User taps "Upload Photo"** in `EnhancedProfileOptimizerView`
2. **PhotoPicker** presents iOS photo library
3. **View** calls `databaseService.uploadProfilePhoto(imageData, order)`
4. **DatabaseService** uploads to Supabase Storage → gets URL
5. **DatabaseService** calls `APIService.scorePhoto(imageData)`
6. **APIService** sends base64 image to OpenAI GPT-4o Vision
7. **OpenAI** returns JSON: `{"score": 8.5, "feedback": "..."}`
8. **DatabaseService** returns `(url, score)` tuple
9. **View** creates `ProfilePhotoData(url, order, score)`
10. **DatabaseService** updates `profiles.photos_data` in Supabase
11. **UI** refreshes with new photo and AI score badge

---

## Common Development Tasks

### Add New AI Feature

1. **Add method to APIService.swift:**
```swift
func generateNewFeature(input: String) async throws -> Result {
    let prompt = """
    Your AI prompt here.

    Return ONLY valid JSON:
    {"field": "value"}
    """

    let completion = try await callOpenAI(prompt: prompt, temperature: 0.7)
    return try parseNewFeature(from: completion)
}

private func parseNewFeature(from json: String) throws -> Result {
    // JSON parsing logic
}
```

2. **Add method to DatabaseService.swift:**
```swift
func saveNewFeature(data: Result) async throws {
    let insert = NewFeatureInsert(...)
    try await client.from("table").insert(insert).execute()
}
```

3. **Update View:**
```swift
Button("Generate") {
    Task {
        let result = try await APIService.shared.generateNewFeature(input)
        try await databaseService.saveNewFeature(data: result)
    }
}
```

### Add New Supabase Table

1. Create table in Supabase dashboard
2. Add model to `SupabaseConfig.swift`:
```swift
struct SupabaseNewTable: Codable {
    let id: UUID
    let userId: String
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case createdAt = "created_at"
    }
}
```

3. Add CRUD methods to `DatabaseService.swift`

### Update UI Theme

Colors are defined in `ColorExtensions.swift`:
```swift
extension Color {
    static let primaryGradientStart = Color(hex: "8B5CF6")
    static let primaryGradientEnd = Color(hex: "D946EF")
}
```

### Add New Subscription Tier

Update `StoreManager.swift`:
```swift
enum ProductID: String, CaseIterable {
    case monthly = "com.rizzgpt.premium.monthly"
    case yearly = "com.rizzgpt.premium.yearly"
    case lifetime = "com.rizzgpt.premium.lifetime" // New!
}
```

---

## Debugging Tips

### Enable Verbose Logging
Add to `SupabaseConfig.swift`:
```swift
static let client = SupabaseClient(
    supabaseURL: URL(string: supabaseURL)!,
    supabaseKey: supabaseAnonKey,
    options: .init(
        db: .init(logger: { print("📊 Supabase: \($0)") })
    )
)
```

### Check API Requests
In `APIService.swift`, add before API call:
```swift
print("🚀 OpenAI Request:")
print("Prompt: \(prompt)")
print("Model: gpt-4")
```

And after:
```swift
print("✅ OpenAI Response:")
print(completion)
```

### Database Issues
Check Supabase logs:
1. Go to Supabase Dashboard
2. Click "Logs" → "Postgres Logs"
3. Look for failed queries

### Photo Upload Failures
- Check bucket exists: Supabase Dashboard → Storage → `profile-photos`
- Verify RLS policy allows uploads for authenticated users
- Check file size < 10MB
- Verify JPEG compression works (line 214 in ProfileView)

---

## Performance Optimization

### Image Caching
Consider adding SDWebImageSwiftUI for photo caching:
```swift
// In Package Dependencies
.package(url: "https://github.com/SDWebImage/SDWebImageSwiftUI", from: "2.0.0")
```

### Reduce AI Costs
- Cache common responses in Supabase
- Use GPT-3.5-turbo for simpler tasks (cheaper)
- Batch multiple requests
- Add rate limiting (already implemented)

### Database Query Optimization
- Add indexes on frequently queried columns
- Use `.select("id, name")` instead of `.select()` for large tables
- Implement pagination for long lists

---

## Security Best Practices

### ✅ Already Implemented
- API keys in environment variables (not hardcoded)
- Passwords validated before auth attempts
- Supabase Row Level Security (RLS)
- Secure photo upload with user-specific paths
- Rate limiting on AI requests

### 🔒 Additional Recommendations
- Enable 2FA on Supabase account
- Rotate API keys periodically
- Monitor API usage for anomalies
- Implement user session timeout
- Add device fingerprinting for fraud prevention

---

## Deployment Checklist

### Before Each Release

1. **Increment Version**
   - Update `CFBundleShortVersionString` (e.g., 1.0.0 → 1.1.0)
   - Update `CFBundleVersion` (build number, e.g., 1 → 2)

2. **Update Dependencies**
   ```bash
   # In Xcode: File → Swift Packages → Update to Latest Package Versions
   ```

3. **Clean Build**
   - Cmd+Shift+K (Clean Build Folder)
   - Product → Archive
   - Validate Archive

4. **Test on Device**
   - Install on real iPhone
   - Test all critical flows
   - Check performance on older devices (iPhone 12, etc.)

5. **Review Changes**
   - Check git diff
   - Update CHANGELOG.md
   - Write release notes

6. **Submit**
   - Archive → Distribute → App Store Connect
   - Add what's new notes
   - Submit for review

---

## Useful Commands

### Git
```bash
# Check current branch
git branch

# Create feature branch
git checkout -b feature/new-ai-feature

# Commit changes
git add .
git commit -m "Add new AI feature"

# Push to remote
git push origin feature/new-ai-feature

# Merge to main
git checkout main
git merge feature/new-ai-feature
```

### Xcode
```bash
# Clean derived data
rm -rf ~/Library/Developer/Xcode/DerivedData/RizzGPT-*

# Reset simulator
xcrun simctl erase all

# List simulators
xcrun simctl list devices
```

### Supabase CLI (Optional)
```bash
# Install
brew install supabase/tap/supabase

# Login
supabase login

# Link project
supabase link --project-ref YOUR_PROJECT_ID

# Pull schema
supabase db pull

# Generate types
supabase gen types swift
```

---

## Resources

### Documentation
- [SwiftUI Tutorials](https://developer.apple.com/tutorials/swiftui)
- [Supabase Swift SDK](https://github.com/supabase/supabase-swift)
- [OpenAI API Docs](https://platform.openai.com/docs)
- [StoreKit 2 Guide](https://developer.apple.com/storekit/)

### Community
- [Swift Forums](https://forums.swift.org/)
- [Supabase Discord](https://discord.supabase.com/)
- [r/iOSProgramming](https://reddit.com/r/iOSProgramming)

### Tools
- [SF Symbols](https://developer.apple.com/sf-symbols/) - iOS icons
- [Paw](https://paw.cloud/) - API testing
- [Postman](https://www.postman.com/) - API testing
- [Figma](https://figma.com/) - Design mockups

---

## Troubleshooting

### "Command 'xcodebuild' failed"
- Clean build folder (Cmd+Shift+K)
- Delete DerivedData
- Restart Xcode
- Update to latest Xcode

### "Could not find module 'Supabase'"
- File → Swift Packages → Resolve Package Versions
- Clean and rebuild

### "API key not found"
- Verify environment variable is set in scheme
- Check for typos in key name
- Print `ProcessInfo.processInfo.environment` to debug

### "Photo upload fails silently"
- Check Supabase Storage bucket exists
- Verify bucket is public or has RLS policy
- Check file size < 10MB
- Look for errors in Xcode console

### "App crashes on launch"
- Check for force unwraps (!) in code
- Verify all @EnvironmentObject are provided
- Look at crash logs in Xcode Organizer

---

## Getting Help

**Found a bug?**
- Open issue on GitHub
- Include: iOS version, Xcode version, steps to reproduce

**Need a feature?**
- Open feature request on GitHub
- Explain use case and expected behavior

**Quick questions?**
- Check existing issues first
- Search documentation
- Ask in discussions

---

**Happy coding! 🚀**

Last Updated: October 2025
Version: 1.0.0 (Pre-Launch)
