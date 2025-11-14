//
//  SuccessTrackerViewModel.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 11/12/25.
//

import SwiftUI
import Combine

@MainActor
class SuccessTrackerViewModel: ObservableObject {
    // MARK: - Published Properties

    @Published var hasBaseline = false

    // Baseline metrics
    @Published var baselineMatches = 0
    @Published var baselineResponses = 0
    @Published var baselineDates = 0
    @Published var baselineConversations = 0

    // Current metrics
    @Published var currentMatches = 0
    @Published var currentResponses = 0
    @Published var currentDates = 0
    @Published var currentConversations = 0

    @Published var weekNumber = 1
    @Published var milestones: [UserSuccessMilestone] = []
    @Published var weeklyData: [WeeklyDataPoint] = []

    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showTestimonialPrompt = false

    // MARK: - Dependencies

    private let databaseService = DatabaseService.shared
    private let authService = AuthService.shared
    private let analytics = AnalyticsService.shared

    // MARK: - Computed Properties

    var improvementPercentage: Double {
        let totalBaseline = baselineMatches + baselineResponses + baselineDates + baselineConversations
        let totalCurrent = currentMatches + currentResponses + currentDates + currentConversations

        guard totalBaseline > 0 else { return 0 }

        return (Double(totalCurrent) / Double(totalBaseline) - 1.0) * 100
    }

    var successStats: SuccessStats {
        SuccessStats(
            improvementPercentage: Int(improvementPercentage),
            beforeMatches: baselineMatches,
            afterMatches: currentMatches,
            beforeResponses: baselineResponses,
            afterResponses: currentResponses,
            beforeDates: baselineDates,
            afterDates: currentDates,
            weekNumber: weekNumber
        )
    }

    // MARK: - Public Methods

    func loadMetrics() async {
        isLoading = true
        errorMessage = nil

        do {
            // Fetch metrics from database
            let metrics = try await databaseService.fetchUserSuccessMetrics()

            // Update state
            if !metrics.isEmpty {
                hasBaseline = true

                for metric in metrics {
                    switch metric.metricType {
                    case "matches":
                        baselineMatches = metric.baselineValue
                        currentMatches = metric.currentValue
                        weekNumber = metric.weekNumber
                    case "responses":
                        baselineResponses = metric.baselineValue
                        currentResponses = metric.currentValue
                    case "dates":
                        baselineDates = metric.baselineValue
                        currentDates = metric.currentValue
                    case "conversations":
                        baselineConversations = metric.baselineValue
                        currentConversations = metric.currentValue
                    default:
                        break
                    }
                }
            }

            // Fetch milestones
            milestones = try await databaseService.fetchSuccessMilestones()

            // Fetch weekly data
            weeklyData = try await databaseService.fetchWeeklyProgress()

            // Check for new milestone achievements
            await checkMilestones()

        } catch {
            print("Error loading metrics: \(error)")
            errorMessage = "Failed to load success metrics"
        }

        isLoading = false
    }

    func setBaseline(matches: Int, responses: Int, dates: Int, conversations: Int) async {
        isLoading = true
        errorMessage = nil

        // Track baseline setup started
        await analytics.track(.baselineSetupStarted, category: .success, properties: [
            "matches": matches,
            "responses": responses,
            "dates": dates,
            "conversations": conversations,
            "total": matches + responses + dates + conversations
        ])

        do {
            try await databaseService.setBaselineMetrics(
                matches: matches,
                responses: responses,
                dates: dates,
                conversations: conversations
            )

            // Track baseline setup completed
            await analytics.track(.baselineSetupCompleted, category: .success, properties: [
                "matches": matches,
                "responses": responses,
                "dates": dates,
                "conversations": conversations,
                "total": matches + responses + dates + conversations
            ])

            // Track funnel step
            await analytics.trackFunnelStep(
                funnel: "success_tracking",
                step: "baseline_complete",
                order: 1
            )

            // Reload metrics
            await loadMetrics()

        } catch {
            print("Error setting baseline: \(error)")
            errorMessage = "Failed to set baseline metrics"
        }

        isLoading = false
    }

    func updateMetrics(matches: Int, responses: Int, dates: Int, conversations: Int) async {
        isLoading = true
        errorMessage = nil

        do {
            // Update current values
            currentMatches = matches
            currentResponses = responses
            currentDates = dates
            currentConversations = conversations

            let totalCurrent = matches + responses + dates + conversations
            let totalBaseline = baselineMatches + baselineResponses + baselineDates + baselineConversations
            let improvement = totalBaseline > 0 ? ((Double(totalCurrent) / Double(totalBaseline) - 1.0) * 100) : 0

            // Track metrics update
            await analytics.track(.metricsUpdated, category: .success, properties: [
                "week": weekNumber + 1,
                "matches": matches,
                "responses": responses,
                "dates": dates,
                "conversations": conversations,
                "total": totalCurrent,
                "improvement_percentage": Int(improvement)
            ])

            try await databaseService.updateCurrentMetrics(
                matches: matches,
                responses: responses,
                dates: dates,
                conversations: conversations,
                week: weekNumber + 1
            )

            // Increment week number
            weekNumber += 1

            // Check for milestone achievements
            await checkMilestones()

            // Create weekly snapshot
            try await databaseService.createWeeklySnapshot()

            // Reload all data
            await loadMetrics()

        } catch {
            print("Error updating metrics: \(error)")
            errorMessage = "Failed to update metrics"
        }

        isLoading = false
    }

    // MARK: - Private Methods

    private func checkMilestones() async {
        do {
            // Check for 3x improvement
            if improvementPercentage >= 300 && !milestones.contains(where: { $0.milestoneType == "3x_matches" }) {
                try await databaseService.recordMilestone(
                    type: "3x_matches",
                    improvementPercentage: improvementPercentage,
                    baseline: baselineMatches,
                    current: currentMatches
                )

                // Track milestone achievement
                await analytics.track(.milestoneReached, category: .success, properties: [
                    "milestone_type": "3x_matches",
                    "improvement_percentage": Int(improvementPercentage),
                    "baseline": baselineMatches,
                    "current": currentMatches
                ])

                // Show celebration
                await showCelebration()
            }

            // Check for 5x improvement
            if improvementPercentage >= 500 && !milestones.contains(where: { $0.milestoneType == "5x_matches" }) {
                try await databaseService.recordMilestone(
                    type: "5x_matches",
                    improvementPercentage: improvementPercentage,
                    baseline: baselineMatches,
                    current: currentMatches
                )

                // Track milestone achievement
                await analytics.track(.milestoneReached, category: .success, properties: [
                    "milestone_type": "5x_matches",
                    "improvement_percentage": Int(improvementPercentage),
                    "baseline": baselineMatches,
                    "current": currentMatches
                ])

                await showCelebration()
            }

            // Check for first date
            if currentDates > baselineDates && !milestones.contains(where: { $0.milestoneType == "first_date" }) {
                try await databaseService.recordMilestone(
                    type: "first_date",
                    improvementPercentage: 0,
                    baseline: baselineDates,
                    current: currentDates
                )

                // Track milestone achievement
                await analytics.track(.milestoneReached, category: .success, properties: [
                    "milestone_type": "first_date",
                    "baseline": baselineDates,
                    "current": currentDates
                ])
            }

            // Check if should show testimonial prompt
            if improvementPercentage >= 200 && shouldShowTestimonialPrompt() {
                showTestimonialPrompt = true
            }

            // Reload milestones
            milestones = try await databaseService.fetchSuccessMilestones()

        } catch {
            print("Error checking milestones: \(error)")
        }
    }

    private func shouldShowTestimonialPrompt() -> Bool {
        // Don't show if user has declined
        if UserDefaults.standard.bool(forKey: "hasDeclinedTestimonial") {
            return false
        }

        // Check if reminder date has passed
        if let reminderDate = UserDefaults.standard.object(forKey: "testimonialReminderDate") as? Date {
            return Date() >= reminderDate
        }

        // Show if not prompted before
        return !UserDefaults.standard.bool(forKey: "hasBeenPromptedForTestimonial")
    }

    func markTestimonialPromptShown() {
        UserDefaults.standard.set(true, forKey: "hasBeenPromptedForTestimonial")
    }

    private func showCelebration() async {
        // Post notification for celebration animation
        NotificationCenter.default.post(name: .showCelebration, object: nil)

        // Could also trigger haptic feedback here
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }

    func shareSuccess() {
        let text = """
        I improved my dating results by \(Int(improvementPercentage))% using RizzGPT! 🚀

        Before:
        • \(baselineMatches) matches/week
        • \(baselineResponses) responses/week
        • \(baselineDates) dates/week

        After:
        • \(currentMatches) matches/week
        • \(currentResponses) responses/week
        • \(currentDates) dates/week

        Try it yourself: https://www.rizzgpt.dev
        """

        let activityVC = UIActivityViewController(
            activityItems: [text],
            applicationActivities: nil
        )

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
    }
}

// MARK: - Notification Extension

extension Notification.Name {
    static let showCelebration = Notification.Name("showCelebration")
}

// MARK: - Supporting Models

struct SuccessStats {
    let improvementPercentage: Int
    let beforeMatches: Int
    let afterMatches: Int
    let beforeResponses: Int
    let afterResponses: Int
    let beforeDates: Int
    let afterDates: Int
    let weekNumber: Int
}

struct WeeklyDataPoint: Identifiable {
    let id = UUID()
    let week: Int
    let matchesCount: Int
    let responsesCount: Int
    let datesCount: Int
    let conversationsCount: Int
}

struct UserSuccessMilestone: Identifiable, Codable {
    let id: UUID
    let userId: UUID
    let milestoneType: String
    let achievedAt: Date
    let improvementPercentage: Double?
    let baselineValue: Int?
    let currentValue: Int?

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case milestoneType = "milestone_type"
        case achievedAt = "achieved_at"
        case improvementPercentage = "improvement_percentage"
        case baselineValue = "baseline_value"
        case currentValue = "current_value"
    }
}

struct UserSuccessMetric: Identifiable, Codable {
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
