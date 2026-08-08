import Foundation
import StoreKit
import KTapDomain

@MainActor
final class StoreManager: ObservableObject, StoreProtocol {
    nonisolated static let unlimitedProductID = "com.ktap.unlimited"

    @Published private(set) var product: Product?
    @Published private(set) var isUnlimited: Bool = false
    @Published private(set) var isPurchasing: Bool = false
    @Published var lastError: String?

    var isProductAvailable: Bool { product != nil }

    private var transactionListener: Task<Void, Never>?

    var priceText: String? {
        product?.displayPrice
    }

    init() {
        transactionListener = listenForTransactions()
        Task {
            await loadProduct()
            await refreshEntitlements()
        }
    }

    deinit {
        transactionListener?.cancel()
    }

    func loadProduct() async {
        do {
            let products = try await Product.products(for: [Self.unlimitedProductID])
            self.product = products.first
        } catch {
            self.lastError = error.localizedDescription
        }
    }

    func purchase() async {
        guard let product else {
            lastError = "Product unavailable. Try again later."
            return
        }
        isPurchasing = true
        defer { isPurchasing = false }

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified(let transaction) = verification {
                    await transaction.finish()
                    isUnlimited = true
                }
            case .userCancelled, .pending:
                break
            @unknown default:
                break
            }
        } catch {
            lastError = error.localizedDescription
        }
    }

    func restore() async {
        do {
            try await AppStore.sync()
            await refreshEntitlements()
        } catch {
            lastError = error.localizedDescription
        }
    }

    func refreshEntitlements() async {
        var found = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               transaction.productID == Self.unlimitedProductID,
               transaction.revocationDate == nil {
                found = true
                break
            }
        }
        self.isUnlimited = found
    }

    private func listenForTransactions() -> Task<Void, Never> {
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                guard let self else { continue }
                if case .verified(let transaction) = result {
                    await transaction.finish()
                    if transaction.productID == Self.unlimitedProductID {
                        await MainActor.run {
                            self.isUnlimited = true
                        }
                    }
                }
            }
        }
    }
}
