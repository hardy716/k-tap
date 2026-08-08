import Foundation

public struct PhraseItem: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let category: String
    public let englishText: String
    public let koreanText: String
    public let pronunciation: String
    public let imageName: String
    public let imagePath: String?
    public let examples: [ExampleSentence]

    public init(
        id: String,
        category: String,
        englishText: String,
        koreanText: String,
        pronunciation: String,
        imageName: String,
        imagePath: String? = nil,
        examples: [ExampleSentence]
    ) {
        self.id = id
        self.category = category
        self.englishText = englishText
        self.koreanText = koreanText
        self.pronunciation = pronunciation
        self.imageName = imageName
        self.imagePath = imagePath
        self.examples = examples
    }

    public var isCustom: Bool { id.hasPrefix("custom_") }
}
