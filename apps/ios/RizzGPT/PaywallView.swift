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
    @Environment(\.dismiss) private var dismiss
    @State private var selectedProduct: Product?
    @State private var isPurchasing = false
    @State private var showError = false
    @State private var errorMessage = ""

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
            
            // Info about App Store promo codes
            VStack(spacing: 8) {
                HStack {
                    Image(systemName: "gift.fill")
                        .foregroundColor(.orange)
                    Text("Have a promo code?")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Spacer()
                }
                
                Text("Redeem promo codes in the App Store app under your account settings.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.leading)
            }
            .padding()
            .background(Color(UIColor.tertiarySystemBackground))
            .cornerRadius(12)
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

    private func purchaseProduct(_ product: Product) async {
        isPurchasing = true

        do {
            let transaction = try await store.purchase(product)
            if transaction != nil {
                dismiss()
            }
        } catch {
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

#Preview {
    PaywallView()
        .environmentObject(AuthService.shared)
        .environmentObject(DatabaseService.shared)
        .environmentObject(RealtimeService.shared)
}
