//
//  AnalyticsService.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 11/13/25.
//

import Foundation
import Supabase
import UIKit
import Combine

// MARK: - Analytics Event Categories

enum AnalyticsCategory: String {
    case userAction = "user_action"
    case viralLoop = "viral_loop"
    case revenue = "revenue"
    case featureUsage = "feature_usage"
    case success = "success_tracking"
    case onboarding = "onboarding"
}

// MARK: - Analytics Events

enum AnalyticsEvent: String {
    // User Actions
    case appLaunched = "app_launched"
    case appBackgrounded = "app_backgrounded"
    case screenViewed = "screen_viewed"

    // Onboarding
    case onboardingStarted = "onboarding_started"
    case onboardingCompleted = "onboarding_completed"
    case signupStarted = "signup_started"
    case signupCompleted = "signup_completed"
    case loginCompleted = "login_completed"

    // Feature Usage
    case aiRequestStarted = "ai_request_started"
    case aiRequestCompleted = "ai_request_completed"
    case conversationStarterGenerated = "conversation_starter_generated"
    case profileReviewRequested = "profile_review_requested"
    case datingStrategyViewed = "dating_strategy_viewed"

    // Success Tracking
    case baselineSetupStarted = "baseline_setup_started"
    case baselineSetupCompleted = "baseline_setup_completed"
    case metricsUpdated = "metrics_updated"
    case milestoneReached = "milestone_reached"
    case testimonialPromptShown = "testimonial_prompt_shown"
    case testimonialSubmitted = "testimonial_submitted"

    // Viral Loop
    case referralLinkCopied = "referral_link_copied"
    case referralLinkShared = "referral_link_shared"
    case successCardShared = "success_card_shared"
    case referralCodeReceived = "referral_code_received"
    case referralCodeApplied = "referral_code_applied"
    case deepLinkOpened = "deep_link_opened"

    // Revenue
    case paywallViewed = "paywall_viewed"
    case subscriptionStarted = "subscription_started"
    case subscriptionCompleted = "subscription_completed"
    case subscriptionCancelled = "subscription_cancelled"
    case purchaseRestored = "purchase_restored"
}

// MARK: - Analytics Service

@MainActor
class AnalyticsService: ObservableObject {
    static let shared = AnalyticsService()

    @Published var isInitialized = true

    private let client: SupabaseClient
    private var authService: AuthService { AuthService.shared }
    private var sessionId: String
    private var sessionStartTime: Date

    // Device info (collected once)
    private let platform = "ios"
    private let appVersion: String
    private let osVersion: String
    private let deviceModel: String

    private init() {
        // Get Supabase client directly from SupabaseConfig
        self.client = SupabaseConfig.client

        // Generate session ID
        self.sessionId = UUID().uuidString
        self.sessionStartTime = Date()

        // Collect device info
        self.appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        self.osVersion = UIDevice.current.systemVersion
        self.deviceModel = Self.getDeviceModel()

        debugLog("📊 AnalyticsService initialized - Session: \(sessionId)")
    }

    // MARK: - Session Management

    func startNewSession() {
        sessionId = UUID().uuidString
        sessionStartTime = Date()
        debugLog("📊 New session started: \(sessionId)")

        // Track app launch
        Task {
            await track(.appLaunched, category: .userAction)
        }
    }

    func endSession() async {
        let duration = Int(Date().timeIntervalSince(sessionStartTime))

        do {
            try await client
                .from("user_sessions")
                .update([
                    "ended_at": ISO8601DateFormatter().string(from: Date()),
                    "duration_seconds": "\(duration)"
                ])
                .eq("session_id", value: sessionId)
                .execute()

            debugLog("📊 Session ended: \(duration)s")
        } catch {
            debugLog("⚠️ Failed to end session: \(error)")
        }

        await track(.appBackgrounded, category: .userAction)
    }

    // MARK: - Event Tracking

    /// Track an analytics event
    func track(
        _ event: AnalyticsEvent,
        category: AnalyticsCategory,
        properties: [String: Any] = [:]
    ) async {
        guard let userId = authService.currentUser?.id else {
            // If no user, still track but without user_id (for pre-signup events)
            await trackAnonymousEvent(event, category: category, properties: properties)
            return
        }

        var eventProperties = properties
        eventProperties["session_id"] = sessionId
        eventProperties["timestamp"] = ISO8601DateFormatter().string(from: Date())

        do {
            let jsonData = try JSONSerialization.data(withJSONObject: eventProperties)
            let jsonString = String(data: jsonData, encoding: .utf8) ?? "{}"

            try await client
                .rpc("track_event", params: [
                    "p_user_id": userId.uuidString,
                    "p_event_name": event.rawValue,
                    "p_event_category": category.rawValue,
                    "p_properties": jsonString,
                    "p_session_id": sessionId,
                    "p_platform": platform
                ])
                .execute()

            debugLog("📊 Event tracked: \(event.rawValue)")
        } catch {
            debugLog("⚠️ Failed to track event \(event.rawValue): \(error)")
        }
    }

    /// Track event without user (for pre-signup tracking)
    private func trackAnonymousEvent(
        _ event: AnalyticsEvent,
        category: AnalyticsCategory,
        properties: [String: Any]
    ) async {
        // Store in UserDefaults for later attribution
        var anonymousEvents = UserDefaults.standard.array(forKey: "anonymousEvents") as? [[String: Any]] ?? []
        anonymousEvents.append([
            "event": event.rawValue,
            "category": category.rawValue,
            "properties": properties,
            "timestamp": ISO8601DateFormatter().string(from: Date())
        ])
        UserDefaults.standard.set(anonymousEvents, forKey: "anonymousEvents")
    }

    /// Flush anonymous events after signup
    func flushAnonymousEvents() async {
        guard let userId = authService.currentUser?.id else { return }
        guard let anonymousEvents = UserDefaults.standard.array(forKey: "anonymousEvents") as? [[String: Any]] else { return }

        debugLog("📊 Flushing \(anonymousEvents.count) anonymous events")

        for eventData in anonymousEvents {
            if let eventName = eventData["event"] as? String,
               let categoryName = eventData["category"] as? String,
               let properties = eventData["properties"] as? [String: Any] {

                do {
                    let jsonData = try JSONSerialization.data(withJSONObject: properties)
                    let jsonString = String(data: jsonData, encoding: .utf8) ?? "{}"

                    try await client
                        .rpc("track_event", params: [
                            "p_user_id": userId.uuidString,
                            "p_event_name": eventName,
                            "p_event_category": categoryName,
                            "p_properties": jsonString,
                            "p_session_id": sessionId,
                            "p_platform": platform
                        ])
                        .execute()
                } catch {
                    debugLog("⚠️ Failed to flush event: \(error)")
                }
            }
        }

        // Clear anonymous events
        UserDefaults.standard.removeObject(forKey: "anonymousEvents")
        debugLog("✅ Anonymous events flushed")
    }

    // MARK: - Convenience Methods

    func trackScreen(_ screenName: String) async {
        await track(.screenViewed, category: .userAction, properties: ["screen_name": screenName])
    }

    func trackAIRequest(feature: String, success: Bool, responseTime: TimeInterval, properties: [String: Any] = [:]) async {
        var allProperties = properties
        allProperties["feature"] = feature
        allProperties["success"] = success
        allProperties["response_time_ms"] = Int(responseTime * 1000)

        await track(.aiRequestCompleted, category: .featureUsage, properties: allProperties)
    }

    func trackMilestone(type: String, value: Int) async {
        await track(.milestoneReached, category: .success, properties: [
            "milestone_type": type,
            "value": value
        ])
    }

    func trackReferralAction(action: String, code: String? = nil) async {
        var properties: [String: Any] = ["action": action]
        if let code = code {
            properties["referral_code"] = code
        }
        await track(.referralLinkShared, category: .viralLoop, properties: properties)
    }

    func trackDeepLink(url: String, source: String) async {
        await track(.deepLinkOpened, category: .viralLoop, properties: [
            "url": url,
            "source": source
        ])
    }

    func trackPaywall(source: String) async {
        await track(.paywallViewed, category: .revenue, properties: [
            "source": source
        ])
    }

    func trackSubscription(action: String, plan: String, price: Double) async {
        let event: AnalyticsEvent = action == "started" ? .subscriptionStarted :
                                     action == "completed" ? .subscriptionCompleted :
                                     .subscriptionCancelled

        await track(event, category: .revenue, properties: [
            "plan": plan,
            "price": price
        ])
    }

    // MARK: - Funnel Tracking

    func trackFunnelStep(funnel: String, step: String, order: Int, metadata: [String: Any] = [:]) async {
        guard let userId = authService.currentUser?.id else { return }

        do {
            let jsonData = try JSONSerialization.data(withJSONObject: metadata)
            let jsonString = String(data: jsonData, encoding: .utf8) ?? "{}"

            try await client
                .from("funnel_steps")
                .insert([
                    "user_id": userId.uuidString,
                    "funnel_name": funnel,
                    "step_name": step,
                    "step_order": "\(order)",
                    "properties": jsonString
                ])
                .execute()

            debugLog("📊 Funnel step tracked: \(funnel) - \(step)")
        } catch {
            debugLog("⚠️ Failed to track funnel step: \(error)")
        }
    }

    // MARK: - User Properties

    func setUserProperty(key: String, value: Any) async {
        guard let userId = authService.currentUser?.id else { return }

        // Update user cohort or create custom user properties table
        // For now, we'll track this as an event
        await track(.screenViewed, category: .userAction, properties: [
            "user_property_update": true,
            "property_key": key,
            "property_value": "\(value)"
        ])
    }

    // MARK: - Beta Feedback

    func submitFeedback(
        type: String,
        title: String,
        description: String,
        priority: String = "medium",
        screenName: String? = nil
    ) async throws {
        guard let userId = authService.currentUser?.id else {
            throw NSError(domain: "AnalyticsService", code: 401, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }

        try await client
            .from("beta_feedback")
            .insert([
                "user_id": userId.uuidString,
                "feedback_type": type,
                "priority": priority,
                "title": title,
                "description": description,
                "screen_name": screenName ?? "",
                "app_version": appVersion,
                "os_version": osVersion,
                "device_model": deviceModel
            ])
            .execute()

        debugLog("✅ Feedback submitted: \(title)")
    }

    // MARK: - Helpers

    private static func getDeviceModel() -> String {
        var systemInfo = utsname()
        uname(&systemInfo)
        let machineMirror = Mirror(reflecting: systemInfo.machine)
        let identifier = machineMirror.children.reduce("") { identifier, element in
            guard let value = element.value as? Int8, value != 0 else { return identifier }
            return identifier + String(UnicodeScalar(UInt8(value)))
        }
        return identifier
    }

    // MARK: - Get Analytics Summary

    func getUserAnalyticsSummary() async throws -> UserAnalyticsSummary {
        guard let userId = authService.currentUser?.id else {
            throw NSError(domain: "AnalyticsService", code: 401, userInfo: [NSLocalizedDescriptionKey: "User not authenticated"])
        }

        let response: String = try await client
            .rpc("get_user_analytics_summary", params: ["p_user_id": userId.uuidString])
            .execute()
            .value

        guard let jsonData = response.data(using: .utf8) else {
            throw NSError(domain: "AnalyticsService", code: 500, userInfo: [NSLocalizedDescriptionKey: "Invalid response"])
        }

        let summary = try JSONDecoder().decode(UserAnalyticsSummary.self, from: jsonData)

        return summary
    }
}

// MARK: - Models

struct UserAnalyticsSummary: Codable {
    let totalEvents: Int
    let totalSessions: Int
    let avgSessionDuration: Double?
    let daysActive: Int
    let favoriteFeatures: [FeatureUsage]?

    enum CodingKeys: String, CodingKey {
        case totalEvents = "total_events"
        case totalSessions = "total_sessions"
        case avgSessionDuration = "avg_session_duration"
        case daysActive = "days_active"
        case favoriteFeatures = "favorite_features"
    }
}

struct FeatureUsage: Codable {
    let eventName: String
    let usageCount: Int

    enum CodingKeys: String, CodingKey {
        case eventName = "event_name"
        case usageCount = "usage_count"
    }
}

// MARK: - Debug Logging

private func debugLog(_ message: String) {
    #if DEBUG
    print(message)
    #endif
}
