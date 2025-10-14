# Supabase iOS Integration Guide

## Step 1: Add Supabase Swift SDK via Swift Package Manager

1. Open `RizzGPT.xcodeproj` in Xcode
2. Go to **File → Add Package Dependencies...**
3. In the search bar, enter: `https://github.com/supabase/supabase-swift`
4. Select the latest version (2.0.0 or higher)
5. Click **Add Package**
6. Select the following products to add to your target:
   - ✅ Supabase
   - ✅ Auth
   - ✅ PostgREST
   - ✅ Storage
   - ✅ Realtime
7. Click **Add Package**

## Step 2: Verify Installation

After adding the package, ensure these files compile without errors:
- [SupabaseConfig.swift](RizzGPT/SupabaseConfig.swift)
- [AuthService.swift](RizzGPT/AuthService.swift)
- [DatabaseService.swift](RizzGPT/DatabaseService.swift)
- [RealtimeService.swift](RizzGPT/RealtimeService.swift)

Build the project (`Cmd + B`) to verify all imports resolve correctly.

## Step 3: Update Info.plist for Apple Sign-In

Add the following capability to your app:

1. In Xcode, select your project in the navigator
2. Select the RizzGPT target
3. Go to **Signing & Capabilities** tab
4. Click **+ Capability**
5. Add **Sign in with Apple**

## Step 4: Configure URL Schemes (for OAuth redirects)

1. In Xcode, select your project
2. Select the RizzGPT target
3. Go to **Info** tab
4. Expand **URL Types**
5. Click **+** to add a new URL type
6. Set:
   - **Identifier**: `com.rizzgpt.auth`
   - **URL Schemes**: `rizzgpt`
   - **Role**: Editor

## Step 5: Update RizzGPTApp.swift

Replace your app entry point with the following to integrate authentication:

```swift
import SwiftUI

@main
struct RizzGPTApp: App {
    @StateObject private var authService = AuthService.shared
    @StateObject private var databaseService = DatabaseService.shared
    @StateObject private var realtimeService = RealtimeService.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authService)
                .environmentObject(databaseService)
                .environmentObject(realtimeService)
                .onOpenURL { url in
                    Task {
                        // Handle OAuth callback
                        try? await authService.handleOAuthCallback(url: url)
                    }
                }
        }
    }
}
```

## Step 6: Create Login View

Create a new file `LoginView.swift`:

```swift
import SwiftUI
import AuthenticationServices

struct LoginView: View {
    @EnvironmentObject var authService: AuthService
    @State private var email = ""
    @State private var password = ""
    @State private var fullName = ""
    @State private var isSignUp = false
    @State private var showError = false
    @State private var isLoading = false

    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Logo and title
                VStack(spacing: 12) {
                    Image(systemName: "heart.circle.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.purple, .pink],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    Text("RizzGPT")
                        .font(.system(size: 36, weight: .bold))

                    Text("Your AI Dating Coach")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.bottom, 32)

                // Form fields
                VStack(spacing: 16) {
                    if isSignUp {
                        TextField("Full Name", text: $fullName)
                            .textFieldStyle(.roundedBorder)
                            .autocapitalization(.words)
                    }

                    TextField("Email", text: $email)
                        .textFieldStyle(.roundedBorder)
                        .textContentType(.emailAddress)
                        .autocapitalization(.none)
                        .keyboardType(.emailAddress)

                    SecureField("Password", text: $password)
                        .textFieldStyle(.roundedBorder)
                        .textContentType(isSignUp ? .newPassword : .password)
                }
                .disabled(isLoading)

                // Main action button
                Button {
                    handleAuth()
                } label: {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .tint(.white)
                    } else {
                        Text(isSignUp ? "Sign Up" : "Sign In")
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    LinearGradient(
                        colors: [.purple, .pink],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .foregroundColor(.white)
                .cornerRadius(12)
                .disabled(isLoading || !isFormValid)
                .opacity(isFormValid ? 1.0 : 0.6)

                // Toggle sign up/sign in
                Button {
                    withAnimation {
                        isSignUp.toggle()
                    }
                } label: {
                    Text(isSignUp ? "Already have an account? Sign In" : "Don't have an account? Sign Up")
                        .font(.footnote)
                        .foregroundColor(.purple)
                }
                .disabled(isLoading)

                // Divider
                HStack {
                    Rectangle()
                        .frame(height: 1)
                        .foregroundColor(.gray.opacity(0.3))
                    Text("or")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Rectangle()
                        .frame(height: 1)
                        .foregroundColor(.gray.opacity(0.3))
                }
                .padding(.vertical, 8)

                // Apple Sign In
                SignInWithAppleButton(
                    onRequest: { request in
                        request.requestedScopes = [.fullName, .email]
                    },
                    onCompletion: { result in
                        handleAppleSignIn(result)
                    }
                )
                .frame(height: 50)
                .cornerRadius(12)
                .disabled(isLoading)

                // Biometric sign in (if available)
                if Task { await authService.canUseBiometrics() }.result != nil {
                    Button {
                        handleBiometricAuth()
                    } label: {
                        HStack {
                            Image(systemName: "faceid")
                            Text("Sign in with Face ID")
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(12)
                    }
                    .disabled(isLoading)
                }
            }
            .padding(24)
            .navigationBarHidden(true)
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(authService.error?.localizedDescription ?? "An error occurred")
            }
        }
    }

    private var isFormValid: Bool {
        if isSignUp {
            return !email.isEmpty && !password.isEmpty && !fullName.isEmpty && password.count >= 6
        } else {
            return !email.isEmpty && !password.isEmpty
        }
    }

    private func handleAuth() {
        isLoading = true

        Task {
            do {
                if isSignUp {
                    try await authService.signUp(email: email, password: password, fullName: fullName)
                } else {
                    try await authService.signIn(email: email, password: password)
                }
            } catch {
                showError = true
            }
            isLoading = false
        }
    }

    private func handleAppleSignIn(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let authorization):
            if let credential = authorization.credential as? ASAuthorizationAppleIDCredential {
                isLoading = true
                Task {
                    do {
                        try await authService.signInWithApple(credential: credential)
                    } catch {
                        showError = true
                    }
                    isLoading = false
                }
            }
        case .failure:
            showError = true
        }
    }

    private func handleBiometricAuth() {
        isLoading = true
        Task {
            do {
                try await authService.signInWithBiometrics()
            } catch {
                showError = true
            }
            isLoading = false
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthService.shared)
}
```

## Step 7: Update ContentView.swift

Update your ContentView to show login screen when not authenticated:

```swift
import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authService: AuthService
    @State private var showOnboarding = !UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")

    var body: some View {
        Group {
            switch authService.authState {
            case .loading:
                ProgressView()
                    .progressViewStyle(.circular)

            case .authenticated:
                if showOnboarding {
                    OnboardingFlow(isPresented: $showOnboarding)
                } else {
                    MainTabView()
                }

            case .unauthenticated, .error:
                LoginView()
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthService.shared)
}
```

## Step 8: Test Authentication Flow

1. Build and run the app (`Cmd + R`)
2. Test email/password sign up
3. Test email/password sign in
4. Test Apple Sign-In
5. Test Face ID/Touch ID (if available)
6. Verify data syncs to Supabase dashboard

## Step 9: Update Existing Views

Now update your existing views to use the DatabaseService. Example for ProfileOptimizerView:

```swift
struct EnhancedProfileOptimizerView: View {
    @EnvironmentObject var databaseService: DatabaseService
    @State private var bio = ""
    @State private var isAnalyzing = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Use databaseService.profile instead of local state
                if let profile = databaseService.profile {
                    ProfileScoreCard(score: profile.profileScore ?? 0)
                    PhotoGrid(photos: profile.photos)
                    BioEditor(bio: $bio, profile: profile)

                    Button("Save Changes") {
                        Task {
                            try? await databaseService.updateProfile([
                                "bio": bio,
                                "bio_char_count": bio.count
                            ])
                        }
                    }
                } else {
                    ProgressView()
                        .onAppear {
                            Task {
                                try? await databaseService.fetchProfile()
                            }
                        }
                }
            }
            .padding()
        }
    }
}
```

## Troubleshooting

### Build Errors
- Clean build folder: `Cmd + Shift + K`
- Delete derived data: `Cmd + Shift + K` → Product → Clean Build Folder
- Restart Xcode

### Import Errors
- Verify Supabase package is added in Package Dependencies
- Check minimum deployment target is iOS 15.0+

### Authentication Errors
- Verify Supabase URL and anon key in SupabaseConfig.swift
- Check email auth is enabled in Supabase dashboard
- For Apple Sign-In: verify capability is added

### Database Errors
- Verify schema.sql was applied successfully
- Check RLS policies are enabled
- Test queries in Supabase SQL Editor

## Next Steps

1. ✅ Authentication working
2. ✅ Data sync working
3. ✅ Real-time updates working
4. 🔄 Migrate all views to use Supabase services
5. 🔄 Add offline caching with Core Data hybrid
6. 🔄 Implement AI service integration
7. 🔄 Set up subscription management
8. 🔄 Add analytics and monitoring

## Resources

- [Supabase Swift Docs](https://supabase.com/docs/reference/swift)
- [Auth Documentation](https://supabase.com/docs/guides/auth)
- [Database Queries](https://supabase.com/docs/guides/database)
- [Real-time Subscriptions](https://supabase.com/docs/guides/realtime)
