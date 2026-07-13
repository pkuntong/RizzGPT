//
//  SupabaseConfig.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/13/25.
//

import Foundation
import Supabase

/// Supabase configuration and client setup
enum SupabaseConfig {
    /// Resolved Supabase URL. Falls back to a placeholder instead of crashing
    /// at launch when SUPABASE_URL is missing or malformed — requests will
    /// fail with a network error the UI can surface and retry.
    static let url: URL = {
        if !Config.supabaseURL.isEmpty, let url = URL(string: Config.supabaseURL) {
            return url
        }
        assertionFailure("SUPABASE_URL is not configured — set it via .env / Secrets.xcconfig")
        return URL(string: "https://not-configured.supabase.co")!
    }()

    static let anonKey = Config.supabaseAnonKey

    /// Shared Supabase client instance
    static let client: SupabaseClient = {
        // Create custom JSONDecoder with flexible date decoding
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let dateString = try container.decode(String.self)

            // Try ISO8601 with fractional seconds first (Postgres format)
            let isoFormatter = ISO8601DateFormatter()
            isoFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let date = isoFormatter.date(from: dateString) {
                return date
            }

            // Try ISO8601 without fractional seconds
            isoFormatter.formatOptions = [.withInternetDateTime]
            if let date = isoFormatter.date(from: dateString) {
                return date
            }

            // Try date-only format (YYYY-MM-DD)
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd"
            if let date = dateFormatter.date(from: dateString) {
                return date
            }

            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Cannot decode date string: \(dateString)")
        }

        // Create custom JSONEncoder with consistent date encoding
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return SupabaseClient(
            supabaseURL: url,
            supabaseKey: anonKey,
            options: SupabaseClientOptions(
                db: SupabaseClientOptions.DatabaseOptions(
                    encoder: encoder,
                    decoder: decoder
                )
            )
        )
    }()
}

/// Supabase database models
struct SupabaseUser: Codable {
    let id: UUID
    let email: String
    var fullName: String?
    var age: Int?
    var datingGoals: [String]?
    var subscriptionStatus: String
    var subscriptionExpiresAt: Date?
    var trialEndsAt: Date?
    var isTrialUsed: Bool
    var totalAiRequests: Int
    var dailyAiRequests: Int
    var lastRequestDate: Date?
    var createdAt: Date
    var updatedAt: Date
    var lastSeenAt: Date?
    var preferredTone: String?
    var notificationEnabled: Bool
    var darkModeEnabled: Bool
    var onboardingCompleted: Bool
    var onboardingStep: Int
    var referralCode: String?
    var referredBy: UUID?
    var referralCount: Int

    enum CodingKeys: String, CodingKey {
        case id, email, age
        case fullName = "full_name"
        case datingGoals = "dating_goals"
        case subscriptionStatus = "subscription_status"
        case subscriptionExpiresAt = "subscription_expires_at"
        case trialEndsAt = "trial_ends_at"
        case isTrialUsed = "is_trial_used"
        case totalAiRequests = "total_ai_requests"
        case dailyAiRequests = "daily_ai_requests"
        case lastRequestDate = "last_request_date"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case lastSeenAt = "last_seen_at"
        case preferredTone = "preferred_tone"
        case notificationEnabled = "notification_enabled"
        case darkModeEnabled = "dark_mode_enabled"
        case onboardingCompleted = "onboarding_completed"
        case onboardingStep = "onboarding_step"
        case referralCode = "referral_code"
        case referredBy = "referred_by"
        case referralCount = "referral_count"
    }
}

struct SupabaseProfile: Codable {
    let id: UUID
    let userId: UUID
    var bio: String?
    var bioLength: Int?
    var photosData: [ProfilePhotoData]?
    var photoCount: Int
    var profileScore: Double?
    var lastAnalyzedAt: Date?
    var improvementSuggestions: [ImprovementSuggestion]?
    var viewsCount: Int
    var optimizationCount: Int
    var createdAt: Date
    var updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case bio
        case bioLength = "bio_length"
        case photosData = "photos_data"
        case photoCount = "photo_count"
        case profileScore = "profile_score"
        case lastAnalyzedAt = "last_analyzed_at"
        case improvementSuggestions = "improvement_suggestions"
        case viewsCount = "views_count"
        case optimizationCount = "optimization_count"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct ProfilePhotoData: Codable {
    let url: String
    let order: Int
    let score: Double?
}

struct ImprovementSuggestion: Codable {
    let category: String
    let title: String
    let description: String
    let priority: String
}

struct SupabaseConversation: Codable {
    let id: UUID
    let userId: UUID
    let matchName: String
    let matchInterests: String?
    let context: String?
    let attentionGrabber: String?
    let status: String
    var messagesCount: Int
    var lastMessageAt: Date?
    var successOutcome: String?
    let createdAt: Date
    var updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case matchName = "match_name"
        case matchInterests = "match_interests"
        case context
        case attentionGrabber = "attention_grabber"
        case status
        case messagesCount = "messages_count"
        case lastMessageAt = "last_message_at"
        case successOutcome = "success_outcome"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct SupabaseConversationStarter: Codable {
    let id: UUID
    let conversationId: UUID?
    let userId: UUID
    let openerText: String
    let explanation: String?
    let category: String
    let successRate: Double
    var isFavorite: Bool
    var usedCount: Int
    var wasSuccessful: Bool?
    let aiModel: String?
    let generationTimeMs: Int?
    let createdAt: Date
    var lastUsedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case conversationId = "conversation_id"
        case userId = "user_id"
        case openerText = "opener_text"
        case explanation, category
        case successRate = "success_rate"
        case isFavorite = "is_favorite"
        case usedCount = "used_count"
        case wasSuccessful = "was_successful"
        case aiModel = "ai_model"
        case generationTimeMs = "generation_time_ms"
        case createdAt = "created_at"
        case lastUsedAt = "last_used_at"
    }
}

struct SupabaseChatResponse: Codable {
    let id: UUID
    let userId: UUID
    let conversationId: UUID?
    let originalMessage: String
    let conversationContext: String?
    let aiSuggestions: [AISuggestion]
    var chosenResponse: String?
    var chosenIndex: Int?
    let tone: String
    let context: String
    var wasSuccessful: Bool?
    var userFeedback: Int?
    let aiModel: String?
    let generationTimeMs: Int?
    let tokensUsed: Int?
    let createdAt: Date
    var responseSentAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case conversationId = "conversation_id"
        case originalMessage = "original_message"
        case conversationContext = "conversation_context"
        case aiSuggestions = "ai_suggestions"
        case chosenResponse = "chosen_response"
        case chosenIndex = "chosen_index"
        case tone, context
        case wasSuccessful = "was_successful"
        case userFeedback = "user_feedback"
        case aiModel = "ai_model"
        case generationTimeMs = "generation_time_ms"
        case tokensUsed = "tokens_used"
        case createdAt = "created_at"
        case responseSentAt = "response_sent_at"
    }
}

struct AISuggestion: Codable {
    let text: String
    let tone: String
    let successProbability: Double
}

struct SupabaseDatingStrategy: Codable {
    let id: UUID
    let userId: UUID
    let experienceLevel: String
    let challenges: [String]?
    let goals: [String]?
    var weeklyGoals: [WeeklyGoalData]?
    var actionItems: [String]?
    var achievements: [AchievementData]?
    var assessmentCompleted: Bool
    var assessmentScore: Int?
    var lastAssessmentAt: Date?
    var progressPercentage: Int
    var successScore: Int
    let createdAt: Date
    var updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case experienceLevel = "experience_level"
        case challenges, goals
        case weeklyGoals = "weekly_goals"
        case actionItems = "action_items"
        case achievements
        case assessmentCompleted = "assessment_completed"
        case assessmentScore = "assessment_score"
        case lastAssessmentAt = "last_assessment_at"
        case progressPercentage = "progress_percentage"
        case successScore = "success_score"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct WeeklyGoalData: Codable {
    let title: String
    let description: String
    let target: Int
    var progress: Int
}

struct AchievementData: Codable {
    let id: String
    let title: String
    let icon: String
    var unlocked: Bool
    var unlockedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id, title, icon, unlocked
        case unlockedAt = "unlocked_at"
    }
}

struct SupabaseSuccessMetric: Codable {
    let id: UUID
    let userId: UUID
    let metricType: String
    let metricValue: Int
    let date: Date
    let week: Int?
    let month: Int?
    let year: Int?
    let source: String?
    let context: [String: String]?
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case metricType = "metric_type"
        case metricValue = "metric_value"
        case date, week, month, year, source, context
        case createdAt = "created_at"
    }
}

/// API Error types
enum SupabaseError: LocalizedError {
    case notAuthenticated
    case networkError(Error)
    case decodingError(Error)
    case serverError(String)
    case rateLimitExceeded
    case subscriptionRequired
    case dailyLimitExceeded

    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "You must be logged in to perform this action"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .decodingError(let error):
            return "Data parsing error: \(error.localizedDescription)"
        case .serverError(let message):
            return "Server error: \(message)"
        case .rateLimitExceeded:
            return "Too many requests. Please try again later."
        case .subscriptionRequired:
            return "This feature requires a premium subscription"
        case .dailyLimitExceeded:
            return "You've reached your daily limit. Upgrade to premium for unlimited access."
        }
    }
}
