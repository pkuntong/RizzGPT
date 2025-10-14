//
//  Models.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/13/25.
//

import Foundation

// MARK: - User Models

struct SupabaseUser: Codable, Identifiable {
    let id: UUID
    let email: String
    let fullName: String?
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
    let subscriptionExpiresAt: Date?
    let trialEndsAt: Date?
    let lastRequestDate: Date?
    let lastSeenAt: Date?
    let createdAt: Date
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case email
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
        case subscriptionExpiresAt = "subscription_expires_at"
        case trialEndsAt = "trial_ends_at"
        case lastRequestDate = "last_request_date"
        case lastSeenAt = "last_seen_at"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

// MARK: - Error Types

enum SupabaseError: LocalizedError {
    case networkError(Error)
    case serverError(String)
    case notAuthenticated
    case invalidResponse
    
    var errorDescription: String? {
        switch self {
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .serverError(let message):
            return "Server error: \(message)"
        case .notAuthenticated:
            return "Not authenticated"
        case .invalidResponse:
            return "Invalid response from server"
        }
    }
}