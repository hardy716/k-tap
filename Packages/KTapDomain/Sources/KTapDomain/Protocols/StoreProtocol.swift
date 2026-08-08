import Foundation

public protocol StoreProtocol: AnyObject {
    var isUnlimited: Bool { get }
    var isPurchasing: Bool { get }
    var priceText: String? { get }
    var isProductAvailable: Bool { get }
    var lastError: String? { get set }

    func loadProduct() async
    func purchase() async
    func restore() async
}
