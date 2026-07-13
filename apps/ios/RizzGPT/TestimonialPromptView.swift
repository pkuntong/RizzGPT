//
//  TestimonialPromptView.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 11/13/25.
//

import SwiftUI

struct TestimonialPromptView: View {
    @Environment(\.dismiss) var dismiss
    let improvementPercentage: Int
    let onSubmit: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    Spacer()
                        .frame(height: 20)

                    // Success Animation
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.green.opacity(0.3), Color.mint.opacity(0.2)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 140, height: 140)

                        Image(systemName: "star.fill")
                            .font(.system(size: 70))
                            .foregroundColor(.yellow)
                            .shadow(color: .yellow.opacity(0.5), radius: 10)
                    }

                    // Congratulations
                    VStack(spacing: 12) {
                        Text("You're Crushing It! 🎉")
                            .font(.system(size: 32, weight: .bold))
                            .multilineTextAlignment(.center)

                        Text("You've improved by \(improvementPercentage)%!")
                            .font(.title2.bold())
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.green, .mint],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    }

                    // Value Proposition
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Help Others Like You:")
                            .font(.headline)
                            .foregroundColor(.primary)

                        BulletPointRow(
                            icon: "text.bubble.fill",
                            text: "Share your success story",
                            detail: "Takes 2 minutes",
                            color: .blue
                        )

                        BulletPointRow(
                            icon: "gift.fill",
                            text: "Get 3 FREE months premium",
                            detail: "$60 value",
                            color: .purple
                        )

                        BulletPointRow(
                            icon: "star.fill",
                            text: "Be featured on our website",
                            detail: "Inspire others",
                            color: .yellow
                        )
                    }
                    .padding(20)
                    .background(Color(.systemGray6))
                    .cornerRadius(16)
                    .padding(.horizontal)

                    // Testimonial Preview
                    VStack(spacing: 12) {
                        Text("Example:")
                            .font(.caption.bold())
                            .foregroundColor(.secondary)

                        Text("\"RizzGPT helped me go from 2 matches/week to 8. I finally got a date after 3 months of nothing!\" - Alex M.")
                            .font(.subheadline)
                            .italic()
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding()
                            .background(Color(.systemGray5))
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)

                    // Action Buttons
                    VStack(spacing: 16) {
                        Button(action: {
                            openTestimonialSurvey()
                            onSubmit()
                            dismiss()
                        }) {
                            HStack {
                                Image(systemName: "square.and.pencil")
                                Text("Share My Story (Get 3 Free Months)")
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
                            .cornerRadius(16)
                            .shadow(color: .green.opacity(0.3), radius: 10, x: 0, y: 5)
                        }

                        Button(action: {
                            // Remind me later (show again in 1 week)
                            let oneWeekFromNow = Date().addingTimeInterval(7 * 24 * 60 * 60)
                            UserDefaults.standard.set(oneWeekFromNow, forKey: "testimonialReminderDate")
                            dismiss()
                        }) {
                            Text("Remind Me in 1 Week")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }

                        Button(action: {
                            // Never show again
                            UserDefaults.standard.set(true, forKey: "hasDeclinedTestimonial")
                            dismiss()
                        }) {
                            Text("No Thanks")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.horizontal)

                    Spacer()
                }
            }
            .navigationTitle("Your Success!")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
    }

    private func openTestimonialSurvey() {
        // TODO: Replace with your actual Typeform URL
        let typeformURL = "https://form.typeform.com/to/Fxtk7KFC"

        if let url = URL(string: typeformURL) {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Supporting Views

struct BulletPointRow: View {
    let icon: String
    let text: String
    let detail: String
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
                .frame(width: 32, height: 32)

            VStack(alignment: .leading, spacing: 2) {
                Text(text)
                    .font(.body)
                    .foregroundColor(.primary)

                Text(detail)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
        }
    }
}

// MARK: - Preview

#Preview {
    TestimonialPromptView(
        improvementPercentage: 300,
        onSubmit: {
            print("Testimonial submitted!")
        }
    )
}
