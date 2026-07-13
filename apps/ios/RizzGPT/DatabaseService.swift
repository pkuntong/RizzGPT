//
//  DatabaseService.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/13/25.
//

import Foundation
import Supabase
import Combine

@MainActor
class DatabaseService: ObservableObject {
    nonisolated static let shared = DatabaseService()

    private let client = SupabaseConfig.client
    private var authService: AuthService { AuthService.shared }
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Codable Insert/Update Structs

    private struct ProfileUpdate: Encodable {
        let bio: String?
        let bioCharCount: Int?
        let age: Int?
        let gender: String?
        let location: String?
        let occupation: String?
        let interests: [String]?
        let photos: [[String: String]]?
        let photoCount: Int?
        let lookingFor: String?
        let datingGoal: String?
        let height: String?
        let education: String?
        let relationshipStatus: String?

        enum CodingKeys: String, CodingKey {
            case bio
            case bioCharCount = "bio_char_count"
            case age, gender, location, occupation, interests, photos
            case photoCount = "photo_count"
            case lookingFor = "looking_for"
            case datingGoal = "dating_goal"
            case height, education
            case relationshipStatus = "relationship_status"
        }
    }

    private struct ConversationInsert: Encodable {
        let userId: String
        let matchName: String
        let platform: String
        let context: String
        let messageCount: Int
        let isActive: Bool

        enum CodingKeys: String, CodingKey {
            case userId = "user_id"
            case matchName = "match_name"
            case platform, context
            case messageCount = "message_count"
            case isActive = "is_active"
        }
    }

    private struct WeeklyGoalInsert: Codable {
        let title: String
        let description: String
        let isCompleted: Bool
        let targetCount: Int
        let currentCount: Int

        enum CodingKeys: String, CodingKey {
            case title, description
            case isCompleted = "is_completed"
            case targetCount = "target_count"
            case currentCount = "current_count"
        }
    }

    private struct AchievementInsert: Codable {
        let title: String
        let description: String
        let isUnlocked: Bool
        let unlockedAt: Date?

        enum CodingKeys: String, CodingKey {
            case title, description
            case isUnlocked = "is_unlocked"
            case unlockedAt = "unlocked_at"
        }
    }

    private struct DatingStrategyInsert: Encodable {
        let userId: String
        let assessmentAnswers: [String: String]
        let datingGoal: String
        let preferredStyle: String
        let challenges: [String]
        let personalizedAdvice: String
        let weeklyGoals: [WeeklyGoalInsert]
        let achievements: [AchievementInsert]
        let strategyVersion: Int

        enum CodingKeys: String, CodingKey {
            case userId = "user_id"
            case assessmentAnswers = "assessment_answers"
            case datingGoal = "dating_goal"
            case preferredStyle = "preferred_style"
            case challenges
            case personalizedAdvice = "personalized_advice"
            case weeklyGoals = "weekly_goals"
            case achievements
            case strategyVersion = "strategy_version"
        }
    }

    private struct SuccessMetricInsert: Encodable {
        let userId: String
        let metricType: String
        let metricValue: Int
        let date: String
        let source: String?

        enum CodingKeys: String, CodingKey {
            case userId = "user_id"
            case metricType = "metric_type"
            case metricValue = "metric_value"
            case date, source
        }
    }

    private struct AppUsageInsert: Encodable {
        let userId: String
        let featureName: String
        let metadata: [String: String]

        enum CodingKeys: String, CodingKey {
            case userId = "user_id"
            case featureName = "feature_name"
            case metadata
        }
    }

    private struct FeedbackInsert: Encodable {
        let userId: String
        let feedbackType: String
        let subject: String
        let message: String
        let rating: Int?
        let status: String

        enum CodingKeys: String, CodingKey {
            case userId = "user_id"
            case feedbackType = "feedback_type"
            case subject, message, rating, status
        }
    }

    private struct DatingStrategyUpdate: Encodable {
        let weeklyGoals: [WeeklyGoalInsert]?
        let achievements: [AchievementInsert]?

        enum CodingKeys: String, CodingKey {
            case weeklyGoals = "weekly_goals"
            case achievements
        }
    }

    // MARK: - Published State

    @Published var profile: SupabaseProfile?
    @Published var conversations: [SupabaseConversation] = []
    @Published var conversationStarters: [SupabaseConversationStarter] = []
    @Published var chatResponses: [SupabaseChatResponse] = []
    @Published var datingStrategy: SupabaseDatingStrategy?
    @Published var successMetrics: [SupabaseSuccessMetric] = []

    @Published var isLoading = false
    @Published var error: SupabaseError?

    nonisolated private init() {
        Task { @MainActor in
            setupAuthObserver()
        }
    }

    private func setupAuthObserver() {
        authService.$currentUser
            .sink { [weak self] user in
                Task { @MainActor [weak self] in
                    if user != nil {
                        await self?.loadUserData()
                    } else {
                        self?.clearCache()
                    }
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Profile Management

    func fetchProfile() async throws -> SupabaseProfile? {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            let profile: SupabaseProfile = try await client
                .from("profiles")
                .select()
                .eq("user_id", value: userId.uuidString)
                .single()
                .execute()
                .value

            self.profile = profile
            return profile
        } catch {
            self.error = SupabaseError.networkError(error)
            throw self.error!
        }
    }

    func updateProfile(bio: String? = nil, bioCharCount: Int? = nil, age: Int? = nil, gender: String? = nil, location: String? = nil, occupation: String? = nil, interests: [String]? = nil, photos: [[String: String]]? = nil, photoCount: Int? = nil, lookingFor: String? = nil, datingGoal: String? = nil, height: String? = nil, education: String? = nil, relationshipStatus: String? = nil) async throws {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            let update = ProfileUpdate(
                bio: bio,
                bioCharCount: bioCharCount,
                age: age,
                gender: gender,
                location: location,
                occupation: occupation,
                interests: interests,
                photos: photos,
                photoCount: photoCount,
                lookingFor: lookingFor,
                datingGoal: datingGoal,
                height: height,
                education: education,
                relationshipStatus: relationshipStatus
            )

            try await client
                .from("profiles")
                .update(update)
                .eq("user_id", value: userId.uuidString)
                .execute()

            // Refresh profile
            _ = try await fetchProfile()
        } catch {
            self.error = SupabaseError.networkError(error)
            throw self.error!
        }
    }

    func uploadProfilePhoto(imageData: Data, order: Int) async throws -> String {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            // Upload to Supabase Storage
            let fileName = "\(userId.uuidString)/photo_\(order)_\(UUID().uuidString).jpg"
            _ = try await client.storage
                .from("profile-photos")
                .upload(
                    fileName,
                    data: imageData,
                    options: FileOptions(
                        contentType: "image/jpeg",
                        upsert: true
                    )
                )

            // Get public URL
            let url = try client.storage
                .from("profile-photos")
                .getPublicURL(path: fileName)

            return url.absoluteString
        } catch {
            print("❌ Failed to upload photo: \(error)")
            throw SupabaseError.serverError("Failed to upload photo")
        }
    }

    func updatePhotosData(photosData: [ProfilePhotoData]) async throws {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            struct ProfilePhotosUpdate: Codable {
                let photosData: [ProfilePhotoData]
                let photoCount: Int
                let updatedAt: String

                enum CodingKeys: String, CodingKey {
                    case photosData = "photos_data"
                    case photoCount = "photo_count"
                    case updatedAt = "updated_at"
                }
            }

            let update = ProfilePhotosUpdate(
                photosData: photosData,
                photoCount: photosData.count,
                updatedAt: ISO8601DateFormatter().string(from: Date())
            )

            try await client
                .from("profiles")
                .update(update)
                .eq("user_id", value: userId.uuidString)
                .execute()

            print("✅ Updated photos_data with \(photosData.count) photos")
        } catch {
            print("❌ Failed to update photos data: \(error)")
            throw SupabaseError.serverError("Failed to update profile photos")
        }
    }

    func deleteProfilePhoto(url: String) async throws {
        guard authService.currentUser?.id != nil else {
            throw SupabaseError.notAuthenticated
        }

        do {
            // Storage objects live at "<userId>/<fileName>" inside the bucket,
            // so take everything after the bucket segment of the public URL.
            guard let urlObj = URL(string: url),
                  let bucketIndex = urlObj.pathComponents.firstIndex(of: "profile-photos"),
                  bucketIndex + 1 < urlObj.pathComponents.count else {
                throw SupabaseError.serverError("Invalid photo URL")
            }
            let storagePath = urlObj.pathComponents[(bucketIndex + 1)...].joined(separator: "/")

            // Delete from storage
            try await client.storage
                .from("profile-photos")
                .remove(paths: [storagePath])

            print("✅ Deleted photo from storage")
        } catch {
            print("❌ Failed to delete photo: \(error)")
            throw SupabaseError.serverError("Failed to delete photo")
        }
    }

    // MARK: - Conversation Management

    func fetchConversations(limit: Int = 50) async throws -> [SupabaseConversation] {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            let conversations: [SupabaseConversation] = try await client
                .from("conversations")
                .select()
                .eq("user_id", value: userId.uuidString)
                .order("created_at", ascending: false)
                .limit(limit)
                .execute()
                .value

            self.conversations = conversations
            return conversations
        } catch {
            self.error = SupabaseError.networkError(error)
            throw self.error!
        }
    }

    func createConversation(matchName: String, platform: String, context: String? = nil) async throws -> SupabaseConversation {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            let newConversation = ConversationInsert(
                userId: userId.uuidString,
                matchName: matchName,
                platform: platform,
                context: context ?? "",
                messageCount: 0,
                isActive: true
            )

            let conversation: SupabaseConversation = try await client
                .from("conversations")
                .insert(newConversation)
                .select()
                .single()
                .execute()
                .value

            conversations.insert(conversation, at: 0)
            return conversation
        } catch {
            self.error = SupabaseError.networkError(error)
            throw self.error!
        }
    }

    func deleteConversation(conversationId: UUID) async throws {
        do {
            try await client
                .from("conversations")
                .delete()
                .eq("id", value: conversationId.uuidString)
                .execute()

            conversations.removeAll { $0.id == conversationId }
        } catch {
            self.error = SupabaseError.networkError(error)
            throw self.error!
        }
    }

    // MARK: - Conversation Starters

    func fetchConversationStarters(limit: Int = 50) async throws -> [SupabaseConversationStarter] {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            let starters: [SupabaseConversationStarter] = try await client
                .from("conversation_starters")
                .select()
                .eq("user_id", value: userId.uuidString)
                .order("created_at", ascending: false)
                .limit(limit)
                .execute()
                .value

            self.conversationStarters = starters
            return starters
        } catch {
            self.error = SupabaseError.networkError(error)
            throw self.error!
        }
    }

    func toggleFavoriteStarter(starterId: UUID) async throws {
        guard let index = conversationStarters.firstIndex(where: { $0.id == starterId }) else {
            throw SupabaseError.serverError("Starter not found")
        }

        let newFavoriteStatus = !conversationStarters[index].isFavorite

        do {
            try await client
                .from("conversation_starters")
                .update(["is_favorite": newFavoriteStatus])
                .eq("id", value: starterId.uuidString)
                .execute()

            conversationStarters[index].isFavorite = newFavoriteStatus
        } catch {
            self.error = SupabaseError.networkError(error)
            throw self.error!
        }
    }

    func markStarterAsUsed(starterId: UUID, didGetReply: Bool) async throws {
        do {
            try await client
                .from("conversation_starters")
                .update([
                    "was_used": true,
                    "got_reply": didGetReply
                ])
                .eq("id", value: starterId.uuidString)
                .execute()

            // Refresh starters
            _ = try await fetchConversationStarters()
        } catch {
            self.error = SupabaseError.networkError(error)
            throw self.error!
        }
    }

    // MARK: - Chat Responses

    func fetchChatResponses(conversationId: UUID? = nil, limit: Int = 50) async throws -> [SupabaseChatResponse] {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            var query = client
                .from("chat_responses")
                .select()
                .eq("user_id", value: userId.uuidString)

            if let conversationId = conversationId {
                query = query.eq("conversation_id", value: conversationId.uuidString)
            }

            let responses: [SupabaseChatResponse] = try await query
                .order("created_at", ascending: false)
                .limit(limit)
                .execute()
                .value

            self.chatResponses = responses
            return responses
        } catch {
            self.error = SupabaseError.networkError(error)
            throw self.error!
        }
    }

    func markResponseAsUsed(responseId: UUID, suggestionIndex: Int, didGetReply: Bool) async throws {
        do {
            // Update in two separate calls to avoid type conflicts
            try await client
                .from("chat_responses")
                .update(["chosen_index": suggestionIndex])
                .eq("id", value: responseId.uuidString)
                .execute()

            try await client
                .from("chat_responses")
                .update(["was_successful": didGetReply])
                .eq("id", value: responseId.uuidString)
                .execute()

            // Refresh responses
            _ = try await fetchChatResponses()
        } catch {
            self.error = SupabaseError.networkError(error)
            throw self.error!
        }
    }

    func submitFeedback(responseId: UUID, rating: Int, feedback: String?) async throws {
        do {
            // Update with user_feedback field (Int) from SupabaseChatResponse model
            try await client
                .from("chat_responses")
                .update(["user_feedback": rating])
                .eq("id", value: responseId.uuidString)
                .execute()

            // If feedback text is provided, update context field separately
            if let feedbackText = feedback {
                try await client
                    .from("chat_responses")
                    .update(["context": feedbackText])
                    .eq("id", value: responseId.uuidString)
                    .execute()
            }
        } catch {
            self.error = SupabaseError.networkError(error)
            throw self.error!
        }
    }

    // MARK: - Dating Strategy

    func fetchDatingStrategy() async throws -> SupabaseDatingStrategy? {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            let strategy: SupabaseDatingStrategy = try await client
                .from("dating_strategies")
                .select()
                .eq("user_id", value: userId.uuidString)
                .single()
                .execute()
                .value

            self.datingStrategy = strategy
            return strategy
        } catch {
            // No strategy exists yet
            return nil
        }
    }

    func createDatingStrategy(
        assessmentAnswers: [String: String],
        datingGoal: String,
        preferredStyle: String,
        challenges: [String]
    ) async throws -> SupabaseDatingStrategy {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            // TODO: Replace with actual AI-generated strategy
            let mockWeeklyGoals = [
                WeeklyGoalInsert(title: "Start 3 conversations", description: "Reach out to new matches", isCompleted: false, targetCount: 3, currentCount: 0),
                WeeklyGoalInsert(title: "Update profile photos", description: "Add 2 new photos", isCompleted: false, targetCount: 2, currentCount: 0)
            ]

            let mockAchievements = [
                AchievementInsert(title: "First Match", description: "Matched with someone", isUnlocked: false, unlockedAt: nil),
                AchievementInsert(title: "Conversation Starter", description: "Started 5 conversations", isUnlocked: false, unlockedAt: nil)
            ]

            let newStrategy = DatingStrategyInsert(
                userId: userId.uuidString,
                assessmentAnswers: assessmentAnswers,
                datingGoal: datingGoal,
                preferredStyle: preferredStyle,
                challenges: challenges,
                personalizedAdvice: "Based on your goals, focus on authentic connections and be yourself.",
                weeklyGoals: mockWeeklyGoals,
                achievements: mockAchievements,
                strategyVersion: 1
            )

            let strategy: SupabaseDatingStrategy = try await client
                .from("dating_strategies")
                .insert(newStrategy)
                .select()
                .single()
                .execute()
                .value

            self.datingStrategy = strategy
            return strategy
        } catch {
            self.error = SupabaseError.networkError(error)
            throw self.error!
        }
    }

    func updateWeeklyGoalProgress(goalIndex: Int, increment: Bool = true) async throws {
        guard let strategy = datingStrategy,
              let goals = strategy.weeklyGoals,
              goalIndex < goals.count else {
            throw SupabaseError.serverError("Invalid goal index")
        }

        var updatedGoals = goals
        if increment {
            updatedGoals[goalIndex].progress += 1
        }

        let goalsInsert = updatedGoals.map { WeeklyGoalInsert(
            title: $0.title,
            description: $0.description,
            isCompleted: $0.progress >= $0.target,
            targetCount: $0.target,
            currentCount: $0.progress
        )}

        try await updateDatingStrategy(weeklyGoals: goalsInsert)
    }

    func unlockAchievement(achievementIndex: Int) async throws {
        guard let strategy = datingStrategy,
              let achievements = strategy.achievements,
              achievementIndex < achievements.count else {
            throw SupabaseError.serverError("Invalid achievement index")
        }

        var updatedAchievements = achievements
        if !updatedAchievements[achievementIndex].unlocked {
            updatedAchievements[achievementIndex].unlocked = true
            updatedAchievements[achievementIndex].unlockedAt = Date()

            let achievementsInsert = updatedAchievements.map { AchievementInsert(
                title: $0.title,
                description: $0.icon,  // Using icon as description placeholder
                isUnlocked: $0.unlocked,
                unlockedAt: $0.unlockedAt
            )}

            try await updateDatingStrategy(achievements: achievementsInsert)
        }
    }

    private func updateDatingStrategy(weeklyGoals: [WeeklyGoalInsert]? = nil, achievements: [AchievementInsert]? = nil) async throws {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            let update = DatingStrategyUpdate(
                weeklyGoals: weeklyGoals,
                achievements: achievements
            )

            try await client
                .from("dating_strategies")
                .update(update)
                .eq("user_id", value: userId.uuidString)
                .execute()

            // Refresh strategy
            _ = try await fetchDatingStrategy()
        } catch {
            self.error = SupabaseError.networkError(error)
            throw self.error!
        }
    }

    // MARK: - Success Metrics

    func fetchSuccessMetrics() async throws -> [SupabaseSuccessMetric] {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            let metrics: [SupabaseSuccessMetric] = try await client
                .from("success_metrics")
                .select()
                .eq("user_id", value: userId.uuidString)
                .order("date", ascending: false)
                .execute()
                .value

            self.successMetrics = metrics
            return metrics
        } catch {
            self.error = SupabaseError.networkError(error)
            throw self.error!
        }
    }

    func trackSuccessMetric(
        metricType: String,
        count: Int = 1,
        notes: String? = nil
    ) async throws {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            let today = Calendar.current.startOfDay(for: Date())

            // Check if metric exists for today
            let existing: [SupabaseSuccessMetric] = try await client
                .from("success_metrics")
                .select()
                .eq("user_id", value: userId.uuidString)
                .eq("metric_type", value: metricType)
                .gte("date", value: ISO8601DateFormatter().string(from: today))
                .execute()
                .value

            if let existingMetric = existing.first {
                // Update existing metric
                try await client
                    .from("success_metrics")
                    .update(["metric_value": existingMetric.metricValue + count])
                    .eq("id", value: existingMetric.id.uuidString)
                    .execute()
            } else {
                // Create new metric
                let newMetric = SuccessMetricInsert(
                    userId: userId.uuidString,
                    metricType: metricType,
                    metricValue: count,
                    date: ISO8601DateFormatter().string(from: today),
                    source: notes
                )

                try await client
                    .from("success_metrics")
                    .insert(newMetric)
                    .execute()
            }

            // Refresh metrics
            _ = try await fetchSuccessMetrics()
        } catch {
            self.error = SupabaseError.networkError(error)
            throw self.error!
        }
    }

    // MARK: - App Usage Tracking

    func trackFeatureUsage(featureName: String, metadata: [String: String]? = nil) async throws {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            let usage = AppUsageInsert(
                userId: userId.uuidString,
                featureName: featureName,
                metadata: metadata ?? [:]
            )

            try await client
                .from("app_usage")
                .insert(usage)
                .execute()
        } catch {
            // Don't throw error for analytics failures
            print("Failed to track feature usage: \(error)")
        }
    }

    // MARK: - Feedback

    func submitAppFeedback(
        feedbackType: String,
        subject: String,
        message: String,
        rating: Int? = nil
    ) async throws {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            let feedback = FeedbackInsert(
                userId: userId.uuidString,
                feedbackType: feedbackType,
                subject: subject,
                message: message,
                rating: rating,
                status: "new"
            )

            try await client
                .from("feedback")
                .insert(feedback)
                .execute()
        } catch {
            self.error = SupabaseError.networkError(error)
            throw self.error!
        }
    }

    // MARK: - Success Tracking (Enhanced)

    func fetchUserSuccessMetrics() async throws -> [UserSuccessMetric] {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            struct MetricResponse: Codable {
                let id: UUID
                let userId: UUID
                let metricType: String
                let baselineValue: Int
                let currentValue: Int
                let weekNumber: Int
                let createdAt: Date
                let updatedAt: Date

                enum CodingKeys: String, CodingKey {
                    case id
                    case userId = "user_id"
                    case metricType = "metric_type"
                    case baselineValue = "baseline_value"
                    case currentValue = "current_value"
                    case weekNumber = "week_number"
                    case createdAt = "created_at"
                    case updatedAt = "updated_at"
                }
            }

            let response: [MetricResponse] = try await client
                .from("user_success_metrics")
                .select()
                .eq("user_id", value: userId.uuidString)
                .order("created_at", ascending: false)
                .execute()
                .value

            return response.map { UserSuccessMetric(
                id: $0.id,
                userId: $0.userId,
                metricType: $0.metricType,
                baselineValue: $0.baselineValue,
                currentValue: $0.currentValue,
                weekNumber: $0.weekNumber,
                createdAt: $0.createdAt,
                updatedAt: $0.updatedAt
            )}
        } catch {
            print("Error fetching success metrics: \(error)")
            throw SupabaseError.networkError(error)
        }
    }

    func setBaselineMetrics(matches: Int, responses: Int, dates: Int, conversations: Int) async throws {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            struct MetricInsert: Codable {
                let userId: String
                let metricType: String
                let baselineValue: Int
                let currentValue: Int
                let weekNumber: Int

                enum CodingKeys: String, CodingKey {
                    case userId = "user_id"
                    case metricType = "metric_type"
                    case baselineValue = "baseline_value"
                    case currentValue = "current_value"
                    case weekNumber = "week_number"
                }
            }

            let metrics = [
                MetricInsert(userId: userId.uuidString, metricType: "matches", baselineValue: matches, currentValue: matches, weekNumber: 1),
                MetricInsert(userId: userId.uuidString, metricType: "responses", baselineValue: responses, currentValue: responses, weekNumber: 1),
                MetricInsert(userId: userId.uuidString, metricType: "dates", baselineValue: dates, currentValue: dates, weekNumber: 1),
                MetricInsert(userId: userId.uuidString, metricType: "conversations", baselineValue: conversations, currentValue: conversations, weekNumber: 1)
            ]

            try await client
                .from("user_success_metrics")
                .insert(metrics)
                .execute()

            print("✅ Baseline metrics set successfully")
        } catch {
            print("❌ Error setting baseline metrics: \(error)")
            throw SupabaseError.networkError(error)
        }
    }

    func updateCurrentMetrics(matches: Int, responses: Int, dates: Int, conversations: Int, week: Int) async throws {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            struct MetricUpdate: Codable {
                let currentValue: Int
                let weekNumber: Int
                let updatedAt: String

                enum CodingKeys: String, CodingKey {
                    case currentValue = "current_value"
                    case weekNumber = "week_number"
                    case updatedAt = "updated_at"
                }
            }

            let timestamp = ISO8601DateFormatter().string(from: Date())

            // Update matches
            try await client
                .from("user_success_metrics")
                .update(MetricUpdate(currentValue: matches, weekNumber: week, updatedAt: timestamp))
                .eq("user_id", value: userId.uuidString)
                .eq("metric_type", value: "matches")
                .execute()

            // Update responses
            try await client
                .from("user_success_metrics")
                .update(MetricUpdate(currentValue: responses, weekNumber: week, updatedAt: timestamp))
                .eq("user_id", value: userId.uuidString)
                .eq("metric_type", value: "responses")
                .execute()

            // Update dates
            try await client
                .from("user_success_metrics")
                .update(MetricUpdate(currentValue: dates, weekNumber: week, updatedAt: timestamp))
                .eq("user_id", value: userId.uuidString)
                .eq("metric_type", value: "dates")
                .execute()

            // Update conversations
            try await client
                .from("user_success_metrics")
                .update(MetricUpdate(currentValue: conversations, weekNumber: week, updatedAt: timestamp))
                .eq("user_id", value: userId.uuidString)
                .eq("metric_type", value: "conversations")
                .execute()

            print("✅ Current metrics updated successfully")
        } catch {
            print("❌ Error updating current metrics: \(error)")
            throw SupabaseError.networkError(error)
        }
    }

    func fetchSuccessMilestones() async throws -> [UserSuccessMilestone] {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            let milestones: [UserSuccessMilestone] = try await client
                .from("success_milestones")
                .select()
                .eq("user_id", value: userId.uuidString)
                .order("achieved_at", ascending: false)
                .execute()
                .value

            return milestones
        } catch {
            print("Error fetching milestones: \(error)")
            return []
        }
    }

    func recordMilestone(type: String, improvementPercentage: Double, baseline: Int, current: Int) async throws {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            struct MilestoneInsert: Codable {
                let userId: String
                let milestoneType: String
                let improvementPercentage: Double
                let baselineValue: Int
                let currentValue: Int
                let achievedAt: String

                enum CodingKeys: String, CodingKey {
                    case userId = "user_id"
                    case milestoneType = "milestone_type"
                    case improvementPercentage = "improvement_percentage"
                    case baselineValue = "baseline_value"
                    case currentValue = "current_value"
                    case achievedAt = "achieved_at"
                }
            }

            let milestone = MilestoneInsert(
                userId: userId.uuidString,
                milestoneType: type,
                improvementPercentage: improvementPercentage,
                baselineValue: baseline,
                currentValue: current,
                achievedAt: ISO8601DateFormatter().string(from: Date())
            )

            try await client
                .from("success_milestones")
                .insert([milestone])
                .execute()

            print("✅ Milestone '\(type)' recorded successfully")
        } catch {
            print("❌ Error recording milestone: \(error)")
            throw SupabaseError.networkError(error)
        }
    }

    func trackFeatureUsageAnalytics(feature: String) async {
        guard let userId = authService.currentUser?.id else { return }

        do {
            // Call the increment function
            try await client
                .rpc("increment_feature_usage", params: [
                    "p_user_id": userId.uuidString,
                    "p_feature_name": feature
                ])
                .execute()

            print("✅ Feature usage tracked: \(feature)")
        } catch {
            print("⚠️ Failed to track feature usage: \(error)")
        }
    }

    func fetchWeeklyProgress() async throws -> [WeeklyDataPoint] {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            struct WeeklySnapshot: Codable {
                let weekNumber: Int
                let matchesCount: Int
                let responsesCount: Int
                let datesCount: Int
                let conversationsCount: Int

                enum CodingKeys: String, CodingKey {
                    case weekNumber = "week_number"
                    case matchesCount = "matches_count"
                    case responsesCount = "responses_count"
                    case datesCount = "dates_count"
                    case conversationsCount = "conversations_count"
                }
            }

            let snapshots: [WeeklySnapshot] = try await client
                .from("weekly_progress_snapshots")
                .select()
                .eq("user_id", value: userId.uuidString)
                .order("week_number", ascending: true)
                .execute()
                .value

            return snapshots.map { WeeklyDataPoint(
                week: $0.weekNumber,
                matchesCount: $0.matchesCount,
                responsesCount: $0.responsesCount,
                datesCount: $0.datesCount,
                conversationsCount: $0.conversationsCount
            )}
        } catch {
            print("Error fetching weekly progress: \(error)")
            return []
        }
    }

    func createWeeklySnapshot() async throws {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            try await client
                .rpc("create_weekly_snapshot", params: ["p_user_id": userId.uuidString])
                .execute()

            print("✅ Weekly snapshot created")
        } catch {
            print("❌ Error creating weekly snapshot: \(error)")
            throw SupabaseError.networkError(error)
        }
    }

    // MARK: - Data Loading

    private func loadUserData() async {
        isLoading = true

        do {
            // Load all user data in parallel
            async let profileTask = fetchProfile()
            async let conversationsTask = fetchConversations()
            async let startersTask = fetchConversationStarters()
            async let responsesTask = fetchChatResponses()
            async let strategyTask = fetchDatingStrategy()
            async let metricsTask = fetchSuccessMetrics()

            _ = try await (profileTask, conversationsTask, startersTask, responsesTask, strategyTask, metricsTask)
        } catch {
            self.error = error as? SupabaseError ?? SupabaseError.networkError(error)
        }

        isLoading = false
    }

    func refreshAllData() async {
        await loadUserData()
    }

    private func clearCache() {
        profile = nil
        conversations = []
        conversationStarters = []
        chatResponses = []
        datingStrategy = nil
        successMetrics = []
    }

    // MARK: - Referral System

    func fetchReferralStats() async throws -> ReferralStats {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        struct StatsResponse: Codable {
            let referralCode: String?
            let totalReferrals: Int
            let convertedReferrals: Int
            let pendingReferrals: Int
            let totalRewards: Int
            let pendingRewardDays: Int

            enum CodingKeys: String, CodingKey {
                case referralCode = "referral_code"
                case totalReferrals = "total_referrals"
                case convertedReferrals = "converted_referrals"
                case pendingReferrals = "pending_referrals"
                case totalRewards = "total_rewards"
                case pendingRewardDays = "pending_reward_days"
            }
        }

        do {
            let stats: StatsResponse = try await client
                .rpc("get_referral_stats", params: ["p_user_id": userId.uuidString])
                .execute()
                .value

            return ReferralStats(
                code: stats.referralCode ?? "",
                totalReferrals: stats.totalReferrals,
                convertedReferrals: stats.convertedReferrals,
                pendingRewardDays: stats.pendingRewardDays
            )
        } catch {
            print("Error fetching referral stats: \(error)")
            throw SupabaseError.networkError(error)
        }
    }

    func fetchReferralHistory() async throws -> [ReferralItem] {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        struct ReferralItemResponse: Codable {
            let id: UUID
            let signupAt: Date
            let isConverted: Bool

            enum CodingKeys: String, CodingKey {
                case id
                case signupAt = "signup_at"
                case isConverted = "is_converted"
            }
        }

        do {
            let response: [ReferralItemResponse] = try await client
                .from("referrals")
                .select()
                .eq("referrer_user_id", value: userId.uuidString)
                .order("signup_at", ascending: false)
                .limit(10)
                .execute()
                .value

            return response.map { item in
                ReferralItem(
                    id: item.id,
                    signupAt: item.signupAt,
                    isConverted: item.isConverted
                )
            }
        } catch {
            print("Error fetching referral history: \(error)")
            throw SupabaseError.networkError(error)
        }
    }

    func fetchPendingRewards() async throws -> [ReferralReward] {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        struct ReferralRewardResponse: Codable {
            let id: UUID
            let rewardType: String
            let rewardValue: Int
            let expiresAt: Date?

            enum CodingKeys: String, CodingKey {
                case id
                case rewardType = "reward_type"
                case rewardValue = "reward_value"
                case expiresAt = "expires_at"
            }
        }

        do {
            let response: [ReferralRewardResponse] = try await client
                .from("referral_rewards")
                .select()
                .eq("user_id", value: userId.uuidString)
                .eq("reward_applied", value: false)
                .execute()
                .value

            return response.map { reward in
                ReferralReward(
                    id: reward.id,
                    rewardType: reward.rewardType,
                    rewardValue: reward.rewardValue,
                    expiresAt: reward.expiresAt
                )
            }
        } catch {
            print("Error fetching pending rewards: \(error)")
            throw SupabaseError.networkError(error)
        }
    }

    func applyReferralReward(_ rewardId: UUID) async throws {
        do {
            try await client
                .rpc("apply_referral_reward", params: ["p_reward_id": rewardId.uuidString])
                .execute()

            // TODO: Implement subscription extension logic if needed
            // Rewards are currently tracked in the database only

            print("✅ Referral reward applied: \(rewardId)")
        } catch {
            print("⚠️ Error applying referral reward: \(error)")
            throw SupabaseError.networkError(error)
        }
    }

    func trackReferral(code: String, source: String = "app_share") async throws {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            try await client
                .rpc("track_referral", params: [
                    "p_referral_code": code,
                    "p_referred_user_id": userId.uuidString,
                    "p_source": source,
                    "p_platform": "ios"
                ])
                .execute()

            print("✅ Referral tracked with code: \(code)")
        } catch {
            print("⚠️ Error tracking referral: \(error)")
            throw SupabaseError.networkError(error)
        }
    }

    func markReferralConverted(_ referralId: UUID) async throws {
        do {
            try await client
                .rpc("mark_referral_converted", params: ["p_referral_id": referralId.uuidString])
                .execute()

            print("✅ Referral marked as converted: \(referralId)")
        } catch {
            print("⚠️ Error marking referral as converted: \(error)")
            throw SupabaseError.networkError(error)
        }
    }
}
