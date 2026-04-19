import AVFoundation
import SwiftUI

struct FlowTimerView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var mode: FlowDurationPreset = .focus25
    @State private var stage: FlowStage = .idle
    @State private var timeRemaining: TimeInterval = FlowDurationPreset.focus25.workDuration
    @State private var phase: PranayamaBreathingPhase = .inhale
    @State private var phaseElapsed: TimeInterval = 0
    @State private var round = 1
    @State private var timer: Timer?
    @StateObject private var bellPlayer = SoftBellPlayer()

    private let resetTechnique = BreathingCatalog.techniques.first { $0.name == "Sama Vritti" }!

    var body: some View {
        NavigationStack {
            CalmModalContainer {
                AdaptiveBackground(mood: stage == .reset ? .dawn : .mint)
            } content: {
                VStack(spacing: 24) {
                    capsuleHandle

                    VStack(spacing: 8) {
                        Text("Flow State")
                            .font(.system(size: 36, weight: .semibold, design: .serif))
                            .foregroundStyle(ZenTheme.ink)
                        Text(stage.subtitle)
                            .font(.system(size: 15))
                            .foregroundStyle(ZenTheme.subtleInk)
                            .multilineTextAlignment(.center)
                    }

                    if stage == .idle || stage == .completed {
                        presetPicker
                    }

                    ZStack {
                        Circle()
                            .stroke(Color.white.opacity(0.22), lineWidth: 16)
                            .frame(width: 250, height: 250)

                        Circle()
                            .trim(from: 0, to: progress)
                            .stroke(
                                ZenTheme.sunsetGlow,
                                style: StrokeStyle(lineWidth: 16, lineCap: .round)
                            )
                            .rotationEffect(.degrees(-90))
                            .frame(width: 250, height: 250)

                        if stage == .reset {
                            RoundedRectangle(cornerRadius: 40, style: .continuous)
                                .fill(Color.white.opacity(0.22))
                                .frame(width: 152, height: 152)
                                .scaleEffect(phase == .inhale ? 0.84 + (phaseProgress * 0.24) : phase == .exhale ? 1.08 - (phaseProgress * 0.24) : 1.08)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 40, style: .continuous)
                                        .stroke(Color.white.opacity(0.58), lineWidth: 2)
                                )
                        } else {
                            VStack(spacing: 8) {
                                Text(timeString(timeRemaining))
                                    .font(.system(size: 42, weight: .bold, design: .rounded))
                                    .foregroundStyle(ZenTheme.ink)
                                Text(stage == .focus ? "Deep work" : stage == .completed ? "Ready again" : "Cognitive reset")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(ZenTheme.subtleInk)
                            }
                        }
                    }

                    if stage == .reset {
                        VStack(spacing: 8) {
                            Text("Cognitive Reset")
                                .font(.system(size: 28, weight: .semibold, design: .serif))
                                .foregroundStyle(ZenTheme.ink)
                            Text(resetLabel)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(ZenTheme.textSecondary)
                            Text("Round \(round) of \(resetRounds)")
                                .font(.system(size: 13))
                                .foregroundStyle(ZenTheme.subtleInk)
                        }
                    }

                    controls

                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)
            }
            .navigationBarHidden(true)
            .onDisappear {
                stop()
                bellPlayer.stop()
            }
        }
    }

    private var capsuleHandle: some View {
        Capsule()
            .fill(Color.white.opacity(0.6))
            .frame(width: 46, height: 6)
            .padding(.top, 6)
    }

    private var presetPicker: some View {
        HStack(spacing: 10) {
            ForEach(FlowDurationPreset.allCases, id: \.self) { preset in
                Button {
                    mode = preset
                    timeRemaining = preset.workDuration
                } label: {
                    Text(preset.title)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(mode == preset ? ZenTheme.ink : ZenTheme.subtleInk)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(mode == preset ? Color.white.opacity(0.5) : Color.white.opacity(0.18))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }

    @ViewBuilder
    private var controls: some View {
        if stage == .idle {
            primaryButton("Start Focus Cycle", action: startFocus)
        } else if stage == .focus || stage == .reset {
            HStack(spacing: 12) {
                primaryButton(timer == nil ? "Resume" : "Pause", action: togglePause)
                secondaryButton("End", action: endCycle)
            }
        } else {
            VStack(spacing: 12) {
                primaryButton("Start Next Flow", action: startFocus)
                secondaryButton("Close", action: { dismiss() })
            }
        }
    }

    private var progress: Double {
        switch stage {
        case .idle:
            return 1
        case .focus:
            let total = max(mode.workDuration, 1)
            return max(timeRemaining / total, 0)
        case .reset:
            let total = Double(resetRounds * roundDuration)
            let elapsedInReset = Double((round - 1) * roundDuration) + phaseElapsed + elapsedIntoPhasePrefix
            return max(1 - (elapsedInReset / max(total, 1)), 0)
        case .completed:
            return 1
        }
    }

    private var phaseProgress: Double {
        let duration = max(duration(for: phase), 1)
        return min(max(phaseElapsed / Double(duration), 0), 1)
    }

    private var resetLabel: String {
        switch phase {
        case .inhale: return "Inhale"
        case .holdIn: return "Hold"
        case .exhale: return "Exhale"
        case .holdOut: return "Hold"
        }
    }

    private var elapsedIntoPhasePrefix: Double {
        switch phase {
        case .inhale:
            return 0
        case .holdIn:
            return Double(resetTechnique.inhale ?? 0)
        case .exhale:
            return Double((resetTechnique.inhale ?? 0) + (resetTechnique.holdIn ?? 0))
        case .holdOut:
            return Double((resetTechnique.inhale ?? 0) + (resetTechnique.holdIn ?? 0) + (resetTechnique.exhale ?? 0))
        }
    }

    private var roundDuration: Int {
        (resetTechnique.inhale ?? 0) + (resetTechnique.holdIn ?? 0) + (resetTechnique.exhale ?? 0) + (resetTechnique.holdOut ?? 0)
    }

    private var resetRounds: Int {
        mode.resetRounds
    }

    private func startFocus() {
        stop()
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        stage = .focus
        timeRemaining = mode.workDuration
        timer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { _ in
            timeRemaining -= 0.2
            if timeRemaining <= 0 {
                launchReset()
            }
        }
    }

    private func launchReset() {
        bellPlayer.trigger()
        timer?.invalidate()
        timer = nil
        stage = .reset
        phase = .inhale
        phaseElapsed = 0
        round = 1

        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            phaseElapsed += 0.05
            if phaseElapsed >= Double(max(duration(for: phase), 1)) {
                advanceResetPhase()
            }
        }
    }

    private func advanceResetPhase() {
        phaseElapsed = 0
        switch phase {
        case .inhale:
            phase = .holdIn
        case .holdIn:
            phase = .exhale
        case .exhale:
            phase = .holdOut
        case .holdOut:
            if round >= resetRounds {
                bellPlayer.trigger()
                stop()
                stage = .completed
            } else {
                round += 1
                phase = .inhale
            }
        }
    }

    private func duration(for phase: PranayamaBreathingPhase) -> Int {
        switch phase {
        case .inhale:
            return resetTechnique.inhale ?? 0
        case .holdIn:
            return resetTechnique.holdIn ?? 0
        case .exhale:
            return resetTechnique.exhale ?? 0
        case .holdOut:
            return resetTechnique.holdOut ?? 0
        }
    }

    private func togglePause() {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        if timer == nil {
            resume()
        } else {
            stop()
        }
    }

    private func resume() {
        if stage == .focus {
            timer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { _ in
                timeRemaining -= 0.2
                if timeRemaining <= 0 {
                    launchReset()
                }
            }
        } else if stage == .reset {
            timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
                phaseElapsed += 0.05
                if phaseElapsed >= Double(max(duration(for: phase), 1)) {
                    advanceResetPhase()
                }
            }
        }
    }

    private func endCycle() {
        stop()
        stage = .completed
    }

    private func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func primaryButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(ZenTheme.ink)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.white.opacity(0.56))
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func secondaryButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(ZenTheme.subtleInk)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.white.opacity(0.2))
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func timeString(_ time: TimeInterval) -> String {
        let whole = max(Int(time.rounded(.down)), 0)
        return String(format: "%02d:%02d", whole / 60, whole % 60)
    }
}

private enum FlowStage {
    case idle
    case focus
    case reset
    case completed

    var subtitle: String {
        switch self {
        case .idle:
            return "Work with a softer rhythm, then clear the mental cache with a breathing reset."
        case .focus:
            return "One uninterrupted block of focused work."
        case .reset:
            return "Cognitive Reset with Sama Vritti."
        case .completed:
            return "The reset is complete. Start the next focus block when you are ready."
        }
    }
}

private enum FlowDurationPreset: CaseIterable {
    case focus25
    case focus10
    case focus1

    var title: String {
        switch self {
        case .focus25: return "25m"
        case .focus10: return "10m"
        case .focus1: return "1m test"
        }
    }

    var workDuration: TimeInterval {
        switch self {
        case .focus25: return 25 * 60
        case .focus10: return 10 * 60
        case .focus1: return 60
        }
    }

    var resetRounds: Int {
        switch self {
        case .focus25: return 11
        case .focus10: return 6
        case .focus1: return 2
        }
    }
}

@MainActor
private final class SoftBellPlayer: ObservableObject {
    private let engine = AVAudioEngine()
    private var sourceNode: AVAudioSourceNode?
    private var time: Double = 0
    private let sampleRate: Double = 44_100
    private var bellAmplitude: Double = 0

    func trigger() {
        configureIfNeeded()
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        if engine.isRunning == false {
            try? engine.start()
        }
        bellAmplitude = 1
    }

    func stop() {
        engine.stop()
        engine.reset()
        sourceNode = nil
        bellAmplitude = 0
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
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
        engine.mainMixerNode.outputVolume = 0.28
        sourceNode = node
    }

    private func nextSample() -> Double {
        time += 1 / sampleRate
        guard bellAmplitude > 0.0001 else { return 0 }

        let bowl = (
            sin(time * 2 * .pi * 432) * 0.06 +
            sin(time * 2 * .pi * 648) * 0.03 +
            sin(time * 2 * .pi * 864) * 0.02
        ) * bellAmplitude

        bellAmplitude *= 0.9991
        return bowl
    }
}
