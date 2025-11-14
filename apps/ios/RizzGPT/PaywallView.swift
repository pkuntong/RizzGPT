//
//  PaywallView.swift
//  RizzGPT
//
//  Created by Pau Kuntong on 10/12/25.
//

import SwiftUI
import StoreKit

struct PaywallView: View {
    @StateObject private var store = StoreManager.shared
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var analytics: AnalyticsService
    @Environment(\.dismiss) private var dismiss
    @State private var selectedProduct: Product?
    @State private var isPurchasing = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var promoCode = ""
    @State private var showPromoInput = false

    let premiumFeatures: [PremiumFeature] = [
        .unlimitedConversationStarters,
        .advancedProfileAnalysis,
        .personalizedDatingStrategy,
        .aiPoweredSuggestions,
        .prioritySupport,
        .adFree
    ]

    var body: some View {
        NavigationView {
            scrollContent
                .navigationTitle("Premium")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Close") {
                            dismiss()
                        }
                    }
                }
                .background(backgroundGradient)
                .alert("Purchase Failed", isPresented: $showError) {
                    Button("OK", role: .cancel) {}
                } message: {
                    Text(errorMessage)
                }
        }
        .task {
            // Track paywall view
            await analytics.track(.paywallViewed, category: .revenue, properties: [
                "trigger": "direct_navigation",
                "products_available": store.products.count
            ])

            if selectedProduct == nil, let firstProduct = store.products.first {
                selectedProduct = firstProduct
            }
        }
    }
    
    private var scrollContent: some View {
        ScrollView {
            VStack(spacing: 32) {
                headerSection
                featuresListSection
                socialProofSection
                subscriptionOptionsSection
                subscribeButtonSection
                restoreButton
                legalLinks
            }
        }
    }
    
    private var backgroundGradient: some View {
        LinearGradient(
            colors: [Color.yellow.opacity(0.05), Color.orange.opacity(0.05)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
    
    @ViewBuilder
    private var subscriptionOptionsSection: some View {
        switch store.loadingState {
        case .idle, .loading:
            loadingView
        case .loaded:
            if !store.products.isEmpty {
                productsView
            } else {
                errorRetryView
            }
        case .failed(let errorMessage):
            ErrorStateView(errorMessage: errorMessage) {
                Task {
                    await store.loadProducts()
                }
            }
        }
    }
    
    private var loadingView: some View {
        VStack(spacing: 12) {
            ProgressView()
                .scaleEffect(1.2)
            Text("Loading subscription plans...")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
    }
    
    private var productsView: some View {
        VStack(spacing: 16) {
            Text("Choose Your Plan")
                .font(.headline)
                .fontWeight(.semibold)

            ForEach(store.products, id: \.id) { product in
                SubscriptionCard(
                    product: product,
                    isSelected: selectedProduct?.id == product.id,
                    store: store
                ) {
                    selectedProduct = product
                }
            }

            // In-App Promo Code Section
            PromoCodeSection(
                promoCode: $promoCode,
                showPromoInput: $showPromoInput,
                store: store,
                userId: authService.currentUser?.id.uuidString ?? "",
                selectedProductId: selectedProduct?.id
            )
        }
        .padding(.horizontal)
    }
    
    private var errorRetryView: some View {
        ErrorStateView {
            Task {
                await store.loadProducts()
            }
        }
    }
    
    @ViewBuilder
    private var subscribeButtonSection: some View {
        if let selectedProduct = selectedProduct {
            Button(action: {
                Task {
                    await purchaseProduct(selectedProduct)
                }
            }) {
                subscribeButtonContent
            }
            .disabled(isPurchasing)
            .padding(.horizontal)
        }
    }
    
    private var subscribeButtonContent: some View {
        HStack(spacing: 12) {
            if isPurchasing {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
            } else {
                Image(systemName: "crown.fill")
                Text("Subscribe Now")
            }
        }
        .font(.headline)
        .foregroundColor(.white)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            LinearGradient(
                colors: [.yellow, .orange],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .cornerRadius(16)
        .shadow(color: .orange.opacity(0.3), radius: 10, x: 0, y: 5)
    }
    
    private var restoreButton: some View {
        Button(action: {
            Task {
                await store.restorePurchases()
            }
        }) {
            Text("Restore Purchases")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
    
    private var legalLinks: some View {
        HStack(spacing: 16) {
            Link("Terms of Service", destination: URL(string: "https://www.rizzgpt.dev/terms")!)
                .font(.caption)
                .foregroundColor(.secondary)

            Text("•")
                .foregroundColor(.secondary)

            Link("Privacy Policy", destination: URL(string: "https://www.rizzgpt.dev/privacy")!)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.bottom, 32)
    }
    
    // MARK: - View Components
    
    private var headerSection: some View {
        VStack(spacing: 16) {
            Image(systemName: "crown.fill")
                .font(.system(size: 60))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.yellow, .orange],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Text("Unlock Premium")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("Get unlimited access to all features")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 32)
    }
    
    private var featuresListSection: some View {
        VStack(spacing: 16) {
            ForEach(premiumFeatures, id: \.displayName) { feature in
                FeatureRow(feature: feature)
            }
        }
        .padding(.horizontal)
    }

    private var socialProofSection: some View {
        VStack(spacing: 16) {
            Text("Join 1,247 users who improved their dating")
                .font(.subheadline.bold())
                .foregroundColor(.primary)

            HStack(spacing: 20) {
                StatBubble(icon: "heart.fill", value: "3X", label: "More Matches", color: .pink)
                StatBubble(icon: "message.fill", value: "87%", label: "Response Rate", color: .blue)
                StatBubble(icon: "star.fill", value: "4.8", label: "App Rating", color: .yellow)
            }

            // Mini testimonial
            Text("\"Went from 2 to 6 matches/week in 2 weeks!\" - Alex M.")
                .font(.caption)
                .italic()
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
        .padding(.horizontal)
    }

    private func purchaseProduct(_ product: Product) async {
        isPurchasing = true

        // Track subscription started
        let subscriptionType = product.subscription != nil ? "\(product.subscription!.subscriptionPeriod.unit)" : "unknown"
        await analytics.track(.subscriptionStarted, category: .revenue, properties: [
            "product_id": product.id,
            "price": product.displayPrice,
            "subscription_type": subscriptionType
        ])

        do {
            let transaction = try await store.purchase(product)
            if transaction != nil {
                // Track subscription completed
                await analytics.track(.subscriptionCompleted, category: .revenue, properties: [
                    "product_id": product.id,
                    "price": product.displayPrice,
                    "subscription_type": subscriptionType,
                    "transaction_id": transaction?.id.description ?? "unknown"
                ])

                // Track funnel step
                await analytics.trackFunnelStep(
                    funnel: "subscription",
                    step: "purchase_complete",
                    order: 2
                )

                dismiss()
            }
        } catch {
            // Track subscription failed
            await analytics.track(.subscriptionCancelled, category: .revenue, properties: [
                "product_id": product.id,
                "error": error.localizedDescription,
                "cancellation_reason": "purchase_error"
            ])

            errorMessage = error.localizedDescription
            showError = true
        }

        isPurchasing = false
    }
}

// MARK: - Feature Row
struct FeatureRow: View {
    let feature: PremiumFeature

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: feature.icon)
                .font(.title2)
                .foregroundStyle(
                    LinearGradient(
                        colors: [.yellow, .orange],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(feature.displayName)
                    .font(.headline)
                    .fontWeight(.semibold)

                Text(feature.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .padding()
        .background(Color(UIColor.secondarySystemBackground))
        .cornerRadius(12)
    }
}

// MARK: - Subscription Card
struct SubscriptionCard: View {
    let product: Product
    let isSelected: Bool
    let store: StoreManager
    let action: () -> Void

    var isPopular: Bool {
        // Yearly subscription is marked as popular
        product.id.contains("yearly")
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                // Popular Badge
                if isPopular {
                    Text("MOST POPULAR")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(
                            LinearGradient(
                                colors: [.yellow, .orange],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(8)
                        .offset(y: -24)
                }

                HStack {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(product.displayName)
                            .font(.headline)
                            .fontWeight(.semibold)

                        if let period = store.subscriptionPeriod(for: product) {
                            Text(period)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 4) {
                        // Show discounted price if promo code is applied
                        if let priceInfo = store.calculateFinalPrice(for: product), priceInfo.discount > 0 {
                            VStack(alignment: .trailing, spacing: 2) {
                                Text(product.displayPrice)
                                    .font(.caption)
                                    .strikethrough()
                                    .foregroundColor(.secondary)

                                Text("$\(priceInfo.final as NSDecimalNumber)")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [.green, .green.opacity(0.7)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            }
                        } else {
                            Text(product.displayPrice)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.yellow, .orange],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }

                        if product.id.contains("yearly") {
                            Text("Save 50%")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(.green)
                        }
                    }

                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.title2)
                        .foregroundColor(isSelected ? .orange : .gray)
                }
            }
            .padding()
            .background(
                isSelected ?
                LinearGradient(
                    colors: [Color.yellow.opacity(0.1), Color.orange.opacity(0.1)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ) : LinearGradient(
                    colors: [Color(UIColor.secondarySystemBackground)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        isSelected ?
                        LinearGradient(
                            colors: [.yellow, .orange],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ) : LinearGradient(
                            colors: [Color.clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 2
                    )
            )
            .shadow(color: isSelected ? .orange.opacity(0.2) : .clear, radius: 10, x: 0, y: 5)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Error State View
struct ErrorStateView: View {
    var errorMessage: String = "Unable to load subscription plans"
    var retryAction: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 50))
                .foregroundColor(.orange)

            VStack(spacing: 8) {
                Text("Oops!")
                    .font(.title2)
                    .fontWeight(.bold)

                Text(errorMessage)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                Text("Please check:")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.top, 8)

                VStack(alignment: .leading, spacing: 4) {
                    Text("• You're signed into App Store")
                    Text("• Network connection is working")
                    Text("• Try again in a moment")
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }

            Button(action: retryAction) {
                HStack {
                    Image(systemName: "arrow.clockwise")
                    Text("Try Again")
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 32)
                .padding(.vertical, 12)
                .background(
                    LinearGradient(
                        colors: [.yellow, .orange],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(12)
            }
        }
        .padding()
    }
}

// MARK: - Promo Code Section
struct PromoCodeSection: View {
    @Binding var promoCode: String
    @Binding var showPromoInput: Bool
    @ObservedObject var store: StoreManager
    let userId: String
    let selectedProductId: String?

    var body: some View {
        VStack(spacing: 12) {
            // Toggle Button
            Button(action: {
                withAnimation {
                    showPromoInput.toggle()
                    if !showPromoInput {
                        store.clearPromoCode()
                        promoCode = ""
                    }
                }
            }) {
                HStack {
                    Image(systemName: "giftcard.fill")
                        .foregroundColor(.orange)
                    Text("Have a promo code?")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Spacer()
                    Image(systemName: showPromoInput ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color(UIColor.tertiarySystemBackground))
                .cornerRadius(12)
            }
            .buttonStyle(.plain)

            // Promo Code Input
            if showPromoInput {
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        TextField("Enter promo code", text: $promoCode)
                            .textInputAutocapitalization(.characters)
                            .font(.body)
                            .padding()
                            .background(Color(UIColor.secondarySystemBackground))
                            .cornerRadius(12)
                            .onChange(of: promoCode) { _, newValue in
                                // Auto-uppercase
                                promoCode = newValue.uppercased()
                            }

                        Button(action: {
                            Task {
                                let productType = selectedProductId?.contains("monthly") == true ? "premium_monthly" : "premium_yearly"
                                await store.validatePromoCode(promoCode, userId: userId, productType: productType)
                            }
                        }) {
                            Group {
                                switch store.promoCodeValidationState {
                                case .validating:
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle())
                                case .valid:
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.green)
                                default:
                                    Text("Apply")
                                        .fontWeight(.semibold)
                                }
                            }
                            .frame(width: 70)
                            .padding(.vertical, 12)
                            .padding(.horizontal, 16)
                            .background(
                                LinearGradient(
                                    colors: [.yellow, .orange],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        .disabled(promoCode.isEmpty || store.promoCodeValidationState == .validating)
                    }

                    // Validation Feedback
                    switch store.promoCodeValidationState {
                    case .valid(let details):
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Promo code applied!")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.green)
                                if let description = details.description {
                                    Text(description)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Text(discountText(for: details))
                                    .font(.caption)
                                    .fontWeight(.medium)
                                    .foregroundColor(.orange)
                            }
                            Spacer()
                            Button(action: {
                                store.clearPromoCode()
                                promoCode = ""
                            }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding()
                        .background(Color.green.opacity(0.1))
                        .cornerRadius(12)

                    case .invalid(let message):
                        HStack {
                            Image(systemName: "exclamationmark.circle.fill")
                                .foregroundColor(.red)
                            Text(message)
                                .font(.subheadline)
                                .foregroundColor(.red)
                            Spacer()
                        }
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(12)

                    default:
                        EmptyView()
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }

    private func discountText(for details: StoreManager.PromoCodeDetails) -> String {
        switch details.discountType {
        case "percentage":
            return "\(Int(details.discountValue))% off"
        case "fixed_amount":
            return "$\(String(format: "%.2f", details.discountValue)) off"
        case "free_period":
            return "Free trial period"
        default:
            return "Discount applied"
        }
    }
}

// MARK: - Stat Bubble Component

struct StatBubble: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 50, height: 50)

                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
            }

            Text(value)
                .font(.headline.bold())
                .foregroundColor(.primary)

            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    PaywallView()
        .environmentObject(AuthService.shared)
        .environmentObject(DatabaseService.shared)
        .environmentObject(RealtimeService.shared)
}
