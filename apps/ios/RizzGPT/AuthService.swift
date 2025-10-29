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
        }
    }

    // MARK: - Session Management

    func checkCurrentSession() async {
        do {
            authState = .loading

            // Try to restore session from storage
            let session = try await client.auth.session

            self.session = session

            // Fetch user data from database
            if let user = try await fetchUserData(userId: session.user.id) {
                self.currentUser = user
                authState = .authenticated

                // Update last seen timestamp
                await updateLastSeen()
            } else {
                // Session exists but no user record - create one
                try await createUserRecord(from: session.user)
                await checkCurrentSession() // Retry
            }

        } catch {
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

        // Clear biometric credentials
        clearBiometricCredentials()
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

    func signUp(email: String, password: String, fullName: String) async throws {
        // Validate inputs before attempting signup
        let emailValidation = validateEmail(email)
        if case .invalid(let message) = emailValidation {
            throw SupabaseError.serverError(message)
        }

        let passwordValidation = validatePassword(password)
        if case .invalid(let message) = passwordValidation {
            throw SupabaseError.serverError(message)
        }

        let nameValidation = validateFullName(fullName)
        if case .invalid(let message) = nameValidation {
            throw SupabaseError.serverError(message)
        }

        // For testing purposes, always use mock authentication
        print("⚠️ Using mock authentication for Sign Up (testing mode)")
        await createMockUserFromSignUp(email: email, fullName: fullName)
        return

        // Original Supabase code (commented out for testing)
        /*
        do {
            let response = try await client.auth.signUp(
                email: email,
                password: password,
                data: [
                    "full_name": .string(fullName)
                ]
            )

            guard let session = response.session else {
                throw SupabaseError.serverError("Email confirmation required")
            }

            self.session = session

            // Create user record in database
            try await createUserRecord(from: session.user, fullName: fullName)

            // Fetch the created user
            if let user = try await fetchUserData(userId: session.user.id) {
                self.currentUser = user
                authState = .authenticated
            }

        } catch let error as SupabaseError {
            print("Sign-Up Supabase error: \(error)")
            
            // Fallback: Create a mock user for testing purposes
            print("⚠️ Supabase unavailable, creating mock user for email sign-up")
            await createMockUserFromSignUp(email: email, fullName: fullName)
            
        } catch {
            print("Sign-Up general error: \(error)")
            
            // Fallback: Create a mock user for testing purposes
            print("⚠️ Authentication service unavailable, creating mock user for email sign-up")
            await createMockUserFromSignUp(email: email, fullName: fullName)
        }
        */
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

        // For testing purposes, always use mock authentication
        print("⚠️ Using mock authentication for Sign In (testing mode)")
        await createMockUserFromEmail(email)
        return

        // Original Supabase code (commented out for testing)
        /*
        do {
            let session = try await client.auth.signIn(
                email: email,
                password: password
            )

            self.session = session

            // Fetch user data
            if let user = try await fetchUserData(userId: session.user.id) {
                self.currentUser = user
                authState = .authenticated

                // Update last seen
                await updateLastSeen()

                // Save credentials for biometric auth if enabled
                if await canUseBiometrics() {
                    saveBiometricCredentials(email: email, password: password)
                }
            }

        } catch let error as SupabaseError {
            self.error = error
            authState = .error(error)
            throw error
        } catch {
            print("Sign-In Supabase error: \(error)")
            
            // Fallback: Create a mock user for testing purposes
            print("⚠️ Supabase unavailable, creating mock user for email sign-in")
            await createMockUserFromEmail(email)
        }
        */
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
        // For testing purposes, always use mock authentication
        print("⚠️ Using mock authentication for Apple Sign-In (testing mode)")
        await createMockUserFromAppleCredential(credential)
        return

        // Original Supabase code (commented out for testing)
        /*
        // Extract identity token
        guard let identityToken = credential.identityToken,
              let tokenString = String(data: identityToken, encoding: .utf8) else {
            print("Failed to extract identity token from Apple credential")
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

            // Check if user exists in database
            if let user = try await fetchUserData(userId: session.user.id) {
                self.currentUser = user
                authState = .authenticated
            } else {
                // Create user record for new Apple sign-in
                let fullName = [credential.fullName?.givenName, credential.fullName?.familyName]
                    .compactMap { $0 }
                    .joined(separator: " ")

                try await createUserRecord(
                    from: session.user,
                    fullName: fullName.isEmpty ? nil : fullName
                )

                await checkCurrentSession()
            }

        } catch {
            print("Apple Sign-In Supabase error: \(error)")
            
            // Fallback: Create a mock user for testing purposes
            print("⚠️ Supabase unavailable, creating mock user for Apple Sign-In")
            await createMockUserFromAppleCredential(credential)
        }
        */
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
        // Google Sign-In implementation
        // You'll need to add Google Sign-In SDK
        throw SupabaseError.serverError("Google Sign-In not yet implemented")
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

    private func getBiometricCredentials() -> (email: String, password: String)? {
        guard let data = KeychainHelper.load(key: "biometric_credentials"),
              let credentials = try? JSONDecoder().decode([String: String].self, from: data),
              let email = credentials["email"],
              let password = credentials["password"] else {
            return nil
        }
        return (email, password)
    }

    private func clearBiometricCredentials() {
        KeychainHelper.delete(key: "biometric_credentials")
    }

    // MARK: - User Data Management

    private func fetchUserData(userId: UUID) async throws -> SupabaseUser? {
        print("🔍 DEBUG: Fetching user data for ID: \(userId)")

        do {
            let response: SupabaseUser = try await client
                .from("users")
                .select()
                .eq("id", value: userId.uuidString)
                .single()
                .execute()
                .value

            print("✅ DEBUG: Successfully fetched user data for: \(response.email)")
            return response
        } catch {
            print("❌ DEBUG: Failed to fetch user data. Error: \(error)")
            print("❌ DEBUG: Error type: \(type(of: error))")
            print("❌ DEBUG: Error description: \(error.localizedDescription)")
            throw error
        }
    }

    private func createUserRecord(from authUser: User, fullName: String? = nil) async throws {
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

        try await client
            .from("users")
            .insert(newUser)
            .execute()

        // Also create empty profile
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
    }

    func updateUserProfile(updates: [String: Any]) async throws {
        // TODO: Convert to proper Codable type when needed
        // This method is not currently used, will be implemented with proper types later
        throw SupabaseError.serverError("updateUserProfile needs Codable implementation")
    }

    private func updateLastSeen() async {
        guard let userId = currentUser?.id else { return }

        try? await client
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
        guard let user = currentUser else { return false }

        // Check if user has active subscription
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

    // MARK: - Helpers

    private func generateReferralCode() -> String {
        let letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        return String((0..<8).map { _ in letters.randomElement()! })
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
