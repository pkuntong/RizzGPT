//
//  ReferralView.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 11/13/25.
//

import SwiftUI
import Combine

struct ReferralView: View {
    @StateObject private var viewModel = ReferralViewModel()
    @EnvironmentObject var analytics: AnalyticsService
    @State private var showShareSheet = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 32) {
                    // Header
                    headerSection

                    // Referral code card
                    if let code = viewModel.referralCode {
                        referralCodeCard(code: code)
                    }

                    // How it works
                    howItWorksSection

                    // Stats
                    if viewModel.totalReferrals > 0 {
                        statsSection
                    }

                    // Referral history
                    if !viewModel.referrals.isEmpty {
                        referralHistorySection
                    }

                    // Pending rewards
                    if !viewModel.pendingRewards.isEmpty {
                        pendingRewardsSection
                    }
                }
                .padding()
            }
            .navigationTitle("Referral Program")
            .navigationBarTitleDisplayMode(.large)
            .refreshable {
                await viewModel.loadReferralData()
            }
        }
        .withBetaFeedback(screen: "Referral")
        .task {
            await analytics.trackScreen("Referral")
            await viewModel.loadReferralData()
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: [viewModel.shareText])
        }
    }

    // MARK: - Header Section

    private var headerSection: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.green.opacity(0.2), .mint.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)

                Image(systemName: "gift.fill")
                    .font(.system(size: 50))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.green, .mint],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }

            Text("Give 1 Month, Get 1 Month")
                .font(.title.bold())
                .multilineTextAlignment(.center)

            Text("Share RizzGPT with friends and you'll both get 1 month of premium free!")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
    }

    // MARK: - Referral Code Card

    private func referralCodeCard(code: String) -> some View {
        VStack(spacing: 20) {
            Text("Your Referral Code")
                .font(.headline)
                .foregroundColor(.primary)

            // Code display
            Text(code)
                .font(.system(size: 48, weight: .black, design: .monospaced))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.green, .mint],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(16)

            // Action buttons
            HStack(spacing: 12) {
                Button(action: {
                    Task {
                        await analytics.track(.referralLinkCopied, category: .viralLoop, properties: [
                            "code": code,
                            "total_referrals": viewModel.totalReferrals
                        ])
                    }
                    UIPasteboard.general.string = viewModel.referralLink
                    let generator = UINotificationFeedbackGenerator()
                    generator.notificationOccurred(.success)
                }) {
                    HStack {
                        Image(systemName: "link")
                        Text("Copy Link")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .cornerRadius(12)
                }

                Button(action: {
                    Task {
                        await analytics.track(.referralLinkShared, category: .viralLoop, properties: [
                            "code": code,
                            "method": "system_share_sheet",
                            "total_referrals": viewModel.totalReferrals
                        ])
                    }
                    showShareSheet = true
                }) {
                    HStack {
                        Image(systemName: "square.and.arrow.up")
                        Text("Share")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [.green, .mint],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(12)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
    }

    // MARK: - How It Works

    private var howItWorksSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("How It Works")
                .font(.title2.bold())

            VStack(alignment: .leading, spacing: 16) {
                StepRow(
                    number: 1,
                    icon: "square.and.arrow.up",
                    title: "Share your code",
                    description: "Send your unique link to friends"
                )

                StepRow(
                    number: 2,
                    icon: "person.badge.plus",
                    title: "They sign up",
                    description: "They use your code when joining"
                )

                StepRow(
                    number: 3,
                    icon: "creditcard",
                    title: "They subscribe",
                    description: "They become a premium member"
                )

                StepRow(
                    number: 4,
                    icon: "gift",
                    title: "You both win!",
                    description: "You each get 1 month free"
                )
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }

    // MARK: - Stats Section

    private var statsSection: some View {
        VStack(spacing: 16) {
            Text("Your Stats")
                .font(.title2.bold())

            HStack(spacing: 16) {
                ReferralStatCard(
                    icon: "person.2.fill",
                    value: "\(viewModel.totalReferrals)",
                    label: "Total Referrals",
                    color: .blue
                )

                ReferralStatCard(
                    icon: "checkmark.circle.fill",
                    value: "\(viewModel.convertedReferrals)",
                    label: "Converted",
                    color: .green
                )

                ReferralStatCard(
                    icon: "calendar",
                    value: "\(viewModel.pendingRewardDays)",
                    label: "Free Days",
                    color: .purple
                )
            }
        }
    }

    // MARK: - Referral History

    private var referralHistorySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Recent Referrals")
                .font(.title2.bold())

            ForEach(viewModel.referrals.prefix(5), id: \.id) { referral in
                HStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(referral.isConverted ? Color.green.opacity(0.15) : Color.gray.opacity(0.15))
                            .frame(width: 50, height: 50)

                        Image(systemName: referral.isConverted ? "checkmark" : "clock")
                            .font(.title3)
                            .foregroundColor(referral.isConverted ? .green : .gray)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(referral.isConverted ? "Converted!" : "Pending")
                            .font(.headline)
                            .foregroundColor(.primary)

                        Text(referral.signupAt, style: .date)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    if referral.isConverted {
                        Text("+30 days")
                            .font(.caption.bold())
                            .foregroundColor(.green)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.green.opacity(0.15))
                            .cornerRadius(8)
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(12)
            }
        }
    }

    // MARK: - Pending Rewards

    private var pendingRewardsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Pending Rewards")
                .font(.title2.bold())

            ForEach(viewModel.pendingRewards, id: \.id) { reward in
                HStack(spacing: 16) {
                    Image(systemName: "gift.fill")
                        .font(.title2)
                        .foregroundColor(.purple)
                        .frame(width: 50, height: 50)
                        .background(Color.purple.opacity(0.15))
                        .cornerRadius(12)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(reward.rewardValue) days premium")
                            .font(.headline)

                        Text("Apply in Settings")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    Button(action: {
                        Task {
                            await viewModel.applyReward(reward.id)
                        }
                    }) {
                        Text("Apply")
                            .font(.caption.bold())
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.purple)
                            .cornerRadius(8)
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(12)
            }
        }
    }
}

// MARK: - Step Row Component

struct StepRow: View {
    let number: Int
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.15))
                    .frame(width: 50, height: 50)

                Text("\(number)")
                    .font(.title3.bold())
                    .foregroundColor(.green)
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Image(systemName: icon)
                        .font(.caption)
                        .foregroundColor(.green)

                    Text(title)
                        .font(.headline)
                        .foregroundColor(.primary)
                }

                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
    }
}

// MARK: - Stat Card Component

struct ReferralStatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
                .frame(width: 50, height: 50)
                .background(color.opacity(0.15))
                .cornerRadius(12)

            Text(value)
                .font(.title.bold())
                .foregroundColor(.primary)

            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - View Model

@MainActor
class ReferralViewModel: ObservableObject {
    @Published var referralCode: String?
    @Published var totalReferrals = 0
    @Published var convertedReferrals = 0
    @Published var pendingRewardDays = 0
    @Published var referrals: [ReferralItem] = []
    @Published var pendingRewards: [ReferralReward] = []
    @Published var isLoading = false

    private let databaseService = DatabaseService.shared
    private let authService = AuthService.shared

    var referralLink: String {
        guard let code = referralCode else { return "https://www.rizzgpt.dev" }
        return "https://www.rizzgpt.dev?ref=\(code)"
    }

    var shareText: String {
        """
        Try RizzGPT - the AI dating coach that helped me 3x my matches! 🚀

        Use my code \(referralCode ?? "CODE") and we'll both get 1 month of premium free!

        \(referralLink)
        """
    }

    func loadReferralData() async {
        isLoading = true

        do {
            // Load referral code and stats
            let stats = try await databaseService.fetchReferralStats()
            self.referralCode = stats.code
            self.totalReferrals = stats.totalReferrals
            self.convertedReferrals = stats.convertedReferrals
            self.pendingRewardDays = stats.pendingRewardDays

            // Load referral history
            self.referrals = try await databaseService.fetchReferralHistory()

            // Load pending rewards
            self.pendingRewards = try await databaseService.fetchPendingRewards()

        } catch {
            print("Error loading referral data: \(error)")
        }

        isLoading = false
    }

    func applyReward(_ rewardId: UUID) async {
        do {
            try await databaseService.applyReferralReward(rewardId)
            await loadReferralData()

            // Show success notification
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        } catch {
            print("Error applying reward: \(error)")
        }
    }
}

// MARK: - Models

struct ReferralStats {
    let code: String
    let totalReferrals: Int
    let convertedReferrals: Int
    let pendingRewardDays: Int
}

struct ReferralItem: Identifiable {
    let id: UUID
    let signupAt: Date
    let isConverted: Bool
}

struct ReferralReward: Identifiable {
    let id: UUID
    let rewardType: String
    let rewardValue: Int
    let expiresAt: Date?
}

// MARK: - Preview

#Preview {
    ReferralView()
}
