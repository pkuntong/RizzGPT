//
//  APIService.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/12/25.
//

import Foundation

class APIService {
    static let shared = APIService()

    private let baseURL = "https://api.openai.com/v1"
    private var apiKey: String {
        // In production, store API key securely in Keychain or environment variable
        return ProcessInfo.processInfo.environment["OPENAI_API_KEY"] ?? ""
    }

    private init() {}

    // MARK: - Profile Analysis

    func analyzeProfile(bio: String, photoCount: Int) async throws -> ProfileAnalysisResult {
        let prompt = """
        Analyze the following dating profile and provide constructive feedback:

        Bio: \(bio)
        Number of photos: \(photoCount)

        Return ONLY valid JSON (no markdown, no code blocks) with this exact structure:
        {
          "overallScore": 7.5,
          "feedback": [
            {
              "category": "Photos",
              "message": "Great variety. Consider adding an activity shot.",
              "score": 0.8,
              "icon": "photo.fill",
              "isPositive": true
            }
          ],
          "improvements": [
            {
              "category": "Bio Enhancement",
              "before": "I love traveling",
              "after": "Just got back from hiking in Patagonia 🥾",
              "impact": "high"
            }
          ]
        }

        Rules:
        - overallScore: 0-10 scale
        - feedback: array of 2-4 specific observations
        - improvements: array of 1-3 concrete before/after examples
        - impact: "low", "medium", or "high"
        - icons: SF Symbol names (photo.fill, text.quote, heart.fill, star.fill)
        """

        let completion = try await callOpenAI(prompt: prompt, temperature: 0.7)

        // Parse JSON response
        return try parseProfileAnalysis(from: completion)
    }

    // MARK: - Conversation Starters

    func generateConversationStarters(
        matchName: String,
        interests: String,
        attentionGrabber: AttentionGrabber
    ) async throws -> [ConversationOpener] {
        let prompt = """
        Generate 3 unique conversation starters for a dating match:

        Name: \(matchName)
        Interests: \(interests)
        Focus on: \(attentionGrabber.displayName)

        Return ONLY valid JSON array (no markdown, no code blocks):
        [
          {
            "text": "Hey \(matchName)! I noticed you're into hiking. What's your favorite trail?",
            "explanation": "References their interest and asks an open-ended question",
            "successRate": 0.85,
            "category": "\(attentionGrabber.rawValue)"
          }
        ]

        Rules:
        - Generate exactly 3 different openers
        - Each 1-2 sentences, authentic and personalized
        - Use their name naturally
        - successRate: 0.6-0.95 (realistic estimates)
        - Make them engaging but not try-hard
        """

        let completion = try await callOpenAI(prompt: prompt, temperature: 0.9)

        // Parse JSON response
        return try parseConversationStarters(from: completion, category: attentionGrabber)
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

        Generate 3 response suggestions with a \(tone.displayName) tone for \(context.displayName).

        Return ONLY valid JSON array (no markdown, no code blocks):
        [
          {
            "text": "That sounds amazing! Tell me more about what got you into that.",
            "tone": "\(tone.rawValue)",
            "successProbability": 0.82,
            "context": "\(context.rawValue)"
          }
        ]

        Rules:
        - Generate exactly 3 different responses
        - Each 1-3 sentences, match the \(tone.displayName) tone
        - Be contextually appropriate for \(context.displayName)
        - Show genuine engagement
        - successProbability: 0.6-0.95
        """

        let completion = try await callOpenAI(prompt: prompt, temperature: 0.8)

        // Parse JSON response
        return try parseResponseSuggestions(from: completion, tone: tone, context: context)
    }

    // MARK: - Dating Strategy

    func generateDatingStrategy(
        experienceLevel: String,
        challenge: String,
        goal: String
    ) async throws -> DatingStrategy {
        let prompt = """
        Create a personalized dating strategy for:

        Experience Level: \(experienceLevel)
        Main Challenge: \(challenge)
        Dating Goal: \(goal)

        Return ONLY valid JSON (no markdown, no code blocks):
        {
          "experienceLevel": "\(experienceLevel)",
          "primaryChallenge": "\(challenge)",
          "goals": "\(goal)",
          "successRate": 0.73,
          "actionItems": [
            "Update your profile photos this week",
            "Send 5 thoughtful opening messages"
          ],
          "weeklyGoals": [
            "Get 3 new matches",
            "Start 2 meaningful conversations"
          ]
        }

        Rules:
        - actionItems: 3-5 specific, actionable tasks
        - weeklyGoals: 2-4 measurable goals
        - successRate: realistic 0.5-0.9 based on difficulty
        """

        let completion = try await callOpenAI(prompt: prompt, temperature: 0.7)

        // Parse JSON response
        return try parseDatingStrategy(from: completion)
    }

    // MARK: - Photo Quality Scoring

    func scorePhoto(imageData: Data) async throws -> Double {
        guard !apiKey.isEmpty else {
            // Return random score if no API key
            return Double.random(in: 6.0...9.5)
        }

        // Convert image to base64
        let base64Image = imageData.base64EncodedString()

        let url = URL(string: "\(baseURL)/chat/completions")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let requestBody: [String: Any] = [
            "model": "gpt-4o",
            "messages": [
                [
                    "role": "user",
                    "content": [
                        [
                            "type": "text",
                            "text": """
                            Rate this dating profile photo on a scale of 1-10. Consider:
                            - Lighting and photo quality
                            - Facial clarity and expression
                            - Background and composition
                            - Overall attractiveness for a dating profile

                            Return ONLY a JSON object with this format (no markdown):
                            {"score": 8.5, "feedback": "Great natural lighting and genuine smile"}
                            """
                        ],
                        [
                            "type": "image_url",
                            "image_url": [
                                "url": "data:image/jpeg;base64,\(base64Image)"
                            ]
                        ]
                    ]
                ]
            ],
            "max_tokens": 300
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            // If API fails, return random score
            print("⚠️ Photo scoring API failed with status \(httpResponse.statusCode)")
            return Double.random(in: 6.5...8.5)
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = json["choices"] as? [[String: Any]],
              let firstChoice = choices.first,
              let message = firstChoice["message"] as? [String: Any],
              let content = message["content"] as? String else {
            throw APIError.invalidResponse
        }

        // Parse score from JSON response
        return try parsePhotoScore(from: content)
    }

    private func parsePhotoScore(from jsonString: String) throws -> Double {
        let cleanedJSON = cleanJSONString(jsonString)
        guard let data = cleanedJSON.data(using: .utf8) else {
            return 7.5 // Default score if parsing fails
        }

        struct ScoreJSON: Codable {
            let score: Double
            let feedback: String?
        }

        do {
            let decoded = try JSONDecoder().decode(ScoreJSON.self, from: data)
            return min(max(decoded.score, 1.0), 10.0) // Clamp between 1-10
        } catch {
            print("⚠️ Failed to parse photo score: \(error)")
            return 7.5 // Default score
        }
    }

    // MARK: - Dating Tips

    func getDailyTip(for category: String) async throws -> DatingTip {
        let prompt = """
        Generate a practical dating tip for: \(category)

        Return ONLY valid JSON (no markdown, no code blocks):
        {
          "title": "Quality over quantity in messages",
          "content": "Instead of sending generic messages to many matches, focus on crafting thoughtful, personalized messages to fewer people. This shows genuine interest and increases response rates.",
          "category": "\(category)"
        }

        Rules:
        - Actionable and specific
        - Based on relationship psychology
        - 2-3 sentences explaining why and how
        """

        let completion = try await callOpenAI(prompt: prompt, temperature: 0.8)

        // Parse JSON response
        return try parseDatingTip(from: completion)
    }

    // MARK: - Core OpenAI API Call

    private func callOpenAI(prompt: String, temperature: Double = 0.7) async throws -> String {
        guard !apiKey.isEmpty else {
            throw APIError.missingAPIKey
        }

        let url = URL(string: "\(baseURL)/chat/completions")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let requestBody: [String: Any] = [
            "model": "gpt-4",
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

    // MARK: - JSON Parsing Helpers

    private func parseProfileAnalysis(from jsonString: String) throws -> ProfileAnalysisResult {
        let cleanedJSON = cleanJSONString(jsonString)
        guard let data = cleanedJSON.data(using: .utf8) else {
            throw APIError.decodingError
        }

        struct ProfileJSON: Codable {
            let overallScore: Double
            let feedback: [FeedbackJSON]
            let improvements: [ImprovementJSON]

            struct FeedbackJSON: Codable {
                let category: String
                let message: String
                let score: Double
                let icon: String
                let isPositive: Bool
            }

            struct ImprovementJSON: Codable {
                let category: String
                let before: String
                let after: String
                let impact: String
            }
        }

        let decoded = try JSONDecoder().decode(ProfileJSON.self, from: data)

        let feedback = decoded.feedback.map {
            ProfileFeedback(
                category: $0.category,
                message: $0.message,
                score: $0.score,
                icon: $0.icon,
                isPositive: $0.isPositive
            )
        }

        let improvements = decoded.improvements.map {
            ProfileImprovement(
                category: $0.category,
                before: $0.before,
                after: $0.after,
                impact: parseImpact($0.impact)
            )
        }

        return ProfileAnalysisResult(
            overallScore: decoded.overallScore,
            feedback: feedback,
            improvements: improvements
        )
    }

    private func parseConversationStarters(from jsonString: String, category: AttentionGrabber) throws -> [ConversationOpener] {
        let cleanedJSON = cleanJSONString(jsonString)
        guard let data = cleanedJSON.data(using: .utf8) else {
            throw APIError.decodingError
        }

        struct StarterJSON: Codable {
            let text: String
            let explanation: String
            let successRate: Double
        }

        let decoded = try JSONDecoder().decode([StarterJSON].self, from: data)

        return decoded.map {
            ConversationOpener(
                text: $0.text,
                explanation: $0.explanation,
                successRate: $0.successRate,
                category: category
            )
        }
    }

    private func parseResponseSuggestions(from jsonString: String, tone: ChatTone, context: ChatContext) throws -> [ResponseSuggestion] {
        let cleanedJSON = cleanJSONString(jsonString)
        guard let data = cleanedJSON.data(using: .utf8) else {
            throw APIError.decodingError
        }

        struct ResponseJSON: Codable {
            let text: String
            let successProbability: Double
        }

        let decoded = try JSONDecoder().decode([ResponseJSON].self, from: data)

        return decoded.map {
            ResponseSuggestion(
                text: $0.text,
                tone: tone,
                successProbability: $0.successProbability,
                context: context
            )
        }
    }

    private func parseDatingStrategy(from jsonString: String) throws -> DatingStrategy {
        let cleanedJSON = cleanJSONString(jsonString)
        guard let data = cleanedJSON.data(using: .utf8) else {
            throw APIError.decodingError
        }

        struct StrategyJSON: Codable {
            let experienceLevel: String
            let primaryChallenge: String
            let goals: String
            let successRate: Double
            let actionItems: [String]
            let weeklyGoals: [String]
        }

        let decoded = try JSONDecoder().decode(StrategyJSON.self, from: data)

        return DatingStrategy(
            experienceLevel: parseExperienceLevel(decoded.experienceLevel),
            primaryChallenge: parseChallenge(decoded.primaryChallenge),
            goals: parseDatingGoal(decoded.goals),
            successRate: decoded.successRate,
            actionItems: decoded.actionItems,
            weeklyGoals: decoded.weeklyGoals
        )
    }

    private func parseDatingTip(from jsonString: String) throws -> DatingTip {
        let cleanedJSON = cleanJSONString(jsonString)
        guard let data = cleanedJSON.data(using: .utf8) else {
            throw APIError.decodingError
        }

        struct TipJSON: Codable {
            let title: String
            let content: String
            let category: String
        }

        let decoded = try JSONDecoder().decode(TipJSON.self, from: data)

        return DatingTip(
            title: decoded.title,
            content: decoded.content,
            category: decoded.category
        )
    }

    // MARK: - Helper Functions

    private func cleanJSONString(_ input: String) -> String {
        // Remove markdown code blocks if present
        var cleaned = input.trimmingCharacters(in: .whitespacesAndNewlines)

        if cleaned.hasPrefix("```json") {
            cleaned = String(cleaned.dropFirst(7))
        } else if cleaned.hasPrefix("```") {
            cleaned = String(cleaned.dropFirst(3))
        }

        if cleaned.hasSuffix("```") {
            cleaned = String(cleaned.dropLast(3))
        }

        return cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func parseImpact(_ impact: String) -> ProfileImprovement.ImpactLevel {
        switch impact.lowercased() {
        case "low": return .low
        case "medium": return .medium
        case "high": return .high
        default: return .medium
        }
    }

    private func parseExperienceLevel(_ level: String) -> ExperienceLevel {
        switch level.lowercased() {
        case "beginner": return .beginner
        case "intermediate": return .intermediate
        case "advanced": return .advanced
        default: return .intermediate
        }
    }

    private func parseChallenge(_ challenge: String) -> Challenge {
        let lower = challenge.lowercased()
        if lower.contains("starting") || lower.contains("conversation") {
            return .startingConversations
        } else if lower.contains("keeping") || lower.contains("interest") {
            return .keepingInterest
        } else {
            return .gettingDates
        }
    }

    private func parseDatingGoal(_ goal: String) -> DatingGoal {
        let lower = goal.lowercased()
        if lower.contains("relationship") {
            return .relationship
        } else if lower.contains("casual") {
            return .casual
        } else {
            return .notSure
        }
    }

    // MARK: - Alternative: Claude API (Anthropic)

    private func callClaude(prompt: String, temperature: Double = 0.7) async throws -> String {
        let claudeURL = "https://api.anthropic.com/v1/messages"
        let claudeAPIKey = ProcessInfo.processInfo.environment["ANTHROPIC_API_KEY"] ?? ""

        guard !claudeAPIKey.isEmpty else {
            throw APIError.missingAPIKey
        }

        var request = URLRequest(url: URL(string: claudeURL)!)
        request.httpMethod = "POST"
        request.setValue(claudeAPIKey, forHTTPHeaderField: "x-api-key")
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
    case decodingError

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "API key is missing. Please configure your API key in the environment."
        case .invalidResponse:
            return "Received an invalid response from the server."
        case .httpError(let statusCode):
            return "HTTP error occurred with status code: \(statusCode)"
        case .decodingError:
            return "Failed to decode the response data."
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
