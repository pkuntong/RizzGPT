//
//  AuthService.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/13/25.
//

import Foundation
import Combine
import Supabase
import AuthenticationServices
import LocalAuthentication
import RevenueCat
#if canImport(UIKit)
import UIKit
#endif

@MainActor
class AuthService: ObservableObject {
    nonisolated static let shared = AuthService()

    @Published var currentUser: SupabaseUser?
    @Published var session: Auth.Session?
    @Published var authState: AuthState = .loading
    @Published var error: SupabaseError?

    private let client = SupabaseConfig.client
    private let biometricContext = LAContext()

    enum AuthState {
        case loading
        case authenticated
        case unauthenticated
        case error(SupabaseError)
    }

    enum ValidationResult {
        case valid
        case invalid(String)

        var isValid: Bool {
            if case .valid = self {
                return true
            }
            return false
        }

        var errorMessage: String? {
            if case .invalid(let message) = self {
                return message
            }
            return nil
        }
    }

    // MARK: - Database Insert Types

    private struct UserInsert: Encodable {
        let id: String
        let email: String
        let fullName: String
        let subscriptionStatus: String
        let isTrialUsed: Bool
        let totalAiRequests: Int
        let dailyAiRequests: Int
        let notificationEnabled: Bool
        let darkModeEnabled: Bool
        let onboardingCompleted: Bool
        let onboardingStep: Int
        let referralCode: String
        let referralCount: Int

        enum CodingKeys: String, CodingKey {
            case id, email
            case fullName = "full_name"
            case subscriptionStatus = "subscription_status"
            case isTrialUsed = "is_trial_used"
            case totalAiRequests = "total_ai_requests"
            case dailyAiRequests = "daily_ai_requests"
            case notificationEnabled = "notification_enabled"
            case darkModeEnabled = "dark_mode_enabled"
            case onboardingCompleted = "onboarding_completed"
            case onboardingStep = "onboarding_step"
            case referralCode = "referral_code"
            case referralCount = "referral_count"
        }
    }

    private struct ProfileInsert: Encodable {
        let userId: String
        let photoCount: Int
        let viewsCount: Int
        let optimizationCount: Int

        enum CodingKeys: String, CodingKey {
            case userId = "user_id"
            case photoCount = "photo_count"
            case viewsCount = "views_count"
            case optimizationCount = "optimization_count"
        }
    }

    nonisolated private init() {
        Task { @MainActor in
            await checkCurrentSession()
            setupNotificationObservers()
        }
    }
    
    @MainActor
    private func setupNotificationObservers() {
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name("RefreshUserData"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                await self?.refreshUserDataFromDatabase()
            }
        }
    }
    
    @MainActor
    func refreshUserDataFromDatabase() async {
        guard let userId = session?.user.id else { return }
        
        do {
            if let user = try await fetchUserData(userId: userId) {
                self.currentUser = user
                print("✅ User data refreshed from database")
                print("✅ Subscription status: \(user.subscriptionStatus)")
            }
        } catch {
            print("❌ Failed to refresh user data: \(error)")
        }
    }

    // MARK: - Session Management

    func checkCurrentSession() async {
        debugLog("🔍 Checking current session...")

        do {
            authState = .loading

            // Try to restore session from storage
            let session = try await client.auth.session
            debugLog("✅ Session found for user: \(session.user.email ?? "unknown")")

            self.session = session

            // Fetch user data from database
            do {
                if let user = try await fetchUserData(userId: session.user.id) {
                    self.currentUser = user
                    authState = .authenticated
                    debugLog("✅ User data loaded successfully")

                    // Sync with RevenueCat
                    Purchases.shared.logIn(session.user.id.uuidString) { _, _, _ in }

                    // Update last seen timestamp
                    await updateLastSeen()
                } else {
                    // Session exists but no user record - this shouldn't happen
                    // User needs to sign in properly to trigger user creation
                    debugLog("⚠️ User record not found in database")
                    debugLog("ℹ️ User should sign in to create the record")
                    authState = .unauthenticated
                    currentUser = nil
                    self.session = nil
                }
            } catch {
                // Error fetching user data
                debugLog("❌ Error fetching user data: \(error)")

                // Check if it's a duplicate key error (user exists but we can't fetch it - RLS issue)
                let errorMessage = error.localizedDescription
                if errorMessage.contains("duplicate") || errorMessage.contains("unique constraint") {
                    debugLog("⚠️ Duplicate key error - user exists but can't be fetched (possible RLS policy issue)")
                    debugLog("ℹ️ User should sign in to proceed")
                }

                debugLog("🔄 Clearing session and going to unauthenticated")
                authState = .unauthenticated
                currentUser = nil
                self.session = nil
            }

        } catch {
            debugLog("ℹ️ No session found: \(error.localizedDescription)")
            // Check if it's a network error or just no session
            if let urlError = error as? URLError {
                // Network error - show error state
                authState = .error(SupabaseError.networkError(urlError))
                self.error = SupabaseError.networkError(urlError)
            } else {
                // No session found - just unauthenticated
                authState = .unauthenticated
            }
            currentUser = nil
            session = nil
        }
    }

    func signOut() async throws {
        try await client.auth.signOut()
        currentUser = nil
        session = nil
        authState = .unauthenticated

        // Sync with RevenueCat
        Purchases.shared.logOut { _, _ in }

        // Clear biometric credentials
        clearBiometricCredentials()
    }

    // MARK: - Account Deletion

    func deleteAccount() async throws {
        guard let user = currentUser else {
            throw SupabaseError.serverError("No user logged in")
        }

        let userId = user.id

        do {
            // 1. Delete user's profile photos from storage
            do {
                let photosList = try await client.storage
                    .from("profile-photos")
                    .list(path: "\(userId.uuidString)/")

                for file in photosList {
                    try await client.storage
                        .from("profile-photos")
                        .remove(paths: ["\(userId.uuidString)/\(file.name)"])
                }
            } catch {
                debugLog("⚠️ Error deleting photos (may not exist): \(error)")
                // Continue with deletion even if no photos exist
            }

            // 2. Delete user's database records first
            // This will trigger the delete_auth_user_trigger which deletes from auth.users
            // The CASCADE will also delete related records (profiles, etc.)
            try await client
                .from("users")
                .delete()
                .eq("id", value: userId.uuidString)
                .execute()

            debugLog("✅ User database record deleted, auth.users should be deleted by trigger")

            // 3. Sign out locally (this will clear the session)
            try await client.auth.signOut()

            // 4. Clear local state
            self.currentUser = nil
            self.session = nil
            self.authState = .unauthenticated

            debugLog("✅ Account deleted successfully")

        } catch {
            debugLog("❌ Account deletion error: \(error)")
            throw SupabaseError.serverError("Failed to delete account: \(error.localizedDescription)")
        }
    }

    // MARK: - Input Validation

    /// Validates email format
    func validateEmail(_ email: String) -> ValidationResult {
        let trimmedEmail = email.trimmingCharacters(in: .whitespaces)

        // Check if empty
        if trimmedEmail.isEmpty {
            return .invalid("Email is required")
        }

        // Check format using regex
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)

        if !emailPredicate.evaluate(with: trimmedEmail) {
            return .invalid("Please enter a valid email address")
        }

        return .valid
    }

    /// Validates password strength
    func validatePassword(_ password: String) -> ValidationResult {
        // Check minimum length
        if password.isEmpty {
            return .invalid("Password is required")
        }

        if password.count < 8 {
            return .invalid("Password must be at least 8 characters")
        }

        // Check for at least one number
        if !password.contains(where: { $0.isNumber }) {
            return .invalid("Password must contain at least one number")
        }

        // Check for at least one uppercase letter
        if !password.contains(where: { $0.isUppercase }) {
            return .invalid("Password must contain at least one uppercase letter")
        }

        // Check for at least one lowercase letter
        if !password.contains(where: { $0.isLowercase }) {
            return .invalid("Password must contain at least one lowercase letter")
        }

        return .valid
    }

    /// Validates full name
    func validateFullName(_ name: String) -> ValidationResult {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)

        if trimmedName.isEmpty {
            return .invalid("Name is required")
        }

        if trimmedName.count < 2 {
            return .invalid("Name must be at least 2 characters")
        }

        // Check if name contains only letters and spaces
        let nameRegex = "^[a-zA-Z\\s]+$"
        let namePredicate = NSPredicate(format: "SELF MATCHES %@", nameRegex)

        if !namePredicate.evaluate(with: trimmedName) {
            return .invalid("Name can only contain letters and spaces")
        }

        return .valid
    }

    // MARK: - Email/Password Authentication

    enum SignUpResult {
        case success  // Email confirmation disabled, user is signed in
        case emailVerificationRequired  // Email confirmation enabled, user needs to verify
    }

    func signUp(email: String, password: String, fullName: String) async throws -> SignUpResult {
        debugLog("📝 Starting sign up for: \(email)")

        // Track signup started
        await AnalyticsService.shared.track(.signupStarted, category: .onboarding, properties: [
            "method": "email"
        ])

        // Validate inputs before attempting signup
        let emailValidation = validateEmail(email)
        if case .invalid(let message) = emailValidation {
            debugLog("❌ Email validation failed: \(message)")
            throw SupabaseError.serverError(message)
        }

        let passwordValidation = validatePassword(password)
        if case .invalid(let message) = passwordValidation {
            debugLog("❌ Password validation failed: \(message)")
            throw SupabaseError.serverError(message)
        }

        let nameValidation = validateFullName(fullName)
        if case .invalid(let message) = nameValidation {
            debugLog("❌ Name validation failed: \(message)")
            throw SupabaseError.serverError(message)
        }

        debugLog("✅ All validations passed, calling Supabase signUp...")
        do {
            let response = try await client.auth.signUp(
                email: email,
                password: password,
                data: [
                    "full_name": .string(fullName)
                ]
            )

            // Check if we got a session (email confirmation disabled)
            if let session = response.session {
                // Email confirmation is disabled - we got a session immediately
                self.session = session

                // Try to fetch existing user first (user might already exist from previous signup)
                let existingUser = try? await fetchUserData(userId: session.user.id)

                if let user = existingUser {
                    // User already exists, just use it
                    self.currentUser = user
                    authState = .authenticated
                    debugLog("✅ Existing user found, signing in")
                } else {
                    // User doesn't exist, create new record
                    debugLog("📝 Creating new user record...")
                    do {
                        try await createUserRecord(from: session.user, fullName: fullName)
                        debugLog("✅ User record created successfully")

                        // Fetch the newly created user
                        if let user = try await fetchUserData(userId: session.user.id) {
                            self.currentUser = user
                            authState = .authenticated
                            debugLog("✅ New user loaded successfully")

                            // Sync with RevenueCat
                            Purchases.shared.logIn(session.user.id.uuidString) { _, _, _ in }
                        } else {
                            throw SupabaseError.serverError("Failed to load newly created user")
                        }
                    } catch {
                        // If creating user fails with duplicate error, try to fetch existing user one more time
                        if error.localizedDescription.contains("duplicate") || error.localizedDescription.contains("unique constraint") {
                            debugLog("⚠️ Duplicate detected, fetching existing record...")
                            if let user = try? await fetchUserData(userId: session.user.id) {
                                self.currentUser = user
                                authState = .authenticated
                                debugLog("✅ Existing user loaded after duplicate error")
                            } else {
                                throw SupabaseError.serverError("Account setup failed. Please try signing in instead.")
                            }
                        } else {
                            debugLog("❌ Failed to create user record: \(error)")
                            throw error
                        }
                    }
                }

                // Track signup completed
                await AnalyticsService.shared.track(.signupCompleted, category: .onboarding, properties: [
                    "method": "email",
                    "user_id": session.user.id.uuidString
                ])

                // Flush anonymous events (events tracked before signup)
                await AnalyticsService.shared.flushAnonymousEvents()

                // Track funnel step
                await AnalyticsService.shared.trackFunnelStep(
                    funnel: "onboarding",
                    step: "signup_complete",
                    order: 1
                )

                // Check for pending referral code and apply it
                await applyPendingReferralCode()

                return .success
            } else {
                // Email confirmation is enabled - user needs to confirm email
                debugLog("ℹ️ Sign up successful, email confirmation required for: \(email)")
                debugLog("📧 User will receive confirmation email from Supabase")

                // Return success state instead of throwing error
                return .emailVerificationRequired
            }

        } catch {
            debugLog("Sign-Up error: \(error)")

            // Check if this is a duplicate email error
            if error.localizedDescription.contains("duplicate") || error.localizedDescription.contains("unique constraint") {
                authState = .error(SupabaseError.serverError("An account with this email already exists. Please sign in instead."))
                throw SupabaseError.serverError("An account with this email already exists. Please sign in instead.")
            }

            authState = .error(SupabaseError.serverError(error.localizedDescription))
            throw error
        }
    }
    
    private func createMockUserFromSignUp(email: String, fullName: String) async {
        let mockUser = SupabaseUser(
            id: UUID(),
            email: email,
            fullName: fullName,
            age: nil,
            datingGoals: nil,
            subscriptionStatus: "free",
            subscriptionExpiresAt: nil,
            trialEndsAt: nil,
            isTrialUsed: false,
            totalAiRequests: 0,
            dailyAiRequests: 0,
            lastRequestDate: nil,
            createdAt: Date(),
            updatedAt: Date(),
            lastSeenAt: Date(),
            preferredTone: nil,
            notificationEnabled: true,
            darkModeEnabled: false,
            onboardingCompleted: false,
            onboardingStep: 0,
            referralCode: nil,
            referredBy: nil,
            referralCount: 0
        )
        
        self.currentUser = mockUser
        authState = .authenticated
    }

    func signIn(email: String, password: String) async throws {
        // Validate inputs before attempting signin
        let emailValidation = validateEmail(email)
        if case .invalid(let message) = emailValidation {
            throw SupabaseError.serverError(message)
        }

        if password.isEmpty {
            throw SupabaseError.serverError("Password is required")
        }

        do {
            let session = try await client.auth.signIn(
                email: email,
                password: password
            )

            self.session = session

            // Try to fetch existing user data
            var user: SupabaseUser?

            do {
                user = try await fetchUserData(userId: session.user.id)
                debugLog("✅ Found existing user record")
            } catch {
                debugLog("⚠️ No existing user record found or fetch error: \(error.localizedDescription)")
                user = nil
            }

            // If user doesn't exist, create the record
            if user == nil {
                debugLog("⚠️ User record not found, creating new record...")

                // Extract full name from auth user metadata
                let fullName = session.user.userMetadata["full_name"]?.stringValue
                debugLog("📝 Retrieved full name from metadata: \(fullName ?? "nil")")
                debugLog("📝 All metadata keys: \(session.user.userMetadata.keys.joined(separator: ", "))")

                do {
                    try await createUserRecord(from: session.user, fullName: fullName)
                    debugLog("✅ User record created successfully")

                    // Add a small delay to ensure database consistency
                    try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds

                    // Fetch the newly created user
                    do {
                        user = try await fetchUserData(userId: session.user.id)
                        debugLog("✅ Successfully fetched newly created user")
                    } catch {
                        debugLog("❌ First attempt to fetch new user failed: \(error.localizedDescription)")
                        // Try one more time
                        try await Task.sleep(nanoseconds: 500_000_000)
                        user = try await fetchUserData(userId: session.user.id)
                        debugLog("✅ Successfully fetched user on retry")
                    }
                } catch {
                    let errorMessage = error.localizedDescription
                    debugLog("❌ Error during user creation: \(errorMessage)")
                    debugLog("❌ Full error: \(error)")

                    // Handle duplicate key error - user already exists with wrong ID
                    if errorMessage.contains("duplicate") || errorMessage.contains("unique constraint") || errorMessage.contains("users_email_key") {
                        debugLog("⚠️ Duplicate email detected! This means public.users has old ID, auth.users has new ID")
                        debugLog("🔄 Attempting to sync IDs by fetching by email and updating...")

                        do {
                            // Call database function to sync IDs (bypasses RLS)
                            if let email = session.user.email {
                                debugLog("🔄 Calling sync_user_id_by_email function...")

                                let syncResult = try await syncUserIdByEmail(
                                    email: email,
                                    newUserId: session.user.id
                                )

                                if syncResult {
                                    debugLog("✅ Successfully synced user IDs via database function!")

                                    // Now fetch with the updated ID
                                    try await Task.sleep(nanoseconds: 500_000_000)
                                    user = try? await fetchUserData(userId: session.user.id)

                                    if user != nil {
                                        debugLog("✅ Successfully fetched synced user data!")
                                    }
                                } else {
                                    debugLog("⚠️ Sync function returned false, trying direct fetch...")
                                    try await Task.sleep(nanoseconds: 500_000_000)
                                    user = try? await fetchUserData(userId: session.user.id)
                                }
                            } else {
                                debugLog("⚠️ No email available, trying direct ID fetch...")
                                try await Task.sleep(nanoseconds: 500_000_000)
                                user = try? await fetchUserData(userId: session.user.id)
                            }
                        } catch {
                            debugLog("❌ Failed to sync user IDs: \(error)")
                            // Fallback to old behavior
                            try await Task.sleep(nanoseconds: 500_000_000)
                            user = try? await fetchUserData(userId: session.user.id)
                        }
                    } else {
                        // Some other error occurred, rethrow it
                        debugLog("❌ Rethrowing error as it's not a duplicate")
                        throw error
                    }
                }
            }

            // Ensure we have a user before proceeding
            guard let finalUser = user else {
                debugLog("❌ CRITICAL: Still no user data after all attempts")
                debugLog("📧 Email: \(session.user.email ?? "unknown")")
                debugLog("🆔 User ID: \(session.user.id)")
                debugLog("🔑 Metadata: \(session.user.userMetadata)")
                throw SupabaseError.serverError("Failed to load user data. Please try again.")
            }
            
            self.currentUser = finalUser
            authState = .authenticated

            // Sync with RevenueCat
            Purchases.shared.logIn(session.user.id.uuidString) { _, _, _ in }

            // Track login completed
            await AnalyticsService.shared.track(.loginCompleted, category: .onboarding, properties: [
                "method": "email",
                "user_id": session.user.id.uuidString
            ])

            // Flush anonymous events (events tracked before login)
            await AnalyticsService.shared.flushAnonymousEvents()

            // Update last seen
            await updateLastSeen()

            // Save credentials for biometric auth if enabled
            let biometricsAvailable = await canUseBiometrics()
            debugLog("🔐 Biometrics available: \(biometricsAvailable)")
            if biometricsAvailable {
                debugLog("💾 Saving biometric credentials...")
                saveBiometricCredentials(email: email, password: password)
                debugLog("✅ Biometric credentials saved successfully!")

                // Verify the credentials were saved
                if let savedCreds = getBiometricCredentials() {
                    debugLog("✅ Verified saved credentials for: \(savedCreds.email)")
                } else {
                    debugLog("⚠️ Warning: Failed to verify saved credentials")
                }
            } else {
                debugLog("⚠️ Biometrics not available on this device/simulator")
            }

        } catch let error as SupabaseError {
            self.error = error
            authState = .error(error)
            throw error
        } catch {
            debugLog("Sign-In error: \(error)")
            let errorMessage = error.localizedDescription

            // Check for email confirmation error
            if errorMessage.contains("Email not confirmed") || errorMessage.contains("email_not_confirmed") || errorMessage.contains("Email link is invalid or has expired") {
                let confirmError = SupabaseError.serverError("Email not confirmed. Please check your inbox for the confirmation link from RizzGPT and click it. If you can't find it, check your spam folder or try signing up again.")
                self.error = confirmError
                authState = .error(confirmError)
                throw confirmError
            }

            self.error = SupabaseError.serverError(error.localizedDescription)
            authState = .error(SupabaseError.serverError(error.localizedDescription))
            throw error
        }
    }
    
    private func createMockUserFromEmail(_ email: String) async {
        let mockUser = SupabaseUser(
            id: UUID(),
            email: email,
            fullName: "Test User",
            age: nil,
            datingGoals: nil,
            subscriptionStatus: "free",
            subscriptionExpiresAt: nil,
            trialEndsAt: nil,
            isTrialUsed: false,
            totalAiRequests: 0,
            dailyAiRequests: 0,
            lastRequestDate: nil,
            createdAt: Date(),
            updatedAt: Date(),
            lastSeenAt: Date(),
            preferredTone: nil,
            notificationEnabled: true,
            darkModeEnabled: false,
            onboardingCompleted: false,
            onboardingStep: 0,
            referralCode: nil,
            referredBy: nil,
            referralCount: 0
        )
        
        self.currentUser = mockUser
        authState = .authenticated
    }

    func resetPassword(email: String) async throws {
        try await client.auth.resetPasswordForEmail(email)
    }

    // MARK: - Social Authentication

    func signInWithApple(credential: ASAuthorizationAppleIDCredential) async throws {
        // Extract identity token
        guard let identityToken = credential.identityToken,
              let tokenString = String(data: identityToken, encoding: .utf8) else {
            debugLog("Failed to extract identity token from Apple credential")
            throw SupabaseError.serverError("Failed to get identity token from Apple")
        }

        do {
            let session = try await client.auth.signInWithIdToken(
                credentials: .init(
                    provider: .apple,
                    idToken: tokenString
                )
            )

            self.session = session

            // Try to fetch existing user data
            var user: SupabaseUser?

            do {
                user = try await fetchUserData(userId: session.user.id)
                debugLog("✅ Found existing user record for Apple Sign-In")
            } catch {
                debugLog("⚠️ No existing user record found for Apple Sign-In: \(error.localizedDescription)")
                user = nil
            }

            // If user doesn't exist, create the record
            if user == nil {
                debugLog("⚠️ User record not found for Apple Sign-In, creating...")

                let fullName = [credential.fullName?.givenName, credential.fullName?.familyName]
                    .compactMap { $0 }
                    .joined(separator: " ")

                do {
                    try await createUserRecord(
                        from: session.user,
                        fullName: fullName.isEmpty ? nil : fullName
                    )
                    debugLog("✅ User record created successfully for Apple Sign-In")

                    // Add a small delay to ensure database consistency
                    try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds

                    // Fetch the newly created user
                    do {
                        user = try await fetchUserData(userId: session.user.id)
                        debugLog("✅ Successfully fetched newly created Apple user")
                    } catch {
                        debugLog("❌ First attempt to fetch new Apple user failed: \(error.localizedDescription)")
                        // Try one more time
                        try await Task.sleep(nanoseconds: 500_000_000)
                        user = try await fetchUserData(userId: session.user.id)
                        debugLog("✅ Successfully fetched Apple user on retry")
                    }
                } catch {
                    let errorMessage = error.localizedDescription
                    debugLog("❌ Error creating Apple user record: \(errorMessage)")

                    // Handle duplicate key error - user already exists
                    if errorMessage.contains("duplicate") || errorMessage.contains("unique constraint") {
                        debugLog("⚠️ Apple user already exists (duplicate key), fetching existing record...")
                        try await Task.sleep(nanoseconds: 500_000_000)
                        user = try? await fetchUserData(userId: session.user.id)
                    } else {
                        // Some other error occurred, rethrow it
                        throw error
                    }
                }
            }

            // Ensure we have a user before proceeding
            guard let finalUser = user else {
                debugLog("❌ CRITICAL: Still no user data after all attempts for Apple Sign-In")
                debugLog("📧 Email: \(session.user.email ?? "unknown")")
                debugLog("🆔 User ID: \(session.user.id)")
                throw SupabaseError.serverError("Failed to load user data after Apple Sign-In. Please try again.")
            }
            
            self.currentUser = finalUser
            authState = .authenticated
            debugLog("✅ Apple Sign-In successful for: \(finalUser.email)")

            // Sync with RevenueCat
            Purchases.shared.logIn(session.user.id.uuidString) { _, _, _ in }

        } catch {
            debugLog("Apple Sign-In error: \(error)")
            authState = .error(SupabaseError.serverError(error.localizedDescription))
            throw error
        }
    }
    
    private func createMockUserFromAppleCredential(_ credential: ASAuthorizationAppleIDCredential) async {
        let fullName = [credential.fullName?.givenName, credential.fullName?.familyName]
            .compactMap { $0 }
            .joined(separator: " ")
        
        let mockUser = SupabaseUser(
            id: UUID(),
            email: credential.email ?? "apple.user@example.com",
            fullName: fullName.isEmpty ? "Apple User" : fullName,
            age: nil,
            datingGoals: nil,
            subscriptionStatus: "free",
            subscriptionExpiresAt: nil,
            trialEndsAt: nil,
            isTrialUsed: false,
            totalAiRequests: 0,
            dailyAiRequests: 0,
            lastRequestDate: nil,
            createdAt: Date(),
            updatedAt: Date(),
            lastSeenAt: Date(),
            preferredTone: nil,
            notificationEnabled: true,
            darkModeEnabled: false,
            onboardingCompleted: false,
            onboardingStep: 0,
            referralCode: nil,
            referredBy: nil,
            referralCount: 0
        )
        
        self.currentUser = mockUser
        authState = .authenticated
    }

    func signInWithGoogle() async throws {
        debugLog("🔑 Starting Google Sign-In via Supabase OAuth")

        do {
            // Use Supabase's OAuth flow for Google
            // This will open Safari for authentication, then deep link back to app
            let session = try await client.auth.signInWithOAuth(
                provider: .google,
                redirectTo: URL(string: "paukuntong.rizzgpt://auth/callback")
            )

            debugLog("✅ Google OAuth session received")

            try await processOAuthSession(session)

        } catch {
            debugLog("❌ Google Sign-In error: \(error.localizedDescription)")
            throw SupabaseError.serverError("Failed to initiate Google sign-in. Please try again.")
        }
    }

    func handleOAuthCallback(accessToken: String, refreshToken: String) async throws {
        debugLog("🔑 Handling OAuth callback with tokens")

        do {
            // Set the session using the OAuth tokens
            let session = try await client.auth.setSession(
                accessToken: accessToken,
                refreshToken: refreshToken
            )

            try await processOAuthSession(session)

        } catch {
            debugLog("❌ OAuth callback error: \(error.localizedDescription)")
            let supabaseError = SupabaseError.serverError("Failed to complete OAuth sign-in")
            self.error = supabaseError
            authState = .error(supabaseError)
            throw error
        }
    }

    private func processOAuthSession(_ session: Session) async throws {
        self.session = session
        debugLog("✅ Session stored from OAuth response")

        // Fetch or create user data
        do {
            if let user = try await fetchUserData(userId: session.user.id) {
                self.currentUser = user
                authState = .authenticated
                debugLog("✅ User found in database")

                // Sync with RevenueCat
                Purchases.shared.logIn(session.user.id.uuidString) { _, _, _ in }

                await updateLastSeen()
                return
            }

            debugLog("⚠️ User not found in database, creating...")
            try await createUserRecord(from: session.user, fullName: nil)

            if let createdUser = try await fetchUserData(userId: session.user.id) {
                self.currentUser = createdUser
                authState = .authenticated
                await updateLastSeen()
                debugLog("✅ User record created and fetched")
                return
            }

            throw SupabaseError.serverError("Failed to load user profile after sign-in.")

        } catch {
            let errorMessage = error.localizedDescription

            // Handle duplicate key error gracefully
            if errorMessage.contains("duplicate") || errorMessage.contains("unique constraint") {
                debugLog("⚠️ User already exists (duplicate key), fetching existing record...")
                if let user = try await fetchUserData(userId: session.user.id) {
                    self.currentUser = user
                    authState = .authenticated
                    await updateLastSeen()
                    return
                }
            }

            let supabaseError = SupabaseError.serverError("Failed to fetch user data: \(error.localizedDescription)")
            self.error = supabaseError
            authState = .error(supabaseError)
            throw supabaseError
        }
    }

    // MARK: - Biometric Authentication

    func canUseBiometrics() async -> Bool {
        var error: NSError?
        return biometricContext.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }

    func signInWithBiometrics() async throws {
        guard await canUseBiometrics() else {
            throw SupabaseError.serverError("Biometric authentication not available")
        }

        // Check if credentials are saved
        guard let credentials = getBiometricCredentials() else {
            throw SupabaseError.serverError("No saved credentials")
        }

        // Request biometric authentication
        do {
            try await biometricContext.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: "Sign in to RizzGPT"
            )

            // Biometric auth succeeded, sign in with saved credentials
            try await signIn(email: credentials.email, password: credentials.password)

        } catch {
            throw SupabaseError.serverError("Biometric authentication failed")
        }
    }

    private func saveBiometricCredentials(email: String, password: String) {
        let credentials = ["email": email, "password": password]
        if let data = try? JSONEncoder().encode(credentials) {
            KeychainHelper.save(key: "biometric_credentials", data: data)
        }
    }

    func getBiometricCredentials() -> (email: String, password: String)? {
        guard let data = KeychainHelper.load(key: "biometric_credentials"),
              let credentials = try? JSONDecoder().decode([String: String].self, from: data),
              let email = credentials["email"],
              let password = credentials["password"] else {
            return nil
        }
        return (email, password)
    }

    func clearBiometricCredentials() {
        KeychainHelper.delete(key: "biometric_credentials")
    }

    func authenticateWithBiometrics() async throws {
        let context = biometricContext
        var error: NSError?

        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            throw SupabaseError.serverError("Biometric authentication not available")
        }

        let reason = "Authenticate to enable Face ID sign in"
        let success = try await context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason)

        if !success {
            throw SupabaseError.serverError("Biometric authentication failed")
        }
    }

    // MARK: - User Data Management

    private func fetchUserData(userId: UUID) async throws -> SupabaseUser? {
        debugLog("🔍 Fetching user data for ID: \(userId)")

        do {
            let response: [SupabaseUser] = try await client
                .from("users")
                .select()
                .eq("id", value: userId.uuidString)
                .execute()
                .value

            if let user = response.first {
                debugLog("✅ Successfully fetched user data for: \(user.email)")
                return user
            } else {
                debugLog("ℹ️ No user data found for ID: \(userId)")
                return nil
            }
        } catch {
            debugLog("❌ Failed to fetch user data. Error: \(error)")
            debugLog("❌ Error type: \(type(of: error))")
            debugLog("❌ Error description: \(error.localizedDescription)")
            throw error
        }
    }

    private func fetchUserByEmail(email: String) async throws -> SupabaseUser? {
        debugLog("🔍 Fetching user data by email: \(email)")

        do {
            let response: [SupabaseUser] = try await client
                .from("users")
                .select()
                .eq("email", value: email)
                .execute()
                .value

            if let user = response.first {
                debugLog("✅ Found user with email \(email), ID: \(user.id)")
                return user
            } else {
                debugLog("ℹ️ No user data found for email: \(email)")
                return nil
            }
        } catch {
            debugLog("❌ Failed to fetch user by email. Error: \(error)")
            throw error
        }
    }

    private func syncUserIdByEmail(email: String, newUserId: UUID) async throws -> Bool {
        debugLog("🔄 Calling database function to sync user ID for email: \(email)")

        do {
            // Call the database function that bypasses RLS
            let response = try await client
                .rpc("sync_user_id_by_email", params: [
                    "user_email": email,
                    "new_user_id": newUserId.uuidString
                ])
                .execute()

            debugLog("📥 Sync function response: \(String(data: response.data, encoding: .utf8) ?? "nil")")

            // Parse the JSON response
            if let json = try JSONSerialization.jsonObject(with: response.data) as? [String: Any],
               let success = json["success"] as? Bool {
                if success {
                    debugLog("✅ Database function successfully synced user ID")
                    return true
                } else {
                    let message = json["message"] as? String ?? "Unknown error"
                    debugLog("⚠️ Database function returned success=false: \(message)")
                    return false
                }
            }

            debugLog("⚠️ Unexpected response format from database function")
            return false
        } catch {
            debugLog("❌ Failed to call sync function. Error: \(error)")
            throw error
        }
    }

    private func updateUserIdInDatabase(oldId: String, newId: String) async throws {
        debugLog("🔄 Syncing user ID from \(oldId) to \(newId)")

        do {
            // First, fetch the existing user data
            let response: [SupabaseUser] = try await client
                .from("users")
                .select()
                .eq("id", value: oldId)
                .execute()
                .value

            guard let existingUser = response.first else {
                debugLog("❌ No existing user found with old ID")
                throw SupabaseError.serverError("User not found")
            }

            // Delete the old record
            try await client
                .from("users")
                .delete()
                .eq("id", value: oldId)
                .execute()

            debugLog("✅ Deleted old user record")

            // Create new record with correct ID but same data
            let newUser = UserInsert(
                id: newId,
                email: existingUser.email,
                fullName: existingUser.fullName ?? "User",
                subscriptionStatus: existingUser.subscriptionStatus,
                isTrialUsed: existingUser.isTrialUsed,
                totalAiRequests: existingUser.totalAiRequests,
                dailyAiRequests: existingUser.dailyAiRequests,
                notificationEnabled: existingUser.notificationEnabled,
                darkModeEnabled: existingUser.darkModeEnabled,
                onboardingCompleted: existingUser.onboardingCompleted,
                onboardingStep: existingUser.onboardingStep,
                referralCode: existingUser.referralCode ?? generateReferralCode(),
                referralCount: existingUser.referralCount
            )

            try await client
                .from("users")
                .insert(newUser)
                .execute()

            debugLog("✅ Successfully synced user ID to match auth.users")
        } catch {
            debugLog("❌ Failed to sync user ID. Error: \(error)")
            throw error
        }
    }

    private func createUserRecord(from authUser: User, fullName: String? = nil) async throws {
        debugLog("📝 Creating user record for ID: \(authUser.id)")
        debugLog("📧 Email: \(authUser.email ?? "nil")")
        debugLog("👤 Full Name: \(fullName ?? "nil")")
        
        let referralCode = generateReferralCode()

        let newUser = UserInsert(
            id: authUser.id.uuidString,
            email: authUser.email ?? "",
            fullName: fullName ?? "",
            subscriptionStatus: "free",
            isTrialUsed: false,
            totalAiRequests: 0,
            dailyAiRequests: 0,
            notificationEnabled: true,
            darkModeEnabled: false,
            onboardingCompleted: false,
            onboardingStep: 0,
            referralCode: referralCode,
            referralCount: 0
        )

        do {
            debugLog("🔄 Attempting to insert user into database...")
            try await client
                .from("users")
                .insert(newUser)
                .execute()
            debugLog("✅ User record inserted successfully")
        } catch {
            debugLog("❌ Failed to insert user record")
            debugLog("❌ Error: \(error)")
            debugLog("❌ Error type: \(type(of: error))")
            debugLog("❌ Localized description: \(error.localizedDescription)")
            throw error
        }

        // Also create empty profile
        do {
            debugLog("🔄 Attempting to insert profile...")
            let profile = ProfileInsert(
                userId: authUser.id.uuidString,
                photoCount: 0,
                viewsCount: 0,
                optimizationCount: 0
            )

            try await client
                .from("profiles")
                .insert(profile)
                .execute()
            debugLog("✅ Profile record inserted successfully")
        } catch {
            debugLog("❌ Failed to insert profile record")
            debugLog("❌ Error: \(error)")
            // Don't throw here - profile is optional, user record is more important
        }
    }

    func updateUserProfile(updates: [String: Any]) async throws {
        // TODO: Convert to proper Codable type when needed
        // This method is not currently used, will be implemented with proper types later
        throw SupabaseError.serverError("updateUserProfile needs Codable implementation")
    }

    private func updateLastSeen() async {
        guard let userId = currentUser?.id else { return }

        _ = try? await client
            .from("users")
            .update(["last_seen_at": ISO8601DateFormatter().string(from: Date())])
            .eq("id", value: userId.uuidString)
            .execute()
    }

    func completeOnboarding() async throws {
        try await updateUserProfile(updates: [
            "onboarding_completed": true,
            "onboarding_step": 5
        ])
    }

    // MARK: - Subscription Status

    func checkSubscriptionStatus() -> Bool {
        // First check StoreKit for active Apple subscriptions (includes promo codes!)
        if StoreManager.shared.isPremium {
            return true
        }
        
        // Then check Supabase database for subscription status
        guard let user = currentUser else { return false }

        // Check if user has active subscription in database
        let isPremium = ["premium_monthly", "premium_yearly", "lifetime"].contains(user.subscriptionStatus)

        // Check if subscription hasn't expired
        if let expiresAt = user.subscriptionExpiresAt {
            return isPremium && expiresAt > Date()
        }

        // Lifetime subscriptions never expire
        return isPremium && user.subscriptionStatus == "lifetime"
    }

    func isTrialActive() -> Bool {
        guard let user = currentUser else { return false }

        if let trialEndsAt = user.trialEndsAt {
            return trialEndsAt > Date()
        }

        return false
    }

    func canMakeAIRequest() async -> Bool {
        guard let user = currentUser else { return false }

        // Premium users have unlimited requests
        if checkSubscriptionStatus() || isTrialActive() {
            return true
        }

        // Free users: check daily limit
        let today = Calendar.current.startOfDay(for: Date())
        let lastRequestDate = user.lastRequestDate ?? Date.distantPast

        // Reset counter if it's a new day
        if !Calendar.current.isDate(lastRequestDate, inSameDayAs: today) {
            return true
        }

        // Check if under limit (3 per day for free users)
        return user.dailyAiRequests < 3
    }

    func trackAIRequest() async throws {
        guard let user = currentUser else { return }

        // Premium users don't need tracking
        if checkSubscriptionStatus() || isTrialActive() {
            return
        }

        let today = Calendar.current.startOfDay(for: Date())
        let lastRequestDate = user.lastRequestDate ?? Date.distantPast

        var newDailyCount = user.dailyAiRequests
        let newTotalCount = user.totalAiRequests + 1

        // Reset counter if it's a new day
        if !Calendar.current.isDate(lastRequestDate, inSameDayAs: today) {
            newDailyCount = 1
        } else {
            newDailyCount += 1
        }

        // Create Encodable update struct
        struct RequestUpdate: Encodable {
            let dailyAiRequests: Int
            let totalAiRequests: Int
            let lastRequestDate: String

            enum CodingKeys: String, CodingKey {
                case dailyAiRequests = "daily_ai_requests"
                case totalAiRequests = "total_ai_requests"
                case lastRequestDate = "last_request_date"
            }
        }

        let updateData = RequestUpdate(
            dailyAiRequests: newDailyCount,
            totalAiRequests: newTotalCount,
            lastRequestDate: ISO8601DateFormatter().string(from: Date())
        )

        try await client
            .from("users")
            .update(updateData)
            .eq("id", value: user.id.uuidString)
            .execute()

        // Update local user object
        var updatedUser = user
        updatedUser.dailyAiRequests = newDailyCount
        updatedUser.totalAiRequests = newTotalCount
        updatedUser.lastRequestDate = Date()
        self.currentUser = updatedUser
    }

    // MARK: - Helpers

    private func generateReferralCode() -> String {
        let letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        return String((0..<8).map { _ in letters.randomElement()! })
    }

    // MARK: - Referral Code Handling

    private func applyPendingReferralCode() async {
        // Check if there's a pending referral code
        guard let referralCode = UserDefaults.standard.string(forKey: "pendingReferralCode") else {
            debugLog("ℹ️ No pending referral code found")
            return
        }

        debugLog("🎁 Applying pending referral code: \(referralCode)")

        do {
            // Track the referral
            try await DatabaseService.shared.trackReferral(code: referralCode, source: "app_share")

            // Track analytics event
            await AnalyticsService.shared.track(.referralCodeApplied, category: .viralLoop, properties: [
                "code": referralCode,
                "source": "app_share"
            ])

            // Clear pending code
            UserDefaults.standard.removeObject(forKey: "pendingReferralCode")
            UserDefaults.standard.removeObject(forKey: "referralCodeReceivedAt")

            debugLog("✅ Referral code applied successfully")

            // Show success notification
            await MainActor.run {
                NotificationCenter.default.post(name: .showReferralSuccess, object: nil)
            }
        } catch {
            debugLog("⚠️ Failed to apply referral code: \(error.localizedDescription)")
            // Don't throw - we don't want signup to fail if referral tracking fails
            // The code will remain in UserDefaults for retry later
        }
    }
}

// MARK: - Keychain Helper

class KeychainHelper {
    static func save(key: String, data: Data) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]

        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }

    static func load(key: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true
        ]

        var result: AnyObject?
        SecItemCopyMatching(query as CFDictionary, &result)
        return result as? Data
    }

    static func delete(key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]

        SecItemDelete(query as CFDictionary)
    }
}
