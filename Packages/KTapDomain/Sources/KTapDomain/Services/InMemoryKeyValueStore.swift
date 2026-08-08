import Foundation

public final class InMemoryKeyValueStore: KeyValueStore {
    private var storage: [String: Any] = [:]

    public init(initial: [String: Any] = [:]) {
        self.storage = initial
    }

    public func data(forKey key: String) -> Data? {
        storage[key] as? Data
    }

    public func stringArray(forKey key: String) -> [String]? {
        storage[key] as? [String]
    }

    public func set(_ value: Any?, forKey key: String) {
        if let value {
            storage[key] = value
        } else {
            storage.removeValue(forKey: key)
        }
    }
}
