//
//  OnboardingFlow.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/12/25.
//

import SwiftUI

struct OnboardingFlow: View {
    @Binding var isPresented: Bool
    @State private var currentPage = 0
    @State private var name = ""
    @State private var age = ""
    @State private var selectedGoal: DatingGoal = .notSure
    @State private var showValidationError = false

    private let totalPages = 6 // Welcome + 3 Features + How It Works + Signup

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color.purple.opacity(0.15),
                    Color.pink.opacity(0.15),
                    Color.purple.opacity(0.1)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            TabView(selection: $currentPage) {
                // Page 0: Welcome
                WelcomeScreen()
                    .tag(0)

                // Page 1: Profile Optimization Feature
                FeatureScreen(
                    icon: "person.crop.circle.badge.checkmark",
                    title: "Profile Optimization",
                    description: "Get AI-powered feedback on your photos and bio",
                    features: [
                        "Photo analysis with detailed suggestions",
                        "Bio enhancement recommendations",
                        "Overall profile score and improvements",
                        "Before/after comparisons"
                    ],
                    accentColor: .purple
                )
                .tag(1)

                // Page 2: Conversation Starters Feature
                FeatureScreen(
                    icon: "message.badge.filled.fill",
                    title: "Conversation Starters",
                    description: "Break the ice with personalized opening lines",
                    features: [
                        "Custom openers based on their profile",
                        "20+ proven conversation templates",
                        "Success rate indicators",
                        "Save your favorites for quick access"
                    ],
                    accentColor: .pink
                )
                .tag(2)

                // Page 3: Dating Strategy Feature
                FeatureScreen(
                    icon: "chart.line.uptrend.xyaxis",
                    title: "Personalized Strategy",
                    description: "Get a custom dating plan that works for you",
                    features: [
                        "Weekly goals based on your experience",
                        "Daily tips and challenges",
                        "Track your dating success",
                        "Scenario-based advice"
                    ],
                    accentColor: .blue
                )
                .tag(3)

                // Page 4: How it works
                HowItWorksView()
                    .tag(4)

                // Page 5: Sign Up
                SignUpScreen(
                    name: $name,
                    age: $age,
                    selectedGoal: $selectedGoal,
                    showValidationError: $showValidationError,
                    onComplete: handleSignUp
                )
                .tag(5)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: currentPage)

            VStack {
                Spacer()

                // Custom page indicator
                HStack(spacing: 8) {
                    ForEach(0..<totalPages, id: \.self) { index in
                        Circle()
                            .fill(currentPage == index ? Color.purple : Color.gray.opacity(0.3))
                            .frame(width: currentPage == index ? 10 : 8, height: currentPage == index ? 10 : 8)
                            .animation(.spring(response: 0.3), value: currentPage)
                    }
                }
                .padding(.bottom, 100)

                // Navigation buttons
                HStack(spacing: 20) {
                    if currentPage > 0 {
                        Button(action: { withAnimation { currentPage -= 1 } }) {
                            Text("Back")
                                .font(.headline)
                                .foregroundColor(.purple)
                                .frame(width: 100)
                                .padding()
                                .background(Color.white)
                                .cornerRadius(12)
                        }
                    }

                    Spacer()

                    if currentPage < totalPages - 1 {
                        Button(action: { withAnimation { currentPage += 1 } }) {
                            HStack {
                                Text(currentPage == 0 ? "Get Started" : "Next")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                Image(systemName: "arrow.right")
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 14)
                            .background(
                                LinearGradient(
                                    colors: [.purple, .pink],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                            .shadow(color: .purple.opacity(0.4), radius: 10, x: 0, y: 5)
                        }
                    }
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 40)
            }
        }
    }

    private func handleSignUp() {
        guard !name.isEmpty, let ageValue = Int(age), (18...120).contains(ageValue) else {
            withAnimation {
                showValidationError = true
            }
            return
        }

        // Save user data locally
        UserDefaults.standard.set(name, forKey: "userName")
        UserDefaults.standard.set(age, forKey: "userAge")
        UserDefaults.standard.set(selectedGoal.rawValue, forKey: "userGoal")
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")

        // Persist onboarding completion to the user's account
        let goal = selectedGoal.rawValue
        Task {
            do {
                try await AuthService.shared.completeOnboarding(age: ageValue, datingGoal: goal)
            } catch {
                debugLog("⚠️ Failed to sync onboarding to account: \(error)")
            }
            await AnalyticsService.shared.track(.onboardingCompleted, category: .onboarding, properties: [
                "dating_goal": goal
            ])
        }

        // Dismiss with animation
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            isPresented = false
        }
    }
}

// MARK: - Welcome Screen

struct WelcomeScreen: View {
    @State private var animateHeart = false

    var body: some View {
        VStack(spacing: 40) {
            Spacer()

            // Animated Logo
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.purple.opacity(0.2), .pink.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 140, height: 140)
                    .scaleEffect(animateHeart ? 1.1 : 1.0)
                    .animation(
                        Animation.easeInOut(duration: 1.5).repeatForever(autoreverses: true),
                        value: animateHeart
                    )

                Image(systemName: "heart.fill")
                    .font(.system(size: 70))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.purple, .pink],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .onAppear { animateHeart = true }

            VStack(spacing: 16) {
                Text("RizzGPT")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.purple, .pink],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                Text("Your AI Dating Coach")
                    .font(.title2)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)

                Text("Get personalized advice, conversation starters,\nand dating strategies powered by AI")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .padding(.top, 8)
            }

            Spacer()
        }
        .padding()
    }
}

// MARK: - Feature Screen

struct FeatureScreen: View {
    let icon: String
    let title: String
    let description: String
    let features: [String]
    let accentColor: Color

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                Spacer(minLength: 60)

                // Icon
                ZStack {
                    Circle()
                        .fill(accentColor.opacity(0.15))
                        .frame(width: 120, height: 120)

                    Image(systemName: icon)
                        .font(.system(size: 50))
                        .foregroundColor(accentColor)
                }

                // Title and Description
                VStack(spacing: 12) {
                    Text(title)
                        .font(.system(size: 32, weight: .bold))
                        .multilineTextAlignment(.center)

                    Text(description)
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 30)
                }

                // Features List
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(features, id: \.self) { feature in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(accentColor)
                                .font(.title3)

                            Text(feature)
                                .font(.body)
                                .foregroundColor(.primary)
                        }
                    }
                }
                .padding(.horizontal, 40)
                .padding(.vertical, 20)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color(.systemBackground))
                        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                )
                .padding(.horizontal, 30)

                Spacer(minLength: 100)
            }
            .padding()
        }
    }
}

// MARK: - Sign Up Screen

struct SignUpScreen: View {
    @Binding var name: String
    @Binding var age: String
    @Binding var selectedGoal: DatingGoal
    @Binding var showValidationError: Bool
    let onComplete: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                Spacer(minLength: 40)

                // Header
                VStack(spacing: 12) {
                    Text("Let's Get Started")
                        .font(.system(size: 32, weight: .bold))

                    Text("Tell us a bit about yourself")
                        .font(.body)
                        .foregroundColor(.secondary)
                }

                // Form
                VStack(spacing: 24) {
                    // Name field
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Name")
                            .font(.headline)
                            .foregroundColor(.primary)

                        TextField("Enter your name", text: $name)
                            .textFieldStyle(OnboardingTextFieldStyle())
                            .autocorrectionDisabled()
                    }

                    // Age field
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Age")
                            .font(.headline)
                            .foregroundColor(.primary)

                        TextField("Enter your age", text: $age)
                            .textFieldStyle(OnboardingTextFieldStyle())
                            .keyboardType(.numberPad)
                    }

                    // Dating goals
                    VStack(alignment: .leading, spacing: 10) {
                        Text("What are you looking for?")
                            .font(.headline)
                            .foregroundColor(.primary)

                        VStack(spacing: 12) {
                            ForEach(DatingGoal.allCases, id: \.self) { goal in
                                GoalButton(
                                    goal: goal,
                                    isSelected: selectedGoal == goal,
                                    action: { selectedGoal = goal }
                                )
                            }
                        }
                    }

                    if showValidationError {
                        Text("Please enter your name and a valid age (18+)")
                            .font(.caption)
                            .foregroundColor(.red)
                            .transition(.opacity)
                    }
                }
                .padding(.horizontal, 30)

                // Complete button
                Button(action: onComplete) {
                    HStack {
                        Text("Complete Setup")
                            .font(.headline)
                            .fontWeight(.semibold)
                        Image(systemName: "checkmark")
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        LinearGradient(
                            colors: isFormValid ? [.purple, .pink] : [.gray, .gray.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(16)
                    .shadow(color: isFormValid ? .purple.opacity(0.4) : .clear, radius: 10, x: 0, y: 5)
                }
                .disabled(!isFormValid)
                .padding(.horizontal, 30)

                Spacer(minLength: 120)
            }
        }
    }

    private var isFormValid: Bool {
        guard !name.isEmpty, let ageValue = Int(age) else { return false }
        return (18...120).contains(ageValue)
    }
}

// MARK: - Goal Button

struct GoalButton: View {
    let goal: DatingGoal
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(goal.displayName)
                        .font(.headline)
                        .foregroundColor(isSelected ? .white : .primary)

                    Text(goal.description)
                        .font(.caption)
                        .foregroundColor(isSelected ? .white.opacity(0.9) : .secondary)
                }

                Spacer()

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundColor(isSelected ? .white : .gray)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        isSelected ?
                        LinearGradient(colors: [.purple, .pink], startPoint: .leading, endPoint: .trailing) :
                        LinearGradient(colors: [Color(.systemBackground)], startPoint: .leading, endPoint: .trailing)
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.clear : Color.purple.opacity(0.3), lineWidth: 1)
            )
            .shadow(color: isSelected ? .purple.opacity(0.3) : .clear, radius: 5, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Custom Text Field Style

struct OnboardingTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.purple.opacity(0.3), lineWidth: 1.5)
            )
            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

// MARK: - Dating Goal Extension

extension DatingGoal {
    var description: String {
        switch self {
        case .relationship:
            return "Finding something serious and long-term"
        case .casual:
            return "Keeping it light and fun"
        case .notSure:
            return "Exploring what's out there"
        }
    }
}

#Preview {
    OnboardingFlow(isPresented: .constant(true))
}
