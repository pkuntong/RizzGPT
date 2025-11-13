//
//  TestimonialCarouselView.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 11/13/25.
//

import SwiftUI

struct TestimonialCarouselView: View {
    @State private var currentIndex = 0

    let testimonials = [
        Testimonial(
            name: "Alex M.",
            result: "3X MORE MATCHES",
            quote: "Went from 2 matches/week to 6. The conversation starters actually work!",
            improvement: "200%",
            timeframe: "2 weeks",
            avatar: "👨‍💼"
        ),
        Testimonial(
            name: "Jordan K.",
            result: "FIRST DATE IN MONTHS",
            quote: "Finally got a date after 3 months of nothing. The profile feedback was game-changing.",
            improvement: "∞",
            timeframe: "3 weeks",
            avatar: "👩‍🎨"
        ),
        Testimonial(
            name: "Sam P.",
            result: "10X RESPONSE RATE",
            quote: "My messages actually get responses now. The chat assistant is like having a wingman.",
            improvement: "900%",
            timeframe: "1 month",
            avatar: "👨‍🔬"
        ),
        Testimonial(
            name: "Casey T.",
            result: "FOUND A RELATIONSHIP",
            quote: "Used RizzGPT for 6 weeks and met someone amazing. Now we're 3 months strong!",
            improvement: "∞",
            timeframe: "6 weeks",
            avatar: "👩‍💻"
        )
    ]

    var body: some View {
        VStack(spacing: 32) {
            Text("Real Results from Real Users")
                .font(.title.bold())
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            TabView(selection: $currentIndex) {
                ForEach(0..<testimonials.count, id: \.self) { index in
                    TestimonialCard(testimonial: testimonials[index])
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .frame(height: 400)

            Text("Join 1,247 users who improved their dating")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
    }
}

struct TestimonialCard: View {
    let testimonial: Testimonial

    var body: some View {
        VStack(spacing: 20) {
            // Avatar
            Text(testimonial.avatar)
                .font(.system(size: 60))
                .frame(width: 100, height: 100)
                .background(
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.purple.opacity(0.2), .pink.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )

            // Badge
            Text(testimonial.result)
                .font(.caption.bold())
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    LinearGradient(
                        colors: [.green, .mint],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(20)

            // Quote
            Text("\"\(testimonial.quote)\"")
                .font(.body)
                .italic()
                .multilineTextAlignment(.center)
                .foregroundColor(.primary)
                .padding(.horizontal, 24)
                .lineLimit(4)

            // Stats
            HStack(spacing: 40) {
                VStack(spacing: 4) {
                    Text(testimonial.improvement)
                        .font(.title.bold())
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.green, .mint],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    Text("IMPROVEMENT")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }

                VStack(spacing: 4) {
                    Text(testimonial.timeframe)
                        .font(.title3.bold())
                        .foregroundColor(.purple)
                    Text("TIMEFRAME")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }

            // Attribution
            Text("— \(testimonial.name)")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(24)
        .background(Color(.systemGray6))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
        .padding(.horizontal)
    }
}

struct Testimonial {
    let name: String
    let result: String
    let quote: String
    let improvement: String
    let timeframe: String
    let avatar: String
}

// MARK: - Preview

#Preview {
    TestimonialCarouselView()
}
