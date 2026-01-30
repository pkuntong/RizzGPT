//
//  APIService.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/12/25.
//

import Foundation

class APIService {
    static let shared = APIService()

    // Using Groq API - FREE and FAST!
    private let baseURL = "https://api.groq.com/openai/v1"
    private var apiKey: String {
        // API key loaded from secure Config
        return Config.groqAPIKey
    }

    private init() {}

    // MARK: - Profile Analysis

    func analyzeProfile(bio: String, photoCount: Int) async throws -> ProfileAnalysisResult {
        // Check if API key is available
        guard !apiKey.isEmpty else {
            debugLog("⚠️ Groq API key not set, using mock data")
            return ProfileAnalysisResult.mockResult()
        }

        let prompt = """
        Analyze the following dating profile and provide constructive feedback:

        Bio: \(bio)
        Number of photos: \(photoCount)

        Provide:
        1. An overall score out of 10
        2. Specific feedback on what's good and what needs improvement
        3. Concrete suggestions for improvement

        Format your response as JSON with keys: overallScore, feedback (array), improvements (array)
        """

        do {
            _ = try await callGroqAPI(prompt: prompt, temperature: 0.7)
            // Parse response and create ProfileAnalysisResult
            // For now, return mock data
            return ProfileAnalysisResult.mockResult()
        } catch {
            debugLog("⚠️ Groq API call failed: \(error), using mock data")
            return ProfileAnalysisResult.mockResult()
        }
    }

    // MARK: - Conversation Starters

    func generateConversationStarters(
        matchName: String,
        interests: String,
        attentionGrabber: AttentionGrabber
    ) async throws -> [ConversationOpener] {
        // Check if API key is available
        guard !apiKey.isEmpty else {
            debugLog("⚠️ Groq API key not set, using mock data")
            return ConversationOpener.mockStarters()
        }

        let prompt = """
        Generate 3 unique conversation starters for a dating match with the following details:

        Name: \(matchName)
        Interests: \(interests)
        Focus on: \(attentionGrabber.displayName)

        Requirements:
        - Each opener should be authentic and personalized
        - Include a mix of humor, genuine interest, and creativity
        - Should be 1-2 sentences maximum
        - Reference their name or interests naturally

        Format as JSON array with objects containing: text, explanation, successRate (0-1), category
        """

        do {
            _ = try await callGroqAPI(prompt: prompt, temperature: 0.9)
            // Parse response and create ConversationOpeners
            // For now, return mock data
            return ConversationOpener.mockStarters()
        } catch {
            debugLog("⚠️ Groq API call failed: \(error), using mock data")
            return ConversationOpener.mockStarters()
        }
    }

    // MARK: - Response Suggestions

    func generateResponseSuggestions(
        conversationContext: String,
        tone: ChatTone,
        context: ChatContext
    ) async throws -> [ResponseSuggestion] {
        let prompt = """
        Based on this conversation:

        \(conversationContext)

        Generate 3 response suggestions with a \(tone.displayName) tone, suitable for the context: \(context.displayName)

        Requirements:
        - Match the specified tone authentically
        - Be contextually appropriate
        - Show genuine engagement
        - Be 1-3 sentences

        Format as JSON array with: text, tone, successProbability (0-1), context
        """

        _ = try await callGroqAPI(prompt: prompt, temperature: 0.8)

        // Parse response and create ResponseSuggestions
        // For now, return mock data
        return []
    }

    // MARK: - Dating Strategy

    func generateDatingStrategy(
        experienceLevel: String,
        challenge: String,
        goal: String
    ) async throws -> DatingStrategy {
        let prompt = """
        Create a personalized dating strategy for someone with:

        Experience Level: \(experienceLevel)
        Main Challenge: \(challenge)
        Dating Goal: \(goal)

        Provide:
        1. Specific action items for this week
        2. Weekly goals with measurable targets
        3. Success rate estimate based on following the plan

        Format as JSON with keys: actionItems (array), weeklyGoals (array), successRate (0-1)
        """

        _ = try await callGroqAPI(prompt: prompt, temperature: 0.7)

        // Parse response and create DatingStrategy
        // For now, return mock data
        return DatingStrategy.generateStrategy(from: [])
    }

    // MARK: - Dating Tips

    func getDailyTip(for category: String) async throws -> DatingTip {
        let prompt = """
        Generate a practical dating tip for the category: \(category)

        Requirements:
        - Actionable and specific
        - Based on relationship psychology
        - 2-3 sentences
        - Include both the "why" and the "how"

        Format as JSON with keys: title, content, category
        """

        _ = try await callGroqAPI(prompt: prompt, temperature: 0.8)

        // Parse response and create DatingTip
        // For now, return mock data
        return DatingTip.getDailyTip(for: DatingStrategy.generateStrategy(from: []))
    }

    // MARK: - Core Groq API Call

    private func callGroqAPI(prompt: String, temperature: Double = 0.7) async throws -> String {
        guard !apiKey.isEmpty else {
            throw APIError.missingAPIKey
        }

        let url = URL(string: "\(baseURL)/chat/completions")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let requestBody: [String: Any] = [
            "model": "llama-3.3-70b-versatile", // Groq's best free model - FAST & FREE!
            "messages": [
                ["role": "system", "content": "You are a dating coach AI that provides helpful, respectful, and actionable advice for improving dating profiles and conversations."],
                ["role": "user", "content": prompt]
            ],
            "temperature": temperature,
            "max_tokens": 1000
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            throw APIError.httpError(statusCode: httpResponse.statusCode)
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = json["choices"] as? [[String: Any]],
              let firstChoice = choices.first,
              let message = firstChoice["message"] as? [String: Any],
              let content = message["content"] as? String else {
            throw APIError.invalidResponse
        }

        return content
    }

    // MARK: - Alternative: Anthropic API

    private func callAnthropic(prompt: String, temperature: Double = 0.7) async throws -> String {
        let anthropicURL = "https://api.anthropic.com/v1/messages"
        let anthropicAPIKey = ProcessInfo.processInfo.environment["ANTHROPIC_API_KEY"] ?? ""

        guard !anthropicAPIKey.isEmpty else {
            throw APIError.missingAPIKey
        }

        var request = URLRequest(url: URL(string: anthropicURL)!)
        request.httpMethod = "POST"
        request.setValue(anthropicAPIKey, forHTTPHeaderField: "x-api-key")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")

        let requestBody: [String: Any] = [
            "model": "claude-3-5-sonnet-20241022",
            "max_tokens": 1024,
            "messages": [
                ["role": "user", "content": prompt]
            ]
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            throw APIError.httpError(statusCode: httpResponse.statusCode)
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let content = json["content"] as? [[String: Any]],
              let firstContent = content.first,
              let text = firstContent["text"] as? String else {
            throw APIError.invalidResponse
        }

        return text
    }
}

// MARK: - API Error

enum APIError: LocalizedError {
    case missingAPIKey
    case invalidResponse
    case httpError(statusCode: Int)
    case serverError(Int)
    case decodingError
    case custom(String)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "API key is missing. Please configure your API key in the environment."
        case .invalidResponse:
            return "Received an invalid response from the server."
        case .httpError(let statusCode):
            return "HTTP error occurred with status code: \(statusCode)"
        case .serverError(let code):
            return "Server error: \(code)"
        case .decodingError:
            return "Failed to decode the response data."
        case .custom(let message):
            return message
        }
    }
}

// MARK: - Mock API Service (for testing without API key)

class MockAPIService {
    static let shared = MockAPIService()

    private init() {}

    func analyzeProfile(bio: String, photoCount: Int) async throws -> ProfileAnalysisResult {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 1_500_000_000)
        return ProfileAnalysisResult.mockResult()
    }

    func generateConversationStarters(
        matchName: String,
        interests: String,
        attentionGrabber: AttentionGrabber
    ) async throws -> [ConversationOpener] {
        try await Task.sleep(nanoseconds: 1_500_000_000)

        // Return template-based openers
        let templates = OpenerGenerator.getTemplates(for: attentionGrabber, interests: interests)
        return templates.map { template in
            ConversationOpener(
                text: template.text.replacingOccurrences(of: "{name}", with: matchName)
                    .replacingOccurrences(of: "{interest}", with: interests),
                explanation: template.explanation,
                successRate: template.successRate,
                category: template.category
            )
        }
    }

    func generateResponseSuggestions(
        conversationContext: String,
        tone: ChatTone,
        context: ChatContext
    ) async throws -> [ResponseSuggestion] {
        try await Task.sleep(nanoseconds: 1_500_000_000)

        let templates = ResponseGenerator.getTemplates(for: context, tone: tone)
        return templates.map { template in
            ResponseSuggestion(
                text: template.text,
                tone: template.tone,
                successProbability: template.successRate,
                context: template.context
            )
        }
    }

    func generateDatingStrategy(
        experienceLevel: String,
        challenge: String,
        goal: String
    ) async throws -> DatingStrategy {
        try await Task.sleep(nanoseconds: 1_500_000_000)
        return DatingStrategy.generateStrategy(from: [experienceLevel, challenge, goal])
    }

    func getDailyTip(for category: String) async throws -> DatingTip {
        try await Task.sleep(nanoseconds: 1_000_000_000)
        return DatingTip.getDailyTip(for: DatingStrategy.generateStrategy(from: []))
    }
}
