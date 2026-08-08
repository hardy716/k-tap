import Foundation

public protocol CustomPhrasesServiceProtocol: AnyObject {
    var customPhrases: [PhraseItem] { get }
    var freeLimit: Int { get }
    var hasReachedFreeLimit: Bool { get }

    @discardableResult
    func add(englishText: String, koreanText: String, pronunciation: String, imageName: String, imagePath: String?) -> PhraseItem
    func delete(id: String)
}
