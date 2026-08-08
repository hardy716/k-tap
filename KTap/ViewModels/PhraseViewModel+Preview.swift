#if DEBUG
import Foundation
import KTapDomain

extension PhraseViewModel {
    @MainActor
    static var preview: PhraseViewModel {
        let store = InMemoryKeyValueStore()
        return PhraseViewModel(
            repository: PhrasesRepository.fromBundle(),
            favorites: FavoritesService(store: store),
            custom: CustomPhrasesService(store: store),
            speech: NoOpSpeechService()
        )
    }
}

private final class NoOpSpeechService: SpeechServiceProtocol {
    func speak(_ text: String, language: String) {}
    func stop() {}
}
#endif
