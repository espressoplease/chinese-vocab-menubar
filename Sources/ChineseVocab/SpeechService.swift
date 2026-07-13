import AVFoundation

final class SpeechService {
    static let shared = SpeechService()
    private let synth = AVSpeechSynthesizer()

    /// Always pass Chinese characters here, never pinyin — Apple TTS mangles pinyin.
    func speak(_ chinese: String) {
        let utterance = AVSpeechUtterance(string: chinese)
        utterance.voice = AVSpeechSynthesisVoice(language: "zh-CN")
        utterance.rate = 0.45
        synth.stopSpeaking(at: .immediate)
        synth.speak(utterance)
    }
}
