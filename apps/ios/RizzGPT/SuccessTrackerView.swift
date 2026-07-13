//
//  SuccessTrackerView.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 11/12/25.
//

import SwiftUI
import Charts

struct SuccessTrackerView: View {
    @StateObject private var viewModel = SuccessTrackerViewModel()
    @EnvironmentObject var analytics: AnalyticsService
    @State private var showBaselineSetup = false
    @State private var showShareSheet = false
    @State private var showUpdateMetrics = false

    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [Color.purple.opacity(0.3), Color.pink.opacity(0.2)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        if viewModel.hasBaseline {
                            // Hero Stats Card
                            successStatsCard

                            // Improvement Badge
                            if viewModel.improvementPercentage >= 100 {
                                improvementBadge
                            }

                            // Stats Grid
                            statsGrid

                            // Weekly Progress Chart
                            if !viewModel.weeklyData.isEmpty {
                                weeklyProgressSection
                            }

                            // Milestones Section
                            if !viewModel.milestones.isEmpty {
                                milestonesSection
                            }

                            // Action Buttons
                            actionButtons

                        } else {
                            // First-time setup card
                            baselineSetupCard
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Your Success")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showBaselineSetup) {
                BaselineSetupView(viewModel: viewModel)
            }
            .sheet(isPresented: $showUpdateMetrics) {
                UpdateMetricsView(viewModel: viewModel)
            }
            .sheet(isPresented: $showShareSheet) {
                ShareSuccessView(stats: viewModel.successStats)
            }
            .sheet(isPresented: $viewModel.showTestimonialPrompt) {
                TestimonialPromptView(
                    improvementPercentage: Int(viewModel.improvementPercentage),
                    onSubmit: {
                        viewModel.markTestimonialPromptShown()
                        Task {
                            await DatabaseService.shared.trackFeatureUsageAnalytics(feature: "testimonial_prompted")
                        }
                    }
                )
            }
            .withBetaFeedback(screen: "SuccessTracker")
            .onAppear {
                Task {
                    await analytics.trackScreen("SuccessTracker")
                    await viewModel.loadMetrics()
                }
            }
        }
    }

    // MARK: - Success Stats Card

    private var successStatsCard: some View {
        VStack(spacing: 16) {
            Text("Your Dating Success")
                .font(.title2.bold())
                .foregroundColor(.primary)

            // Main improvement percentage
            if viewModel.improvementPercentage > 0 {
                VStack(spacing: 8) {
                    Text("+\(Int(viewModel.improvementPercentage))%")
                        .font(.system(size: 60, weight: .black))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.green, .mint],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )

                    Text("Overall Improvement")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 8)
            }

            Text("Week \(viewModel.weekNumber)")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.purple.opacity(0.1))
                .cornerRadius(12)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
    }

    // MARK: - Improvement Badge

    private var improvementBadge: some View {
        HStack(spacing: 12) {
            Image(systemName: viewModel.improvementPercentage >= 300 ? "star.fill" : "chart.line.uptrend.xyaxis")
                .font(.title2)

            VStack(alignment: .leading, spacing: 4) {
                if viewModel.improvementPercentage >= 300 {
                    Text("3X IMPROVEMENT ACHIEVED! 🎉")
                        .font(.headline)
                        .fontWeight(.bold)
                    Text("You're crushing it!")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else if viewModel.improvementPercentage >= 200 {
                    Text("2X IMPROVEMENT! 🔥")
                        .font(.headline)
                        .fontWeight(.bold)
                    Text("Keep going to hit 3x!")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    Text("Great Progress!")
                        .font(.headline)
                        .fontWeight(.bold)
                    Text("You're on the right track")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()
        }
        .padding()
        .background(
            viewModel.improvementPercentage >= 300
            ? Color.green.opacity(0.15)
            : Color.purple.opacity(0.15)
        )
        .cornerRadius(16)
    }

    // MARK: - Stats Grid

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            StatCard(
                title: "Matches",
                baseline: viewModel.baselineMatches,
                current: viewModel.currentMatches,
                icon: "heart.fill",
                color: .pink
            )

            StatCard(
                title: "Responses",
                baseline: viewModel.baselineResponses,
                current: viewModel.currentResponses,
                icon: "message.fill",
                color: .blue
            )

            StatCard(
                title: "Dates",
                baseline: viewModel.baselineDates,
                current: viewModel.currentDates,
                icon: "calendar.badge.plus",
                color: .green
            )

            StatCard(
                title: "Conversations",
                baseline: viewModel.baselineConversations,
                current: viewModel.currentConversations,
                icon: "bubble.left.and.bubble.right.fill",
                color: .orange
            )
        }
    }

    // MARK: - Weekly Progress Chart

    private var weeklyProgressSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Weekly Trend")
                .font(.headline)
                .padding(.horizontal)

            Chart(viewModel.weeklyData) { dataPoint in
                LineMark(
                    x: .value("Week", "W\(dataPoint.week)"),
                    y: .value("Matches", dataPoint.matchesCount)
                )
                .foregroundStyle(.pink)
                .interpolationMethod(.catmullRom)

                PointMark(
                    x: .value("Week", "W\(dataPoint.week)"),
                    y: .value("Matches", dataPoint.matchesCount)
                )
                .foregroundStyle(.pink)
            }
            .frame(height: 200)
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(16)
        }
    }

    // MARK: - Milestones Section

    private var milestonesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Milestones Achieved")
                .font(.headline)
                .padding(.horizontal)

            ForEach(viewModel.milestones, id: \.id) { milestone in
                HStack(spacing: 16) {
                    Image(systemName: milestoneIcon(for: milestone.milestoneType))
                        .font(.title2)
                        .foregroundColor(.yellow)
                        .frame(width: 50, height: 50)
                        .background(Color.yellow.opacity(0.15))
                        .cornerRadius(12)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(milestoneTitle(for: milestone.milestoneType))
                            .font(.headline)

                        Text(milestone.achievedAt, style: .date)
                            .font(.caption)
                            .foregroundColor(.secondary)

                        if let improvement = milestone.improvementPercentage {
                            Text("+\(Int(improvement))% improvement")
                                .font(.caption)
                                .foregroundColor(.green)
                        }
                    }

                    Spacer()
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(16)
            }
        }
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button(action: { showUpdateMetrics = true }) {
                HStack {
                    Image(systemName: "chart.bar.fill")
                    Text("Update My Metrics")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    LinearGradient(
                        colors: [.purple, .pink],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(16)
            }

            if viewModel.improvementPercentage >= 100 {
                Button(action: {
                    Task {
                        await analytics.track(.successCardShared, category: .viralLoop, properties: [
                            "improvement_percentage": Int(viewModel.improvementPercentage),
                            "trigger": "success_card_button"
                        ])
                    }
                    showShareSheet = true
                }) {
                    HStack {
                        Image(systemName: "square.and.arrow.up")
                        Text("Share My Success Story")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .cornerRadius(16)
                }
            }
        }
    }

    // MARK: - Baseline Setup Card

    private var baselineSetupCard: some View {
        VStack(spacing: 24) {
            Image(systemName: "chart.bar.doc.horizontal")
                .font(.system(size: 80))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.purple, .pink],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            VStack(spacing: 12) {
                Text("Track Your Dating Success")
                    .font(.title.bold())
                    .multilineTextAlignment(.center)

                Text("Set your baseline metrics to see how RizzGPT improves your dating results over time")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            VStack(alignment: .leading, spacing: 16) {
                FeatureBullet(icon: "heart.fill", text: "Track matches per week", color: .pink)
                FeatureBullet(icon: "message.fill", text: "Monitor response rates", color: .blue)
                FeatureBullet(icon: "calendar", text: "Count dates", color: .green)
                FeatureBullet(icon: "chart.line.uptrend.xyaxis", text: "See your improvement %", color: .purple)
            }
            .padding(.horizontal)

            Button(action: { showBaselineSetup = true }) {
                Text("Set Baseline Metrics")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [.purple, .pink],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(16)
            }
            .padding(.horizontal)
        }
        .padding(32)
        .background(Color(.systemBackground))
        .cornerRadius(24)
        .shadow(color: .black.opacity(0.1), radius: 20, x: 0, y: 10)
    }

    // MARK: - Helper Functions

    private func milestoneIcon(for type: String) -> String {
        switch type {
        case "3x_matches": return "star.fill"
        case "5x_matches": return "crown.fill"
        case "first_date": return "calendar.badge.checkmark"
        case "first_match_improvement": return "heart.fill"
        default: return "sparkles"
        }
    }

    private func milestoneTitle(for type: String) -> String {
        switch type {
        case "3x_matches": return "3X Matches Achieved!"
        case "5x_matches": return "5X Matches - Legendary!"
        case "first_date": return "First Date Success"
        case "first_match_improvement": return "First Improvement"
        default: return "Milestone Achieved"
        }
    }
}

// MARK: - Stat Card Component

struct StatCard: View {
    let title: String
    let baseline: Int
    let current: Int
    let icon: String
    let color: Color

    private var improvement: Double {
        guard baseline > 0 else { return current > 0 ? 100 : 0 }
        return Double(current - baseline) / Double(baseline) * 100
    }

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
                .frame(width: 50, height: 50)
                .background(color.opacity(0.15))
                .cornerRadius(12)

            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)

            Text("\(current)")
                .font(.title.bold())
                .foregroundColor(.primary)

            HStack(spacing: 4) {
                Image(systemName: improvement >= 0 ? "arrow.up.right" : "arrow.down.right")
                    .font(.caption2)
                Text(String(format: "%.0f%%", abs(improvement)))
                    .font(.caption.bold())
            }
            .foregroundColor(improvement >= 0 ? .green : .red)

            Text("from \(baseline)")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

// MARK: - Feature Bullet Component

struct FeatureBullet: View {
    let icon: String
    let text: String
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
                .frame(width: 32, height: 32)

            Text(text)
                .font(.body)
                .foregroundColor(.primary)

            Spacer()
        }
    }
}

// MARK: - Preview

#Preview {
    SuccessTrackerView()
        .environmentObject(AuthService.shared)
}
