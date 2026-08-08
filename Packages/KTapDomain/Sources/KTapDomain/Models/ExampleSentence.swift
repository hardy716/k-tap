import Foundation

public struct ExampleSentence: Identifiable, Codable, Hashable, Sendable {
    public var id: String { englishText }
    public let englishText: String
    public let koreanText: String

    public init(englishText: String, koreanText: String) {
        self.englishText = englishText
        self.koreanText = koreanText
    }
}
