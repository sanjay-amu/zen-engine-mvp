import AVFoundation
import Foundation

@MainActor
final class SoundscapeEngine: ObservableObject {
    @Published var selectedMode: SoundscapeMode = .off {
        didSet {
            restartIfNeeded()
        }
    }

    private let engine = AVAudioEngine()
    private var sourceNode: AVAudioSourceNode?
    private var phase: Double = 0
    private let sampleRate: Double = 44_100
    private var brownState: Double = 0

    func start() {
        guard selectedMode != .off else { return }
        configureEngineIfNeeded()
        guard engine.isRunning == false else { return }
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        try? engine.start()
    }

    func stop() {
        engine.stop()
        engine.reset()
        sourceNode = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func restartIfNeeded() {
        stop()
        if selectedMode != .off {
            start()
        }
    }

    private func configureEngineIfNeeded() {
        guard sourceNode == nil else { return }

        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2)!
        let node = AVAudioSourceNode { [weak self] _, _, frameCount, audioBufferList -> OSStatus in
            guard let self else { return noErr }
            let ablPointer = UnsafeMutableAudioBufferListPointer(audioBufferList)

            for frame in 0..<Int(frameCount) {
                let sample = Float(self.nextSample(for: self.selectedMode))
                for buffer in ablPointer {
                    let pointer = UnsafeMutableBufferPointer<Float>(buffer)
                    pointer[frame] = sample
                }
            }

            return noErr
        }

        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = 0.22
        sourceNode = node
    }

    private func nextSample(for mode: SoundscapeMode) -> Double {
        let white = Double.random(in: -1...1)
        brownState = (brownState + (0.02 * white)).clamped(to: -1...1)
        phase += 1 / sampleRate

        switch mode {
        case .off:
            return 0
        case .rain:
            let hiss = 0.35 * white
            let body = 0.65 * brownState
            return (hiss + body) * 0.16
        case .shore:
            let wave = sin(phase * 2 * .pi * 0.12) * 0.5 + 0.5
            let foam = white * 0.12 * wave
            let swell = brownState * 0.18
            return (foam + swell) * 0.22
        case .wind:
            let gust = sin(phase * 2 * .pi * 0.06) * 0.5 + 0.5
            let airy = white * 0.08
            let bed = brownState * 0.24 * gust
            return (airy + bed) * 0.18
        case .ember:
            let crackle = white * 0.07 * (sin(phase * 2 * .pi * 1.7) * 0.5 + 0.5)
            let bed = brownState * 0.14
            return (crackle + bed) * 0.22
        case .drone:
            let toneA = sin(phase * 2 * .pi * 110)
            let toneB = sin(phase * 2 * .pi * 164.81)
            let breath = sin(phase * 2 * .pi * 0.08) * 0.5 + 0.5
            return ((toneA * 0.05) + (toneB * 0.03) + (brownState * 0.04 * breath)) * 0.8
        }
    }
}

enum SoundscapeMode: String, CaseIterable, Identifiable, Codable {
    case off
    case rain
    case shore
    case wind
    case ember
    case drone

    var id: String { rawValue }

    var title: String {
        switch self {
        case .off:
            return "Off"
        case .rain:
            return "Rain"
        case .shore:
            return "Shore"
        case .wind:
            return "Wind"
        case .ember:
            return "Ember"
        case .drone:
            return "Drone"
        }
    }
}

private extension Double {
    func clamped(to range: ClosedRange<Double>) -> Double {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
