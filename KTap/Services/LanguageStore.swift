import Foundation

@MainActor
final class LanguageStore: ObservableObject {
    nonisolated static let defaultKey = "ktap.selectedLanguage"

    @Published var selectedLanguage: String? {
        didSet { persist() }
    }

    private let store: UserDefaults
    private let key: String

    init(store: UserDefaults = .standard, key: String = LanguageStore.defaultKey) {
        self.store = store
        self.key = key
        self.selectedLanguage = store.string(forKey: key)
    }

    var effectiveLocale: Locale {
        if let code = selectedLanguage {
            return Locale(identifier: code)
        }
        return Locale.current
    }

    private func persist() {
        if let selectedLanguage {
            store.set(selectedLanguage, forKey: key)
        } else {
            store.removeObject(forKey: key)
        }
    }
}
