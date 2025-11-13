//
//  ReferralBannerView.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 11/13/25.
//

import SwiftUI

struct ReferralBannerView: View {
    let referralCode: String
    @Binding var isPresented: Bool

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 16) {
                // Gift icon
                ZStack {
                    Circle()
                        .fill(Color.green.opacity(0.15))
                        .frame(width: 50, height: 50)

                    Image(systemName: "gift.fill")
                        .font(.title2)
                        .foregroundColor(.green)
                }

                // Message
                VStack(alignment: .leading, spacing: 4) {
                    Text("You've been referred! 🎉")
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text("Sign up to get 1 month of premium free")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Spacer()

                // Close button
                Button(action: {
                    withAnimation(.spring()) {
                        isPresented = false
                    }
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.green.opacity(0.3), lineWidth: 2)
            )
            .padding(.horizontal)
            .padding(.top, 60) // Account for status bar
        }
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        Color.gray.opacity(0.3)
            .ignoresSafeArea()

        VStack {
            ReferralBannerView(
                referralCode: "TEST1234",
                isPresented: .constant(true)
            )
            Spacer()
        }
    }
}
