//
//  DatingStrategyView.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/12/25.
//

import SwiftUI

struct DatingStrategyView: View {
    @AppStorage("hasCompletedAssessment") private var hasCompletedAssessment = false
    @AppStorage("userExperienceLevel") private var userExperienceLevel = ""
    @AppStorage("userChallenge") private var userChallenge = ""
    @AppStorage("userGoal") private var userGoal = ""
    @State private var showAssessment = false
    @State private var selectedTab: DashboardTab = .overview

    var body: some View {
        NavigationView {
            Group {
                if hasCompletedAssessment {
                    PersonalizedDashboard(selectedTab: $selectedTab)
                } else {
                    AssessmentPromptView(showAssessment: $showAssessment)
                }
            }
            .navigationTitle("Dating Strategy")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if hasCompletedAssessment {
                        Button(action: { showAssessment = true }) {
                            Image(systemName: "arrow.clockwise")
                        }
                    }
                }
            }
            .sheet(isPresented: $showAssessment) {
                AssessmentView(isPresented: $showAssessment, hasCompleted: $hasCompletedAssessment)
            }
        }
        .navigationViewStyle(.stack)  // Force stack style for iPad (prevents split-view)
    }
}

// MARK: - Assessment Prompt View
struct AssessmentPromptView: View {
    @Binding var showAssessment: Bool

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "chart.bar.doc.horizontal")
                .font(.system(size: 80))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.purple, .pink],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            VStack(spacing: 12) {
                Text("Get Your Personalized Strategy")
                    .font(.title)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)

                Text("Answer a few questions to receive a custom dating strategy tailored to your goals and experience level")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            Button(action: { showAssessment = true }) {
                HStack(spacing: 12) {
                    Image(systemName: "sparkles")
                    Text("Start Assessment")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    LinearGradient(
                        colors: [.pink, .purple],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(16)
                .shadow(color: .purple.opacity(0.3), radius: 10, x: 0, y: 5)
            }
            .padding(.horizontal, 32)

            Spacer()
        }
        .background(
            LinearGradient(
                colors: [Color.purple.opacity(0.05), Color.pink.opacity(0.05)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        )
    }
}

// MARK: - Assessment View
struct AssessmentView: View {
    @Binding var isPresented: Bool
    @Binding var hasCompleted: Bool
    @State private var currentQuestion = 0
    @State private var answers: [String] = []
    @AppStorage("userExperienceLevel") private var userExperienceLevel = ""
    @AppStorage("userChallenge") private var userChallenge = ""
    @AppStorage("userGoal") private var userGoal = ""

    let questions = DatingAssessmentQuestions.allQuestions

    var body: some View {
        NavigationView {
            VStack(spacing: 32) {
                // Progress Bar
                VStack(spacing: 8) {
                    HStack {
                        Text("Question \(currentQuestion + 1) of \(questions.count)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("\(Int(Double(currentQuestion + 1) / Double(questions.count) * 100))%")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.purple)
                    }

                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(height: 6)
                                .cornerRadius(3)

                            Rectangle()
                                .fill(
                                    LinearGradient(
                                        colors: [.pink, .purple],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: geometry.size.width * Double(currentQuestion + 1) / Double(questions.count), height: 6)
                                .cornerRadius(3)
                        }
                    }
                    .frame(height: 6)
                }
                .padding(.horizontal)
                .padding(.top)

                // Question Content
                VStack(spacing: 24) {
                    Text(questions[currentQuestion].question)
                        .font(.title2)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    VStack(spacing: 12) {
                        ForEach(questions[currentQuestion].options, id: \.self) { option in
                            Button(action: {
                                selectAnswer(option)
                            }) {
                                Text(option)
                                    .font(.body)
                                    .fontWeight(.medium)
                                    .foregroundColor(.primary)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding()
                                    .background(Color(UIColor.secondarySystemBackground))
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.purple.opacity(0.3), lineWidth: 1)
                                    )
                            }
                        }
                    }
                    .padding(.horizontal)
                }

                Spacer()
            }
            .navigationTitle("Assessment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
            }
            .background(
                LinearGradient(
                    colors: [Color.purple.opacity(0.05), Color.pink.opacity(0.05)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
            )
        }
    }

    private func selectAnswer(_ answer: String) {
        if answers.count <= currentQuestion {
            answers.append(answer)
        } else {
            answers[currentQuestion] = answer
        }

        // Save specific answers
        switch currentQuestion {
        case 0:
            userExperienceLevel = answer
        case 1:
            userChallenge = answer
        case 2:
            userGoal = answer
        default:
            break
        }

        if currentQuestion < questions.count - 1 {
            withAnimation(.spring(response: 0.4)) {
                currentQuestion += 1
            }
        } else {
            // Complete assessment
            hasCompleted = true
            isPresented = false
        }
    }
}

// MARK: - Dashboard Tab
enum DashboardTab: String, CaseIterable {
    case overview = "Overview"
    case tips = "Tips"
    case goals = "Goals"
    case achievements = "Achievements"

    var icon: String {
        switch self {
        case .overview: return "chart.bar.fill"
        case .tips: return "lightbulb.fill"
        case .goals: return "target"
        case .achievements: return "trophy.fill"
        }
    }
}

// MARK: - Personalized Dashboard
struct PersonalizedDashboard: View {
    @Binding var selectedTab: DashboardTab
    @AppStorage("userExperienceLevel") private var userExperienceLevel = ""
    @AppStorage("userChallenge") private var userChallenge = ""
    @AppStorage("userGoal") private var userGoal = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Tab Selector
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(DashboardTab.allCases, id: \.self) { tab in
                            DashboardTabButton(
                                tab: tab,
                                isSelected: selectedTab == tab
                            ) {
                                withAnimation(.spring(response: 0.3)) {
                                    selectedTab = tab
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                }

                // Content based on selected tab
                Group {
                    switch selectedTab {
                    case .overview:
                        OverviewTabContent(
                            experienceLevel: userExperienceLevel,
                            challenge: userChallenge,
                            goal: userGoal
                        )
                    case .tips:
                        TipsTabContent()
                    case .goals:
                        GoalsTabContent()
                    case .achievements:
                        AchievementsTabContent()
                    }
                }
                .padding(.horizontal)

                Spacer(minLength: 50)
            }
            .padding(.vertical)
        }
        .background(
            LinearGradient(
                colors: [Color.purple.opacity(0.05), Color.pink.opacity(0.05)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        )
    }
}

// MARK: - Dashboard Tab Button
struct DashboardTabButton: View {
    let tab: DashboardTab
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: tab.icon)
                Text(tab.rawValue)
                    .fontWeight(.medium)
            }
            .font(.subheadline)
            .foregroundColor(isSelected ? .white : .primary)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                isSelected ?
                LinearGradient(
                    colors: [.pink, .purple],
                    startPoint: .leading,
                    endPoint: .trailing
                ) : LinearGradient(
                    colors: [Color(UIColor.secondarySystemBackground)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(20)
        }
    }
}

// MARK: - Overview Tab Content
struct OverviewTabContent: View {
    let experienceLevel: String
    let challenge: String
    let goal: String
    @State private var selectedTab: Int = 3 // For navigation to tabs

    var body: some View {
        VStack(spacing: 20) {
            // Profile Summary Card
            VStack(alignment: .leading, spacing: 16) {
                Text("Your Profile")
                    .font(.headline)
                    .fontWeight(.semibold)

                ProfileDetailRow(icon: "person.fill", title: "Experience Level", value: experienceLevel)
                ProfileDetailRow(icon: "exclamationmark.triangle.fill", title: "Main Challenge", value: challenge)
                ProfileDetailRow(icon: "target", title: "Dating Goal", value: goal)
            }
            .padding()
            .background(Color(UIColor.secondarySystemBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)

            // Success Score
            VStack(spacing: 16) {
                Text("Your Success Score")
                    .font(.headline)
                    .fontWeight(.semibold)

                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.2), lineWidth: 15)
                        .frame(width: 150, height: 150)

                    Circle()
                        .trim(from: 0, to: 0.73)
                        .stroke(
                            LinearGradient(
                                colors: [.pink, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 15, lineCap: .round)
                        )
                        .frame(width: 150, height: 150)
                        .rotationEffect(.degrees(-90))

                    VStack(spacing: 4) {
                        Text("73")
                            .font(.system(size: 48, weight: .bold))
                        Text("out of 100")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                Text("You're doing great! Focus on the tips below to improve even more.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding()
            .background(Color(UIColor.secondarySystemBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)

            // Quick Actions
            VStack(alignment: .leading, spacing: 12) {
                Text("Quick Actions")
                    .font(.headline)
                    .fontWeight(.semibold)

                Button(action: {
                    // Navigate to Conversation Starters tab (index 3)
                    if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                       let window = windowScene.windows.first,
                       let tabBarController = window.rootViewController as? UITabBarController {
                        tabBarController.selectedIndex = 3
                    }
                }) {
                    QuickActionCard(
                        icon: "message.fill",
                        title: "Get Conversation Starter",
                        description: "Generate personalized openers",
                        color: .pink
                    )
                }
                .buttonStyle(PlainButtonStyle())

                Button(action: {
                    // Navigate to Profile tab (index 1)
                    if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                       let window = windowScene.windows.first,
                       let tabBarController = window.rootViewController as? UITabBarController {
                        tabBarController.selectedIndex = 1
                    }
                }) {
                    QuickActionCard(
                        icon: "person.circle.fill",
                        title: "Optimize Profile",
                        description: "Get AI-powered feedback",
                        color: .purple
                    )
                }
                .buttonStyle(PlainButtonStyle())

                Button(action: {
                    // Show a daily tip alert (simple implementation)
                    let tips = [
                        "First impressions matter! Use natural lighting in your photos.",
                        "Ask open-ended questions to keep conversations flowing.",
                        "Show genuine interest by referencing their profile.",
                        "Be yourself - authenticity is more attractive than perfection."
                    ]
                    if let randomTip = tips.randomElement() {
                        DispatchQueue.main.async {
                            let alert = UIAlertController(
                                title: "💡 Daily Tip",
                                message: randomTip,
                                preferredStyle: .alert
                            )
                            alert.addAction(UIAlertAction(title: "Got it!", style: .default))

                            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                               let window = windowScene.windows.first,
                               let rootVC = window.rootViewController {
                                rootVC.present(alert, animated: true)
                            }
                        }
                    }
                }) {
                    QuickActionCard(
                        icon: "lightbulb.fill",
                        title: "Daily Tip",
                        description: "Learn something new",
                        color: .orange
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
}

// MARK: - Profile Detail Row
struct ProfileDetailRow: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(
                    LinearGradient(
                        colors: [.purple, .pink],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.body)
                    .fontWeight(.medium)
            }

            Spacer()
        }
    }
}

// MARK: - Quick Action Card
struct QuickActionCard: View {
    let icon: String
    let title: String
    let description: String
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(UIColor.tertiarySystemBackground))
        .cornerRadius(12)
    }
}

// MARK: - Tips Tab Content
struct TipsTabContent: View {
    @State private var selectedCategory: TipCategory = .profile

    var body: some View {
        VStack(spacing: 20) {
            // Category Picker
            Picker("Category", selection: $selectedCategory) {
                ForEach(TipCategory.allCases, id: \.self) { category in
                    Text(category.rawValue).tag(category)
                }
            }
            .pickerStyle(SegmentedPickerStyle())

            // Tips List
            ForEach(getTips(for: selectedCategory), id: \.title) { tip in
                TipCard(tip: tip)
            }
        }
    }

    func getTips(for category: TipCategory) -> [DatingTip] {
        // Return different tips based on category
        switch category {
        case .profile:
            return [
                DatingTip(title: "Use Natural Lighting", content: "Photos taken in natural light look more authentic and appealing. Avoid harsh indoor lighting or heavy filters.", category: "Profile"),
                DatingTip(title: "Show Your Personality", content: "Include photos of you doing activities you love. This gives potential matches conversation starters and shows authenticity.", category: "Profile"),
                DatingTip(title: "Update Regularly", content: "Refresh your profile every few weeks with new photos and updated bio information to stay relevant in the algorithm.", category: "Profile")
            ]
        case .messaging:
            return [
                DatingTip(title: "Reference Their Profile", content: "Show you actually read their bio by mentioning specific details. This demonstrates genuine interest and effort.", category: "Messaging"),
                DatingTip(title: "Ask Open-Ended Questions", content: "Questions that can't be answered with yes/no create better conversation flow and show deeper interest.", category: "Messaging"),
                DatingTip(title: "Match Their Energy", content: "Mirror their communication style and response time to create rapport and avoid coming on too strong.", category: "Messaging")
            ]
        case .dating:
            return [
                DatingTip(title: "Choose Activity-Based Dates", content: "Dates with a shared activity reduce pressure and give you natural things to talk about if conversation lulls.", category: "Dating"),
                DatingTip(title: "Be Present", content: "Put your phone away and give your date your full attention. Being present shows respect and builds connection.", category: "Dating"),
                DatingTip(title: "Follow Up Thoughtfully", content: "Send a message after the date mentioning something specific you discussed. It shows you were listening and are interested.", category: "Dating")
            ]
        case .mindset:
            return [
                DatingTip(title: "Rejection is Redirection", content: "Every 'no' gets you closer to the right 'yes'. Don't take rejection personally - it's about compatibility, not worth.", category: "Mindset"),
                DatingTip(title: "Focus on Self-Improvement", content: "The best thing you can do for your dating life is become the best version of yourself. Work on your goals and passions.", category: "Mindset"),
                DatingTip(title: "Enjoy the Process", content: "Dating should be fun, not stressful. Focus on meeting new people and having interesting conversations, not just outcomes.", category: "Mindset")
            ]
        }
    }
}

// MARK: - Tip Category
enum TipCategory: String, CaseIterable {
    case profile = "Profile"
    case messaging = "Messaging"
    case dating = "Dating"
    case mindset = "Mindset"
}

// MARK: - Tip Card
struct TipCard: View {
    let tip: DatingTip
    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button(action: {
                withAnimation(.spring(response: 0.4)) {
                    isExpanded.toggle()
                }
            }) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(tip.title)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)

                        if !isExpanded {
                            Text(tip.content)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .lineLimit(2)
                        }
                    }

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(.purple)
                }
            }

            if isExpanded {
                Text(tip.content)
                    .font(.body)
                    .foregroundColor(.primary)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding()
        .background(Color(UIColor.secondarySystemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

// MARK: - Goals Tab Content
struct GoalsTabContent: View {
    let weeklyGoals = WeeklyGoal.generateGoals(for: DatingStrategy.generateStrategy(from: []))

    var body: some View {
        VStack(spacing: 20) {
            Text("This Week's Goals")
                .font(.title2)
                .fontWeight(.bold)

            ForEach(weeklyGoals) { goal in
                GoalCard(goal: goal)
            }
        }
    }
}

// MARK: - Goal Card
struct GoalCard: View {
    let goal: WeeklyGoal

    var progressPercentage: Double {
        Double(goal.progress) / Double(goal.target)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(goal.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                    Text(goal.description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Spacer()

                Text("\(goal.progress)/\(goal.target)")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.purple)
            }

            // Progress Bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 8)
                        .cornerRadius(4)

                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [.pink, .purple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * min(progressPercentage, 1.0), height: 8)
                        .cornerRadius(4)
                }
            }
            .frame(height: 8)
        }
        .padding()
        .background(Color(UIColor.secondarySystemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

// MARK: - Achievements Tab Content
struct AchievementsTabContent: View {
    let achievements = Achievement.getUserAchievements()

    var body: some View {
        VStack(spacing: 20) {
            Text("Your Achievements")
                .font(.title2)
                .fontWeight(.bold)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                ForEach(achievements) { achievement in
                    AchievementCard(achievement: achievement)
                }
            }
        }
    }
}

// MARK: - Achievement Card
struct AchievementCard: View {
    let achievement: Achievement

    var body: some View {
        VStack(spacing: 12) {
            Text(achievement.icon)
                .font(.system(size: 50))
                .opacity(achievement.isUnlocked ? 1.0 : 0.3)

            Text(achievement.title)
                .font(.caption)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
                .opacity(achievement.isUnlocked ? 1.0 : 0.5)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            achievement.isUnlocked ?
            LinearGradient(
                colors: [Color.purple.opacity(0.1), Color.pink.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ) : LinearGradient(
                colors: [Color.gray.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    achievement.isUnlocked ?
                    LinearGradient(
                        colors: [.purple.opacity(0.3), .pink.opacity(0.3)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ) : LinearGradient(
                        colors: [Color.gray.opacity(0.2)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
    }
}

#Preview {
    DatingStrategyView()
        .environmentObject(AuthService.shared)
        .environmentObject(DatabaseService.shared)
        .environmentObject(RealtimeService.shared)
}
