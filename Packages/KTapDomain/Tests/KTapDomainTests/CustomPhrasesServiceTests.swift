import XCTest
@testable import KTapDomain

final class CustomPhrasesServiceTests: XCTestCase {

    // MARK: - init / persistence

    func test_init_emptyWhenNoData() {
        let sut = CustomPhrasesService(store: InMemoryKeyValueStore())
        XCTAssertTrue(sut.customPhrases.isEmpty)
    }

    func test_add_persistsAcrossInstances() {
        let store = InMemoryKeyValueStore()
        let first = CustomPhrasesService(store: store)
        first.add(englishText: "Hi", koreanText: "안녕", pronunciation: "an-nyeong", imageName: "star.fill", imagePath: nil)

        let second = CustomPhrasesService(store: store)
        XCTAssertEqual(second.customPhrases.count, 1)
        XCTAssertEqual(second.customPhrases.first?.englishText, "Hi")
    }

    // MARK: - add / id / category

    func test_add_generatesCustomPrefixedID() {
        let sut = CustomPhrasesService(store: InMemoryKeyValueStore())
        let phrase = sut.add(englishText: "Hi", koreanText: "안녕", pronunciation: "", imageName: "star.fill", imagePath: nil)
        XCTAssertTrue(phrase.id.hasPrefix("custom_"))
        XCTAssertTrue(phrase.isCustom)
    }

    func test_add_usesCustomCategory() {
        let sut = CustomPhrasesService(store: InMemoryKeyValueStore())
        let phrase = sut.add(englishText: "Hi", koreanText: "안녕", pronunciation: "", imageName: "star.fill", imagePath: nil)
        XCTAssertEqual(phrase.category, "Custom")
    }

    // MARK: - free limit

    func test_hasReachedFreeLimit_falseUnderLimit() {
        let sut = CustomPhrasesService(store: InMemoryKeyValueStore(), freeLimit: 3)
        sut.add(englishText: "1", koreanText: "1", pronunciation: "", imageName: "", imagePath: nil)
        sut.add(englishText: "2", koreanText: "2", pronunciation: "", imageName: "", imagePath: nil)
        XCTAssertFalse(sut.hasReachedFreeLimit)
    }

    func test_hasReachedFreeLimit_trueAtLimit() {
        let sut = CustomPhrasesService(store: InMemoryKeyValueStore(), freeLimit: 3)
        for i in 0..<3 {
            sut.add(englishText: "\(i)", koreanText: "\(i)", pronunciation: "", imageName: "", imagePath: nil)
        }
        XCTAssertTrue(sut.hasReachedFreeLimit)
    }

    // MARK: - delete

    func test_delete_removesByID() {
        let sut = CustomPhrasesService(store: InMemoryKeyValueStore())
        let phrase = sut.add(englishText: "Hi", koreanText: "안녕", pronunciation: "", imageName: "", imagePath: nil)
        sut.delete(id: phrase.id)
        XCTAssertTrue(sut.customPhrases.isEmpty)
    }

    func test_delete_callsImageDeleteHookWhenImagePathExists() {
        var deletedPaths: [String] = []
        let sut = CustomPhrasesService(
            store: InMemoryKeyValueStore(),
            onImageDelete: { deletedPaths.append($0) }
        )
        let phrase = sut.add(englishText: "Hi", koreanText: "안녕", pronunciation: "", imageName: "", imagePath: "abc.jpg")
        sut.delete(id: phrase.id)
        XCTAssertEqual(deletedPaths, ["abc.jpg"])
    }

    func test_delete_doesNotCallImageDeleteHookWhenNoImagePath() {
        var deletedPaths: [String] = []
        let sut = CustomPhrasesService(
            store: InMemoryKeyValueStore(),
            onImageDelete: { deletedPaths.append($0) }
        )
        let phrase = sut.add(englishText: "Hi", koreanText: "안녕", pronunciation: "", imageName: "", imagePath: nil)
        sut.delete(id: phrase.id)
        XCTAssertTrue(deletedPaths.isEmpty)
    }

    // MARK: - migration

    func test_migration_renamesLegacyMyPhrasesCategoryToCustom() {
        let legacy = [
            makePhrase(id: "custom_1", category: "My Phrases"),
            makePhrase(id: "custom_2", category: "Custom")
        ]
        let (migrated, didChange) = CustomPhrasesService.migrateCategoryNames(legacy)
        XCTAssertTrue(didChange)
        XCTAssertEqual(migrated[0].category, "Custom")
        XCTAssertEqual(migrated[1].category, "Custom")
    }

    func test_migration_noChangeWhenAllAlreadyMigrated() {
        let clean = [makePhrase(id: "custom_1", category: "Custom")]
        let (_, didChange) = CustomPhrasesService.migrateCategoryNames(clean)
        XCTAssertFalse(didChange)
    }

    // MARK: - Helpers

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
}
