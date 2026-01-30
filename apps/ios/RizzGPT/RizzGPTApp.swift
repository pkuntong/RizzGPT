//
//  RizzGPTApp.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/12/25.
//

import SwiftUI
import RevenueCat


@main
struct RizzGPTApp: App {
    @StateObject private var authService = AuthService.shared
    @StateObject private var databaseService = DatabaseService.shared
    @StateObject private var realtimeService = RealtimeService.shared
    @StateObject private var analyticsService = AnalyticsService.shared
    @State private var showReferralBanner = false
    @State private var referralCodeForBanner: String?

    init() {
        // Initialize RevenueCat
        #if DEBUG
        Purchases.logLevel = .debug
        #else
        Purchases.logLevel = .warn
        #endif
        Purchases.configure(withAPIKey: Config.revenueCatAPIKey)

        // Start analytics session on app launch
        Task { @MainActor in
            AnalyticsService.shared.startNewSession()
        }
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView()
                    .environmentObject(authService)
                    .environmentObject(databaseService)
                    .environmentObject(realtimeService)
                    .environmentObject(analyticsService)
                    .onOpenURL { url in
                        handleDeepLink(url)
                    }
                    .onContinueUserActivity(NSUserActivityTypeBrowsingWeb) { userActivity in
                        guard let url = userActivity.webpageURL else { return }
                        handleDeepLink(url)
                    }

                // Referral banner overlay
                if showReferralBanner, let code = referralCodeForBanner {
                    VStack {
                        ReferralBannerView(
                            referralCode: code,
                            isPresented: $showReferralBanner
                        )
                        .transition(.move(edge: .top).combined(with: .opacity))
                        Spacer()
                    }
                    .zIndex(999)
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
                // App going to background - end session
                Task {
                    await AnalyticsService.shared.endSession()
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                // App became active - start new session
                Task {
                    await AnalyticsService.shared.startNewSession()
                }
            }
        }
    }

    // Handle deep links (email confirmation, password reset, OAuth callbacks, referrals)
    private func handleDeepLink(_ url: URL) {
        debugLog("🔗 Deep link received: \(url.absoluteString)")

        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: true) else {
            debugLog("❌ Failed to parse URL components")
            return
        }

        let queryItems = components.queryItems ?? []

        // MARK: - Custom URL Scheme (rizzgpt://)

        if url.scheme == "rizzgpt" {
            handleCustomScheme(url)
            return
        }

        // MARK: - Universal Links (https://www.rizzgpt.dev)

        if url.host == "www.rizzgpt.dev" || url.host == "rizzgpt.dev" {
            handleUniversalLink(url, queryItems: queryItems)
            // Also check for OAuth/auth callbacks on our domain
            if url.path.contains("/auth/callback") || url.path.contains("callback") {
                // Fall through to OAuth handling below
            } else {
                return
            }
        }

        // MARK: - OAuth Callback

        // Check for OAuth callback (Google, etc.)
        // Example: paukuntong.rizzgpt://auth/callback?access_token=...&refresh_token=...
        if url.path.contains("/auth/callback") || url.path.contains("callback") {
            debugLog("🔑 OAuth callback detected")

            // Check for access_token and refresh_token
            if let accessToken = queryItems.first(where: { $0.name == "access_token" })?.value,
               let refreshToken = queryItems.first(where: { $0.name == "refresh_token" })?.value {
                debugLog("✅ OAuth tokens found, completing sign-in...")

                // Set the session using the tokens from OAuth
                Task {
                    do {
                        try await authService.handleOAuthCallback(
                            accessToken: accessToken,
                            refreshToken: refreshToken
                        )
                        debugLog("✅ OAuth sign-in completed successfully")
                    } catch {
                        debugLog("❌ OAuth callback error: \(error.localizedDescription)")
                        await MainActor.run {
                            authService.error = SupabaseError.serverError("Failed to complete sign-in. Please try again.")
                        }
                    }
                }
            } else {
                debugLog("⚠️ OAuth callback missing tokens")
            }
            return
        }

        // MARK: - Supabase Email Confirmation

        // Check if this is a Supabase email confirmation link
        // Example: https://sbhjbqbdtyyybiqsoxcr.supabase.co/auth/v1/verify?token=...&type=signup
        if url.host?.contains("supabase.co") == true && url.path.contains("/auth/") {
            debugLog("✅ Supabase auth callback detected")

            // Check if it's an email confirmation
            if let type = queryItems.first(where: { $0.name == "type" })?.value {
                debugLog("📧 Auth type: \(type)")

                if type == "signup" || type == "email" {
                    // Email confirmation successful!
                    debugLog("✅ Email confirmation detected - user can now sign in")

                    // Show success message to user
                    DispatchQueue.main.async {
                        authService.error = SupabaseError.serverError("✅ Email confirmed! You can now sign in with your credentials.")
                    }
                }

                if type == "recovery" {
                    // Password reset link
                    debugLog("🔑 Password reset link detected")

                    if queryItems.first(where: { $0.name == "access_token" })?.value != nil {
                        // User clicked password reset link, handle token
                        debugLog("✅ Access token found for password reset")
                        // TODO: Navigate to password reset screen with token
                    }
                }
            }
        }
    }

    // MARK: - Custom Scheme Handler (rizzgpt://)

    private func handleCustomScheme(_ url: URL) {
        let action = url.host ?? ""

        debugLog("📱 Custom scheme action: \(action)")

        // Track deep link analytics
        Task {
            await analyticsService.trackDeepLink(url: url.absoluteString, source: "custom_scheme")
        }

        switch action {
        case "success":
            // Navigate to Success Tracker tab
            NotificationCenter.default.post(name: .navigateToTab, object: 3)

        case "referral":
            // Navigate to Profile tab (where referral view is)
            NotificationCenter.default.post(name: .navigateToTab, object: 1)

        case "profile":
            // Navigate to Profile tab
            NotificationCenter.default.post(name: .navigateToTab, object: 1)

        case "home":
            // Navigate to Chat tab
            NotificationCenter.default.post(name: .navigateToTab, object: 0)

        default:
            debugLog("⚠️ Unknown custom scheme action: \(action)")
        }
    }

    // MARK: - Universal Link Handler (https://www.rizzgpt.dev)

    private func handleUniversalLink(_ url: URL, queryItems: [URLQueryItem]) {
        debugLog("🌐 Universal link detected")

        // Track deep link analytics
        Task {
            await analyticsService.trackDeepLink(url: url.absoluteString, source: "universal_link")
        }

        // MARK: Check for referral code
        if let refCode = queryItems.first(where: { $0.name == "ref" })?.value {
            handleReferralCode(refCode)
        }

        // MARK: Check for UTM parameters (analytics)
        if let utmSource = queryItems.first(where: { $0.name == "utm_source" })?.value {
            trackCampaignSource(utmSource)
        }

        // MARK: Handle path-based navigation
        switch url.path {
        case "/referral":
            NotificationCenter.default.post(name: .navigateToTab, object: 1)

        case "/success":
            NotificationCenter.default.post(name: .navigateToTab, object: 3)

        default:
            break
        }
    }

    // MARK: - Referral Code Handler

    private func handleReferralCode(_ code: String) {
        debugLog("🎁 Referral code detected: \(code)")

        // Track referral code received
        Task {
            await analyticsService.track(.referralCodeReceived, category: .viralLoop, properties: ["code": code])
        }

        // Store code for later (after user signs up)
        UserDefaults.standard.set(code, forKey: "pendingReferralCode")
        UserDefaults.standard.set(Date(), forKey: "referralCodeReceivedAt")

        // If user is not authenticated, show referral banner
        if authService.currentUser == nil {
            DispatchQueue.main.async {
                self.referralCodeForBanner = code
                withAnimation(.spring()) {
                    self.showReferralBanner = true
                }
            }

            // Auto-hide banner after 10 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 10) {
                withAnimation(.spring()) {
                    self.showReferralBanner = false
                }
            }
        } else {
            // User is already logged in, apply referral now
            Task {
                do {
                    try await databaseService.trackReferral(code: code)
                    debugLog("✅ Referral tracked successfully")

                    // Clear pending code
                    UserDefaults.standard.removeObject(forKey: "pendingReferralCode")

                    // Show success notification
                    await MainActor.run {
                        NotificationCenter.default.post(name: .showReferralSuccess, object: nil)
                    }
                } catch {
                    debugLog("⚠️ Failed to track referral: \(error)")
                }
            }
        }
    }

    // MARK: - Campaign Attribution

    private func trackCampaignSource(_ source: String) {
        debugLog("📊 Campaign source: \(source)")

        UserDefaults.standard.set(source, forKey: "campaignSource")
        UserDefaults.standard.set(Date(), forKey: "campaignSourceReceivedAt")

        // Track campaign attribution
        Task {
            await analyticsService.track(.deepLinkOpened, category: .viralLoop, properties: [
                "utm_source": source,
                "type": "campaign_attribution"
            ])
        }
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let navigateToTab = Notification.Name("navigateToTab")
    static let showReferralSuccess = Notification.Name("showReferralSuccess")
}
