import XCTest
@testable import KTapDomain

final class FavoritesServiceTests: XCTestCase {

    func test_init_loadsPersistedFavorites() {
        let store = InMemoryKeyValueStore(initial: [
            FavoritesService.defaultKey: ["a", "b", "c"]
        ])
        let sut = FavoritesService(store: store)
        XCTAssertEqual(sut.favoriteIDs, ["a", "b", "c"])
    }

    func test_init_emptyWhenNoPersistedData() {
        let sut = FavoritesService(store: InMemoryKeyValueStore())
        XCTAssertTrue(sut.favoriteIDs.isEmpty)
    }

    func test_toggle_addsWhenAbsent() {
        let sut = FavoritesService(store: InMemoryKeyValueStore())
        sut.toggle(id: "hello")
        XCTAssertTrue(sut.isFavorite(id: "hello"))
    }

    func test_toggle_removesWhenPresent() {
        let sut = FavoritesService(store: InMemoryKeyValueStore())
        sut.toggle(id: "hello")
        sut.toggle(id: "hello")
        XCTAssertFalse(sut.isFavorite(id: "hello"))
    }

    func test_toggle_persistsAcrossInstances() {
        let store = InMemoryKeyValueStore()
        let first = FavoritesService(store: store)
        first.toggle(id: "x")
        first.toggle(id: "y")

        let second = FavoritesService(store: store)
        XCTAssertEqual(second.favoriteIDs, ["x", "y"])
    }

    func test_remove_deletesEntry() {
        let sut = FavoritesService(store: InMemoryKeyValueStore())
        sut.toggle(id: "a")
        sut.remove(id: "a")
        XCTAssertFalse(sut.isFavorite(id: "a"))
    }

    func test_remove_noOpForMissingID() {
        let sut = FavoritesService(store: InMemoryKeyValueStore())
        sut.remove(id: "not-there")
        XCTAssertTrue(sut.favoriteIDs.isEmpty)
    }
}
