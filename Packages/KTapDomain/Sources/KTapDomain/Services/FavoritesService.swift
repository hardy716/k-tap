import Foundation

public final class FavoritesService: FavoritesServiceProtocol {
    public static let defaultKey = "ktap.favoriteIDs"

    private let store: KeyValueStore
    private let key: String

    public private(set) var favoriteIDs: Set<String>

    public init(store: KeyValueStore, key: String = FavoritesService.defaultKey) {
        self.store = store
        self.key = key
        self.favoriteIDs = Set(store.stringArray(forKey: key) ?? [])
    }

    public func isFavorite(id: String) -> Bool {
        favoriteIDs.contains(id)
    }

    public func toggle(id: String) {
        if favoriteIDs.contains(id) {
            favoriteIDs.remove(id)
        } else {
            favoriteIDs.insert(id)
        }
        persist()
    }

    public func remove(id: String) {
        guard favoriteIDs.remove(id) != nil else { return }
        persist()
    }

    private func persist() {
        store.set(Array(favoriteIDs), forKey: key)
    }
}
