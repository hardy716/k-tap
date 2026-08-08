import Foundation

public protocol SpeechServiceProtocol: AnyObject {
    func speak(_ text: String, language: String)
    func stop()
}

public extension SpeechServiceProtocol {
    func speakKorean(_ text: String) { speak(text, language: "ko-KR") }
}
