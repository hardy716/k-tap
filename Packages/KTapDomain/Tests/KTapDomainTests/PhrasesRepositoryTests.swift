import XCTest
@testable import KTapDomain

final class PhrasesRepositoryTests: XCTestCase {

    private func makePhrase(id: String, category: String) -> PhraseItem {
        PhraseItem(
            id: id,
            category: category,
            englishText: "e",
            koreanText: "k",
            pronunciation: "p",
            imageName: "i",
            examples: []
        )
    }

    func test_loadBuiltInPhrases_returnsSeedData() {
        let seed = [makePhrase(id: "1", category: "Greetings")]
        let sut = PhrasesRepository(builtInPhrases: seed)
        XCTAssertEqual(sut.loadBuiltInPhrases().map(\.id), ["1"])
    }

    func test_categories_returnsUniqueInInsertionOrder() {
        let sut = PhrasesRepository(builtInPhrases: [])
        let phrases = [
            makePhrase(id: "1", category: "Greetings"),
            makePhrase(id: "2", category: "Directions"),
            makePhrase(id: "3", category: "Greetings"),
            makePhrase(id: "4", category: "Ordering")
        ]
        XCTAssertEqual(sut.categories(from: phrases), ["Greetings", "Directions", "Ordering"])
    }

    func test_filter_nilCategoryReturnsAll() {
        let sut = PhrasesRepository(builtInPhrases: [])
        let phrases = [
            makePhrase(id: "1", category: "A"),
            makePhrase(id: "2", category: "B")
        ]
        XCTAssertEqual(sut.filter(phrases, by: nil).count, 2)
    }

    func test_filter_matchingCategory() {
        let sut = PhrasesRepository(builtInPhrases: [])
        let phrases = [
            makePhrase(id: "1", category: "A"),
            makePhrase(id: "2", category: "B"),
            makePhrase(id: "3", category: "A")
        ]
        XCTAssertEqual(sut.filter(phrases, by: "A").map(\.id), ["1", "3"])
    }
}
