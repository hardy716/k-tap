import SwiftUI

struct LanguageSelector: View {
    @EnvironmentObject private var store: LanguageStore

    struct Language: Identifiable {
        let code: String
        let native: String
        var id: String { code }
    }

    /// Supported UI languages. Native names are intentionally NOT localized —
    /// they are shown in each language's own script so users can find their
    /// language regardless of the currently active UI language.
    static let supported: [Language] = [
        Language(code: "en", native: "English"),
        Language(code: "ko", native: "한국어"),
        Language(code: "ja", native: "日本語"),
        Language(code: "zh-Hans", native: "简体中文"),
        Language(code: "zh-Hant", native: "繁體中文"),
        Language(code: "es", native: "Español"),
        Language(code: "de", native: "Deutsch"),
        Language(code: "fr", native: "Français"),
        Language(code: "vi", native: "Tiếng Việt"),
        Language(code: "pt-BR", native: "Português (Brasil)"),
        Language(code: "pt-PT", native: "Português (Portugal)")
    ]

    var body: some View {
        Menu {
            Button {
                store.selectedLanguage = nil
            } label: {
                Label {
                    Text("System")
                } icon: {
                    if store.selectedLanguage == nil {
                        Image(systemName: "checkmark")
                    }
                }
            }
            Divider()
            ForEach(Self.supported) { lang in
                Button {
                    store.selectedLanguage = lang.code
                } label: {
                    Label {
                        Text(verbatim: lang.native)
                    } icon: {
                        if store.selectedLanguage == lang.code {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            Image(systemName: "globe")
                .font(.system(size: 15, weight: .bold))
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.circle)
        .tint(.accentColor)
        .accessibilityLabel("Language")
    }
}
