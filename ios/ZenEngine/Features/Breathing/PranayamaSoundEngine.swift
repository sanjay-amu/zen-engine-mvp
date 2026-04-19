import AVFoundation
import Foundation

@MainActor
final class PranayamaSoundEngine: ObservableObject {
    private let engine = AVAudioEngine()
    private var sourceNode: AVAudioSourceNode?
    private let sampleRate: Double = 44_100
    private var time: Double = 0
    private var brownState: Double = 0
    private var activeTechnique: BreathingTechnique?
    private var bellAmplitude: Double = 0
    private var exhaleTarget: Double = 0
    private var exhaleEnvelope: Double = 0
    private var holdTarget: Double = 0
    private var holdEnvelope: Double = 0
    private var isStarted = false
    private var masterVolume: Double = 1
    private var textureMix: Double = 1
    private var bellEnabled = true

    func start(for technique: BreathingTechnique) {
        activeTechnique = technique
        configureIfNeeded()
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        if engine.isRunning == false {
            try? engine.start()
        }
        isStarted = true
    }

    func stop() {
        engine.stop()
        engine.reset()
        sourceNode = nil
        activeTechnique = nil
        bellAmplitude = 0
        exhaleTarget = 0
        exhaleEnvelope = 0
        holdTarget = 0
        holdEnvelope = 0
        isStarted = false
        masterVolume = 1
        textureMix = 1
        bellEnabled = true
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    func triggerRoundBell() {
        if bellEnabled {
            bellAmplitude = 1
        }
    }

    func updatePhase(_ phase: PranayamaBreathingPhase) {
        exhaleTarget = phase == .exhale ? 1 : 0
        holdTarget = phase == .holdIn || phase == .holdOut ? 1 : 0
    }

    func setMasterVolume(_ value: Double) {
        masterVolume = min(max(value, 0), 1)
    }

    func setTextureMix(_ value: Double) {
        textureMix = min(max(value, 0), 1)
    }

    func setBellEnabled(_ value: Bool) {
        bellEnabled = value
    }

    private func configureIfNeeded() {
        guard sourceNode == nil else { return }
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2)!

        let node = AVAudioSourceNode { [weak self] _, _, frameCount, audioBufferList -> OSStatus in
            guard let self else { return noErr }
            let buffers = UnsafeMutableAudioBufferListPointer(audioBufferList)

            for frame in 0..<Int(frameCount) {
                let sample = Float(self.nextSample())
                for buffer in buffers {
                    let pointer = UnsafeMutableBufferPointer<Float>(buffer)
                    pointer[frame] = sample
                }
            }

            return noErr
        }

        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = 0.26
        sourceNode = node
    }

    private func nextSample() -> Double {
        guard let technique = activeTechnique, isStarted else { return 0 }

        time += 1 / sampleRate
        let white = Double.random(in: -1...1)
        brownState = (brownState + (0.015 * white)).clamped(to: -1...1)
        exhaleEnvelope += (exhaleTarget - exhaleEnvelope) * 0.0009
        holdEnvelope += (holdTarget - holdEnvelope) * 0.0009

        let baseDrone = drone(for: technique)
        let breathTexture = texture(for: technique, white: white) * textureMix
        let bell = bellSignal()
        let exhaleLayer = exhaleTexture(for: technique, white: white) * textureMix
        let holdLayer = holdTexture(for: technique) * textureMix

        return ((baseDrone + breathTexture + bell + exhaleLayer + holdLayer) * masterVolume).clamped(to: -0.9...0.9)
    }

    private func drone(for technique: BreathingTechnique) -> Double {
        let fundamental: Double
        switch technique.visualStyle {
        case .square: fundamental = 128
        case .leftRight: fundamental = 136.1
        case .pulse: fundamental = 110
        case .wave: fundamental = 96
        case .aura: fundamental = 144
        case .cooling: fundamental = 92
        }

        let toneA = sin(time * 2 * .pi * fundamental) * 0.028
        let toneB = sin(time * 2 * .pi * (fundamental * 1.5)) * 0.016
        return toneA + toneB
    }

    private func texture(for technique: BreathingTechnique, white: Double) -> Double {
        switch technique.visualStyle {
        case .square:
            return brownState * 0.012
        case .leftRight:
            let shimmer = sin(time * 2 * .pi * 0.25) * 0.5 + 0.5
            return brownState * 0.014 * shimmer
        case .pulse:
            return white * 0.01
        case .wave:
            let wave = sin(time * 2 * .pi * 0.16) * 0.5 + 0.5
            return brownState * 0.018 * wave
        case .aura:
            return sin(time * 2 * .pi * 220) * 0.005
        case .cooling:
            let airy = white * 0.006
            return airy + (brownState * 0.008)
        }
    }

    private func exhaleTexture(for technique: BreathingTechnique, white: Double) -> Double {
        guard exhaleEnvelope > 0.01 else { return 0 }

        switch technique.visualStyle {
        case .aura:
            let hum = sin(time * 2 * .pi * 190) * 0.018
            return hum * exhaleEnvelope
        case .wave:
            let ocean = brownState * 0.02 + white * 0.004
            return ocean * exhaleEnvelope
        case .cooling:
            return white * 0.01 * exhaleEnvelope
        default:
            return brownState * 0.008 * exhaleEnvelope
        }
    }

    private func holdTexture(for technique: BreathingTechnique) -> Double {
        guard holdEnvelope > 0.01 else { return 0 }

        switch technique.visualStyle {
        case .square:
            let shimmer = sin(time * 2 * .pi * 6.5) * 0.004
            return shimmer * holdEnvelope
        case .leftRight:
            let innerTone = sin(time * 2 * .pi * 272) * 0.004
            return innerTone * holdEnvelope
        default:
            return 0
        }
    }

    private func bellSignal() -> Double {
        guard bellAmplitude > 0.0001 else { return 0 }

        let bell = (
            sin(time * 2 * .pi * 880) * 0.05 +
            sin(time * 2 * .pi * 1320) * 0.02 +
            sin(time * 2 * .pi * 1760) * 0.012
        ) * bellAmplitude

        bellAmplitude *= 0.9988
        return bell
    }
}

private extension Double {
    func clamped(to range: ClosedRange<Double>) -> Double {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
