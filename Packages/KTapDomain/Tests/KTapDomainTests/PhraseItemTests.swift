import XCTest
@testable import KTapDomain

final class PhraseItemTests: XCTestCase {

    func test_isCustom_trueForCustomPrefix() {
        XCTAssertTrue(makeItem(id: "custom_abc").isCustom)
    }

    func test_isCustom_falseForBuiltIn() {
        XCTAssertFalse(makeItem(id: "greet_hello").isCustom)
    }

    private func makeItem(id: String) -> PhraseItem {
        PhraseItem(
            id: id,
            category: "Cat",
            englishText: "e",
            koreanText: "k",
            pronunciation: "p",
            imageName: "i",
            examples: []
        )
    }

    func test_codable_roundTrip() throws {
        let original = PhraseItem(
            id: "test_id",
            category: "Cat",
            englishText: "e",
            koreanText: "k",
            pronunciation: "p",
            imageName: "i",
            imagePath: "path.jpg",
            examples: [ExampleSentence(englishText: "A", koreanText: "B")]
        )
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(PhraseItem.self, from: data)
        XCTAssertEqual(decoded, original)
    }

    func test_codable_worksWithNilImagePath() throws {
        let original = PhraseItem(
            id: "test_id",
            category: "Cat",
            englishText: "e",
            koreanText: "k",
            pronunciation: "p",
            imageName: "i",
            examples: []
        )
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(PhraseItem.self, from: data)
        XCTAssertNil(decoded.imagePath)
    }
}
