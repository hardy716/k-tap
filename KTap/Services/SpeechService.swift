import Foundation
import AVFoundation
import KTapDomain

final class SpeechService: SpeechServiceProtocol {
    private let synthesizer = AVSpeechSynthesizer()
    private let rate: Float
    private let pitch: Float

    init(rate: Float = 0.45, pitch: Float = 1.0) {
        self.rate = rate
        self.pitch = pitch
    }

    func speak(_ text: String, language: String) {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: language)
        utterance.rate = rate
        utterance.pitchMultiplier = pitch
        synthesizer.speak(utterance)
    }

    func stop() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
    }
}
