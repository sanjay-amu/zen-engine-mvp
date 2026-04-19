import SwiftUI
import UIKit

struct BreathPacingView: View {
    let pattern: BreathPattern

    @State private var phase: BreathPhase = .inhale
    @State private var phaseElapsed: TimeInterval = 0
    @State private var lastTick = Date()
    @State private var timer: Timer?

    private let haptics = BreathHaptics()

    var body: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.white.opacity(0.88),
                                colorForPhase.opacity(0.60),
                                colorForPhase.opacity(0.18)
                            ],
                            center: .center,
                            startRadius: 12,
                            endRadius: 140
                        )
                    )
                    .frame(width: 150, height: 150)
                    .scaleEffect(scaleForPhase)

                Circle()
                    .stroke(Color.white.opacity(0.22), lineWidth: 1)
                    .frame(width: 220, height: 220)
            }
            .padding(.vertical, 14)

            Text(phase.title)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            Text(phaseCue)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(ZenTheme.textSecondary)

            Text("\(remainingSeconds)s")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(ZenTheme.accent)
        }
        .onAppear(perform: startTimer)
        .onDisappear(perform: stopTimer)
    }

    private var currentDuration: Int {
        switch phase {
        case .inhale:
            return pattern.inhaleSeconds
        case .holdIn:
            return pattern.holdAfterInhaleSeconds
        case .exhale:
            return pattern.exhaleSeconds
        case .holdOut:
            return pattern.holdAfterExhaleSeconds
        }
    }

    private var remainingSeconds: Int {
        max(currentDuration - Int(phaseElapsed.rounded(.down)), 0)
    }

    private var phaseProgress: Double {
        guard currentDuration > 0 else { return 1 }
        return min(max(phaseElapsed / Double(currentDuration), 0), 1)
    }

    private var scaleForPhase: CGFloat {
        switch phase {
        case .inhale:
            return 0.82 + (0.38 * phaseProgress)
        case .holdIn:
            return 1.20
        case .exhale:
            return 1.20 - (0.38 * phaseProgress)
        case .holdOut:
            return 0.82
        }
    }

    private var colorForPhase: Color {
        switch phase {
        case .inhale:
            return Color(red: 0.55, green: 0.83, blue: 0.78)
        case .holdIn:
            return Color(red: 0.66, green: 0.70, blue: 0.91)
        case .exhale:
            return Color(red: 0.95, green: 0.64, blue: 0.41)
        case .holdOut:
            return Color(red: 0.48, green: 0.52, blue: 0.78)
        }
    }

    private var phaseCue: String {
        switch phase {
        case .inhale:
            return "Draw the breath in gently through the nose."
        case .holdIn:
            return "Pause without gripping."
        case .exhale:
            return "Let the exhale lengthen and soften the body."
        case .holdOut:
            return "Rest in the empty space."
        }
    }

    private func startTimer() {
        haptics.prepare()
        lastTick = Date()
        haptics.pulse(for: phase)
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            let now = Date()
            phaseElapsed += now.timeIntervalSince(lastTick)
            lastTick = now

            if phaseElapsed >= Double(currentDuration) {
                advancePhase()
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func advancePhase() {
        phaseElapsed = 0
        switch phase {
        case .inhale:
            phase = pattern.holdAfterInhaleSeconds > 0 ? .holdIn : .exhale
        case .holdIn:
            phase = .exhale
        case .exhale:
            phase = pattern.holdAfterExhaleSeconds > 0 ? .holdOut : .inhale
        case .holdOut:
            phase = .inhale
        }
        haptics.pulse(for: phase)
    }
}

private enum BreathPhase {
    case inhale
    case holdIn
    case exhale
    case holdOut

    var title: String {
        switch self {
        case .inhale: return "Inhale"
        case .holdIn: return "Hold"
        case .exhale: return "Exhale"
        case .holdOut: return "Rest"
        }
    }
}

private final class BreathHaptics {
    private let soft = UIImpactFeedbackGenerator(style: .soft)
    private let light = UIImpactFeedbackGenerator(style: .light)
    private let rigid = UIImpactFeedbackGenerator(style: .rigid)

    func prepare() {
        soft.prepare()
        light.prepare()
        rigid.prepare()
    }

    func pulse(for phase: BreathPhase) {
        switch phase {
        case .inhale:
            soft.impactOccurred(intensity: 0.5)
        case .holdIn, .holdOut:
            rigid.impactOccurred(intensity: 0.35)
        case .exhale:
            light.impactOccurred(intensity: 0.65)
        }
        prepare()
    }
}
