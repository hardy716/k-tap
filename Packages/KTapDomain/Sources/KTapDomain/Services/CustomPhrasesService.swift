import Foundation

public final class CustomPhrasesService: CustomPhrasesServiceProtocol {
    public static let defaultKey = "ktap.customPhrases"
    public static let defaultCategoryName = "Custom"

    private let store: KeyValueStore
    private let key: String
    private let onImageDelete: (String) -> Void
    public let freeLimit: Int

    public private(set) var customPhrases: [PhraseItem]

    public var hasReachedFreeLimit: Bool {
        customPhrases.count >= freeLimit
    }

    public init(
        store: KeyValueStore,
        freeLimit: Int = 3,
        key: String = CustomPhrasesService.defaultKey,
        onImageDelete: @escaping (String) -> Void = { _ in }
    ) {
        self.store = store
        self.key = key
        self.freeLimit = freeLimit
        self.onImageDelete = onImageDelete

        if let data = store.data(forKey: key),
           let decoded = try? JSONDecoder().decode([PhraseItem].self, from: data) {
            let (migrated, didChange) = Self.migrateCategoryNames(decoded)
            self.customPhrases = migrated
            if didChange {
                Self.persist(migrated, to: store, key: key)
            }
        } else {
            self.customPhrases = []
        }
    }

    @discardableResult
    public func add(
        englishText: String,
        koreanText: String,
        pronunciation: String,
        imageName: String,
        imagePath: String?
    ) -> PhraseItem {
        let phrase = PhraseItem(
            id: "custom_" + UUID().uuidString,
            category: Self.defaultCategoryName,
            englishText: englishText,
            koreanText: koreanText,
            pronunciation: pronunciation,
            imageName: imageName,
            imagePath: imagePath,
            examples: []
        )
        customPhrases.append(phrase)
        Self.persist(customPhrases, to: store, key: key)
        return phrase
    }

    public func delete(id: String) {
        guard let index = customPhrases.firstIndex(where: { $0.id == id }) else { return }
        let removed = customPhrases.remove(at: index)
        if let path = removed.imagePath {
            onImageDelete(path)
        }
        Self.persist(customPhrases, to: store, key: key)
    }

    private static func persist(_ phrases: [PhraseItem], to store: KeyValueStore, key: String) {
        if let data = try? JSONEncoder().encode(phrases) {
            store.set(data, forKey: key)
        }
    }

    static func migrateCategoryNames(_ phrases: [PhraseItem]) -> (items: [PhraseItem], didChange: Bool) {
        var didChange = false
        let migrated = phrases.map { item -> PhraseItem in
            guard item.category == "My Phrases" else { return item }
            didChange = true
            return PhraseItem(
                id: item.id,
                category: defaultCategoryName,
                englishText: item.englishText,
                koreanText: item.koreanText,
                pronunciation: item.pronunciation,
                imageName: item.imageName,
                imagePath: item.imagePath,
                examples: item.examples
            )
        }
        return (migrated, didChange)
    }
}
