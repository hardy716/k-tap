import Foundation

public protocol PhrasesRepositoryProtocol: Sendable {
    func loadBuiltInPhrases() -> [PhraseItem]
    func categories(from phrases: [PhraseItem]) -> [String]
    func filter(_ phrases: [PhraseItem], by category: String?) -> [PhraseItem]
}

public extension PhrasesRepositoryProtocol {
    func categories(from phrases: [PhraseItem]) -> [String] {
        var seen = Set<String>()
        return phrases.compactMap { item in
            guard seen.insert(item.category).inserted else { return nil }
            return item.category
        }
    }

    func filter(_ phrases: [PhraseItem], by category: String?) -> [PhraseItem] {
        guard let category else { return phrases }
        return phrases.filter { $0.category == category }
    }
}
