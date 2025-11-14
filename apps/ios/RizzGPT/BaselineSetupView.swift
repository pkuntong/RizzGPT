//
//  BaselineSetupView.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 11/12/25.
//

import SwiftUI

struct BaselineSetupView: View {
    @ObservedObject var viewModel: SuccessTrackerViewModel
    @Environment(\.dismiss) var dismiss

    @State private var matches = ""
    @State private var responses = ""
    @State private var dates = ""
    @State private var conversations = ""
    @State private var isLoading = false

    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    colors: [Color.purple.opacity(0.1), Color.pink.opacity(0.05)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 32) {
                        // Header
                        VStack(spacing: 16) {
                            Image(systemName: "chart.bar.fill")
                                .font(.system(size: 60))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.purple, .pink],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )

                            Text("Set Your Baseline")
                                .font(.title.bold())

                            Text("Let's establish your current dating metrics from the past 2 weeks. Be honest - this helps us show your real improvement!")
                                .font(.body)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }
                        .padding(.top, 32)

                        // Input Fields
                        VStack(spacing: 20) {
                            MetricInputField(
                                title: "Matches per Week",
                                icon: "heart.fill",
                                color: .pink,
                                value: $matches,
                                placeholder: "e.g., 2"
                            )

                            MetricInputField(
                                title: "Responses per Week",
                                icon: "message.fill",
                                color: .blue,
                                value: $responses,
                                placeholder: "e.g., 1"
                            )

                            MetricInputField(
                                title: "Dates per Week",
                                icon: "calendar.badge.plus",
                                color: .green,
                                value: $dates,
                                placeholder: "e.g., 0"
                            )

                            MetricInputField(
                                title: "Conversations per Week",
                                icon: "bubble.left.and.bubble.right.fill",
                                color: .orange,
                                value: $conversations,
                                placeholder: "e.g., 3"
                            )
                        }
                        .padding(.horizontal)

                        // Tips
                        VStack(alignment: .leading, spacing: 12) {
                            Label {
                                Text("Count all dating apps (Tinder, Bumble, Hinge, etc.)")
                                    .font(.caption)
                            } icon: {
                                Image(systemName: "info.circle.fill")
                                    .foregroundColor(.purple)
                            }

                            Label {
                                Text("Use your average from the past 2 weeks")
                                    .font(.caption)
                            } icon: {
                                Image(systemName: "calendar")
                                    .foregroundColor(.purple)
                            }

                            Label {
                                Text("It's okay if some numbers are 0!")
                                    .font(.caption)
                            } icon: {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                            }
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .padding(.horizontal)

                        // Save Button
                        Button(action: {
                            Task {
                                await saveBaseline()
                            }
                        }) {
                            HStack {
                                if isLoading {
                                    ProgressView()
                                        .tint(.white)
                                } else {
                                    Text("Start Tracking")
                                        .font(.headline)
                                }
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                isValid
                                ? LinearGradient(
                                    colors: [.purple, .pink],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                                : LinearGradient(
                                    colors: [.gray, .gray],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(16)
                        }
                        .disabled(!isValid || isLoading)
                        .padding(.horizontal)
                        .padding(.bottom, 32)
                    }
                }
            }
            .navigationTitle("Baseline Metrics")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    // MARK: - Computed Properties

    private var isValid: Bool {
        guard let m = Int(matches),
              let r = Int(responses),
              let d = Int(dates),
              let c = Int(conversations) else { return false }
        return m >= 0 && r >= 0 && d >= 0 && c >= 0
    }

    // MARK: - Private Methods

    private func saveBaseline() async {
        isLoading = true

        await viewModel.setBaseline(
            matches: Int(matches) ?? 0,
            responses: Int(responses) ?? 0,
            dates: Int(dates) ?? 0,
            conversations: Int(conversations) ?? 0
        )

        isLoading = false
        dismiss()
    }
}

// MARK: - Update Metrics View

struct UpdateMetricsView: View {
    @ObservedObject var viewModel: SuccessTrackerViewModel
    @Environment(\.dismiss) var dismiss

    @State private var matches = ""
    @State private var responses = ""
    @State private var dates = ""
    @State private var conversations = ""
    @State private var isLoading = false

    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color.purple.opacity(0.1), Color.pink.opacity(0.05)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 32) {
                        // Header
                        VStack(spacing: 16) {
                            Image(systemName: "chart.line.uptrend.xyaxis")
                                .font(.system(size: 60))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.green, .mint],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )

                            Text("Update Your Progress")
                                .font(.title.bold())

                            Text("Enter your current dating metrics for this week (Week \(viewModel.weekNumber + 1))")
                                .font(.body)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }
                        .padding(.top, 32)

                        // Current Stats Reminder
                        VStack(spacing: 12) {
                            Text("Your Baseline (Week 1)")
                                .font(.caption.bold())
                                .foregroundColor(.secondary)

                            HStack(spacing: 20) {
                                QuickStat(value: viewModel.baselineMatches, label: "Matches", color: .pink)
                                QuickStat(value: viewModel.baselineResponses, label: "Responses", color: .blue)
                                QuickStat(value: viewModel.baselineDates, label: "Dates", color: .green)
                            }
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .padding(.horizontal)

                        // Input Fields
                        VStack(spacing: 20) {
                            MetricInputField(
                                title: "Matches This Week",
                                icon: "heart.fill",
                                color: .pink,
                                value: $matches,
                                placeholder: "\(viewModel.currentMatches)"
                            )

                            MetricInputField(
                                title: "Responses This Week",
                                icon: "message.fill",
                                color: .blue,
                                value: $responses,
                                placeholder: "\(viewModel.currentResponses)"
                            )

                            MetricInputField(
                                title: "Dates This Week",
                                icon: "calendar.badge.plus",
                                color: .green,
                                value: $dates,
                                placeholder: "\(viewModel.currentDates)"
                            )

                            MetricInputField(
                                title: "Conversations This Week",
                                icon: "bubble.left.and.bubble.right.fill",
                                color: .orange,
                                value: $conversations,
                                placeholder: "\(viewModel.currentConversations)"
                            )
                        }
                        .padding(.horizontal)

                        // Update Button
                        Button(action: {
                            Task {
                                await updateMetrics()
                            }
                        }) {
                            HStack {
                                if isLoading {
                                    ProgressView()
                                        .tint(.white)
                                } else {
                                    Text("Update Metrics")
                                        .font(.headline)
                                }
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                isValid
                                ? LinearGradient(
                                    colors: [.green, .mint],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                                : LinearGradient(
                                    colors: [.gray, .gray],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(16)
                        }
                        .disabled(!isValid || isLoading)
                        .padding(.horizontal)
                        .padding(.bottom, 32)
                    }
                }
            }
            .navigationTitle("Update Progress")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .onAppear {
            // Pre-fill with current values
            matches = "\(viewModel.currentMatches)"
            responses = "\(viewModel.currentResponses)"
            dates = "\(viewModel.currentDates)"
            conversations = "\(viewModel.currentConversations)"
        }
    }

    private var isValid: Bool {
        guard let m = Int(matches),
              let r = Int(responses),
              let d = Int(dates),
              let c = Int(conversations) else { return false }
        return m >= 0 && r >= 0 && d >= 0 && c >= 0
    }

    private func updateMetrics() async {
        isLoading = true

        await viewModel.updateMetrics(
            matches: Int(matches) ?? 0,
            responses: Int(responses) ?? 0,
            dates: Int(dates) ?? 0,
            conversations: Int(conversations) ?? 0
        )

        isLoading = false
        dismiss()
    }
}

// MARK: - Supporting Views

struct MetricInputField: View {
    let title: String
    let icon: String
    let color: Color
    @Binding var value: String
    let placeholder: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundColor(color)
                Text(title)
                    .font(.headline)
            }

            HStack {
                TextField(placeholder, text: $value)
                    .keyboardType(.numberPad)
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(12)

                Text("per week")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct QuickStat: View {
    let value: Int
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(.title2.bold())
                .foregroundColor(color)
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Share Success View

struct ShareSuccessView: View {
    let stats: SuccessStats
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Success Card Preview
                    successCard
                        .frame(width: 350, height: 500)
                        .shadow(radius: 20)

                    // Share Instructions
                    Text("Take a screenshot or tap the button below to share")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    // Share Button
                    Button(action: shareSuccess) {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                            Text("Share My Success")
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
                    .padding(.horizontal)
                }
                .padding()
            }
            .navigationTitle("Share Your Success")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var successCard: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color.purple, Color.pink, Color.orange],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(spacing: 32) {
                Spacer()

                // Logo
                Text("RizzGPT")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white)

                // Main stat
                VStack(spacing: 8) {
                    Text("MY DATING GLOW-UP")
                        .font(.caption.bold())
                        .foregroundColor(.white.opacity(0.8))

                    Text("+\(stats.improvementPercentage)%")
                        .font(.system(size: 80, weight: .black))
                        .foregroundColor(.white)

                    Text("IMPROVEMENT")
                        .font(.title3.bold())
                        .foregroundColor(.white.opacity(0.9))
                }

                // Before/After Grid
                HStack(spacing: 40) {
                    VStack(spacing: 12) {
                        Text("BEFORE")
                            .font(.caption2.bold())
                            .foregroundColor(.white.opacity(0.7))

                        VStack(spacing: 8) {
                            StatRow(icon: "heart.fill", value: "\(stats.beforeMatches)")
                            StatRow(icon: "message.fill", value: "\(stats.beforeResponses)")
                            StatRow(icon: "calendar", value: "\(stats.beforeDates)")
                        }
                    }

                    Image(systemName: "arrow.right")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundColor(.white)

                    VStack(spacing: 12) {
                        Text("AFTER")
                            .font(.caption2.bold())
                            .foregroundColor(.white.opacity(0.7))

                        VStack(spacing: 8) {
                            StatRow(icon: "heart.fill", value: "\(stats.afterMatches)")
                            StatRow(icon: "message.fill", value: "\(stats.afterResponses)")
                            StatRow(icon: "calendar", value: "\(stats.afterDates)")
                        }
                    }
                }

                Spacer()

                // CTA
                VStack(spacing: 8) {
                    Text("Try it yourself:")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))

                    Text("RizzGPT.dev")
                        .font(.title2.bold())
                        .foregroundColor(.white)
                }

                Spacer()
            }
            .padding(40)
        }
        .cornerRadius(20)
    }

    private func shareSuccess() {
        let text = """
        I improved my dating results by \(stats.improvementPercentage)% using RizzGPT! 🚀

        Before: \(stats.beforeMatches) matches/week
        After: \(stats.afterMatches) matches/week

        Try it: https://www.rizzgpt.dev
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

struct StatRow: View {
    let icon: String
    let value: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption)
            Text(value)
                .font(.title3.bold())
        }
        .foregroundColor(.white)
    }
}

// MARK: - Previews

#Preview("Baseline Setup") {
    BaselineSetupView(viewModel: SuccessTrackerViewModel())
}

#Preview("Update Metrics") {
    UpdateMetricsView(viewModel: SuccessTrackerViewModel())
}

#Preview("Share Success") {
    let previewStats = SuccessStats(
        improvementPercentage: 300,
        beforeMatches: 2,
        afterMatches: 6,
        beforeResponses: 1,
        afterResponses: 5,
        beforeDates: 0,
        afterDates: 2,
        weekNumber: 4
    )
    
    return ShareSuccessView(stats: previewStats)
}
