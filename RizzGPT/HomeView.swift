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

    var body: some View {
        NavigationView {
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

                        if let user = authService.currentUser {
                            Text("Welcome, \(user.fullName ?? "User")!")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .multilineTextAlignment(.center)

                            // Subscription badge
                            HStack(spacing: 8) {
                                Image(systemName: authService.checkSubscriptionStatus() ? "crown.fill" : "star.fill")
                                    .foregroundColor(authService.checkSubscriptionStatus() ? .yellow : .purple)

                                Text(authService.checkSubscriptionStatus() ? "Premium" : "Free Plan")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)

                                if !authService.checkSubscriptionStatus() {
                                    Text("• \(3 - user.dailyAiRequests) requests left today")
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
                    
                    // Feature cards
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        FeatureCard(
                            icon: "person.circle",
                            title: "Profile Optimizer",
                            description: "Enhance your dating profile",
                            colors: [.purple, .pink]
                        )
                        
                        FeatureCard(
                            icon: "message",
                            title: "Chat Assistant",
                            description: "Get conversation help",
                            colors: [.pink, .purple]
                        )
                        
                        FeatureCard(
                            icon: "lightbulb",
                            title: "Dating Strategy",
                            description: "Learn winning tactics",
                            colors: [.purple, .blue]
                        )
                        
                        FeatureCard(
                            icon: "heart",
                            title: "Match Insights",
                            description: "Analyze your matches",
                            colors: [.pink, .red]
                        )
                    }
                    .padding(.horizontal)
                    
                    Spacer(minLength: 50)
                }
                .padding()
            }
            .navigationTitle("Home")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        if let user = authService.currentUser {
                            Text(user.email)
                                .font(.caption)

                            Divider()

                            Button {
                                Task {
                                    try? await authService.signOut()
                                }
                            } label: {
                                Label("Sign Out", systemImage: "arrow.right.square")
                            }
                        }
                    } label: {
                        Image(systemName: "person.circle.fill")
                            .foregroundColor(.purple)
                    }
                }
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
            
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
            
            Text(description)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .background(Color(UIColor.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

#Preview {
    HomeView()
        .environmentObject(AuthService.shared)
        .environmentObject(DatabaseService.shared)
        .environmentObject(RealtimeService.shared)
}