//
//  APIService.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/12/25.
//

import Foundation

/// Client for the Groq chat-completions API.
///
/// Every method returns fully parsed model objects. Callers are expected to
/// catch errors and fall back to the local template generators so the app
/// stays usable without a key or network connection.
final class APIService {
    static let shared = APIService()

    private let endpoint = URL(string: "https://api.groq.com/openai/v1/chat/completions")!
    private let model = "llama-3.3-70b-versatile"
    private let session: URLSession

    private var apiKey: String { Config.groqAPIKey }

    /// True when a Groq API key is configured and real AI responses are available.
    var isConfigured: Bool { !apiKey.isEmpty }

    private init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        session = URLSession(configuration: configuration)
    }

    private static let systemPrompt = """
    You are a dating coach AI that provides helpful, respectful, and actionable advice \
    for improving dating profiles and conversations. Keep suggestions authentic and \
    tasteful; never be manipulative or disrespectful. Always answer with a single JSON \
    object exactly matching the schema requested by the user, with no extra commentary.
    """

    // MARK: - Conversation Starters

    private struct OpenerDTO: Decodable {
        let text: String
        let explanation: String
        let successRate: Double?
    }

    private struct OpenersEnvelope: Decodable {
        let openers: [OpenerDTO]
    }

    func generateConversationStarters(
        matchName: String,
        interests: String,
        attentionGrabber: AttentionGrabber
    ) async throws -> [ConversationOpener] {
        let prompt = """
        Write 3 unique opening messages for a dating-app match.

        Match's name: \(matchName)
        Their interests/hobbies: \(interests.isEmpty ? "not provided" : interests)
        What caught my attention: \(attentionGrabber.displayName)

        Requirements:
        - Each opener is 1-2 sentences, authentic and personalized
        - Reference their name or interests naturally, never generically
        - Vary the styles (playful, curious, warm)

        Respond with JSON: {"openers": [{"text": string, "explanation": string (why it works), "successRate": number between 0 and 1}]}
        """

        let content = try await chatCompletion(user: prompt, temperature: 0.9)
        let envelope: OpenersEnvelope = try decodeJSON(from: content)
        guard !envelope.openers.isEmpty else { throw APIError.invalidResponse }

        return envelope.openers.map { dto in
            ConversationOpener(
                text: dto.text,
                explanation: dto.explanation,
                successRate: normalizedRate(dto.successRate, default: 0.75),
                category: attentionGrabber
            )
        }
    }

    // MARK: - Chat Response Suggestions

    struct ChatAssistantResult {
        let suggestions: [ResponseSuggestion]
        let insights: String
    }

    private struct SuggestionDTO: Decodable {
        let text: String
        let successProbability: Double?
    }

    private struct SuggestionsEnvelope: Decodable {
        let insights: String?
        let suggestions: [SuggestionDTO]
    }

    func generateResponseSuggestions(
        conversationText: String,
        tone: ChatTone,
        context: ChatContext
    ) async throws -> ChatAssistantResult {
        let prompt = """
        Here is a dating-app conversation I'm having:

        ---
        \(conversationText)
        ---

        Situation: \(context.displayName)
        Desired tone for my next message: \(tone.displayName)

        Write 3 reply suggestions I could actually send. Each must fit the conversation, \
        match the requested tone, show genuine engagement, and be 1-3 sentences. Also give \
        one short insight (2-3 sentences) about how the conversation is going and what to aim for.

        Respond with JSON: {"insights": string, "suggestions": [{"text": string, "successProbability": number between 0 and 1}]}
        """

        let content = try await chatCompletion(user: prompt, temperature: 0.8)
        let envelope: SuggestionsEnvelope = try decodeJSON(from: content)
        guard !envelope.suggestions.isEmpty else { throw APIError.invalidResponse }

        let suggestions = envelope.suggestions.map { dto in
            ResponseSuggestion(
                text: dto.text,
                tone: tone,
                successProbability: normalizedRate(dto.successProbability, default: 0.75),
                context: context
            )
        }
        let insights = envelope.insights ?? ResponseGenerator.generateInsights(for: context, tone: tone)
        return ChatAssistantResult(suggestions: suggestions, insights: insights)
    }

    // MARK: - Profile Analysis

    private struct FeedbackDTO: Decodable {
        let category: String
        let message: String
        let score: Double?
        let isPositive: Bool?
    }

    private struct ImprovementDTO: Decodable {
        let category: String
        let before: String
        let after: String
        let impact: String?
    }

    private struct ProfileAnalysisEnvelope: Decodable {
        let overallScore: Double
        let feedback: [FeedbackDTO]
        let improvements: [ImprovementDTO]
    }

    func analyzeProfile(bio: String, photoCount: Int) async throws -> ProfileAnalysisResult {
        let prompt = """
        Analyze this dating profile and give constructive feedback.

        Bio: \(bio.isEmpty ? "(no bio written yet)" : bio)
        Number of photos: \(photoCount)

        Respond with JSON:
        {"overallScore": number 0-10,
         "feedback": [{"category": string (e.g. "Photos", "Bio"), "message": string, "score": number 0-1, "isPositive": boolean}],
         "improvements": [{"category": string, "before": string (a weak phrase from or typical of the bio), "after": string (a stronger rewrite), "impact": "low"|"medium"|"high"}]}

        Give 2-4 feedback items and 1-3 improvements.
        """

        let content = try await chatCompletion(user: prompt, temperature: 0.7)
        let envelope: ProfileAnalysisEnvelope = try decodeJSON(from: content)

        let feedback = envelope.feedback.map { dto in
            ProfileFeedback(
                category: dto.category,
                message: dto.message,
                score: normalizedRate(dto.score, default: 0.6),
                icon: Self.icon(forFeedbackCategory: dto.category),
                isPositive: dto.isPositive ?? (normalizedRate(dto.score, default: 0.6) >= 0.6)
            )
        }
        let improvements = envelope.improvements.map { dto in
            ProfileImprovement(
                category: dto.category,
                before: dto.before,
                after: dto.after,
                impact: Self.impactLevel(from: dto.impact)
            )
        }
        return ProfileAnalysisResult(
            overallScore: min(max(envelope.overallScore, 0), 10),
            feedback: feedback,
            improvements: improvements
        )
    }

    private static func icon(forFeedbackCategory category: String) -> String {
        let lowered = category.lowercased()
        if lowered.contains("photo") { return "photo.fill" }
        if lowered.contains("bio") || lowered.contains("text") { return "text.quote" }
        if lowered.contains("interest") || lowered.contains("hobby") { return "star.fill" }
        return "sparkles"
    }

    private static func impactLevel(from raw: String?) -> ProfileImprovement.ImpactLevel {
        switch raw?.lowercased() {
        case "high": return .high
        case "low": return .low
        default: return .medium
        }
    }

    // MARK: - Core Groq API Call

    private struct ChatMessage: Encodable {
        let role: String
        let content: String
    }

    private struct ChatRequest: Encodable {
        let model: String
        let messages: [ChatMessage]
        let temperature: Double
        let maxTokens: Int
        let responseFormat: ResponseFormat

        struct ResponseFormat: Encodable {
            let type: String
        }

        enum CodingKeys: String, CodingKey {
            case model, messages, temperature
            case maxTokens = "max_tokens"
            case responseFormat = "response_format"
        }
    }

    private struct ChatCompletionResponse: Decodable {
        struct Choice: Decodable {
            struct Message: Decodable {
                let content: String
            }
            let message: Message
        }
        let choices: [Choice]
    }

    private func chatCompletion(
        user userContent: String,
        temperature: Double,
        maxTokens: Int = 1024
    ) async throws -> String {
        guard isConfigured else {
            throw APIError.missingAPIKey
        }

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = ChatRequest(
            model: model,
            messages: [
                ChatMessage(role: "system", content: Self.systemPrompt),
                ChatMessage(role: "user", content: userContent)
            ],
            temperature: temperature,
            maxTokens: maxTokens,
            responseFormat: .init(type: "json_object")
        )
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        guard httpResponse.statusCode == 200 else {
            debugLog("⚠️ Groq API returned HTTP \(httpResponse.statusCode)")
            throw APIError.httpError(statusCode: httpResponse.statusCode)
        }

        let decoded = try JSONDecoder().decode(ChatCompletionResponse.self, from: data)
        guard let content = decoded.choices.first?.message.content, !content.isEmpty else {
            throw APIError.invalidResponse
        }
        return content
    }

    // MARK: - Parsing Helpers

    /// Decodes a JSON object from model output, tolerating stray prose or
    /// markdown fences around the JSON payload.
    private func decodeJSON<T: Decodable>(from content: String) throws -> T {
        guard let start = content.firstIndex(of: "{"),
              let end = content.lastIndex(of: "}"),
              start < end,
              let data = String(content[start...end]).data(using: .utf8) else {
            throw APIError.decodingError
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            debugLog("⚠️ Failed to decode AI response: \(error)")
            throw APIError.decodingError
        }
    }

    /// Clamps a model-reported probability to a sane 0.4–0.95 display range.
    private func normalizedRate(_ value: Double?, default defaultValue: Double) -> Double {
        guard let value, value.isFinite else { return defaultValue }
        let normalized = value > 1 ? value / 100 : value
        return min(max(normalized, 0.4), 0.95)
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
