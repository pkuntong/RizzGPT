//
//  ShareSuccessView.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 11/13/25.
//

import SwiftUI

struct ShareSuccessView: View {
    @Environment(\.dismiss) var dismiss
    let stats: SuccessStats
    @State private var renderedImage: UIImage?
    @State private var isSharing = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Preview of shareable card
                    SuccessCardView(stats: stats)
                        .padding()

                    // Share options
                    VStack(spacing: 16) {
                        Text("Share Your Success Story")
                            .font(.title2.bold())
                            .multilineTextAlignment(.center)

                        Text("Inspire others and spread the word about RizzGPT!")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)

                        // Share buttons
                        VStack(spacing: 12) {
                            ShareButton(
                                icon: "square.and.arrow.up",
                                title: "Share Everywhere",
                                subtitle: "Instagram, Twitter, Messages, etc.",
                                color: .purple
                            ) {
                                shareImage()
                            }

                            ShareButton(
                                icon: "photo",
                                title: "Save to Photos",
                                subtitle: "Save and post later",
                                color: .blue
                            ) {
                                saveToPhotos()
                            }

                            ShareButton(
                                icon: "link",
                                title: "Copy Referral Link",
                                subtitle: "Get 1 month free for each referral",
                                color: .green
                            ) {
                                copyReferralLink()
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Share Success")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            renderCardAsImage()
        }
    }

    private func renderCardAsImage() {
        let cardView = SuccessCardView(stats: stats)
            .frame(width: 1080, height: 1920) // Instagram Story dimensions
            .background(Color.white)

        let renderer = ImageRenderer(content: cardView)
        renderer.scale = 3.0 // High resolution

        if let image = renderer.uiImage {
            renderedImage = image
        }
    }

    private func shareImage() {
        guard let image = renderedImage else { return }

        let activityVC = UIActivityViewController(
            activityItems: [image, generateShareText()],
            applicationActivities: nil
        )

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
    }

    private func saveToPhotos() {
        guard let image = renderedImage else { return }

        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)

        // Show success message
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }

    private func copyReferralLink() {
        // TODO: Implement actual referral system
        let referralLink = "https://www.rizzgpt.dev?ref=USER123"
        UIPasteboard.general.string = referralLink

        // Show success feedback
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }

    private func generateShareText() -> String {
        """
        I improved my dating results by \(stats.improvementPercentage)% using RizzGPT! 🚀

        Before:
        • \(stats.beforeMatches) matches/week
        • \(stats.beforeResponses) responses/week
        • \(stats.beforeDates) dates/week

        After:
        • \(stats.afterMatches) matches/week
        • \(stats.afterResponses) responses/week
        • \(stats.afterDates) dates/week

        Try it yourself: https://www.rizzgpt.dev
        """
    }
}

// MARK: - Success Card View (Shareable Image)

struct SuccessCardView: View {
    let stats: SuccessStats

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color(red: 0.5, green: 0.0, blue: 0.8),
                    Color(red: 0.8, green: 0.0, blue: 0.5)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(spacing: 0) {
                Spacer()

                // Main content
                VStack(spacing: 40) {
                    // Emoji celebration
                    Text("🎉")
                        .font(.system(size: 100))

                    // Main stat
                    VStack(spacing: 12) {
                        Text("+\(stats.improvementPercentage)%")
                            .font(.system(size: 120, weight: .black))
                            .foregroundColor(.white)

                        Text("IMPROVEMENT")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white.opacity(0.9))
                            .tracking(4)
                    }

                    // Stats grid
                    HStack(spacing: 40) {
                        StatColumn(
                            icon: "💕",
                            label: "MATCHES",
                            before: stats.beforeMatches,
                            after: stats.afterMatches
                        )

                        StatColumn(
                            icon: "💬",
                            label: "RESPONSES",
                            before: stats.beforeResponses,
                            after: stats.afterResponses
                        )

                        StatColumn(
                            icon: "📅",
                            label: "DATES",
                            before: stats.beforeDates,
                            after: stats.afterDates
                        )
                    }
                    .padding(.horizontal, 60)

                    // Timeframe
                    Text("In just \(stats.weekNumber) weeks")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(.white.opacity(0.9))
                }

                Spacer()

                // Branding footer
                VStack(spacing: 16) {
                    HStack(spacing: 12) {
                        Image(systemName: "heart.fill")
                            .font(.system(size: 36))
                            .foregroundColor(.white)

                        Text("RizzGPT")
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(.white)
                    }

                    Text("Your AI Dating Coach")
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))

                    Text("www.rizzgpt.dev")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white.opacity(0.8))
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(12)
                }
                .padding(.bottom, 60)
            }
        }
        .aspectRatio(9/16, contentMode: .fit) // Instagram Story ratio
    }
}

// MARK: - Stat Column

struct StatColumn: View {
    let icon: String
    let label: String
    let before: Int
    let after: Int

    var body: some View {
        VStack(spacing: 12) {
            Text(icon)
                .font(.system(size: 48))

            Text(label)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white.opacity(0.8))
                .tracking(2)

            VStack(spacing: 4) {
                Text("\(before)")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))

                Image(systemName: "arrow.down")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)

                Text("\(after)")
                    .font(.system(size: 40, weight: .black))
                    .foregroundColor(.white)
            }
        }
    }
}

// MARK: - Share Button

struct ShareButton: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 56, height: 56)

                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundColor(color)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.body.bold())
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(16)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview

#Preview {
    ShareSuccessView(
        stats: SuccessStats(
            improvementPercentage: 300,
            beforeMatches: 2,
            afterMatches: 8,
            beforeResponses: 1,
            afterResponses: 6,
            beforeDates: 0,
            afterDates: 3,
            weekNumber: 4
        )
    )
}
