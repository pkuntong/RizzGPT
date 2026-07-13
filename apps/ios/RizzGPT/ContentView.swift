//
//  ContentView.swift
//  RizzGPT
//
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
                        .task {
                            // Set timeout to prevent infinite loading
                            try? await Task.sleep(nanoseconds: 5_000_000_000) // 5 seconds
                            loadingTimeout = true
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
        ZStack {
            LaunchScreenView()

            VStack {
                Spacer()
                ProgressView()
                    .progressViewStyle(.circular)
                    .tint(.white)
                    .scaleEffect(1.3)
                    .padding(.bottom, 80)
            }
        }
    }
}

// MARK: - Main Tab View

/// Tab indices used by in-app navigation and deep links
/// (see `Notification.Name.navigateToTab`).
enum AppTab {
    static let home = 0
    static let profile = 1
    static let chat = 2
    static let starters = 3
    static let success = 4
}

struct MainTabView: View {
    @State private var selectedTab = AppTab.home

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(selectedTab: $selectedTab)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(AppTab.home)

            EnhancedProfileOptimizerView()
                .tabItem {
                    Label("Profile", systemImage: "person.circle.fill")
                }
                .tag(AppTab.profile)

            EnhancedChatAssistantView()
                .tabItem {
                    Label("Chat", systemImage: "message.fill")
                }
                .tag(AppTab.chat)

            ConversationStarterView()
                .tabItem {
                    Label("Starters", systemImage: "sparkles")
                }
                .tag(AppTab.starters)

            SuccessTrackerView()
                .tabItem {
                    Label("Success", systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(AppTab.success)
        }
        .tint(Color.purple)
        .onAppear {
            setupTabBarAppearance()
        }
        .onReceive(NotificationCenter.default.publisher(for: .navigateToTab)) { notification in
            if let tab = notification.object as? Int, (AppTab.home...AppTab.success).contains(tab) {
                selectedTab = tab
            }
        }
    }

    private func setupTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()

        // Selected item color
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor.systemPurple
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor.systemPurple]

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthService.shared)
        .environmentObject(DatabaseService.shared)
        .environmentObject(RealtimeService.shared)
}
