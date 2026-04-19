import AVFoundation
import Foundation

enum AtmosphereLayer: String, CaseIterable, Identifiable {
    case rain
    case wind
    case whiteNoise
    case brownNoise
    case templeChants

    var id: String { rawValue }

    var title: String {
        switch self {
        case .rain: return "Rain"
        case .wind: return "Wind"
        case .whiteNoise: return "White Noise"
        case .brownNoise: return "Brown Noise"
        case .templeChants: return "Temple Chants"
        }
    }

    var icon: String {
        switch self {
        case .rain: return "cloud.rain"
        case .wind: return "wind"
        case .whiteNoise: return "waveform"
        case .brownNoise: return "circle.lefthalf.filled"
        case .templeChants: return "music.note"
        }
    }
}

@MainActor
final class AtmosphereMixerEngine: ObservableObject {
    @Published private(set) var activeLayers: Set<AtmosphereLayer> = []
    @Published private(set) var layerLevels: [AtmosphereLayer: Double] = {
        var values: [AtmosphereLayer: Double] = [:]
        for layer in AtmosphereLayer.allCases {
            values[layer] = 0
        }
        return values
    }()

    private let engine = AVAudioEngine()
    private var sourceNode: AVAudioSourceNode?
    private let sampleRate: Double = 44_100
    private var time: Double = 0
    private var brownState: Double = 0
    private var chantPhase: Double = 0

    func toggle(_ layer: AtmosphereLayer) {
        if isEnabled(layer) {
            setLevel(0, for: layer)
        } else {
            setLevel(0.55, for: layer)
        }
    }

    func isEnabled(_ layer: AtmosphereLayer) -> Bool {
        (layerLevels[layer] ?? 0) > 0.01
    }

    func level(for layer: AtmosphereLayer) -> Double {
        layerLevels[layer] ?? 0
    }

    func setLevel(_ level: Double, for layer: AtmosphereLayer) {
        let clamped = min(max(level, 0), 1)
        layerLevels[layer] = clamped
        if clamped > 0.01 {
            activeLayers.insert(layer)
        } else {
            activeLayers.remove(layer)
        }
        restartIfNeeded()
    }

    func stopAll() {
        activeLayers.removeAll()
        for layer in AtmosphereLayer.allCases {
            layerLevels[layer] = 0
        }
        stopEngine()
    }

    private func restartIfNeeded() {
        stopEngine()
        guard activeLayers.isEmpty == false else { return }
        startEngine()
    }

    private func startEngine() {
        configureIfNeeded()
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        if engine.isRunning == false {
            try? engine.start()
        }
    }

    private func stopEngine() {
        engine.stop()
        engine.reset()
        sourceNode = nil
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
        engine.mainMixerNode.outputVolume = 0.24
        sourceNode = node
    }

    private func nextSample() -> Double {
        time += 1 / sampleRate
        let white = Double.random(in: -1...1)
        brownState = (brownState + (0.02 * white)).clamped(to: -1...1)
        chantPhase += 1 / sampleRate

        var mix = 0.0
        if activeLayers.contains(.rain) {
            let level = level(for: .rain)
            mix += ((brownState * 0.08) + (white * 0.04)) * level
        }
        if activeLayers.contains(.wind) {
            let level = level(for: .wind)
            let gust = sin(time * 2 * .pi * 0.06) * 0.5 + 0.5
            mix += ((brownState * 0.1 * gust) + (white * 0.015)) * level
        }
        if activeLayers.contains(.whiteNoise) {
            mix += (white * 0.045) * level(for: .whiteNoise)
        }
        if activeLayers.contains(.brownNoise) {
            mix += (brownState * 0.08) * level(for: .brownNoise)
        }
        if activeLayers.contains(.templeChants) {
            let level = level(for: .templeChants)
            let base = sin(chantPhase * 2 * .pi * 136.1) * 0.03
            let overtone = sin(chantPhase * 2 * .pi * 204.15) * 0.016
            let drift = sin(chantPhase * 2 * .pi * 0.07) * 0.5 + 0.5
            mix += ((base + overtone) * (0.55 + (drift * 0.45))) * level
        }

        return mix.clamped(to: -0.9...0.9)
    }
}

private extension Double {
    func clamped(to range: ClosedRange<Double>) -> Double {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
