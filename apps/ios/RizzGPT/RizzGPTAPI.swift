//
//  RizzGPTAPI.swift
//  RizzGPT
//
//  Supabase API Client for RizzGPT
//

import Foundation

struct PromoCodeValidationResult: Codable {
    let valid: Bool
    let promoCodeId: String?
    let discountType: String?
    let discountValue: Double?
    let description: String?
    let error: String?
    let message: String?

    enum CodingKeys: String, CodingKey {
        case valid
        case promoCodeId = "promo_code_id"
        case discountType = "discount_type"
        case discountValue = "discount_value"
        case description
        case error
        case message
    }
}

struct PromoCodeRedemption {
    let userId: String
    let promoCodeId: String
    let subscriptionEventId: String?
    let discountAmount: Double
    let originalPrice: Double
    let finalPrice: Double
    let productType: String
}

class RizzGPTAPI {
    private let supabaseURL: String
    private let supabaseKey: String

    init() {
        self.supabaseURL = Config.supabaseURL
        self.supabaseKey = Config.supabaseAnonKey
    }

    // MARK: - Promo Code Validation

    func validatePromoCode(code: String, userId: String, productType: String?) async throws -> PromoCodeValidationResult {
        let endpoint = "\(supabaseURL)/rest/v1/rpc/validate_promo_code"

        var request = URLRequest(url: URL(string: endpoint)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(supabaseKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(supabaseKey)", forHTTPHeaderField: "Authorization")

        let body: [String: Any?] = [
            "promo_code_text": code.uppercased(),
            "user_uuid": userId,
            "product_type_param": productType
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body.compactMapValues { $0 })

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            throw APIError.serverError(httpResponse.statusCode)
        }

        let result = try JSONDecoder().decode(PromoCodeValidationResult.self, from: data)
        return result
    }

    // MARK: - Promo Code Redemption

    func redeemPromoCode(_ redemption: PromoCodeRedemption) async throws -> String {
        let endpoint = "\(supabaseURL)/rest/v1/rpc/redeem_promo_code"

        var request = URLRequest(url: URL(string: endpoint)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(supabaseKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(supabaseKey)", forHTTPHeaderField: "Authorization")

        let body: [String: Any?] = [
            "user_uuid": redemption.userId,
            "promo_code_id_param": redemption.promoCodeId,
            "subscription_event_id_param": redemption.subscriptionEventId,
            "discount_amount_param": redemption.discountAmount,
            "original_price_param": redemption.originalPrice,
            "final_price_param": redemption.finalPrice,
            "product_type_param": redemption.productType
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body.compactMapValues { $0 })

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            throw APIError.serverError(httpResponse.statusCode)
        }

        // Parse redemption ID from response
        if let json = try JSONSerialization.jsonObject(with: data) as? String {
            return json
        }

        throw APIError.invalidResponse
    }
}
