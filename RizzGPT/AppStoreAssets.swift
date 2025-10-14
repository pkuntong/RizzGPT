//
//  AppStoreAssets.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/12/25.
//

import Foundation

// MARK: - App Store Metadata

struct AppStoreMetadata {
    static let appName = "RizzGPT"
    static let subtitle = "Your AI Dating Coach"
    static let version = "1.0.0"
    static let buildNumber = "1"

    // App Store Description
    static let description = """
    RizzGPT is your personal AI dating coach that helps you succeed in modern dating. Get personalized conversation starters, optimize your profile, and receive expert dating advice powered by artificial intelligence.

    FEATURES:

    📱 Conversation Starters
    • Generate personalized opening lines
    • Choose from 7 attention-grabber categories
    • Get success rate predictions
    • Save your favorites

    👤 Profile Optimizer
    • Upload up to 6 photos for analysis
    • Get AI-powered feedback on your profile
    • Receive specific improvement suggestions
    • Track your profile score

    💬 Chat Assistant
    • Get response suggestions for any conversation
    • Choose from 4 different tones (flirty, funny, sincere, thoughtful)
    • Analyze conversation context
    • Copy responses with one tap

    🎯 Dating Strategy
    • Take a personalized assessment
    • Get weekly goals and action items
    • Track your achievements
    • Learn from 100+ dating tips

    PREMIUM FEATURES:
    • Unlimited conversation starters
    • Advanced profile analysis
    • AI-powered suggestions (GPT-4)
    • Personalized dating strategy
    • Priority support
    • Ad-free experience

    WHY RIZZGPT?
    • Modern dating requires more than just good looks
    • Stand out with authentic, personalized messages
    • Learn proven strategies from relationship experts
    • Build confidence in your dating approach
    • Track your progress and celebrate wins

    PRIVACY & SECURITY:
    • Your data is encrypted and secure
    • We never share your personal information
    • No screenshots of your conversations required
    • Complete privacy guaranteed

    Download RizzGPT today and transform your dating life!

    Terms of Service: https://rizzgpt.app/terms
    Privacy Policy: https://rizzgpt.app/privacy
    """

    // Keywords for App Store Search Optimization
    static let keywords = [
        "dating",
        "dating app",
        "dating coach",
        "conversation starters",
        "pickup lines",
        "dating advice",
        "relationship",
        "tinder",
        "bumble",
        "hinge",
        "dating profile",
        "flirting",
        "chat assistant",
        "AI dating",
        "love",
        "romance",
        "dating tips",
        "social skills",
        "confidence",
        "relationships"
    ]

    // What's New in This Version
    static let releaseNotes = """
    Welcome to RizzGPT 1.0! 🎉

    • Personalized conversation starters powered by AI
    • Advanced profile optimization with photo analysis
    • Smart chat assistant with 50+ response templates
    • Personalized dating strategy based on your goals
    • Achievement system to track your progress
    • Premium subscription with unlimited access

    Start your dating transformation today!
    """

    // Support Information
    static let supportEmail = "support@rizzgpt.app"
    static let supportURL = "https://rizzgpt.app/support"
    static let websiteURL = "https://rizzgpt.app"

    // Marketing Copy
    static let taglines = [
        "Master the Art of Modern Dating",
        "Your AI-Powered Dating Coach",
        "Get More Matches, Better Conversations",
        "Confidence in Every Message",
        "Turn Matches into Dates"
    ]

    // Screenshot Captions
    static let screenshotCaptions = [
        "Generate personalized conversation starters instantly",
        "Optimize your dating profile with AI feedback",
        "Get smart response suggestions for any conversation",
        "Track your progress with personalized goals",
        "Learn proven dating strategies from experts",
        "Unlock premium features for unlimited access"
    ]

    // App Store Category
    static let primaryCategory = "Lifestyle"
    static let secondaryCategory = "Social Networking"

    // Age Rating
    static let ageRating = "17+"
    static let ageRatingReason = "Infrequent/Mild Mature/Suggestive Themes"

    // Target Audience
    static let targetAudience = """
    • Singles looking to improve their dating success
    • People who struggle with conversation starters
    • Anyone wanting to optimize their dating profile
    • Users seeking personalized dating advice
    • People who want data-driven dating strategies
    """

    // Unique Selling Propositions
    static let usps = [
        "AI-powered conversation starters tailored to each match",
        "Real-time profile optimization with actionable feedback",
        "Smart chat assistant with context-aware suggestions",
        "Personalized dating strategy based on your goals",
        "Privacy-first approach - no data sharing"
    ]

    // Competitive Advantages
    static let competitiveAdvantages = """
    Unlike generic dating advice apps, RizzGPT:
    • Uses advanced AI to personalize every suggestion
    • Analyzes your specific situation and goals
    • Provides actionable, specific advice
    • Tracks your progress with measurable metrics
    • Continuously learns and improves recommendations
    """

    // Press Kit
    static let pressKitDescription = """
    RizzGPT revolutionizes modern dating by combining artificial intelligence with proven relationship psychology. The app helps users craft better conversation starters, optimize their profiles, and develop successful dating strategies through personalized AI coaching.

    Key Features:
    • AI-powered conversation starter generation
    • Profile optimization with photo analysis
    • Context-aware chat response suggestions
    • Personalized dating strategy and goal tracking
    • Achievement system and progress metrics

    Target Market: Singles aged 18-45 using dating apps
    Business Model: Freemium with $19.99/month or $199.99/year premium subscription
    Technology: SwiftUI, CoreData, StoreKit 2, OpenAI GPT-4

    For press inquiries: press@rizzgpt.app
    """
}

// MARK: - Launch Checklist

struct LaunchChecklist {
    static let tasks = [
        LaunchTask(category: "Technical", items: [
            "Set up App Store Connect account",
            "Create app bundle identifier",
            "Configure app signing and provisioning",
            "Set up TestFlight for beta testing",
            "Test on multiple iOS devices and simulators",
            "Verify all features work without crashes",
            "Test in-app purchases in sandbox environment",
            "Implement analytics tracking",
            "Set up crash reporting",
            "Test accessibility features",
            "Verify data persistence and Core Data",
            "Test API integrations",
            "Optimize app size and performance"
        ]),

        LaunchTask(category: "Design Assets", items: [
            "Create app icon (1024x1024)",
            "Design launch screen",
            "Create App Store screenshots for iPhone",
            "Create App Store screenshots for iPad",
            "Design promotional artwork",
            "Create app preview videos (optional)",
            "Design marketing banners",
            "Create social media assets"
        ]),

        LaunchTask(category: "App Store Connect", items: [
            "Upload app metadata and description",
            "Add keywords for search optimization",
            "Upload screenshots and preview videos",
            "Set pricing and availability",
            "Configure in-app purchase products",
            "Set up subscription groups",
            "Add age rating information",
            "Submit for App Review",
            "Prepare for review notes and demo account"
        ]),

        LaunchTask(category: "Legal & Privacy", items: [
            "Create Terms of Service",
            "Create Privacy Policy",
            "Set up cookie consent (if applicable)",
            "Review data collection practices",
            "Ensure GDPR compliance",
            "Add required disclaimers",
            "Review App Store Review Guidelines compliance"
        ]),

        LaunchTask(category: "Marketing", items: [
            "Create landing page/website",
            "Set up social media accounts",
            "Prepare launch announcement",
            "Reach out to tech bloggers and reviewers",
            "Create demo video for press",
            "Prepare press kit",
            "Plan launch day social media posts",
            "Set up email list for users",
            "Create app explainer video"
        ]),

        LaunchTask(category: "Support", items: [
            "Set up support email",
            "Create FAQ page",
            "Write onboarding documentation",
            "Set up help center",
            "Prepare support response templates",
            "Create troubleshooting guides"
        ])
    ]
}

struct LaunchTask {
    let category: String
    let items: [String]
}

// MARK: - App Configuration

struct AppConfiguration {
    // Build Settings
    static let bundleID = "com.rizzgpt.ios"
    static let teamID = "YOUR_TEAM_ID" // Replace with your actual team ID
    static let minimumIOSVersion = "16.0"

    // API Configuration
    static var openAIAPIKey: String {
        return ProcessInfo.processInfo.environment["OPENAI_API_KEY"] ?? ""
    }

    static var anthropicAPIKey: String {
        return ProcessInfo.processInfo.environment["ANTHROPIC_API_KEY"] ?? ""
    }

    // Feature Flags
    static let enablePremiumFeatures = true
    static let enableAnalytics = true
    static let enableCrashReporting = true

    // In-App Purchase Product IDs
    static let monthlySubscriptionProductID = "com.rizzgpt.premium.monthly"
    static let yearlySubscriptionProductID = "com.rizzgpt.premium.yearly"

    // URLs
    static let termsOfServiceURL = URL(string: "https://rizzgpt.app/terms")!
    static let privacyPolicyURL = URL(string: "https://rizzgpt.app/privacy")!
    static let supportURL = URL(string: "https://rizzgpt.app/support")!
    static let websiteURL = URL(string: "https://rizzgpt.app")!

    // Social Links
    static let twitterURL = URL(string: "https://twitter.com/rizzgpt")
    static let instagramURL = URL(string: "https://instagram.com/rizzgpt")
    static let tiktokURL = URL(string: "https://tiktok.com/@rizzgpt")
}
