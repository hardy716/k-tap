import Foundation
import KTapDomain
import SwiftUI

@MainActor
final class PhraseViewModel: ObservableObject {
    @Published private(set) var favoriteIDs: Set<String>
    @Published private(set) var customPhrases: [PhraseItem]
    @Published var isImageMode: Bool = true

    let items: [PhraseItem]
    let freeCustomLimit: Int

    private let repository: PhrasesRepositoryProtocol
    private let favorites: FavoritesServiceProtocol
    private let custom: CustomPhrasesServiceProtocol
    private let speech: SpeechServiceProtocol

    init(
        repository: PhrasesRepositoryProtocol,
        favorites: FavoritesServiceProtocol,
        custom: CustomPhrasesServiceProtocol,
        speech: SpeechServiceProtocol
    ) {
        self.repository = repository
        self.favorites = favorites
        self.custom = custom
        self.speech = speech
        self.items = repository.loadBuiltInPhrases()
        self.freeCustomLimit = custom.freeLimit
        self.favoriteIDs = favorites.favoriteIDs
        self.customPhrases = custom.customPhrases
    }

    // MARK: - Derived state

    var allItems: [PhraseItem] {
        items + customPhrases
    }

    var favoriteItems: [PhraseItem] {
        allItems.filter { favoriteIDs.contains($0.id) }
    }

    var categories: [String] {
        repository.categories(from: items)
    }

    var hasReachedFreeCustomLimit: Bool {
        custom.hasReachedFreeLimit
    }

    // MARK: - Queries

    func items(in category: String?) -> [PhraseItem] {
        repository.filter(items, by: category)
    }

    func isFavorite(_ item: PhraseItem) -> Bool {
        favoriteIDs.contains(item.id)
    }

    // MARK: - Mutations

    func toggleFavorite(_ item: PhraseItem) {
        favorites.toggle(id: item.id)
        favoriteIDs = favorites.favoriteIDs
    }

    func toggleMode() {
        withAnimation(.easeInOut(duration: 0.25)) {
            isImageMode.toggle()
        }
    }

    func speakKorean(_ text: String) {
        speech.speakKorean(text)
    }

    func addCustomPhrase(
        englishText: String,
        koreanText: String,
        pronunciation: String,
        imageName: String,
        imagePath: String? = nil
    ) {
        _ = custom.add(
            englishText: englishText,
            koreanText: koreanText,
            pronunciation: pronunciation,
            imageName: imageName,
            imagePath: imagePath
        )
        customPhrases = custom.customPhrases
    }

    func deleteCustomPhrase(_ item: PhraseItem) {
        custom.delete(id: item.id)
        customPhrases = custom.customPhrases
        if favorites.isFavorite(id: item.id) {
            favorites.remove(id: item.id)
            favoriteIDs = favorites.favoriteIDs
        }
    }
}
