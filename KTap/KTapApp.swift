import SwiftUI
import GoogleMobileAds
import KTapDomain

@main
struct KTapApp: App {
    @StateObject private var viewModel: PhraseViewModel
    @StateObject private var storeManager = StoreManager()
    @StateObject private var languageStore = LanguageStore()

    init() {
        GADMobileAds.sharedInstance().start(completionHandler: nil)

        let store: KeyValueStore = UserDefaults.standard
        let repository = PhrasesRepository.fromBundle()
        let favorites = FavoritesService(store: store)
        let custom = CustomPhrasesService(
            store: store,
            onImageDelete: { ImageStore.delete($0) }
        )
        let speech = SpeechService()

        _viewModel = StateObject(
            wrappedValue: PhraseViewModel(
                repository: repository,
                favorites: favorites,
                custom: custom,
                speech: speech
            )
        )
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(viewModel)
                .environmentObject(storeManager)
                .environmentObject(languageStore)
                .environment(\.locale, languageStore.effectiveLocale)
        }
    }
}
