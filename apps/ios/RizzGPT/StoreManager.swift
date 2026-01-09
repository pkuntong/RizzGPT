//
//  StoreManager.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/12/25.
//

import Foundation
import RevenueCat
import Combine

@MainActor
class StoreManager: NSObject, ObservableObject {
    static let shared = StoreManager()

    @Published private(set) var offering: Offering?
    @Published var isPremium: Bool = false
    @Published var loadingState: LoadingState = .idle

    // Promo Code Properties
    @Published var appliedPromoCode: PromoCodeDetails?
    @Published var promoCodeValidationState: PromoCodeValidationState = .idle

    enum PromoCodeValidationState: Equatable {
        case idle
        case validating
        case valid(PromoCodeDetails)
        case invalid(String)
        
        static func == (lhs: PromoCodeValidationState, rhs: PromoCodeValidationState) -> Bool {
            switch (lhs, rhs) {
            case (.idle, .idle), (.validating, .validating):
                return true
            case (.valid(let lhsDetails), .valid(let rhsDetails)):
                return lhsDetails == rhsDetails
            case (.invalid(let lhsMsg), .invalid(let rhsMsg)):
                return lhsMsg == rhsMsg
            default:
                return false
            }
        }
    }

    struct PromoCodeDetails: Equatable {
        let code: String
        let promoCodeId: String
        let discountType: String
        let discountValue: Double
        let description: String?

        func calculateDiscount(for price: Decimal) -> (discountAmount: Decimal, finalPrice: Decimal) {
            let priceDouble = NSDecimalNumber(decimal: price).doubleValue
            var discountAmount: Double = 0

            switch discountType {
            case "percentage":
                discountAmount = priceDouble * (discountValue / 100.0)
            case "fixed_amount":
                discountAmount = min(discountValue, priceDouble)
            case "free_period":
                discountAmount = priceDouble
            default:
                discountAmount = 0
            }

            let finalPrice = max(priceDouble - discountAmount, 0)
            return (Decimal(discountAmount), Decimal(finalPrice))
        }
    }

    enum LoadingState {
        case idle
        case loading
        case loaded
        case failed(String)
    }

    private override init() {
        super.init()
        // Set up delegate to listen for customer info changes
        Purchases.shared.delegate = self
        
        Task {
            await loadOfferings()
            await updateCustomerInfo()
        }
    }

    // MARK: - Load Offerings

    func loadOfferings() async {
        loadingState = .loading

        do {
            let offerings = try await Purchases.shared.offerings()
            
            if let currentOffering = offerings.current {
                // Check if the offering has any packages
                if currentOffering.availablePackages.isEmpty {
                    // Offering exists but has no packages - configuration issue
                    print("⚠️ RevenueCat offering '\(currentOffering.identifier)' found but has no packages.")
                    print("   This means products are not configured correctly in RevenueCat dashboard or App Store Connect.")
                    print("   Configure products at: https://rev.cat/how-to-configure-offerings")
                    self.offering = nil
                    loadingState = .failed("Subscription plans are being configured. Please add products to your offering in the RevenueCat dashboard.")
                } else {
                    // Offering exists and has packages - success!
                    self.offering = currentOffering
                    loadingState = .loaded
                    print("✅ Loaded RevenueCat offering: \(currentOffering.identifier)")
                    for package in currentOffering.availablePackages {
                        print("   - \(package.storeProduct.productIdentifier): \(package.storeProduct.localizedTitle) - \(package.localizedPriceString)")
                    }
                }
            } else {
                // No current offering configured
                loadingState = .failed("No active offerings found in RevenueCat.")
                print("❌ No current offering found. Check RevenueCat dashboard.")
            }
        } catch let error as ErrorCode {
            // Handle configuration error for empty offerings gracefully
            if error == .configurationError {
                let errorDescription = error.localizedDescription
                if errorDescription.contains("no App Store products registered") || 
                   errorDescription.contains("offerings empty") {
                    // This is a configuration issue - offerings not set up in RevenueCat dashboard yet
                    // Log as warning but don't treat as fatal error
                    print("⚠️ RevenueCat offerings not configured yet. This is expected if you haven't set up products in the RevenueCat dashboard.")
                    print("   You can safely ignore this message. Configure offerings at: https://rev.cat/how-to-configure-offerings")
                    self.offering = nil
                    loadingState = .failed("Subscription plans are being configured. Please try again later.")
                } else {
                    // Other configuration errors
                    loadingState = .failed(errorDescription)
                    print("❌ RevenueCat configuration error: \(errorDescription)")
                }
            } else {
                // Other RevenueCat errors
                loadingState = .failed(error.localizedDescription)
                print("❌ Failed to load offerings: \(error)")
            }
        } catch {
            // Non-RevenueCat errors
            loadingState = .failed(error.localizedDescription)
            print("❌ Failed to load offerings: \(error)")
        }
    }

    // MARK: - Purchase Package

    func purchase(_ package: Package) async throws -> CustomerInfo? {
        do {
            let result = try await Purchases.shared.purchase(package: package)
            
            // Update premium status
            await updateCustomerInfo(with: result.customerInfo)
            
            return result.customerInfo
        } catch let error as ErrorCode {
            if error == .purchaseCancelledError {
                return nil
            }
            throw error
        } catch {
            throw error
        }
    }

    // MARK: - Restore Purchases

    func restorePurchases() async {
        do {
            let customerInfo = try await Purchases.shared.restorePurchases()
            await updateCustomerInfo(with: customerInfo)
        } catch {
            print("❌ Failed to restore purchases: \(error)")
        }
    }

    // MARK: - Update Customer Info

    func updateCustomerInfo(with info: CustomerInfo? = nil) async {
        let customerInfo: CustomerInfo
        
        if let info = info {
            customerInfo = info
        } else {
            do {
                customerInfo = try await Purchases.shared.customerInfo()
            } catch {
                print("❌ Failed to fetch customer info: \(error)")
                return
            }
        }

        // Check for 'premium' entitlement
        self.isPremium = customerInfo.entitlements["premium"]?.isActive ?? false
        print("📊 Premium Status: \(self.isPremium)")
    }

    // MARK: - Helpers

    func priceString(for package: Package) -> String {
        return package.localizedPriceString
    }

    // MARK: - Promo Code Management (Custom Supabase Logic)

    func validatePromoCode(_ code: String, userId: String, productType: String?) async {
        guard !code.isEmpty else {
            promoCodeValidationState = .invalid("Please enter a promo code")
            return
        }

        promoCodeValidationState = .validating

        do {
            let api = RizzGPTAPI()
            let result = try await api.validatePromoCode(code: code, userId: userId, productType: productType)

            if result.valid, let promoCodeId = result.promoCodeId,
               let discountType = result.discountType,
               let discountValue = result.discountValue {

                let details = PromoCodeDetails(
                    code: code.uppercased(),
                    promoCodeId: promoCodeId,
                    discountType: discountType,
                    discountValue: discountValue,
                    description: result.description
                )

                appliedPromoCode = details
                promoCodeValidationState = .valid(details)
                
                if discountType == "free_lifetime" {
                    await redeemLifetimePromoCode(userId: userId, promoCodeId: promoCodeId, productType: productType ?? "premium_yearly")
                }
            } else {
                let errorMessage = result.message ?? "Invalid promo code"
                appliedPromoCode = nil
                promoCodeValidationState = .invalid(errorMessage)
            }
        } catch {
            appliedPromoCode = nil
            promoCodeValidationState = .invalid("Failed to validate promo code. Please try again.")
            print("❌ Promo code validation error: \(error)")
        }
    }

    func clearPromoCode() {
        appliedPromoCode = nil
        promoCodeValidationState = .idle
    }
    
    func redeemLifetimePromoCode(userId: String, promoCodeId: String, productType: String) async {
        do {
            let api = RizzGPTAPI()
            let redemption = PromoCodeRedemption(
                userId: userId,
                promoCodeId: promoCodeId,
                subscriptionEventId: nil,
                discountAmount: 0,
                originalPrice: 0,
                finalPrice: 0,
                productType: productType
            )
            
            let result = try await api.redeemPromoCode(redemption)
            print("✅ Promo code redemption result: \(result)")
            
            isPremium = true
            await refreshUserSubscriptionStatus()
            print("✅ Lifetime premium access granted!")
            
        } catch {
            print("❌ Failed to redeem lifetime promo code: \(error)")
        }
    }
    
    @MainActor
    private func refreshUserSubscriptionStatus() async {
        NotificationCenter.default.post(name: NSNotification.Name("RefreshUserData"), object: nil)
    }

    func calculateFinalPrice(for package: Package) -> (original: Decimal, discount: Decimal, final: Decimal)? {
        let price = package.storeProduct.priceDecimalNumber.decimalValue

        if let promo = appliedPromoCode {
            let (discount, final) = promo.calculateDiscount(for: price)
            return (price, discount, final)
        }

        return (price, 0, price)
    }
}

// MARK: - PurchasesDelegate

extension StoreManager: PurchasesDelegate {
    func purchases(_ purchases: Purchases, receivedUpdated customerInfo: CustomerInfo) {
        Task { @MainActor in
            await updateCustomerInfo(with: customerInfo)
        }
    }
}

// MARK: - Premium Features (Keep existing enum)

enum PremiumFeature {
    case unlimitedConversationStarters
    case advancedProfileAnalysis
    case personalizedDatingStrategy
    case prioritySupport
    case adFree
    case aiPoweredSuggestions

    var displayName: String {
        switch self {
        case .unlimitedConversationStarters: return "Unlimited Conversation Starters"
        case .advancedProfileAnalysis: return "Advanced Profile Analysis"
        case .personalizedDatingStrategy: return "Personalized Dating Strategy"
        case .prioritySupport: return "Priority Support"
        case .adFree: return "Ad-Free Experience"
        case .aiPoweredSuggestions: return "AI-Powered Suggestions"
        }
    }

    var description: String {
        switch self {
        case .unlimitedConversationStarters: return "Generate unlimited personalized conversation starters"
        case .advancedProfileAnalysis: return "Get detailed AI-powered feedback on your profile"
        case .personalizedDatingStrategy: return "Receive a custom dating strategy based on your goals"
        case .prioritySupport: return "Get faster responses from our support team"
        case .adFree: return "Enjoy the app without any advertisements"
        case .aiPoweredSuggestions: return "Get real-time AI-powered suggestions"
        }
    }

    var icon: String {
        switch self {
        case .unlimitedConversationStarters: return "sparkles"
        case .advancedProfileAnalysis: return "chart.bar.fill"
        case .personalizedDatingStrategy: return "target"
        case .prioritySupport: return "headphones"
        case .adFree: return "eye.slash.fill"
        case .aiPoweredSuggestions: return "brain.head.profile"
        }
    }
}
