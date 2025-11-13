//
//  ContentView.swift
//  RizzGPT
//r
//  Created by Pau Kuntong on 10/12/25.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct ContentView: View {
    @EnvironmentObject var authService: AuthService
    @State private var showOnboarding = !UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
    @State private var loadingTimeout = false

    var body: some View {
        Group {
            switch authService.authState {
            case .loading:
                // Show loading screen while checking authentication
                if loadingTimeout {
                    // If loading takes too long, show login screen
                    LoginView()
                } else {
                    LoadingView()
                        .onAppear {
                            // Set timeout to prevent infinite loading
                            Task {
                                try? await Task.sleep(nanoseconds: 5_000_000_000) // 5 seconds
                                loadingTimeout = true
                            }
                        }
                }

            case .authenticated:
                // Show onboarding or main app
                if showOnboarding {
                    OnboardingFlow(isPresented: $showOnboarding)
                } else {
                    MainTabView()
                }

            case .error(let error):
                // Show error screen with retry option
                ErrorView(
                    error: error,
                    retryAction: {
                        Task {
                            await authService.checkCurrentSession()
                        }
                    }
                )

            case .unauthenticated:
                // Show login screen
                LoginView()
            }
        }
    }
}

// MARK: - Loading View

struct LoadingView: View {
    var body: some View {
        VStack(spacing: 20) {
            ProgressView()
                .progressViewStyle(.circular)
                .scaleEffect(1.5)

            Text("RizzGPT")
                .font(.system(size: 36, weight: .bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.purple, .pink],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

            Text("Loading...")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Main Tab View

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            EnhancedProfileOptimizerView()
                .tabItem {
                    Label("Profile", systemImage: "person.circle.fill")
                }
                .tag(1)

            EnhancedChatAssistantView()
                .tabItem {
                    Label("Chat", systemImage: "message.fill")
                }
                .tag(2)

            ConversationStarterView()
                .tabItem {
                    Label("Starters", systemImage: "sparkles")
                }
                .tag(3)

            SuccessTrackerView()
                .tabItem {
                    Label("Success", systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(4)

            DatingStrategyView(selectedTab: $selectedTab)
                .tabItem {
                    Label("Strategy", systemImage: "lightbulb.fill")
                }
                .tag(5)
        }
        .navigationViewStyle(.stack)  // Force stack style for all tabs on iPad
        .tint(Color.purple)
        .onAppear {
            setupTabBarAppearance()
        }
    }

    private func setupTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()

        // Selected item color
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor.systemPurple
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor.systemPurple]

        UITabBar.appearance().standardAppearance = appearance
        if #available(iOS 15.0, *) {
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthService.shared)
        .environmentObject(DatabaseService.shared)
        .environmentObject(RealtimeService.shared)
}
