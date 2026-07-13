//
//  HomeView.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/12/25.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var databaseService: DatabaseService
    @Binding var selectedTab: Int
    @State private var showPaywall = false

    private var isPremium: Bool {
        authService.checkSubscriptionStatus()
    }

    private var requestsLeftToday: Int {
        guard let user = authService.currentUser else { return 0 }
        // The daily counter resets on the first request of a new day, so a
        // stale count from yesterday means the full allowance is available.
        let today = Calendar.current.startOfDay(for: Date())
        let lastRequestDate = user.lastRequestDate ?? .distantPast
        if !Calendar.current.isDate(lastRequestDate, inSameDayAs: today) {
            return 3
        }
        return max(0, 3 - user.dailyAiRequests)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header section with user greeting
                    VStack(spacing: 16) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 60))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.purple, .pink],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .accessibilityHidden(true)

                        if let user = authService.currentUser {
                            Text("Welcome, \(user.fullName?.isEmpty == false ? user.fullName! : "there")!")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .multilineTextAlignment(.center)

                            // Subscription badge
                            HStack(spacing: 8) {
                                Image(systemName: isPremium ? "crown.fill" : "star.fill")
                                    .foregroundColor(isPremium ? .yellow : .purple)

                                Text(isPremium ? "Premium" : "Free Plan")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)

                                if !isPremium {
                                    Text("• \(requestsLeftToday) requests left today")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.purple.opacity(0.1))
                            .cornerRadius(20)
                        } else {
                            Text("Welcome to RizzGPT")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .multilineTextAlignment(.center)

                            Text("Your AI-powered dating companion")
                                .font(.headline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .padding(.top, 20)

                    // Premium Upgrade Button (only show if not premium)
                    if authService.currentUser != nil && !isPremium {
                        Button(action: {
                            showPaywall = true
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: "crown.fill")
                                    .font(.title3)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Upgrade to Premium")
                                        .font(.headline)
                                        .fontWeight(.bold)

                                    Text("Unlock unlimited AI-powered features")
                                        .font(.caption)
                                }

                                Spacer()

                                Image(systemName: "arrow.right")
                                    .font(.headline)
                            }
                            .foregroundColor(.white)
                            .padding()
                            .background(
                                LinearGradient(
                                    colors: [.yellow, .orange],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(16)
                            .shadow(color: .orange.opacity(0.3), radius: 10, x: 0, y: 5)
                        }
                        .padding(.horizontal)
                    }

                    // Feature cards
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        Button {
                            selectedTab = AppTab.profile
                        } label: {
                            FeatureCard(
                                icon: "person.circle",
                                title: "Profile Optimizer",
                                description: "Enhance your dating profile",
                                colors: [.purple, .pink]
                            )
                        }
                        .buttonStyle(.plain)

                        Button {
                            selectedTab = AppTab.chat
                        } label: {
                            FeatureCard(
                                icon: "message",
                                title: "Chat Assistant",
                                description: "Get conversation help",
                                colors: [.pink, .purple]
                            )
                        }
                        .buttonStyle(.plain)

                        Button {
                            selectedTab = AppTab.starters
                        } label: {
                            FeatureCard(
                                icon: "sparkles",
                                title: "Starters",
                                description: "Break the ice with openers",
                                colors: [.pink, .red]
                            )
                        }
                        .buttonStyle(.plain)

                        NavigationLink {
                            DatingStrategyContent(selectedTab: $selectedTab)
                        } label: {
                            FeatureCard(
                                icon: "lightbulb",
                                title: "Dating Strategy",
                                description: "Get a personalized plan",
                                colors: [.purple, .blue]
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal)

                    Spacer(minLength: 50)
                }
                .padding()
            }
            .navigationTitle("Home")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        showPaywall = true
                    }) {
                        Image(systemName: isPremium ? "crown.fill" : "crown")
                            .foregroundColor(isPremium ? .yellow : .purple)
                    }
                    .accessibilityLabel(isPremium ? "Premium subscription" : "Upgrade to Premium")
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: SettingsView()) {
                        Image(systemName: "gearshape.fill")
                            .foregroundColor(.purple)
                    }
                    .accessibilityLabel("Settings")
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
            .background(
                LinearGradient(
                    colors: [Color.purple.opacity(0.1), Color.pink.opacity(0.1)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
            )
        }
    }
}

struct FeatureCard: View {
    let icon: String
    let title: String
    let description: String
    let colors: [Color]

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundStyle(
                    LinearGradient(
                        colors: colors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .accessibilityHidden(true)

            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)

            Text(description)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 120)
        .padding()
        .background(Color(UIColor.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

#Preview {
    HomeView(selectedTab: .constant(0))
        .environmentObject(AuthService.shared)
        .environmentObject(DatabaseService.shared)
        .environmentObject(RealtimeService.shared)
}
