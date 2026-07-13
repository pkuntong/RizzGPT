//
//  ConversationStarterView.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/12/25.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct ConversationStarterView: View {
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var analytics: AnalyticsService
    @State private var matchName = ""
    @State private var interests = ""
    @State private var attentionGrabber: AttentionGrabber = .photo
    @State private var isGenerating = false
    @State private var generatedOpeners: [ConversationOpener] = []
    @State private var favoriteOpeners: [ConversationOpener] = []
    @State private var showLimitAlert = false
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [.pink.opacity(0.2), .purple.opacity(0.2)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 80, height: 80)

                            Image(systemName: "message.badge.filled.fill")
                                .font(.system(size: 40))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.pink, .purple],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }

                        Text("Conversation Starters")
                            .font(.title)
                            .fontWeight(.bold)

                        Text("Break the ice with personalized openers")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top)

                    // Input Form
                    InputFormSection(
                        matchName: $matchName,
                        interests: $interests,
                        attentionGrabber: $attentionGrabber
                    )

                    // Generate Button
                    Button(action: generateOpeners) {
                        HStack {
                            if isGenerating {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(0.9)
                            }
                            Text(isGenerating ? "Generating..." : "Generate Openers")
                                .font(.headline)
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(
                                colors: matchName.isEmpty ? [.gray, .gray.opacity(0.8)] : [.pink, .purple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                        .shadow(color: matchName.isEmpty ? .clear : .pink.opacity(0.4), radius: 10, x: 0, y: 5)
                    }
                    .disabled(isGenerating || matchName.isEmpty)
                    .padding(.horizontal)

                    // Generated Openers
                    if !generatedOpeners.isEmpty {
                        OpenersResultSection(
                            openers: generatedOpeners,
                            favoriteOpeners: $favoriteOpeners
                        )
                    }

                    // Favorites Section
                    if !favoriteOpeners.isEmpty {
                        FavoritesSection(favorites: $favoriteOpeners)
                    }

                    Spacer(minLength: 50)
                }
                .padding()
            }
            .background(limitAlert)
            .navigationTitle("Starters")
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        #if canImport(UIKit)
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                        #endif
                    }
                }
            }
            .onTapGesture {
                // Dismiss keyboard when tapping outside
                #if canImport(UIKit)
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                #endif
            }
            .background(
                LinearGradient(
                    colors: [Color.pink.opacity(0.05), Color.purple.opacity(0.05)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
            )
        }
        .withBetaFeedback(screen: "ConversationStarter")
        .onAppear {
            Task {
                await analytics.trackScreen("ConversationStarter")
            }
        }
    }

    private func generateOpeners() {
        isGenerating = true

        Task {
            // Track AI request started
            await analytics.track(.aiRequestStarted, category: .featureUsage, properties: [
                "feature": "conversation_starter",
                "attention_grabber": "\(attentionGrabber)",
                "has_interests": !interests.isEmpty,
                "interests": interests
            ])

            let startTime = Date()

            // Check if user can make request
            guard await authService.canMakeAIRequest() else {
                // Track paywall view when user hits limit
                await analytics.track(.paywallViewed, category: .revenue, properties: [
                    "trigger": "conversation_starter_limit",
                    "feature": "conversation_starter"
                ])

                await MainActor.run {
                    isGenerating = false
                    showLimitAlert = true
                }
                return
            }

            // Track the AI request
            do {
                try await authService.trackAIRequest()
            } catch {
                print("⚠️ Failed to track AI request: \(error)")
            }

            // Generate openers with the AI, falling back to curated templates
            // when no API key is configured or the request fails.
            let openers: [ConversationOpener]
            var usedAI = false
            do {
                openers = try await APIService.shared.generateConversationStarters(
                    matchName: matchName,
                    interests: interests,
                    attentionGrabber: attentionGrabber
                )
                usedAI = true
            } catch {
                debugLog("⚠️ AI generation failed (\(error)), falling back to templates")
                openers = OpenerGenerator.getTemplates(for: attentionGrabber, interests: interests).map { template in
                    ConversationOpener(
                        text: template.text.replacingOccurrences(of: "{name}", with: matchName)
                            .replacingOccurrences(of: "{interest}", with: interests.isEmpty ? "that" : interests),
                        explanation: template.explanation,
                        successRate: template.successRate,
                        category: template.category
                    )
                }
            }

            await MainActor.run {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    generatedOpeners = openers
                    isGenerating = false
                }
            }

            // Track successful generation with metrics
            let responseTime = Date().timeIntervalSince(startTime)
            await analytics.track(.conversationStarterGenerated, category: .featureUsage, properties: [
                "attention_grabber": "\(attentionGrabber)",
                "openers_count": openers.count,
                "has_interests": !interests.isEmpty,
                "response_time_ms": Int(responseTime * 1000),
                "used_ai": usedAI
            ])

            // Track AI request with standardized metrics
            await analytics.trackAIRequest(
                feature: "conversation_starter",
                success: true,
                responseTime: responseTime,
                properties: [
                    "attention_grabber": "\(attentionGrabber)",
                    "openers_generated": openers.count,
                    "used_ai": usedAI
                ]
            )
        }
    }
}

// MARK: - Limit Alert Extension
extension ConversationStarterView {
    var limitAlert: some View {
        EmptyView()
            .alert("Daily Limit Reached", isPresented: $showLimitAlert) {
                Button("Upgrade to Premium") {
                    showPaywall = true
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("You've used all 3 free requests today. Upgrade to Premium for unlimited AI-powered conversation starters!")
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
    }

    // MARK: - Helper Methods

    private func addWatermark(to text: String) -> String {
        // Add subtle watermark for viral attribution (free users only)
        return text + "\n\n💬 via RizzGPT"
    }
}

// MARK: - Input Form Section

struct InputFormSection: View {
    @Binding var matchName: String
    @Binding var interests: String
    @Binding var attentionGrabber: AttentionGrabber

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Match Details")
                .font(.headline)
                .fontWeight(.semibold)

            // Name field
            VStack(alignment: .leading, spacing: 8) {
                Text("Name")
                    .font(.subheadline)
                    .foregroundColor(.primary)

                TextField("Enter their name", text: $matchName)
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.pink.opacity(0.3), lineWidth: 1)
                    )
            }

            // Interests field
            VStack(alignment: .leading, spacing: 8) {
                Text("Interests/Hobbies")
                    .font(.subheadline)
                    .foregroundColor(.primary)

                TextEditor(text: $interests)
                    .frame(height: 80)
                    .padding(8)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.pink.opacity(0.3), lineWidth: 1)
                    )
                    .overlay(
                        Group {
                            if interests.isEmpty {
                                Text("E.g., hiking, photography, coffee lover...")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal, 12)
                                    .padding(.top, 16)
                                    .allowsHitTesting(false)
                            }
                        },
                        alignment: .topLeading
                    )
            }

            // Attention grabber
            VStack(alignment: .leading, spacing: 8) {
                Text("What caught your attention?")
                    .font(.subheadline)
                    .foregroundColor(.primary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(AttentionGrabber.allCases, id: \.self) { option in
                            AttentionButton(
                                option: option,
                                isSelected: attentionGrabber == option,
                                action: { attentionGrabber = option }
                            )
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct AttentionButton: View {
    let option: AttentionGrabber
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: option.icon)
                    .font(.subheadline)
                Text(option.displayName)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .foregroundColor(isSelected ? .white : .primary)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                isSelected ?
                LinearGradient(colors: [.pink, .purple], startPoint: .leading, endPoint: .trailing) :
                LinearGradient(colors: [Color(.systemGray6)], startPoint: .leading, endPoint: .trailing)
            )
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isSelected ? Color.clear : Color.gray.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Openers Result Section

struct OpenersResultSection: View {
    let openers: [ConversationOpener]
    @Binding var favoriteOpeners: [ConversationOpener]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Generated Openers")
                .font(.headline)
                .fontWeight(.semibold)

            ForEach(openers) { opener in
                OpenerCard(
                    opener: opener,
                    isFavorite: favoriteOpeners.contains(where: { $0.id == opener.id }),
                    onFavorite: {
                        toggleFavorite(opener)
                    }
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }

    private func toggleFavorite(_ opener: ConversationOpener) {
        if let index = favoriteOpeners.firstIndex(where: { $0.id == opener.id }) {
            favoriteOpeners.remove(at: index)
        } else {
            favoriteOpeners.append(opener)
        }
    }
}

struct OpenerCard: View {
    @EnvironmentObject var authService: AuthService
    let opener: ConversationOpener
    let isFavorite: Bool
    let onFavorite: () -> Void
    @State private var showCopiedAlert = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Opener text
            Text(opener.text)
                .font(.body)
                .foregroundColor(.primary)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.systemGray6).opacity(0.5))
                .cornerRadius(12)

            // Success rate
            HStack {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.caption)
                    .foregroundColor(.green)
                Text("Success rate: \(Int(opener.successRate * 100))%")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            // Why this works
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Image(systemName: "lightbulb.fill")
                        .font(.caption)
                        .foregroundColor(.orange)
                    Text("Why this works")
                        .font(.caption)
                        .fontWeight(.semibold)
                }

                Text(opener.explanation)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.systemGray6).opacity(0.3))
            .cornerRadius(8)

            // Actions
            HStack(spacing: 16) {
                Button(action: {
                    // Add watermark if user is not premium (for viral attribution)
                    let textToCopy: String
                    if authService.checkSubscriptionStatus() {
                        textToCopy = opener.text
                    } else {
                        textToCopy = addWatermark(to: opener.text)
                    }

                    UIPasteboard.general.string = textToCopy
                    withAnimation {
                        showCopiedAlert = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        withAnimation {
                            showCopiedAlert = false
                        }
                    }
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: showCopiedAlert ? "checkmark" : "doc.on.doc")
                            .font(.subheadline)
                        Text(showCopiedAlert ? "Copied!" : "Copy")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    .foregroundColor(.pink)
                }

                Spacer()

                Button(action: onFavorite) {
                    HStack(spacing: 6) {
                        Image(systemName: isFavorite ? "heart.fill" : "heart")
                            .font(.subheadline)
                        Text(isFavorite ? "Saved" : "Save")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    .foregroundColor(isFavorite ? .red : .purple)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.pink.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.05), radius: 3, x: 0, y: 2)
    }
    
    private func addWatermark(to text: String) -> String {
        return text + "\n\n(Generated with RizzGPT - rizzgpt.dev)"
    }
}

// MARK: - Favorites Section

struct FavoritesSection: View {
    @Binding var favorites: [ConversationOpener]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "heart.fill")
                    .foregroundColor(.red)
                Text("Saved Favorites")
                    .font(.headline)
                    .fontWeight(.semibold)

                Spacer()

                Text("\(favorites.count)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            ForEach(favorites) { favorite in
                FavoriteRow(opener: favorite) {
                    if let index = favorites.firstIndex(where: { $0.id == favorite.id }) {
                        _ = withAnimation {
                            favorites.remove(at: index)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct FavoriteRow: View {
    let opener: ConversationOpener
    let onRemove: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(opener.text)
                    .font(.subheadline)
                    .lineLimit(2)

                HStack(spacing: 4) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.caption2)
                        .foregroundColor(.green)
                    Text("\(Int(opener.successRate * 100))%")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            Button(action: onRemove) {
                Image(systemName: "heart.slash")
                    .font(.subheadline)
                    .foregroundColor(.red)
            }
        }
        .padding()
        .background(Color(.systemGray6).opacity(0.5))
        .cornerRadius(12)
    }
}

// MARK: - Attention Grabber Extension

extension AttentionGrabber {
    var icon: String {
        switch self {
        case .photo: return "photo"
        case .bio: return "text.quote"
        case .interest: return "star.fill"
        case .humor: return "face.smiling"
        case .compliment: return "heart.text.square"
        case .question: return "questionmark.circle"
        case .observation: return "eye"
        }
    }
}

// MARK: - Opener Generator

class OpenerGenerator {
    struct Template {
        let text: String
        let explanation: String
        let successRate: Double
        let category: AttentionGrabber
    }

    static func getTemplates(for category: AttentionGrabber, interests: String?) -> [Template] {
        switch category {
        case .photo:
            return [
                Template(text: "Hey {name}! That photo of you at the beach looks amazing - where was it taken?", explanation: "References specific photo and asks location-based question", successRate: 0.78, category: .photo),
                Template(text: "{name}, I have to ask - is that your dog in the third pic? They look like the goodest boy/girl!", explanation: "Shows attention to detail and opens conversation about pets", successRate: 0.82, category: .photo),
                Template(text: "That hiking photo is incredible {name}! What trail is that?", explanation: "Shows genuine interest in their activities", successRate: 0.75, category: .photo),
                Template(text: "{name}, your travel photos are giving me serious wanderlust! Which place was your favorite?", explanation: "Opens discussion about experiences and creates connection", successRate: 0.80, category: .photo)
            ]

        case .bio:
            return [
                Template(text: "Hey {name}! Saw you're into {interest} - I've been wanting to try that. Any tips for a beginner?", explanation: "Shows interest in their hobbies and positions them as expert", successRate: 0.79, category: .bio),
                Template(text: "{name}, your bio made me laugh! Especially the part about [specific reference]. Tell me more!", explanation: "References specific bio content and shows appreciation for humor", successRate: 0.81, category: .bio),
                Template(text: "Hey {name}, your bio caught my attention. Someone who loves {interest} AND has a great sense of humor? I'm intrigued!", explanation: "Combines multiple compliments and shows genuine interest", successRate: 0.77, category: .bio)
            ]

        case .interest:
            return [
                Template(text: "No way {name}! Another {interest} enthusiast! What got you into it?", explanation: "Establishes immediate connection through shared interest", successRate: 0.85, category: .interest),
                Template(text: "{name}, I love that you're into {interest} too! Have you tried [related activity]?", explanation: "Builds on shared interest with follow-up suggestion", successRate: 0.83, category: .interest),
                Template(text: "{name}, we need to talk about {interest}. I'm always looking for someone who shares this passion!", explanation: "Creates urgency and excitement around shared interest", successRate: 0.80, category: .interest)
            ]

        case .humor:
            return [
                Template(text: "{name}, I'm not a photographer but I can definitely picture us together... too cheesy? 😅", explanation: "Self-aware humor shows personality while being direct", successRate: 0.72, category: .humor),
                Template(text: "Hey {name}, do you believe in love at first swipe? Asking for a friend... 😉", explanation: "Playful reference to dating apps with plausible deniability", successRate: 0.71, category: .humor),
                Template(text: "{name}, I'd say something smooth but I already used up my one good line today. So... hi! 👋", explanation: "Self-deprecating humor is relatable and disarming", successRate: 0.74, category: .humor)
            ]

        case .compliment:
            return [
                Template(text: "{name}, your smile in that first photo is absolutely radiant! Hope you're having a great day ✨", explanation: "Genuine, specific compliment without being overly intense", successRate: 0.77, category: .compliment),
                Template(text: "Hey {name}, you have such great style! That outfit in your second pic is perfect", explanation: "Compliments taste rather than just appearance", successRate: 0.74, category: .compliment),
                Template(text: "{name}, there's something really captivating about your energy in your photos. Had to say hi!", explanation: "Compliments overall vibe rather than specific physical features", successRate: 0.79, category: .compliment)
            ]

        case .question:
            return [
                Template(text: "{name}, if you could have dinner with anyone in history, who would it be and why?", explanation: "Thought-provoking question that reveals personality", successRate: 0.73, category: .question),
                Template(text: "Hey {name}, what's the best adventure you've been on recently?", explanation: "Open-ended question about positive experiences", successRate: 0.76, category: .question),
                Template(text: "{name}, quick question - if you won the lottery tomorrow, what's the first thing you'd do?", explanation: "Fun hypothetical that reveals values and dreams", successRate: 0.75, category: .question)
            ]

        case .observation:
            return [
                Template(text: "{name}, I get the vibe that you're someone who knows all the best hidden spots in town. True or false?", explanation: "Creates intrigue and positions them as local expert", successRate: 0.80, category: .observation),
                Template(text: "Hey {name}, you strike me as someone with great taste in [coffee/music/books]. Am I right?", explanation: "Shows you've thought about their personality beyond photos", successRate: 0.78, category: .observation),
                Template(text: "{name}, based on your profile, I'm guessing you're the type who always has a great story to tell. What's your latest one?", explanation: "Flattering observation that invites them to share", successRate: 0.81, category: .observation)
            ]
        }
    }
}

#Preview {
    ConversationStarterView()
        .environmentObject(AuthService.shared)
        .environmentObject(DatabaseService.shared)
        .environmentObject(RealtimeService.shared)
}
