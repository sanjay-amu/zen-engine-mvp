import AVFoundation
import Foundation
import QuartzCore

@MainActor
final class OnboardingIntroSoundscape: ObservableObject {
    private let engine = AVAudioEngine()
    private var sourceNode: AVAudioSourceNode?
    private let sampleRate: Double = 44_100
    private var time: Double = 0
    private var windState: Double = 0
    private var active = false
    private var startedAt: CFTimeInterval = 0

    func play() {
        configureIfNeeded()
        startedAt = CACurrentMediaTime()
        active = true
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        if engine.isRunning == false {
            try? engine.start()
        }
    }

    func stop() {
        active = false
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
        engine.mainMixerNode.outputVolume = 0.22
        sourceNode = node
    }

    private func nextSample() -> Double {
        guard active else { return 0 }

        time += 1 / sampleRate
        let elapsed = CACurrentMediaTime() - startedAt
        if elapsed > 3.2 {
            active = false
            return 0
        }

        let white = Double.random(in: -1...1)
        windState = (windState + (0.02 * white)).clamped(to: -1...1)

        let envelope = min(elapsed / 0.35, 1) * max(1 - ((elapsed - 2.3) / 0.9), 0)
        let wind = (windState * 0.05 + white * 0.02) * envelope

        let bird1 = chirp(base: 1320, rate: 1.7, elapsed: elapsed, offset: 0.18) * 0.13
        let bird2 = chirp(base: 1580, rate: 2.1, elapsed: elapsed, offset: 0.86) * 0.1
        let chime = bell(elapsed: elapsed, trigger: 1.05) * 0.16

        return (wind + bird1 + bird2 + chime).clamped(to: -0.9...0.9)
    }

    private func chirp(base: Double, rate: Double, elapsed: Double, offset: Double) -> Double {
        let local = elapsed - offset
        guard local > 0, local < 0.18 else { return 0 }
        let sweep = base + (sin(local * .pi * rate * 2) * 220)
        let env = max(1 - (local / 0.18), 0)
        return sin(time * 2 * .pi * sweep) * env
    }

    private func bell(elapsed: Double, trigger: Double) -> Double {
        let local = elapsed - trigger
        guard local > 0, local < 1.2 else { return 0 }
        let env = exp(-local * 3.4)
        return (
            sin(time * 2 * .pi * 880) * 0.7 +
            sin(time * 2 * .pi * 1320) * 0.24
        ) * env
    }
}

private extension Double {
    func clamped(to range: ClosedRange<Double>) -> Double {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
