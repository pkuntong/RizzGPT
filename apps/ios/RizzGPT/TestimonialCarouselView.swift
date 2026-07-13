//
//  TestimonialCarouselView.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 11/13/25.
//
//  Onboarding "How it works" screen. Replaces an earlier fabricated
//  testimonial carousel — user-generated success stories should come from
//  the in-app testimonial flow (TestimonialPromptView) once real ones exist.
//

import SwiftUI

struct HowItWorksView: View {
    private let steps = [
        HowItWorksStep(
            number: 1,
            icon: "person.crop.circle.badge.checkmark",
            title: "Polish your profile",
            description: "Upload your photos and bio to get AI feedback and concrete rewrites that make your profile stand out.",
            color: .purple
        ),
        HowItWorksStep(
            number: 2,
            icon: "message.badge.filled.fill",
            title: "Start better conversations",
            description: "Generate openers tailored to each match, and get reply suggestions whenever a chat stalls.",
            color: .pink
        ),
        HowItWorksStep(
            number: 3,
            icon: "chart.line.uptrend.xyaxis",
            title: "Track what works",
            description: "Log your matches, replies, and dates each week and watch your numbers improve as you apply the advice.",
            color: .blue
        )
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                Spacer(minLength: 60)

                Text("How RizzGPT Works")
                    .font(.title.bold())
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                VStack(spacing: 20) {
                    ForEach(steps, id: \.number) { step in
                        HowItWorksCard(step: step)
                    }
                }
                .padding(.horizontal, 24)

                Text("Your conversations stay private — analysis happens only when you ask for it.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)

                Spacer(minLength: 120)
            }
            .padding(.vertical)
        }
    }
}

private struct HowItWorksStep {
    let number: Int
    let icon: String
    let title: String
    let description: String
    let color: Color
}

private struct HowItWorksCard: View {
    let step: HowItWorksStep

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack {
                Circle()
                    .fill(step.color.opacity(0.15))
                    .frame(width: 56, height: 56)

                Image(systemName: step.icon)
                    .font(.title2)
                    .foregroundColor(step.color)
            }
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 6) {
                Text("Step \(step.number)")
                    .font(.caption.bold())
                    .foregroundColor(step.color)

                Text(step.title)
                    .font(.headline)

                Text(step.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 4)
        )
    }
}

// MARK: - Preview

#Preview {
    HowItWorksView()
}
