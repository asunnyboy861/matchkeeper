import Foundation
import StoreKit
import Combine

@MainActor
class SubscriptionManager: ObservableObject {
    static let shared = SubscriptionManager()
    
    @Published var products: [Product] = []
    @Published var currentTier: SubscriptionTier = .free
    @Published var isLoading = false
    
    private var updateTask: Task<Void, Error>?
    
    init() {
        Task {
            await loadProducts()
            await listenForTransactions()
        }
    }
    
    func loadProducts() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let productIDs = SubscriptionTier.allCases
                .filter { $0.isPaid }
                .map { $0.rawValue }
            
            let storeProducts = try await Product.products(for: productIDs)
            products = storeProducts.sorted { $0.price < $1.price }
            
            await updateCurrentTier()
        } catch {
            print("Failed to load products: \(error)")
        }
    }
    
    func purchase(_ product: Product) async throws -> Transaction? {
        let result = try await product.purchase()
        
        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)
            await updateCurrentTier()
            return transaction
            
        case .userCancelled:
            return nil
            
        case .pending:
            return nil
            
        @unknown default:
            return nil
        }
    }
    
    func restorePurchases() async {
        do {
            try await AppStore.sync()
            await updateCurrentTier()
        } catch {
            print("Failed to restore purchases: \(error)")
        }
    }
    
    private func updateCurrentTier() async {
        var highestTier: SubscriptionTier = .free
        
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result {
                if let tier = SubscriptionTier(rawValue: transaction.productID) {
                    if tier.isPaid && (highestTier == .free || tier == .pro) {
                        highestTier = tier
                    }
                }
            }
        }
        
        currentTier = highestTier
    }
    
    private func listenForTransactions() async {
        for await result in Transaction.updates {
            if case .verified(let transaction) = result {
                await updateCurrentTier()
                await transaction.finish()
            }
        }
    }
    
    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .verified(let safe):
            return safe
        case .unverified(_, _):
            throw StoreError.failedVerification
        }
    }
    
    func hasFeature(_ feature: SubscriptionFeature) -> Bool {
        let features = currentTier.features
        
        return features.contains { existingFeature in
            switch (existingFeature, feature) {
            case (.activeMatches(let limit1), .activeMatches(let limit2)):
                return limit1 == nil || (limit1 != nil && limit2 != nil && limit1! >= limit2!)
            case (.reminderLevels(let count1), .reminderLevels(let count2)):
                return count1 >= count2
            case (.statistics(let enabled1), .statistics(let enabled2)):
                return enabled1 == enabled2
            case (.widget(let enabled1), .widget(let enabled2)):
                return enabled1 == enabled2
            case (.iCloud(let enabled1), .iCloud(let enabled2)):
                return enabled1 == enabled2
            case (.prioritySupport, .prioritySupport):
                return true
            default:
                return false
            }
        }
    }
    
    var activeMatchLimit: Int? {
        for feature in currentTier.features {
            if case .activeMatches(let limit) = feature {
                return limit
            }
        }
        return nil
    }
    
    var reminderLevelCount: Int {
        for feature in currentTier.features {
            if case .reminderLevels(let count) = feature {
                return count
            }
        }
        return 2
    }
}

enum StoreError: Error {
    case failedVerification
    case productNotFound
    case purchaseFailed
}

extension StoreError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .failedVerification:
            return "Transaction verification failed"
        case .productNotFound:
            return "Product not found"
        case .purchaseFailed:
            return "Purchase failed"
        }
    }
}
