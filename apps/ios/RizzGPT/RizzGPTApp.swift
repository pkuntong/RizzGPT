//
//  RizzGPTApp.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/12/25.
//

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
                    handleDeepLink(url)
                }
        }
    }

    // Handle deep links (email confirmation, password reset, OAuth callbacks)
    private func handleDeepLink(_ url: URL) {
        debugLog("🔗 Deep link received: \(url.absoluteString)")

        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: true) else {
            debugLog("❌ Failed to parse URL components")
            return
        }

        let queryItems = components.queryItems ?? []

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

                    if let accessToken = queryItems.first(where: { $0.name == "access_token" })?.value {
                        // User clicked password reset link, handle token
                        debugLog("✅ Access token found for password reset")
                        // TODO: Navigate to password reset screen with token
                    }
                }
            }
        }
    }
}
