//
//  EnhancedChatAssistantView.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/12/25.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct EnhancedChatAssistantView: View {
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var analytics: AnalyticsService
    @State private var conversationText = ""
    @State private var context: ChatContext = .firstMessage
    @State private var selectedTone: ChatTone = .sincere
    @State private var isAnalyzing = false
    @State private var generatedResponses: [ResponseSuggestion] = []
    @State private var showResults = false
    @State private var conversationHistory: [String] = []
    @State private var analysisInsights: String = ""
    @State private var showLimitAlert = false
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header Section
                    VStack(spacing: 12) {
                        Image(systemName: "message.fill")
                            .font(.system(size: 50))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.pink, .purple],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )

                        Text("Chat Assistant")
                            .font(.largeTitle)
                            .fontWeight(.bold)

                        Text("Get AI-powered response suggestions")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top)

                    // Conversation Input Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Paste Conversation")
                            .font(.headline)
                            .fontWeight(.semibold)

                        TextEditor(text: $conversationText)
                            .frame(minHeight: 150)
                            .padding(12)
                            .background(Color(UIColor.secondarySystemBackground))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.purple.opacity(0.3), lineWidth: 1)
                            )

                        if conversationText.isEmpty {
                            Text("Paste your conversation here to get response suggestions")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding(.leading, 4)
                        }
                    }
                    .padding(.horizontal)

                    // Context Selection
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Conversation Context")
                            .font(.headline)
                            .fontWeight(.semibold)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(ChatContext.allCases, id: \.self) { contextOption in
                                    ContextButton(
                                        context: contextOption,
                                        isSelected: context == contextOption
                                    ) {
                                        withAnimation(.spring(response: 0.3)) {
                                            context = contextOption
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal)

                    // Tone Selection
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Response Tone")
                            .font(.headline)
                            .fontWeight(.semibold)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(ChatTone.allCases, id: \.self) { tone in
                                    ToneButton(
                                        tone: tone,
                                        isSelected: selectedTone == tone
                                    ) {
                                        withAnimation(.spring(response: 0.3)) {
                                            selectedTone = tone
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal)

                    // Generate Button
                    Button(action: generateResponses) {
                        HStack(spacing: 12) {
                            if isAnalyzing {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                Text("Analyzing...")
                            } else {
                                Image(systemName: "sparkles")
                                Text("Generate Responses")
                            }
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(
                                colors: conversationText.isEmpty ? [.gray] : [.pink, .purple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                        .shadow(color: .purple.opacity(0.3), radius: 10, x: 0, y: 5)
                    }
                    .disabled(conversationText.isEmpty || isAnalyzing)
                    .padding(.horizontal)

                    // Analysis Insights
                    if showResults && !analysisInsights.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Image(systemName: "lightbulb.fill")
                                    .foregroundColor(.yellow)
                                Text("Conversation Insights")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                            }

                            Text(analysisInsights)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .padding()
                                .background(Color(UIColor.secondarySystemBackground))
                                .cornerRadius(12)
                        }
                        .padding(.horizontal)
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }

                    // Response Suggestions
                    if showResults && !generatedResponses.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Suggested Responses")
                                .font(.headline)
                                .fontWeight(.semibold)
                                .padding(.horizontal)

                            ForEach(generatedResponses) { response in
                                ResponseCard(response: response)
                                    .padding(.horizontal)
                            }
                        }
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }

                    Spacer(minLength: 50)
                }
                .padding(.vertical)
            }
            .navigationTitle("Chat")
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
            .withBetaFeedback(screen: "ChatAssistant")
            .onAppear {
                Task {
                    await analytics.trackScreen("ChatAssistant")
                }
            }
            .background(
                LinearGradient(
                    colors: [Color.pink.opacity(0.05), Color.purple.opacity(0.05)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
            )
            .alert("Daily Limit Reached", isPresented: $showLimitAlert) {
                Button("Upgrade to Premium") {
                    showPaywall = true
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("You've used all 3 free requests today. Upgrade to Premium for unlimited AI-powered chat responses!")
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }

    private func generateResponses() {
        isAnalyzing = true
        showResults = false

        Task {
            // Track AI request started
            await analytics.track(.aiRequestStarted, category: .featureUsage, properties: [
                "feature": "chat_assistant",
                "context": "\(context)",
                "tone": "\(selectedTone)",
                "message_length": conversationText.count
            ])

            let startTime = Date()

            // Check if user can make request
            guard await authService.canMakeAIRequest() else {
                // Track paywall view when user hits limit
                await analytics.track(.paywallViewed, category: .revenue, properties: [
                    "trigger": "chat_assistant_limit",
                    "feature": "chat_assistant"
                ])

                await MainActor.run {
                    isAnalyzing = false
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

            // Generate suggestions with the AI, falling back to curated
            // templates when no API key is configured or the request fails.
            let responses: [ResponseSuggestion]
            let insights: String
            var usedAI = false
            do {
                let result = try await APIService.shared.generateResponseSuggestions(
                    conversationText: conversationText,
                    tone: selectedTone,
                    context: context
                )
                responses = result.suggestions
                insights = result.insights
                usedAI = true
            } catch {
                debugLog("⚠️ AI generation failed (\(error)), falling back to templates")
                responses = ResponseGenerator.getTemplates(for: context, tone: selectedTone).map { template in
                    ResponseSuggestion(
                        text: template.text,
                        tone: template.tone,
                        successProbability: template.successRate,
                        context: template.context
                    )
                }
                insights = ResponseGenerator.generateInsights(for: context, tone: selectedTone)
            }

            await MainActor.run {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    generatedResponses = responses
                    analysisInsights = insights
                    isAnalyzing = false
                    showResults = true
                }
            }

            // Track successful generation with metrics
            let responseTime = Date().timeIntervalSince(startTime)
            await analytics.track(.aiRequestCompleted, category: .featureUsage, properties: [
                "feature": "chat_assistant",
                "context": "\(context)",
                "tone": "\(selectedTone)",
                "responses_count": responses.count,
                "response_time_ms": Int(responseTime * 1000),
                "used_ai": usedAI
            ])

            // Track AI request with standardized metrics
            await analytics.trackAIRequest(
                feature: "chat_assistant",
                success: true,
                responseTime: responseTime,
                properties: [
                    "context": "\(context)",
                    "tone": "\(selectedTone)",
                    "responses_generated": responses.count,
                    "used_ai": usedAI
                ]
            )
        }
    }
}

// MARK: - Context Button
struct ContextButton: View {
    let context: ChatContext
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(context.displayName)
                .font(.subheadline)
                .fontWeight(.medium)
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

// MARK: - Tone Button
struct ToneButton: View {
    let tone: ChatTone
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(tone.emoji)
                Text(tone.displayName)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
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

// MARK: - Response Card
struct ResponseCard: View {
    let response: ResponseSuggestion
    @State private var isCopied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header with tone and success rate
            HStack {
                HStack(spacing: 6) {
                    Text(response.tone.emoji)
                    Text(response.tone.displayName)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }

                Spacer()

                HStack(spacing: 4) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .font(.caption)
                    Text("\(Int(response.successProbability * 100))% success rate")
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .foregroundColor(.green)
            }

            // Response text
            Text(response.text)
                .font(.body)
                .padding()
                .background(Color(UIColor.tertiarySystemBackground))
                .cornerRadius(12)

            // Action buttons
            HStack(spacing: 12) {
                Button(action: {
                    UIPasteboard.general.string = response.text
                    withAnimation {
                        isCopied = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        withAnimation {
                            isCopied = false
                        }
                    }
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: isCopied ? "checkmark" : "doc.on.doc")
                        Text(isCopied ? "Copied!" : "Copy")
                    }
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(
                        LinearGradient(
                            colors: isCopied ? [.green, .green] : [.pink, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(10)
                }

                Spacer()
            }
        }
        .padding()
        .background(Color(UIColor.secondarySystemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

// MARK: - Response Generator
class ResponseGenerator {
    static func getTemplates(for context: ChatContext, tone: ChatTone) -> [ResponseTemplate] {
        let allTemplates = getAllTemplates()
        return allTemplates
            .filter { $0.context == context && $0.tone == tone }
            .prefix(3)
            .map { $0 }
    }

    static func generateInsights(for context: ChatContext, tone: ChatTone) -> String {
        switch context {
        case .firstMessage:
            return "First impressions matter! Keep it light, show genuine interest, and ask open-ended questions to keep the conversation flowing."
        case .ongoingChat:
            return "You're doing great! Keep the momentum going by showing interest in their responses and sharing relevant stories about yourself."
        case .needComeback:
            return "No worries! These responses will help you re-engage naturally. Pick one that matches the conversation flow and your personality."
        case .askingOut:
            return "Time to take the next step! Be confident but casual. Suggest a specific activity to make it easy for them to say yes."
        }
    }

    static func getAllTemplates() -> [ResponseTemplate] {
        return [
            // First Message - Flirty
            ResponseTemplate(text: "I have to admit, your smile in that photo stopped me mid-scroll 😊 What's the story behind it?", tone: .flirty, context: .firstMessage, successRate: 0.78),
            ResponseTemplate(text: "Okay, I'm intrigued... tell me more about [their interest]. You seem passionate about it!", tone: .flirty, context: .firstMessage, successRate: 0.75),
            ResponseTemplate(text: "I couldn't help but notice we both love [shared interest]. Coincidence? I think not 😏", tone: .flirty, context: .firstMessage, successRate: 0.82),

            // First Message - Funny
            ResponseTemplate(text: "So I have a very important question: [funny question related to their bio]? The fate of this conversation depends on your answer 😄", tone: .funny, context: .firstMessage, successRate: 0.80),
            ResponseTemplate(text: "I see you like [interest]. I'm more of a [humorous opposite], but I'm willing to be converted 😂", tone: .funny, context: .firstMessage, successRate: 0.76),
            ResponseTemplate(text: "Your bio made me laugh out loud in public and now people think I'm weird. Thanks for that 😅 But seriously, [question about their bio]?", tone: .funny, context: .firstMessage, successRate: 0.83),

            // First Message - Sincere
            ResponseTemplate(text: "I really connected with what you said about [their bio detail]. It's refreshing to see someone so genuine. What got you interested in that?", tone: .sincere, context: .firstMessage, successRate: 0.79),
            ResponseTemplate(text: "Your profile stood out to me because [specific compliment]. I'd love to know more about [their interest].", tone: .sincere, context: .firstMessage, successRate: 0.77),
            ResponseTemplate(text: "Hi! I noticed we have [shared interest] in common. What drew you to that?", tone: .sincere, context: .firstMessage, successRate: 0.74),

            // First Message - Thoughtful
            ResponseTemplate(text: "I'm curious about [specific detail from bio]. That's not something you see every day - what's the story there?", tone: .thoughtful, context: .firstMessage, successRate: 0.81),
            ResponseTemplate(text: "Your perspective on [their bio topic] is interesting. Have you always felt that way, or did something change your mind?", tone: .thoughtful, context: .firstMessage, successRate: 0.78),
            ResponseTemplate(text: "I noticed you mentioned [interest]. What's the most underrated thing about it that most people don't know?", tone: .thoughtful, context: .firstMessage, successRate: 0.80),

            // Ongoing Chat - Flirty
            ResponseTemplate(text: "You know, the more we talk, the more I think we should continue this conversation over coffee... or something stronger 😏", tone: .flirty, context: .ongoingChat, successRate: 0.85),
            ResponseTemplate(text: "I have to say, your energy is infectious. What are you doing this weekend? 😊", tone: .flirty, context: .ongoingChat, successRate: 0.82),
            ResponseTemplate(text: "Okay, you're officially interesting. Tell me something you've never told anyone on a dating app before.", tone: .flirty, context: .ongoingChat, successRate: 0.79),

            // Ongoing Chat - Funny
            ResponseTemplate(text: "Plot twist: we're actually long-lost friends who just forgot about each other. It's the only explanation for how well this conversation is going 😄", tone: .funny, context: .ongoingChat, successRate: 0.77),
            ResponseTemplate(text: "Okay, I need to know: what's your most unpopular opinion? And please make it controversial enough to be interesting 😂", tone: .funny, context: .ongoingChat, successRate: 0.83),
            ResponseTemplate(text: "This is going suspiciously well. Should I be worried that you're actually a bot programmed to have perfect banter? 🤖", tone: .funny, context: .ongoingChat, successRate: 0.81),

            // Ongoing Chat - Sincere
            ResponseTemplate(text: "I'm really enjoying getting to know you. You have such an interesting perspective on things.", tone: .sincere, context: .ongoingChat, successRate: 0.84),
            ResponseTemplate(text: "This conversation has been the highlight of my day, honestly. What you said about [previous topic] really resonated with me.", tone: .sincere, context: .ongoingChat, successRate: 0.80),
            ResponseTemplate(text: "I appreciate how open and genuine you're being. It's refreshing. Tell me more about [their interest]?", tone: .sincere, context: .ongoingChat, successRate: 0.78),

            // Ongoing Chat - Thoughtful
            ResponseTemplate(text: "That's a really interesting point about [their topic]. Have you thought about [related question]?", tone: .thoughtful, context: .ongoingChat, successRate: 0.82),
            ResponseTemplate(text: "I love how passionate you are about [their interest]. What would you say to someone who's never experienced it before?", tone: .thoughtful, context: .ongoingChat, successRate: 0.79),
            ResponseTemplate(text: "You mentioned [previous topic] - I'm curious, how did you get into that in the first place?", tone: .thoughtful, context: .ongoingChat, successRate: 0.81),

            // Need Comeback - Flirty
            ResponseTemplate(text: "Hey! Sorry for the delay - life got crazy. But I haven't forgotten about your [reference to previous conversation]. Still want to hear more about that 😊", tone: .flirty, context: .needComeback, successRate: 0.73),
            ResponseTemplate(text: "Okay, I know I dropped the ball there, but in my defense... actually, no defense. How about we start fresh? Tell me about your day!", tone: .flirty, context: .needComeback, successRate: 0.75),
            ResponseTemplate(text: "I just saw something that reminded me of our conversation about [previous topic]. Made me realize I owe you a response! How's your week going?", tone: .flirty, context: .needComeback, successRate: 0.78),

            // Need Comeback - Funny
            ResponseTemplate(text: "I'm back! Like a bad sequel, but hopefully more entertaining 😄 So what have I missed?", tone: .funny, context: .needComeback, successRate: 0.76),
            ResponseTemplate(text: "Breaking news: Local person finally remembers how to use dating app. More at 11. But seriously, how are you? 😂", tone: .funny, context: .needComeback, successRate: 0.80),
            ResponseTemplate(text: "I promise I'm not ghosting - just temporarily haunting 👻 What's new with you?", tone: .funny, context: .needComeback, successRate: 0.74),

            // Need Comeback - Sincere
            ResponseTemplate(text: "Hey, I apologize for going quiet. I've been dealing with [brief honest reason]. I really enjoyed our conversation though - how have you been?", tone: .sincere, context: .needComeback, successRate: 0.77),
            ResponseTemplate(text: "I'm sorry for the delay in responding. Your message deserved better than that. Would love to pick up where we left off if you're still interested?", tone: .sincere, context: .needComeback, successRate: 0.79),
            ResponseTemplate(text: "Hi! I wanted to reach back out because I genuinely enjoyed talking with you. No pressure, but I'd love to continue our conversation if you're up for it?", tone: .sincere, context: .needComeback, successRate: 0.75),

            // Need Comeback - Thoughtful
            ResponseTemplate(text: "I've been thinking about what you said about [previous topic]. It's stayed with me. How have things been going with that?", tone: .thoughtful, context: .needComeback, successRate: 0.81),
            ResponseTemplate(text: "You know, our conversation really got me thinking about [topic]. Have you had any more thoughts on that since we last talked?", tone: .thoughtful, context: .needComeback, successRate: 0.78),
            ResponseTemplate(text: "I realize some time has passed, but I wanted to circle back to what you mentioned about [topic]. That was really interesting to me.", tone: .thoughtful, context: .needComeback, successRate: 0.76),

            // Asking Out - Flirty
            ResponseTemplate(text: "So here's a wild idea: what if we continued this conversation in person? I know this great [coffee shop/bar] that would be perfect for us to [activity] 😊", tone: .flirty, context: .askingOut, successRate: 0.88),
            ResponseTemplate(text: "I'm really enjoying talking to you, and I have a feeling it would be even better in person. Want to grab [coffee/drinks] this weekend?", tone: .flirty, context: .askingOut, successRate: 0.85),
            ResponseTemplate(text: "Okay, I need to meet the person behind these messages. Are you free for [specific activity] on [specific day]? 😊", tone: .flirty, context: .askingOut, successRate: 0.83),

            // Asking Out - Funny
            ResponseTemplate(text: "Alright, I've decided we need to take this conversation to the next level: actual human interaction 😱 Want to grab [coffee/drinks] and see if we're this entertaining in person?", tone: .funny, context: .askingOut, successRate: 0.82),
            ResponseTemplate(text: "This texting thing is great and all, but I think we should field test our banter IRL. [Specific activity] this week? 😄", tone: .funny, context: .askingOut, successRate: 0.84),
            ResponseTemplate(text: "I'm calling it: we'd have great chemistry in person. Let's test my hypothesis over [coffee/drinks]? For science, obviously 🧪", tone: .funny, context: .askingOut, successRate: 0.86),

            // Asking Out - Sincere
            ResponseTemplate(text: "I've really enjoyed getting to know you, and I'd love to meet in person. Would you be interested in getting [coffee/drinks] sometime soon?", tone: .sincere, context: .askingOut, successRate: 0.87),
            ResponseTemplate(text: "I think there's something here worth exploring. Would you like to meet up for [specific activity] this weekend? No pressure at all.", tone: .sincere, context: .askingOut, successRate: 0.84),
            ResponseTemplate(text: "This has been great, but I'd really like to take you out properly. Are you free [specific day] for [specific activity]?", tone: .sincere, context: .askingOut, successRate: 0.89),

            // Asking Out - Thoughtful
            ResponseTemplate(text: "You mentioned you love [their interest]. There's actually a great [related place/event] coming up. Want to check it out together?", tone: .thoughtful, context: .askingOut, successRate: 0.91),
            ResponseTemplate(text: "I remember you said you've been wanting to try [activity]. I know a great place for that - want to go this weekend?", tone: .thoughtful, context: .askingOut, successRate: 0.88),
            ResponseTemplate(text: "Based on everything we've talked about, I think we'd have a great time at [specific place]. Would you be interested in going together on [specific day]?", tone: .thoughtful, context: .askingOut, successRate: 0.90),
        ]
    }
}

#Preview {
    EnhancedChatAssistantView()
        .environmentObject(AuthService.shared)
        .environmentObject(DatabaseService.shared)
        .environmentObject(RealtimeService.shared)
}
