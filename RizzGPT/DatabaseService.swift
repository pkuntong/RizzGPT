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
    static let shared = DatabaseService()

    private let client = SupabaseConfig.client
    private var authService: AuthService { AuthService.shared }
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Published State

    @Published var profile: SupabaseProfile?
    @Published var conversations: [SupabaseConversation] = []
    @Published var conversationStarters: [SupabaseConversationStarter] = []
    @Published var chatResponses: [SupabaseChatResponse] = []
    @Published var datingStrategy: SupabaseDatingStrategy?
    @Published var successMetrics: [SupabaseSuccessMetric] = []

    @Published var isLoading = false
    @Published var error: SupabaseError?

    private init() {
        setupAuthObserver()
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

    func updateProfile(_ updates: [String: Any]) async throws {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            try await client
                .from("profiles")
                .update(updates)
                .eq("user_id", value: userId.uuidString)
                .execute()

            // Refresh profile
            _ = try await fetchProfile()
        } catch {
            self.error = SupabaseError.networkError(error)
            throw self.error!
        }
    }

    func uploadProfilePhoto(imageData: Data, photoIndex: Int) async throws -> String {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        let fileName = "\(userId.uuidString)/photo_\(photoIndex).jpg"

        do {
            // Upload to Supabase Storage
            _ = try await client.storage
                .from("profile-photos")
                .upload(path: fileName, file: imageData, options: .init(upsert: true))

            // Get public URL
            let publicURL = try client.storage
                .from("profile-photos")
                .getPublicURL(path: fileName)

            // Update profile photos array
            var photos = profile?.photos ?? []
            if photoIndex < photos.count {
                photos[photoIndex] = ProfilePhotoData(url: publicURL.absoluteString, uploadedAt: Date())
            } else {
                photos.append(ProfilePhotoData(url: publicURL.absoluteString, uploadedAt: Date()))
            }

            try await updateProfile([
                "photos": photos.map { ["url": $0.url, "uploaded_at": ISO8601DateFormatter().string(from: $0.uploadedAt)] },
                "photo_count": photos.count
            ])

            return publicURL.absoluteString
        } catch {
            self.error = SupabaseError.networkError(error)
            throw self.error!
        }
    }

    func deleteProfilePhoto(photoIndex: Int) async throws {
        guard let userId = authService.currentUser?.id,
              var photos = profile?.photos,
              photoIndex < photos.count else {
            throw SupabaseError.serverError("Invalid photo index")
        }

        do {
            let fileName = "\(userId.uuidString)/photo_\(photoIndex).jpg"

            // Delete from storage
            try await client.storage
                .from("profile-photos")
                .remove(paths: [fileName])

            // Remove from array
            photos.remove(at: photoIndex)

            try await updateProfile([
                "photos": photos.map { ["url": $0.url, "uploaded_at": ISO8601DateFormatter().string(from: $0.uploadedAt)] },
                "photo_count": photos.count
            ])
        } catch {
            self.error = SupabaseError.networkError(error)
            throw self.error!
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
            let newConversation: [String: Any] = [
                "user_id": userId.uuidString,
                "match_name": matchName,
                "platform": platform,
                "context": context ?? "",
                "message_count": 0,
                "is_active": true
            ]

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

    func updateConversation(conversationId: UUID, updates: [String: Any]) async throws {
        do {
            try await client
                .from("conversations")
                .update(updates)
                .eq("id", value: conversationId.uuidString)
                .execute()

            // Refresh conversations
            _ = try await fetchConversations()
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

    func generateConversationStarter(
        matchName: String,
        matchBio: String?,
        matchInterests: [String],
        attentionGrabber: String?,
        tone: String = "flirty"
    ) async throws -> SupabaseConversationStarter {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        // Check AI request limit
        guard await authService.canMakeAIRequest() else {
            throw SupabaseError.rateLimitExceeded
        }

        do {
            // Call database function to increment AI request counter
            try await client.rpc("increment_ai_requests", params: ["user_uuid": userId.uuidString]).execute()

            // TODO: Replace with actual AI service call
            let mockOpener = "Hey \(matchName)! I noticed you're into \(matchInterests.first ?? "adventure"). What's your favorite spot?"
            let mockSuccessRate = Int.random(in: 65...85)

            let newStarter: [String: Any] = [
                "user_id": userId.uuidString,
                "match_name": matchName,
                "match_bio": matchBio ?? "",
                "match_interests": matchInterests,
                "attention_grabber": attentionGrabber ?? "",
                "tone": tone,
                "generated_opener": mockOpener,
                "success_rate": mockSuccessRate,
                "is_favorite": false,
                "was_used": false
            ]

            let starter: SupabaseConversationStarter = try await client
                .from("conversation_starters")
                .insert(newStarter)
                .select()
                .single()
                .execute()
                .value

            conversationStarters.insert(starter, at: 0)
            return starter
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

    func generateChatResponse(
        conversationId: UUID?,
        conversationContext: String,
        lastMessage: String,
        responseContext: String,
        desiredTone: String
    ) async throws -> SupabaseChatResponse {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        // Check AI request limit
        guard await authService.canMakeAIRequest() else {
            throw SupabaseError.rateLimitExceeded
        }

        do {
            // Call database function to increment AI request counter
            try await client.rpc("increment_ai_requests", params: ["user_uuid": userId.uuidString]).execute()

            // TODO: Replace with actual AI service call
            let mockSuggestions = [
                AISuggestion(text: "That's amazing! Tell me more about what got you into that.", confidence: 0.85, reasoning: "Shows genuine interest"),
                AISuggestion(text: "I love that! We should definitely explore that together sometime.", confidence: 0.78, reasoning: "Forward but not pushy"),
                AISuggestion(text: "You have great taste! What's next on your list?", confidence: 0.72, reasoning: "Keeps conversation flowing")
            ]

            let newResponse: [String: Any] = [
                "user_id": userId.uuidString,
                "conversation_id": conversationId?.uuidString ?? NSNull(),
                "conversation_context": conversationContext,
                "last_message": lastMessage,
                "response_context": responseContext,
                "desired_tone": desiredTone,
                "ai_suggestions": mockSuggestions.map { [
                    "text": $0.text,
                    "confidence": $0.confidence,
                    "reasoning": $0.reasoning
                ]},
                "selected_suggestion_index": NSNull(),
                "was_used": false,
                "got_reply": NSNull()
            ]

            let response: SupabaseChatResponse = try await client
                .from("chat_responses")
                .insert(newResponse)
                .select()
                .single()
                .execute()
                .value

            chatResponses.insert(response, at: 0)
            return response
        } catch {
            self.error = SupabaseError.networkError(error)
            throw self.error!
        }
    }

    func markResponseAsUsed(responseId: UUID, suggestionIndex: Int, didGetReply: Bool) async throws {
        do {
            try await client
                .from("chat_responses")
                .update([
                    "was_used": true,
                    "selected_suggestion_index": suggestionIndex,
                    "got_reply": didGetReply
                ])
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
            try await client
                .from("chat_responses")
                .update([
                    "user_feedback_rating": rating,
                    "user_feedback_text": feedback ?? NSNull()
                ])
                .eq("id", value: responseId.uuidString)
                .execute()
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
                WeeklyGoalData(title: "Start 3 conversations", description: "Reach out to new matches", isCompleted: false, targetCount: 3, currentCount: 0),
                WeeklyGoalData(title: "Update profile photos", description: "Add 2 new photos", isCompleted: false, targetCount: 2, currentCount: 0)
            ]

            let mockAchievements = [
                AchievementData(title: "First Match", description: "Matched with someone", isUnlocked: false, unlockedAt: nil),
                AchievementData(title: "Conversation Starter", description: "Started 5 conversations", isUnlocked: false, unlockedAt: nil)
            ]

            let newStrategy: [String: Any] = [
                "user_id": userId.uuidString,
                "assessment_answers": assessmentAnswers,
                "dating_goal": datingGoal,
                "preferred_style": preferredStyle,
                "challenges": challenges,
                "personalized_advice": "Based on your goals, focus on authentic connections and be yourself.",
                "weekly_goals": mockWeeklyGoals.map { [
                    "title": $0.title,
                    "description": $0.description,
                    "is_completed": $0.isCompleted,
                    "target_count": $0.targetCount,
                    "current_count": $0.currentCount
                ]},
                "achievements": mockAchievements.map { [
                    "title": $0.title,
                    "description": $0.description,
                    "is_unlocked": $0.isUnlocked,
                    "unlocked_at": $0.unlockedAt as Any
                ]},
                "strategy_version": 1
            ]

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
        guard var strategy = datingStrategy,
              goalIndex < strategy.weeklyGoals.count else {
            throw SupabaseError.serverError("Invalid goal index")
        }

        var goals = strategy.weeklyGoals
        if increment {
            goals[goalIndex].currentCount += 1
        }
        goals[goalIndex].isCompleted = goals[goalIndex].currentCount >= goals[goalIndex].targetCount

        try await updateDatingStrategy(["weekly_goals": goals.map { [
            "title": $0.title,
            "description": $0.description,
            "is_completed": $0.isCompleted,
            "target_count": $0.targetCount,
            "current_count": $0.currentCount
        ]}])
    }

    func unlockAchievement(achievementIndex: Int) async throws {
        guard var strategy = datingStrategy,
              achievementIndex < strategy.achievements.count else {
            throw SupabaseError.serverError("Invalid achievement index")
        }

        var achievements = strategy.achievements
        if !achievements[achievementIndex].isUnlocked {
            achievements[achievementIndex].isUnlocked = true
            achievements[achievementIndex].unlockedAt = Date()

            try await updateDatingStrategy(["achievements": achievements.map { [
                "title": $0.title,
                "description": $0.description,
                "is_unlocked": $0.isUnlocked,
                "unlocked_at": $0.unlockedAt as Any
            ]}])
        }
    }

    private func updateDatingStrategy(_ updates: [String: Any]) async throws {
        guard let userId = authService.currentUser?.id else {
            throw SupabaseError.notAuthenticated
        }

        do {
            try await client
                .from("dating_strategies")
                .update(updates)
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
                    .update(["count": existingMetric.count + count])
                    .eq("id", value: existingMetric.id.uuidString)
                    .execute()
            } else {
                // Create new metric
                let newMetric: [String: Any] = [
                    "user_id": userId.uuidString,
                    "metric_type": metricType,
                    "count": count,
                    "date": ISO8601DateFormatter().string(from: today),
                    "notes": notes ?? NSNull()
                ]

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
            let usage: [String: Any] = [
                "user_id": userId.uuidString,
                "feature_name": featureName,
                "metadata": metadata ?? [:]
            ]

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
            let feedback: [String: Any] = [
                "user_id": userId.uuidString,
                "feedback_type": feedbackType,
                "subject": subject,
                "message": message,
                "rating": rating ?? NSNull(),
                "status": "new"
            ]

            try await client
                .from("feedback")
                .insert(feedback)
                .execute()
        } catch {
            self.error = SupabaseError.networkError(error)
            throw self.error!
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
}
