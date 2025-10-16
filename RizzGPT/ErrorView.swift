//
//  ErrorView.swift
//  RizzGPT
//
//  Created by Claude Code on 10/15/25.
//

import SwiftUI

struct ErrorView: View {
    let error: SupabaseError
    let retryAction: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            // Error Icon
            ZStack {
                Circle()
                    .fill(Color.orange.opacity(0.1))
                    .frame(width: 100, height: 100)

                Image(systemName: errorIcon)
                    .font(.system(size: 50))
                    .foregroundColor(.orange)
            }

            // Error Title
            Text(errorTitle)
                .font(.title2.bold())
                .multilineTextAlignment(.center)

            // Error Message
            Text(errorMessage)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Spacer()

            // Action Buttons
            VStack(spacing: 12) {
                // Retry Button
                Button(action: retryAction) {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                        Text("Try Again")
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
                    .cornerRadius(12)
                }
                .padding(.horizontal, 32)

                // Help Text
                Text("If the problem persists, check your internet connection")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            .padding(.bottom, 32)
        }
        .padding()
    }

    // MARK: - Computed Properties

    private var errorIcon: String {
        switch error {
        case .notAuthenticated:
            return "person.crop.circle.badge.xmark"
        case .networkError:
            return "wifi.exclamationmark"
        case .rateLimitExceeded, .dailyLimitExceeded:
            return "clock.badge.exclamationmark"
        case .subscriptionRequired:
            return "crown.fill"
        default:
            return "exclamationmark.triangle"
        }
    }

    private var errorTitle: String {
        switch error {
        case .notAuthenticated:
            return "Not Signed In"
        case .networkError:
            return "Connection Problem"
        case .rateLimitExceeded:
            return "Too Many Requests"
        case .dailyLimitExceeded:
            return "Daily Limit Reached"
        case .subscriptionRequired:
            return "Premium Required"
        default:
            return "Oops! Something Went Wrong"
        }
    }

    private var errorMessage: String {
        switch error {
        case .notAuthenticated:
            return "Please sign in to continue using RizzGPT"
        case .networkError(let underlyingError):
            return "We couldn't connect to our servers. Please check your internet connection and try again.\n\n\(underlyingError.localizedDescription)"
        case .rateLimitExceeded:
            return "You're sending requests too quickly. Please wait a moment and try again."
        case .dailyLimitExceeded:
            return "You've reached your daily request limit. Upgrade to premium for unlimited access."
        case .subscriptionRequired:
            return "This feature is only available for premium members. Upgrade now to unlock!"
        case .decodingError:
            return "We received unexpected data from the server. Please try again."
        case .serverError(let message):
            return message.isEmpty ? "A server error occurred. Our team has been notified." : message
        }
    }
}

// MARK: - Preview

struct ErrorView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // Network Error
            ErrorView(
                error: .networkError(NSError(domain: "TestError", code: -1009, userInfo: [NSLocalizedDescriptionKey: "The Internet connection appears to be offline."])),
                retryAction: { print("Retry tapped") }
            )
            .previewDisplayName("Network Error")

            // Rate Limit
            ErrorView(
                error: .rateLimitExceeded,
                retryAction: { print("Retry tapped") }
            )
            .previewDisplayName("Rate Limit")

            // Not Authenticated
            ErrorView(
                error: .notAuthenticated,
                retryAction: { print("Retry tapped") }
            )
            .previewDisplayName("Not Authenticated")

            // Dark Mode
            ErrorView(
                error: .networkError(NSError(domain: "TestError", code: -1009)),
                retryAction: { print("Retry tapped") }
            )
            .preferredColorScheme(.dark)
            .previewDisplayName("Dark Mode")
        }
    }
}
