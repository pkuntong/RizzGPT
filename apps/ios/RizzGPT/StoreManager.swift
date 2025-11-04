//
//  StoreManager.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/12/25.
//

import Foundation
import StoreKit
import Combine

@MainActor
class StoreManager: ObservableObject {
    static let shared = StoreManager()

    @Published private(set) var products: [Product] = []
    @Published private(set) var purchasedProducts: Set<String> = []
    @Published var isPremium: Bool = false
    @Published var loadingState: LoadingState = .idle

    enum LoadingState {
        case idle
        case loading
        case loaded
        case failed(String)
    }

    // Product IDs - these should match your App Store Connect configuration
    private let monthlySubscriptionID = "paukuntong.RizzGPT1.premium.monthly"
    private let yearlySubscriptionID = "paukuntong.RizzGPT1.premium.yearly"

    private var updateListenerTask: Task<Void, Error>?

    private init() {
        updateListenerTask = listenForTransactions()
        Task {
            await loadProducts()
            await updatePurchasedProducts()
        }
    }

    deinit {
        updateListenerTask?.cancel()
    }

    // MARK: - Load Products

    func loadProducts() async {
        loadingState = .loading

        do {
            let productIDs = [monthlySubscriptionID, yearlySubscriptionID]

            // Add timeout to prevent infinite loading
            let timeoutTask = Task {
                try await Task.sleep(nanoseconds: 10_000_000_000) // 10 seconds
                throw StoreError.timeout
            }

            let productsTask = Task {
                try await Product.products(for: productIDs)
            }

            // Race between timeout and actual loading
            products = try await withTaskCancellationHandler {
                try await productsTask.value
            } onCancel: {
                productsTask.cancel()
            }

            timeoutTask.cancel()

            if products.isEmpty {
                loadingState = .failed("No products found. Please check App Store Connect configuration.")
                print("❌ No products returned. Check:")
                print("   1. Paid Apps Agreement is signed")
                print("   2. Product IDs match App Store Connect:")
                print("      - \(monthlySubscriptionID)")
                print("      - \(yearlySubscriptionID)")
            } else {
                loadingState = .loaded
                print("✅ Loaded \(products.count) products")
                for product in products {
                    print("   - \(product.id): \(product.displayName) - \(product.displayPrice)")
                }
            }
        } catch is CancellationError {
            loadingState = .failed("Loading timed out. Please check your network connection and try again.")
            print("❌ Product loading timed out")
        } catch let error as StoreError {
            loadingState = .failed(error.localizedDescription)
            print("❌ Store error: \(error)")
        } catch {
            loadingState = .failed(error.localizedDescription)
            print("❌ Failed to load products: \(error)")
        }
    }

    // MARK: - Purchase Product

    func purchase(_ product: Product) async throws -> Transaction? {
        let result = try await product.purchase()

        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)

            await updatePurchasedProducts()

            await transaction.finish()

            return transaction

        case .userCancelled, .pending:
            return nil

        @unknown default:
            return nil
        }
    }

    // MARK: - Restore Purchases

    func restorePurchases() async {
        do {
            try await AppStore.sync()
            await updatePurchasedProducts()
        } catch {
            print("Failed to restore purchases: \(error)")
        }
    }

    // MARK: - Update Purchased Products

    func updatePurchasedProducts() async {
        var purchasedProductIDs: Set<String> = []

        for await result in Transaction.currentEntitlements {
            do {
                let transaction = try checkVerified(result)

                if transaction.productType == .autoRenewable || transaction.productType == .nonRenewable {
                    if transaction.revocationDate == nil {
                        purchasedProductIDs.insert(transaction.productID)
                    }
                }
            } catch {
                print("Failed to verify transaction: \(error)")
            }
        }

        self.purchasedProducts = purchasedProductIDs
        self.isPremium = !purchasedProductIDs.isEmpty
    }

    // MARK: - Listen for Transactions

    private func listenForTransactions() -> Task<Void, Error> {
        return Task.detached { @MainActor in
            for await result in Transaction.updates {
                do {
                    let transaction = try self.checkVerified(result)
                    await self.updatePurchasedProducts()
                    await transaction.finish()
                } catch {
                    print("Transaction verification failed: \(error)")
                }
            }
        }
    }

    // MARK: - Verify Transaction

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.verificationFailed
        case .verified(let safe):
            return safe
        }
    }

    // MARK: - Check if Product is Purchased

    func isPurchased(_ productID: String) -> Bool {
        return purchasedProducts.contains(productID)
    }

    // MARK: - Get Price String

    func priceString(for product: Product) -> String {
        return product.displayPrice
    }

    // MARK: - Get Subscription Period

    func subscriptionPeriod(for product: Product) -> String? {
        guard let subscription = product.subscription else { return nil }

        switch subscription.subscriptionPeriod.unit {
        case .day:
            return "\(subscription.subscriptionPeriod.value) day(s)"
        case .week:
            return "\(subscription.subscriptionPeriod.value) week(s)"
        case .month:
            return "\(subscription.subscriptionPeriod.value) month(s)"
        case .year:
            return "\(subscription.subscriptionPeriod.value) year(s)"
        @unknown default:
            return nil
        }
    }
}

// MARK: - Store Error

enum StoreError: LocalizedError {
    case verificationFailed
    case purchaseFailed
    case productNotFound
    case timeout

    var errorDescription: String? {
        switch self {
        case .verificationFailed:
            return "Transaction verification failed"
        case .purchaseFailed:
            return "Purchase failed"
        case .productNotFound:
            return "Product not found"
        case .timeout:
            return "Request timed out"
        }
    }
}

// MARK: - Premium Features

enum PremiumFeature {
    case unlimitedConversationStarters
    case advancedProfileAnalysis
    case personalizedDatingStrategy
    case prioritySupport
    case adFree
    case aiPoweredSuggestions

    var displayName: String {
        switch self {
        case .unlimitedConversationStarters:
            return "Unlimited Conversation Starters"
        case .advancedProfileAnalysis:
            return "Advanced Profile Analysis"
        case .personalizedDatingStrategy:
            return "Personalized Dating Strategy"
        case .prioritySupport:
            return "Priority Support"
        case .adFree:
            return "Ad-Free Experience"
        case .aiPoweredSuggestions:
            return "AI-Powered Suggestions"
        }
    }

    var description: String {
        switch self {
        case .unlimitedConversationStarters:
            return "Generate unlimited personalized conversation starters"
        case .advancedProfileAnalysis:
            return "Get detailed AI-powered feedback on your profile"
        case .personalizedDatingStrategy:
            return "Receive a custom dating strategy based on your goals"
        case .prioritySupport:
            return "Get faster responses from our support team"
        case .adFree:
            return "Enjoy the app without any advertisements"
        case .aiPoweredSuggestions:
            return "Get real-time AI-powered suggestions"
        }
    }

    var icon: String {
        switch self {
        case .unlimitedConversationStarters:
            return "sparkles"
        case .advancedProfileAnalysis:
            return "chart.bar.fill"
        case .personalizedDatingStrategy:
            return "target"
        case .prioritySupport:
            return "headphones"
        case .adFree:
            return "eye.slash.fill"
        case .aiPoweredSuggestions:
            return "brain.head.profile"
        }
    }
}
