//
//  StoreKitManager.swift
//  KidSpark Academy
//
//  Handles all StoreKit 2 product loading, purchasing, and entitlement verification.
//  Revenue flows exclusively from parents — no child-facing purchase UI.
//

import StoreKit
import SwiftUI

@Observable
final class StoreKitManager {

    // MARK: - State

    private(set) var products: [Product] = []
    private(set) var purchasedProductIDs: Set<String> = []
    private(set) var isLoading: Bool = false
    private(set) var errorMessage: String? = nil

    var currentTier: SubscriptionTier {
        if purchasedProductIDs.contains(AppConstants.ProductID.familyMonthly) ||
           purchasedProductIDs.contains(AppConstants.ProductID.familyAnnual) {
            return .family
        }
        if purchasedProductIDs.contains(AppConstants.ProductID.personalMonthly) ||
           purchasedProductIDs.contains(AppConstants.ProductID.personalAnnual) {
            return .personal
        }
        return .free
    }

    // Product IDs to fetch
    private let productIDs: Set<String> = [
        AppConstants.ProductID.personalMonthly,
        AppConstants.ProductID.personalAnnual,
        AppConstants.ProductID.familyMonthly,
        AppConstants.ProductID.familyAnnual
    ]

    private var transactionListener: Task<Void, Error>?

    // MARK: - Init / Deinit

    init() {
        transactionListener = listenForTransactions()
    }

    deinit {
        transactionListener?.cancel()
    }

    // MARK: - Load Products

    @MainActor
    func loadProducts() async {
        isLoading = true
        errorMessage = nil
        do {
            products = try await Product.products(for: productIDs)
            products.sort { $0.price < $1.price }
            await refreshPurchasedProducts()
        } catch {
            errorMessage = "Could not load subscription options. Please try again."
        }
        isLoading = false
    }

    // MARK: - Purchase

    @MainActor
    func purchase(_ product: Product) async -> PurchaseResult {
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try checkVerified(verification)
                await updatePurchasedProducts()
                await transaction.finish()
                return .success

            case .userCancelled:
                return .cancelled

            case .pending:
                return .pending

            @unknown default:
                return .failed("An unknown error occurred.")
            }
        } catch StoreKitError.userCancelled {
            return .cancelled
        } catch {
            return .failed(error.localizedDescription)
        }
    }

    // MARK: - Restore

    @MainActor
    func restorePurchases() async {
        do {
            try await AppStore.sync()
            await refreshPurchasedProducts()
        } catch {
            errorMessage = "Could not restore purchases: \(error.localizedDescription)"
        }
    }

    // MARK: - Helpers

    func product(for id: String) -> Product? {
        products.first { $0.id == id }
    }

    func formattedPrice(for productID: String) -> String {
        guard let product = product(for: productID) else { return "—" }
        return product.displayPrice
    }

    // MARK: - Private

    @MainActor
    private func refreshPurchasedProducts() async {
        await updatePurchasedProducts()
    }

    @MainActor
    private func updatePurchasedProducts() async {
        var ids: Set<String> = []
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               transaction.revocationDate == nil {
                ids.insert(transaction.productID)
            }
        }
        purchasedProductIDs = ids
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified(_, let error): throw error
        case .verified(let value): return value
        }
    }

    private func listenForTransactions() -> Task<Void, Error> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                guard let self else { break }
                if case .verified(let transaction) = result {
                    await self.updatePurchasedProducts()
                    await transaction.finish()
                }
            }
        }
    }
}

// MARK: - Result Type

enum PurchaseResult {
    case success
    case cancelled
    case pending
    case failed(String)
}
