import Foundation

public struct PhrasesRepository: PhrasesRepositoryProtocol {
    private let builtIn: [PhraseItem]

    public init(builtInPhrases: [PhraseItem]) {
        self.builtIn = builtInPhrases
    }

    /// Loads the bundled `phrases.json` resource shipped with `KTapDomain`.
    /// Crashes on failure — the JSON is a compile-time asset, so a missing
    /// or malformed file is a build error, not a runtime condition.
    public static func fromBundle() -> PhrasesRepository {
        guard let url = Bundle.module.url(forResource: "phrases", withExtension: "json") else {
            fatalError("KTapDomain: phrases.json missing from bundle")
        }
        do {
            let data = try Data(contentsOf: url)
            let items = try JSONDecoder().decode([PhraseItem].self, from: data)
            return PhrasesRepository(builtInPhrases: items)
        } catch {
            fatalError("KTapDomain: failed to decode phrases.json — \(error)")
        }
    }

    public func loadBuiltInPhrases() -> [PhraseItem] {
        builtIn
    }
}
