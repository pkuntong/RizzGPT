//
//  Models.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/12/25.
//

import SwiftUI
import Foundation

// MARK: - Core Models

struct ConversationOpener: Identifiable {
    let id = UUID()
    let text: String
    let explanation: String
    let successRate: Double
    let category: AttentionGrabber
    
    static func mockStarters() -> [ConversationOpener] {
        return [
            ConversationOpener(
                text: "Hey! I noticed you're into hiking - have you been to Yosemite? I'm planning a trip there next month!",
                explanation: "References a shared interest and invites conversation about future plans",
                successRate: 0.85,
                category: .interest
            ),
            ConversationOpener(
                text: "Your dog in that second photo is absolutely adorable! What's their name?",
                explanation: "Compliments their pet and asks a personal question",
                successRate: 0.78,
                category: .photo
            ),
            ConversationOpener(
                text: "I love that you mentioned you're a coffee enthusiast - any recommendations for the best local spots?",
                explanation: "Shows genuine interest in their hobby and asks for advice",
                successRate: 0.82,
                category: .bio
            )
        ]
    }
}

enum AttentionGrabber: CaseIterable {
    case photo, bio, interest, humor, compliment, question, observation
    
    var displayName: String {
        switch self {
        case .photo: return "Their photos"
        case .bio: return "Something in their bio"
        case .interest: return "Shared interest"
        case .humor: return "Humorous approach"
        case .compliment: return "Genuine compliment"
        case .question: return "Thoughtful question"
        case .observation: return "Creative observation"
        }
    }
}

struct OpenerTemplate {
    let text: String
    let explanation: String
    let successRate: Double
    let category: AttentionGrabber
    
    func generateOpener(name: String, interests: String) -> String {
        return text
            .replacingOccurrences(of: "{name}", with: name)
            .replacingOccurrences(of: "{interest}", with: interests.isEmpty ? "adventure" : interests.components(separatedBy: ",").first?.trimmingCharacters(in: .whitespaces) ?? "adventure")
    }
}

// MARK: - Profile Models

struct ProfilePhoto: Identifiable {
    let id = UUID()
    let image: UIImage
    var isMain: Bool
    var uploadedURL: String? // URL after uploading to Supabase Storage
    var order: Int // Position in the photo grid (0 = main photo)
    var score: Double? // AI-assigned photo quality score

    init(image: UIImage, isMain: Bool, order: Int = 0, uploadedURL: String? = nil, score: Double? = nil) {
        self.image = image
        self.isMain = isMain
        self.order = order
        self.uploadedURL = uploadedURL
        self.score = score
    }
}

struct ProfileAnalysisResult {
    let overallScore: Double
    let feedback: [ProfileFeedback]
    let improvements: [ProfileImprovement]
    
    static func mockResult() -> ProfileAnalysisResult {
        return ProfileAnalysisResult(
            overallScore: 7.2,
            feedback: [
                ProfileFeedback(
                    category: "Photos",
                    message: "Great variety and quality. Consider adding one more activity shot.",
                    score: 0.8,
                    icon: "photo.fill",
                    isPositive: true
                ),
                ProfileFeedback(
                    category: "Bio",
                    message: "Good personality shows through. Add more specific interests.",
                    score: 0.7,
                    icon: "text.quote",
                    isPositive: true
                )
            ],
            improvements: [
                ProfileImprovement(
                    category: "Bio Enhancement",
                    before: "I love traveling and good food",
                    after: "Just got back from hiking in Patagonia 🥾 Always hunting for the best tacos in town 🌮",
                    impact: .high
                )
            ]
        )
    }
}

struct ProfileFeedback {
    let category: String
    let message: String
    let score: Double
    let icon: String
    let isPositive: Bool
}

struct ProfileImprovement: Identifiable {
    let id = UUID()
    let category: String
    let before: String
    let after: String
    let impact: ImpactLevel
    
    enum ImpactLevel {
        case low, medium, high
        
        var displayName: String {
            switch self {
            case .low: return "Low Impact"
            case .medium: return "Medium Impact"
            case .high: return "High Impact"
            }
        }
        
        var color: Color {
            switch self {
            case .low: return .blue
            case .medium: return .orange
            case .high: return .red
            }
        }
    }
}

// MARK: - Chat Models

struct ResponseSuggestion: Identifiable {
    let id = UUID()
    let text: String
    let tone: ChatTone
    let successProbability: Double
    let context: ChatContext
}

enum ChatContext: CaseIterable {
    case firstMessage, ongoingChat, needComeback, askingOut
    
    var displayName: String {
        switch self {
        case .firstMessage: return "First Message"
        case .ongoingChat: return "Ongoing Chat"
        case .needComeback: return "Need Comeback"
        case .askingOut: return "Asking Out"
        }
    }
}

enum ChatTone: CaseIterable {
    case flirty, funny, sincere, thoughtful
    
    var displayName: String {
        switch self {
        case .flirty: return "Flirty"
        case .funny: return "Funny"
        case .sincere: return "Sincere"
        case .thoughtful: return "Thoughtful"
        }
    }
    
    var emoji: String {
        switch self {
        case .flirty: return "😏"
        case .funny: return "😄"
        case .sincere: return "💚"
        case .thoughtful: return "🤔"
        }
    }
}

struct ResponseTemplate {
    let text: String
    let tone: ChatTone
    let context: ChatContext
    let successRate: Double
}

// MARK: - Dating Strategy Models

enum DatingGoal: String, CaseIterable {
    case relationship = "relationship"
    case casual = "casual"
    case notSure = "not_sure"
    
    var displayName: String {
        switch self {
        case .relationship:
            return "Looking for a relationship"
        case .casual:
            return "Casual dating"
        case .notSure:
            return "Not sure yet"
        }
    }
}

struct DatingStrategy {
    let experienceLevel: ExperienceLevel
    let primaryChallenge: Challenge
    let goals: DatingGoal
    let successRate: Double
    let actionItems: [String]
    let weeklyGoals: [String]
    
    static func generateStrategy(from answers: [String]) -> DatingStrategy {
        return DatingStrategy(
            experienceLevel: .intermediate,
            primaryChallenge: .startingConversations,
            goals: .relationship,
            successRate: 0.73,
            actionItems: [
                "Update your profile photos this week",
                "Send 5 thoughtful opening messages",
                "Practice active listening during conversations"
            ],
            weeklyGoals: [
                "Get 3 new matches",
                "Start 2 meaningful conversations",
                "Go on 1 date"
            ]
        )
    }
    
    static func loadUserStrategy() -> DatingStrategy? {
        return generateStrategy(from: [])
    }
}

enum ExperienceLevel: String, CaseIterable {
    case beginner, intermediate, advanced
    
    var displayName: String {
        switch self {
        case .beginner: return "Beginner"
        case .intermediate: return "Intermediate"
        case .advanced: return "Advanced"
        }
    }
}

enum Challenge: String, CaseIterable {
    case startingConversations, keepingInterest, gettingDates
    
    var displayName: String {
        switch self {
        case .startingConversations: return "Starting Conversations"
        case .keepingInterest: return "Keeping Interest"
        case .gettingDates: return "Getting Dates"
        }
    }
}

struct WeeklyGoal: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let target: Int
    let progress: Int
    
    static func generateGoals(for strategy: DatingStrategy) -> [WeeklyGoal] {
        return [
            WeeklyGoal(title: "New Matches", description: "Connect with new people", target: 5, progress: 2),
            WeeklyGoal(title: "Conversations", description: "Start meaningful chats", target: 3, progress: 1),
            WeeklyGoal(title: "Profile Views", description: "Increase visibility", target: 20, progress: 12)
        ]
    }
}

struct DatingTip: Identifiable {
    let id = UUID()
    let title: String
    let content: String
    let category: String
    
    static func getDailyTip(for strategy: DatingStrategy) -> DatingTip {
        let tips = [
            DatingTip(
                title: "Quality over quantity in messages",
                content: "Instead of sending generic messages to many matches, focus on crafting thoughtful, personalized messages to fewer people.",
                category: "Messaging"
            ),
            DatingTip(
                title: "The 3-photo rule for profile success",
                content: "Your first three photos are crucial. Make sure they show your face clearly, an activity you love, and your social side.",
                category: "Profile"
            )
        ]
        
        return tips.randomElement() ?? tips[0]
    }
}

struct Achievement: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    let isUnlocked: Bool
    
    static func getUserAchievements() -> [Achievement] {
        return [
            Achievement(title: "First Match", icon: "🎯", isUnlocked: true),
            Achievement(title: "Conversation Starter", icon: "💬", isUnlocked: true),
            Achievement(title: "Profile Pro", icon: "⭐", isUnlocked: false),
            Achievement(title: "Date Night", icon: "❤️", isUnlocked: false),
            Achievement(title: "Smooth Talker", icon: "🎭", isUnlocked: true),
            Achievement(title: "Success Story", icon: "🏆", isUnlocked: false)
        ]
    }
}

struct AssessmentQuestion {
    let question: String
    let options: [String]
}

class DatingAssessmentQuestions {
    static let allQuestions = [
        AssessmentQuestion(
            question: "How would you describe your dating experience?",
            options: ["Complete beginner", "Some experience", "Pretty experienced", "Very experienced"]
        ),
        AssessmentQuestion(
            question: "What's your biggest challenge in dating?",
            options: ["Starting conversations", "Keeping conversations interesting", "Getting matches", "Converting matches to dates"]
        ),
        AssessmentQuestion(
            question: "What are you primarily looking for?",
            options: ["Serious relationship", "Casual dating", "Just meeting people", "Not sure yet"]
        )
    ]
}