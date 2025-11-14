//
//  FloatingFeedbackButton.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 11/13/25.
//

import SwiftUI

struct FloatingFeedbackButton: View {
    @State private var showFeedback = false
    let currentScreen: String

    var body: some View {
        Button(action: {
            showFeedback = true
        }) {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.bubble.fill")
                    .font(.system(size: 16, weight: .semibold))
                Text("Beta")
                    .font(.system(size: 14, weight: .bold))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                LinearGradient(
                    colors: [.orange, .pink],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(20)
            .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
        }
        .sheet(isPresented: $showFeedback) {
            BetaFeedbackView(currentScreen: currentScreen)
        }
    }
}

// MARK: - View Extension for Easy Integration

extension View {
    func withBetaFeedback(screen: String) -> some View {
        self.overlay(alignment: .bottomTrailing) {
            FloatingFeedbackButton(currentScreen: screen)
                .padding(.trailing, 20)
                .padding(.bottom, 20)
        }
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        Color.gray.opacity(0.1)
            .ignoresSafeArea()

        VStack {
            Text("Main Content Here")
                .font(.title)
        }
    }
    .withBetaFeedback(screen: "Test Screen")
    .environmentObject(AnalyticsService.shared)
}
