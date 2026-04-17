//
//  PaywallView.swift
//  KidSpark Academy
//

import SwiftUI
import StoreKit

struct PaywallView: View {
    @Environment(AppState.self)   private var appState
    @Environment(\.dismiss)       private var dismiss

    @State private var store = StoreKitManager()
    @State private var selectedProductID: String = AppConstants.ProductID.personalAnnual
    @State private var isPurchasing: Bool = false
    @State private var purchaseError: String? = nil
    @State private var showSuccess: Bool = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {

                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 50))
                            .foregroundStyle(.brandPrimary)
                        Text("Go Premium")
                            .font(.largeTitle.bold())
                        Text("Unlock everything in KidSpark Academy")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 16)

                    // Feature list
                    VStack(alignment: .leading, spacing: 14) {
                        PaywallFeatureRow(icon: "infinity",             text: "Unlimited lessons every day")
                        PaywallFeatureRow(icon: "person.2.fill",        text: "Up to 4 child profiles (Family plan)")
                        PaywallFeatureRow(icon: "wifi.slash",           text: "Offline mode — learn anywhere")
                        PaywallFeatureRow(icon: "chart.bar.fill",       text: "Detailed parent dashboard")
                        PaywallFeatureRow(icon: "star.fill",            text: "Exclusive badges & avatar frames")
                        PaywallFeatureRow(icon: "bolt.fill",            text: "2× Sparks earn rate")
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal)

                    // Plan selector
                    if store.isLoading {
                        SwiftUI.ProgressView("Loading plans…")
                    } else {
                        VStack(spacing: 12) {
                            ForEach(store.products, id: \.id) { product in
                                LivePlanRow(
                                    product: product,
                                    isSelected: selectedProductID == product.id
                                ) { selectedProductID = product.id }
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Trial note
                    Text("7-day free trial • Cancel anytime • No ads ever")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    // Error
                    if let error = purchaseError {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }

                    // CTA
                    KidButton(
                        title: isPurchasing ? "Processing…" : "Start Free Trial",
                        color: isPurchasing ? .gray : .brandPrimary
                    ) {
                        Task { await startPurchase() }
                    }
                    .disabled(isPurchasing || store.products.isEmpty)
                    .padding(.horizontal, 32)

                    Button("Restore Purchases") {
                        Task { await store.restorePurchases() }
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.bottom, 24)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Not now") { dismiss() }
                }
            }
            .background(Color.brandBackground.ignoresSafeArea())
            .task { await store.loadProducts() }
            .alert("Subscribed! 🎉", isPresented: $showSuccess) {
                Button("Start Learning!") {
                    appState.subscriptionTier = store.currentTier
                    dismiss()
                }
            } message: {
                Text("Welcome to KidSpark Premium. All features are now unlocked.")
            }
        }
    }

    private func startPurchase() async {
        guard let product = store.product(for: selectedProductID) else { return }
        isPurchasing = true
        purchaseError = nil

        let result = await store.purchase(product)
        isPurchasing = false

        switch result {
        case .success:
            appState.subscriptionTier = store.currentTier
            showSuccess = true
        case .cancelled:
            break
        case .pending:
            purchaseError = "Your purchase is pending approval."
        case .failed(let msg):
            purchaseError = msg
        }
    }
}

// MARK: - Live Plan Row

private struct LivePlanRow: View {
    let product: Product
    let isSelected: Bool
    let onSelect: () -> Void

    private var badge: String? {
        if product.id == AppConstants.ProductID.personalAnnual  { return "Best Value" }
        if product.id == AppConstants.ProductID.familyAnnual    { return "Family Pick" }
        return nil
    }

    var body: some View {
        Button(action: onSelect) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(product.displayName)
                            .font(.headline)
                        if let badge {
                            Text(badge)
                                .font(.caption2.bold())
                                .padding(.horizontal, 6).padding(.vertical, 2)
                                .background(Color.brandSecondary)
                                .foregroundStyle(.white)
                                .clipShape(Capsule())
                        }
                    }
                    Text(product.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text(product.displayPrice)
                    .font(.subheadline.bold())
                    .foregroundStyle(isSelected ? .brandPrimary : .primary)
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? .brandPrimary : .secondary)
            }
            .padding()
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isSelected ? Color.brandPrimary : Color.clear, lineWidth: 2)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Feature Row

private struct PaywallFeatureRow: View {
    let icon: String
    let text: String
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon).foregroundStyle(.brandPrimary).frame(width: 24)
            Text(text).font(.subheadline)
        }
    }
}
