import Foundation

public protocol FavoritesServiceProtocol: AnyObject {
    var favoriteIDs: Set<String> { get }
    func isFavorite(id: String) -> Bool
    func toggle(id: String)
    func remove(id: String)
}
