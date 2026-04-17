//
//  VoiceService.swift
//  KidSpark Academy
//
//  AVFoundation text-to-speech service. Reads question prompts aloud
//  for younger learners (Spark Starters, 4-6) and optionally for all tiers.
//  Uses on-device synthesis — no network, no data collection.
//

import AVFoundation
import SwiftUI

@Observable
final class VoiceService: NSObject {

    // MARK: - State
    private(set) var isSpeaking: Bool = false
    var isEnabled: Bool = true          // User can toggle in settings

    private let synthesizer = AVSpeechSynthesizer()

    // MARK: - Voice config per age tier
    private static func voiceConfig(for tier: AgeTier) -> (rate: Float, pitch: Float, voice: String?) {
        switch tier {
        case .sparkStarters:
            // Slower, higher pitched, very friendly
            return (rate: 0.40, pitch: 1.2, voice: "com.apple.ttsbundle.Samantha-compact")
        case .juniorLearners:
            return (rate: 0.48, pitch: 1.1, voice: "com.apple.ttsbundle.Samantha-compact")
        case .academyScholars:
            return (rate: 0.52, pitch: 1.0, voice: nil)  // system default
        }
    }

    // MARK: - Init

    override init() {
        super.init()
        synthesizer.delegate = self
        configureAudioSession()
    }

    // MARK: - Public API

    /// Speak a question prompt.
    func speak(_ text: String, tier: AgeTier) {
        guard isEnabled else { return }
        stopSpeaking()

        let utterance = AVSpeechUtterance(string: text)
        let config = VoiceService.voiceConfig(for: tier)

        utterance.rate       = config.rate
        utterance.pitchMultiplier = config.pitch
        utterance.volume     = 0.9
        utterance.preUtteranceDelay  = 0.2
        utterance.postUtteranceDelay = 0.1

        // Use preferred voice if available, fall back gracefully
        if let voiceID = config.voice,
           let voice = AVSpeechSynthesisVoice(identifier: voiceID) {
            utterance.voice = voice
        } else {
            utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        }

        isSpeaking = true
        synthesizer.speak(utterance)
    }

    /// Speak a short feedback phrase.
    func speakFeedback(isCorrect: Bool, tier: AgeTier) {
        guard isEnabled else { return }
        let phrases: [String]
        if isCorrect {
            phrases = tier == .sparkStarters
                ? ["Great job!", "Woohoo!", "You got it!", "Amazing!", "Super!"]
                : ["Correct!", "Well done!", "Excellent!", "Nice work!"]
        } else {
            phrases = tier == .sparkStarters
                ? ["Almost! Try again!", "Good try!", "Not quite, keep going!"]
                : ["Not quite.", "Keep trying!", "Good effort!"]
        }
        speak(phrases.randomElement()!, tier: tier)
    }

    func stopSpeaking() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
    }

    // MARK: - Audio Session

    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(
                .playback,
                mode: .spokenAudio,
                options: [.duckOthers, .allowBluetooth]
            )
        } catch {
            // Non-fatal — TTS still works without explicit session config
        }
    }
}

// MARK: - AVSpeechSynthesizerDelegate

extension VoiceService: AVSpeechSynthesizerDelegate {
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer,
                           didFinish utterance: AVSpeechUtterance) {
        isSpeaking = false
    }
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer,
                           didCancel utterance: AVSpeechUtterance) {
        isSpeaking = false
    }
}

// MARK: - SwiftUI View Modifier

struct AutoReadModifier: ViewModifier {
    let text: String
    let tier: AgeTier
    let voiceService: VoiceService

    func body(content: Content) -> some View {
        content
            .onAppear {
                // Only auto-read for youngest tier
                if tier == .sparkStarters {
                    voiceService.speak(text, tier: tier)
                }
            }
            .onDisappear {
                voiceService.stopSpeaking()
            }
    }
}

extension View {
    /// Automatically reads text aloud when view appears (Spark Starters only by default).
    func autoRead(_ text: String, tier: AgeTier, voice: VoiceService) -> some View {
        modifier(AutoReadModifier(text: text, tier: tier, voiceService: voice))
    }
}
