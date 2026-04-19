import AVFoundation
import AudioToolbox
import SwiftUI
import UIKit

struct PranayamaPlayerView: View {
    let technique: BreathingTechnique
    @Environment(\.dismiss) private var dismiss

    @State private var phase: PranayamaPhase = .inhale
    @State private var round = 1
    @State private var elapsed: TimeInterval = 0
    @State private var timer: Timer?
    @State private var shimmer = false
    @State private var alternateSide: NostrilSide = .left
    @GestureState private var dragOffset: CGFloat = 0
    @StateObject private var soundEngine = PranayamaSoundEngine()
    @StateObject private var cueGuide = PranayamaCueGuide()
    @State private var isClosing = false
    @State private var inhaleDuration = 4
    @State private var holdInDuration = 0
    @State private var exhaleDuration = 4
    @State private var holdOutDuration = 0
    @State private var ratioMode: BreathRatioMode = .default
    @State private var soundLevel = 0.72
    @State private var textureLevel = 0.78
    @State private var bellEnabled = true
    @State private var cueMode: CueGuideMode = .chime
    @State private var didLoadDefaults = false

    private let haptics = PranayamaHaptics()
    private let preferences = BreathingPracticePreferencesStore()

    var body: some View {
        CalmModalContainer {
            ZStack {
                LinearGradient(
                    colors: darkPalette,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                AdaptiveBackground(mood: technique.mood)
                    .opacity(0.34)
            }
        } content: {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    HStack {
                        Capsule()
                            .fill(Color.white.opacity(0.52))
                            .frame(width: 46, height: 6)

                        Spacer()

                        Button {
                            dismissAnimated()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(.white.opacity(0.88))
                                .frame(width: 34, height: 34)
                                .background(Color.white.opacity(0.10))
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 10)

                    VStack(spacing: 10) {
                        Text(technique.name)
                            .font(.system(size: 34, weight: .semibold, design: .serif))
                            .foregroundStyle(.white)
                        Text(technique.focus)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.white.opacity(0.76))
                        Text(technique.guidance)
                            .font(.system(size: 14))
                            .foregroundStyle(.white.opacity(0.72))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }

                    breathingVisual
                        .frame(height: 240)
                        .padding(.vertical, 6)

                    VStack(spacing: 6) {
                        Text(phase.title)
                            .font(.system(size: 28, weight: .semibold, design: .serif))
                            .foregroundStyle(.white)
                        Text(phaseInstruction)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.white.opacity(0.76))
                    }

                    HStack(spacing: 16) {
                        metricPill("Round \(round)/\(technique.rounds)")
                        metricPill("\(remainingSeconds)s left")
                        metricPill("Ratio \(ratioLabel)")
                    }

                    cueRail

                    playbackButton
                    ratioSection
                    soundSection
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 42)
            }
        }
        .opacity(isClosing ? 0 : 1)
        .scaleEffect(isClosing ? 1.02 : 1)
        .blur(radius: isClosing ? 10 : 0)
        .offset(y: dragOffset)
        .gesture(
            DragGesture()
                .updating($dragOffset) { value, state, _ in
                    if value.translation.height > 0 {
                        state = value.translation.height
                    }
                }
                .onEnded { value in
                    if value.translation.height > 120 {
                        dismissAnimated()
                    }
                }
        )
        .onAppear {
            loadDefaultDurationsIfNeeded()
            loadStoredPreferences()
            applySoundSettings()
            soundEngine.updatePhase(phase.enginePhase)
            cueGuide.configure(mode: cueMode)
        }
        .onDisappear {
            stop()
            soundEngine.stop()
            cueGuide.stop()
        }
        .onChange(of: soundLevel) { _, _ in
            applySoundSettings()
            savePreferences()
        }
        .onChange(of: textureLevel) { _, _ in
            applySoundSettings()
            savePreferences()
        }
        .onChange(of: bellEnabled) { _, _ in
            applySoundSettings()
            savePreferences()
        }
        .onChange(of: cueMode) { _, _ in
            cueGuide.configure(mode: cueMode)
            savePreferences()
        }
        .onChange(of: ratioMode) { _, _ in savePreferences() }
        .onChange(of: inhaleDuration) { _, _ in savePreferences() }
        .onChange(of: holdInDuration) { _, _ in savePreferences() }
        .onChange(of: exhaleDuration) { _, _ in savePreferences() }
        .onChange(of: holdOutDuration) { _, _ in savePreferences() }
    }

    private var playbackButton: some View {
        Button {
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            if timer == nil {
                start()
            } else {
                stop()
            }
        } label: {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.16))
                    .frame(width: 96, height: 96)
                Circle()
                    .stroke(Color.white.opacity(0.22), lineWidth: 1)
                    .frame(width: 96, height: 96)
                Image(systemName: timer == nil ? "play.fill" : "pause.fill")
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundStyle(.white)
            }
        }
        .buttonStyle(.plain)
    }

    private var ratioSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Rhythm")
                .font(.system(size: 22, weight: .semibold, design: .serif))
                .foregroundStyle(.white)

            HStack(spacing: 10) {
                ratioModeButton(.default, "Default")
                ratioModeButton(.gentle, "Gentle")
                ratioModeButton(.deep, "Deep")
                ratioModeButton(.custom, "Custom")
            }

            if ratioMode == .custom {
                VStack(spacing: 10) {
                    durationStepper("Inhale", value: $inhaleDuration)
                    durationStepper("Hold", value: $holdInDuration)
                    durationStepper("Exhale", value: $exhaleDuration)
                    durationStepper("Rest", value: $holdOutDuration)
                }
            }
        }
        .padding(18)
        .background(Color.white.opacity(0.08))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.white.opacity(0.10), lineWidth: 0.8)
        )
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private var cueRail: some View {
        HStack(spacing: 10) {
            cueChip("Inhale", isActive: phase == .inhale)
            cueChip("Hold", isActive: phase == .holdIn)
            cueChip("Exhale", isActive: phase == .exhale)
            cueChip("Rest", isActive: phase == .holdOut)
        }
    }

    private var soundSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Sound")
                    .font(.system(size: 22, weight: .semibold, design: .serif))
                    .foregroundStyle(.white)
                Spacer()
                Toggle("", isOn: $bellEnabled)
                    .labelsHidden()
                    .tint(Color.orange.opacity(0.8))
                Text("Bell")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.72))
            }

            HStack(spacing: 10) {
                cueModeButton(.off, "Cue Off")
                cueModeButton(.chime, "Chime")
                cueModeButton(.voice, "Voice")
            }

            sliderRow(title: "Depth", value: $soundLevel)
            sliderRow(title: "Texture", value: $textureLevel)
            Text(technique.soundLabel)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white.opacity(0.66))
        }
        .padding(18)
        .background(Color.white.opacity(0.08))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.white.opacity(0.10), lineWidth: 0.8)
        )
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private func sliderRow(title: String, value: Binding<Double>) -> some View {
        HStack(spacing: 14) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.white.opacity(0.74))
                .frame(width: 58, alignment: .leading)
            Slider(value: value, in: 0...1)
                .tint(Color.orange.opacity(0.85))
            Text("\(Int((value.wrappedValue * 100).rounded()))%")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.74))
                .frame(width: 40, alignment: .trailing)
        }
    }

    private func metricPill(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 13, weight: .semibold, design: .rounded))
            .foregroundStyle(.white.opacity(0.78))
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color.white.opacity(0.08))
            .clipShape(Capsule())
    }

    private func cueChip(_ title: String, isActive: Bool) -> some View {
        Text(title)
            .font(.system(size: 12, weight: .semibold, design: .rounded))
            .foregroundStyle(isActive ? Color.black.opacity(0.82) : .white.opacity(0.72))
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(isActive ? Color.white.opacity(0.94) : Color.white.opacity(0.08))
            .clipShape(Capsule())
    }

    private func cueModeButton(_ mode: CueGuideMode, _ title: String) -> some View {
        Button {
            cueMode = mode
        } label: {
            Text(title)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(cueMode == mode ? Color.black.opacity(0.82) : .white.opacity(0.72))
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(cueMode == mode ? Color.white.opacity(0.94) : Color.white.opacity(0.08))
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func ratioModeButton(_ mode: BreathRatioMode, _ title: String) -> some View {
        Button {
            ratioMode = mode
            applyRatioMode(mode)
        } label: {
            Text(title)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(ratioMode == mode ? Color.black.opacity(0.82) : .white.opacity(0.74))
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(ratioMode == mode ? Color.white.opacity(0.92) : Color.white.opacity(0.10))
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func durationStepper(_ title: String, value: Binding<Int>) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.white.opacity(0.74))
            Spacer()
            Button {
                value.wrappedValue = max(value.wrappedValue - 1, 0)
            } label: {
                Image(systemName: "minus.circle.fill")
                    .foregroundStyle(.white.opacity(0.74))
            }
            .buttonStyle(.plain)
            Text("\(value.wrappedValue)s")
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .frame(width: 40)
            Button {
                value.wrappedValue += 1
            } label: {
                Image(systemName: "plus.circle.fill")
                    .foregroundStyle(.white.opacity(0.74))
            }
            .buttonStyle(.plain)
        }
    }

    private var darkPalette: [Color] {
        switch technique.visualStyle {
        case .square:
            return [Color(red: 0.10, green: 0.13, blue: 0.22), Color(red: 0.15, green: 0.19, blue: 0.30)]
        case .leftRight:
            return [Color(red: 0.08, green: 0.12, blue: 0.22), Color(red: 0.18, green: 0.14, blue: 0.24)]
        case .pulse:
            return [Color(red: 0.18, green: 0.12, blue: 0.10), Color(red: 0.28, green: 0.17, blue: 0.12)]
        case .wave:
            return [Color(red: 0.07, green: 0.13, blue: 0.18), Color(red: 0.10, green: 0.19, blue: 0.25)]
        case .aura:
            return [Color(red: 0.12, green: 0.10, blue: 0.20), Color(red: 0.19, green: 0.13, blue: 0.28)]
        case .cooling:
            return [Color(red: 0.06, green: 0.12, blue: 0.18), Color(red: 0.08, green: 0.18, blue: 0.26)]
        }
    }

    private var phaseInstruction: String {
        switch technique.visualStyle {
        case .square:
            return "Trace the box with your breath and let the corners steady you."
        case .leftRight:
            return alternateSide == .left ? "Left channel active. Moon side softens first." : "Right channel active. Sun side clears and lengthens."
        case .pulse:
            return "Snap the exhale from the belly and let the inhale arrive on its own."
        case .wave:
            return "Let the breath roll like a wave across the back of the throat."
        case .aura:
            return "Hum through the face and let the vibration widen around the head."
        case .cooling:
            return "Breathe in cool and narrow, breathe out soft and long."
        }
    }

    private var ratioLabel: String {
        if technique.name == "Kapalbhati" {
            return "\(inhaleDuration):\(exhaleDuration)"
        }
        return "\(inhaleDuration):\(holdInDuration):\(exhaleDuration):\(holdOutDuration)"
    }

    private var currentDuration: Int {
        switch phase {
        case .inhale: return inhaleDuration
        case .holdIn: return holdInDuration
        case .exhale: return exhaleDuration
        case .holdOut: return holdOutDuration
        }
    }

    private var phaseProgress: Double {
        guard currentDuration > 0 else { return 1 }
        return min(max(elapsed / Double(currentDuration), 0), 1)
    }

    @ViewBuilder
    private var breathingVisual: some View {
        switch technique.visualStyle {
        case .square:
            BoxBreathingVisual(phase: phase, progress: phaseProgress, shimmer: shimmer)
        case .leftRight:
            NadiVisual(phase: phase, progress: phaseProgress, side: alternateSide)
        case .pulse:
            KapalbhatiVisual(progress: phaseProgress, phase: phase)
        case .wave:
            UjjayiVisual(progress: phaseProgress, phase: phase)
        case .aura:
            BhramariVisual(progress: phaseProgress, phase: phase, shimmer: shimmer)
        case .cooling:
            SitaliVisual(progress: phaseProgress, phase: phase)
        }
    }

    private func start() {
        haptics.prepare()
        applySoundSettings()
        soundEngine.start(for: technique)
        soundEngine.updatePhase(phase.enginePhase)
        cueGuide.announce(phase: phase, technique: technique, side: alternateSide)
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            elapsed += 0.05
            shimmer = phase == .holdIn || phase == .holdOut

            if elapsed >= Double(max(currentDuration, 1)) {
                advancePhase()
            }
        }
    }

    private func stop() {
        timer?.invalidate()
        timer = nil
        shimmer = false
        soundEngine.stop()
    }

    private func advancePhase() {
        elapsed = 0
        switch phase {
        case .inhale:
            if holdInDuration > 0 {
                phase = .holdIn
                haptics.holdImpact()
            } else {
                phase = .exhale
                haptics.exhalePulse()
            }
        case .holdIn:
            phase = .exhale
            haptics.exhalePulse()
        case .exhale:
            if holdOutDuration > 0 {
                phase = .holdOut
                haptics.holdImpact()
            } else {
                completeRound()
            }
        case .holdOut:
            completeRound()
        }
        soundEngine.updatePhase(phase.enginePhase)
        cueGuide.announce(phase: phase, technique: technique, side: alternateSide)
    }

    private func completeRound() {
        if round >= technique.rounds {
            soundEngine.triggerRoundBell()
            UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
            timer?.invalidate()
            timer = nil
            shimmer = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.32) {
                soundEngine.stop()
                dismissAnimated()
            }
            return
        }
        soundEngine.triggerRoundBell()
        round += 1
        phase = .inhale
        if technique.visualStyle == .leftRight {
            alternateSide = alternateSide == .left ? .right : .left
        }
        soundEngine.updatePhase(phase.enginePhase)
        cueGuide.announce(phase: phase, technique: technique, side: alternateSide)
    }

    private var remainingSeconds: Int {
        max(currentDuration - Int(elapsed.rounded(.down)), 0)
    }

    private func dismissAnimated() {
        guard isClosing == false else { return }
        withAnimation(.easeInOut(duration: 0.35)) {
            isClosing = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            dismiss()
        }
    }

    private func loadDefaultDurationsIfNeeded() {
        guard didLoadDefaults == false else { return }
        inhaleDuration = technique.inhale ?? 0
        holdInDuration = technique.holdIn ?? 0
        exhaleDuration = technique.exhale ?? 0
        holdOutDuration = technique.holdOut ?? 0
        didLoadDefaults = true
    }

    private func applyRatioMode(_ mode: BreathRatioMode) {
        let baseIn = technique.inhale ?? 0
        let baseHoldIn = technique.holdIn ?? 0
        let baseEx = technique.exhale ?? 0
        let baseHoldOut = technique.holdOut ?? 0

        switch mode {
        case .default:
            inhaleDuration = baseIn
            holdInDuration = baseHoldIn
            exhaleDuration = baseEx
            holdOutDuration = baseHoldOut
        case .gentle:
            inhaleDuration = max(Int((Double(baseIn) * 0.8).rounded()), baseIn == 0 ? 0 : 1)
            holdInDuration = max(Int((Double(baseHoldIn) * 0.8).rounded()), 0)
            exhaleDuration = max(Int((Double(baseEx) * 0.8).rounded()), baseEx == 0 ? 0 : 1)
            holdOutDuration = max(Int((Double(baseHoldOut) * 0.8).rounded()), 0)
        case .deep:
            inhaleDuration = max(Int((Double(baseIn) * 1.25).rounded()), baseIn)
            holdInDuration = max(Int((Double(baseHoldIn) * 1.25).rounded()), baseHoldIn)
            exhaleDuration = max(Int((Double(baseEx) * 1.25).rounded()), baseEx)
            holdOutDuration = max(Int((Double(baseHoldOut) * 1.25).rounded()), baseHoldOut)
        case .custom:
            break
        }
    }

    private func applySoundSettings() {
        soundEngine.setMasterVolume(soundLevel)
        soundEngine.setTextureMix(textureLevel)
        soundEngine.setBellEnabled(bellEnabled)
    }

    private func loadStoredPreferences() {
        guard let stored = preferences.load(for: technique.name) else { return }
        cueMode = stored.cueMode
        ratioMode = stored.ratioMode
        soundLevel = stored.soundLevel
        textureLevel = stored.textureLevel
        bellEnabled = stored.bellEnabled
        inhaleDuration = stored.inhaleDuration
        holdInDuration = stored.holdInDuration
        exhaleDuration = stored.exhaleDuration
        holdOutDuration = stored.holdOutDuration
    }

    private func savePreferences() {
        preferences.save(
            StoredBreathingPracticePreferences(
                cueMode: cueMode,
                ratioMode: ratioMode,
                soundLevel: soundLevel,
                textureLevel: textureLevel,
                bellEnabled: bellEnabled,
                inhaleDuration: inhaleDuration,
                holdInDuration: holdInDuration,
                exhaleDuration: exhaleDuration,
                holdOutDuration: holdOutDuration
            ),
            for: technique.name
        )
    }
}

enum PranayamaBreathingPhase {
    case inhale
    case holdIn
    case exhale
    case holdOut
}

private enum BreathRatioMode: String, Codable {
    case `default`
    case gentle
    case deep
    case custom
}

private enum CueGuideMode: String, Codable {
    case off
    case chime
    case voice
}

private enum PranayamaPhase {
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

    var enginePhase: PranayamaBreathingPhase {
        switch self {
        case .inhale: return .inhale
        case .holdIn: return .holdIn
        case .exhale: return .exhale
        case .holdOut: return .holdOut
        }
    }
}

private enum NostrilSide {
    case left
    case right
}

private final class PranayamaHaptics {
    private let heavy = UIImpactFeedbackGenerator(style: .heavy)
    private let light = UIImpactFeedbackGenerator(style: .light)

    func prepare() {
        heavy.prepare()
        light.prepare()
    }

    func holdImpact() {
        heavy.impactOccurred(intensity: 0.8)
        prepare()
    }

    func exhalePulse() {
        light.impactOccurred(intensity: 0.6)
        prepare()
    }
}

private struct BoxBreathingVisual: View {
    let phase: PranayamaPhase
    let progress: Double
    let shimmer: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 38, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.10), Color.clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 240, height: 240)

            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .stroke(Color.white.opacity(0.18), lineWidth: 2)
                .frame(width: 210, height: 210)

            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .stroke(Color.white.opacity(shimmer ? 0.62 : 0.34), lineWidth: 4)
                .frame(width: 210, height: 210)

            Circle()
                .fill(Color.white.opacity(0.94))
                .frame(width: 18, height: 18)
                .offset(dotOffset)
                .shadow(color: Color.white.opacity(0.55), radius: 14)

            Circle()
                .stroke(Color.white.opacity(shimmer ? 0.24 : 0.10), lineWidth: 10)
                .frame(width: 236, height: 236)
        }
    }

    private var dotOffset: CGSize {
        let edge = 105.0
        switch phase {
        case .inhale:
            return CGSize(width: -edge + (progress * edge * 2), height: -edge)
        case .holdIn:
            return CGSize(width: edge, height: -edge + (progress * edge * 2))
        case .exhale:
            return CGSize(width: edge - (progress * edge * 2), height: edge)
        case .holdOut:
            return CGSize(width: -edge, height: edge - (progress * edge * 2))
        }
    }
}

private struct NadiVisual: View {
    let phase: PranayamaPhase
    let progress: Double
    let side: NostrilSide

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill((side == .left ? Color(red: 0.53, green: 0.73, blue: 0.96) : Color(red: 0.95, green: 0.74, blue: 0.46)).opacity(phase == .inhale ? 0.16 : 0.08))
                    .frame(width: 220, height: 220)
                    .blur(radius: 30)

                Capsule()
                    .fill(Color.white.opacity(0.08))
                    .frame(width: 92, height: 184)

                HStack(spacing: 26) {
                    nostril(active: side == .left, color: Color(red: 0.53, green: 0.73, blue: 0.96))
                    nostril(active: side == .right, color: Color(red: 0.95, green: 0.74, blue: 0.46))
                }

                Circle()
                    .fill((side == .left ? Color(red: 0.53, green: 0.73, blue: 0.96) : Color(red: 0.95, green: 0.74, blue: 0.46)).opacity(0.95))
                    .frame(width: 16, height: 16)
                    .offset(x: side == .left ? -28 : 28, y: airflowOffsetY)
                    .shadow(color: .white.opacity(0.3), radius: 10)
            }

            Text(side == .left ? "Left / Moon" : "Right / Sun")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.84))
        }
    }

    private func nostril(active: Bool, color: Color) -> some View {
        Capsule()
            .fill(active ? color.opacity(phase == .holdIn || phase == .holdOut ? 0.62 : 0.88) : Color.white.opacity(0.12))
            .frame(width: 28, height: 146)
            .overlay(Capsule().stroke(Color.white.opacity(0.16), lineWidth: 1))
    }

    private var airflowOffsetY: CGFloat {
        let track = 58.0
        switch phase {
        case .inhale:
            return track - (progress * track * 2)
        case .holdIn:
            return -track
        case .exhale:
            return -track + (progress * track * 2)
        case .holdOut:
            return track
        }
    }
}

private struct KapalbhatiVisual: View {
    let progress: Double
    let phase: PranayamaPhase

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.orange.opacity(0.10))
                .frame(width: 220, height: 220)
                .blur(radius: 26)

            ForEach(0..<3, id: \.self) { ring in
                Circle()
                    .stroke(Color.orange.opacity(0.35 - Double(ring) * 0.08), lineWidth: 8)
                    .frame(width: 96 + CGFloat(ring * 38), height: 96 + CGFloat(ring * 38))
                    .scaleEffect(phase == .exhale ? 1 + (progress * CGFloat(ring + 1) * 0.12) : 0.96)
            }

            Circle()
                .fill(Color.orange.opacity(phase == .exhale ? 0.82 : 0.36))
                .frame(width: phase == .exhale ? 110 : 78, height: phase == .exhale ? 110 : 78)
        }
    }
}

private struct UjjayiVisual: View {
    let progress: Double
    let phase: PranayamaPhase

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.white.opacity(0.08))
                .frame(width: 196, height: 196)

            Circle()
                .fill(Color.cyan.opacity(0.08))
                .frame(width: 224, height: 224)
                .blur(radius: 24)

            WaveShape(amplitude: phase == .inhale ? 16 : 10, frequency: 1.4)
                .stroke(Color.white.opacity(0.72), lineWidth: 4)
                .frame(width: 184, height: 88)

            Circle()
                .fill(Color.white.opacity(0.92))
                .frame(width: 14, height: 14)
                .offset(x: -64 + (progress * 128), y: 10)
        }
    }
}

private struct BhramariVisual: View {
    let progress: Double
    let phase: PranayamaPhase
    let shimmer: Bool

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.purple.opacity(0.12))
                .frame(width: 230, height: 230)
                .blur(radius: 28)

            ForEach(0..<4, id: \.self) { ring in
                Circle()
                    .stroke(Color.purple.opacity(0.42 - Double(ring) * 0.08), lineWidth: 4)
                    .frame(width: 108 + CGFloat(ring * 28), height: 108 + CGFloat(ring * 28))
                    .scaleEffect(phase == .exhale ? 1 + (progress * CGFloat(ring + 1) * 0.08) : 1)
            }

            Circle()
                .fill(Color.purple.opacity(shimmer ? 0.55 : 0.28))
                .frame(width: 120, height: 120)
                .shadow(color: Color.purple.opacity(0.4), radius: 22)
        }
    }
}

private struct SitaliVisual: View {
    let progress: Double
    let phase: PranayamaPhase

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.cyan.opacity(0.10))
                .frame(width: 226, height: 226)
                .blur(radius: 26)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color(red: 0.80, green: 0.92, blue: 1.0), Color(red: 0.42, green: 0.70, blue: 0.94)],
                        center: .center,
                        startRadius: 14,
                        endRadius: 120
                    )
                )
                .frame(width: 200, height: 200)
                .scaleEffect(phase == .inhale ? 1.08 : 1.0 - (progress * 0.16))

            Image(systemName: "snowflake")
                .font(.system(size: 28, weight: .medium))
                .foregroundStyle(.white.opacity(0.88))
        }
    }
}

private struct WaveShape: Shape {
    var amplitude: CGFloat
    var frequency: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let midY = rect.midY
        path.move(to: CGPoint(x: rect.minX, y: midY))

        for x in stride(from: rect.minX, through: rect.maxX, by: 1) {
            let relativeX = (x - rect.minX) / rect.width
            let y = midY + sin(relativeX * .pi * 2 * frequency) * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
        }

        return path
    }
}

private struct StoredBreathingPracticePreferences: Codable {
    let cueMode: CueGuideMode
    let ratioMode: BreathRatioMode
    let soundLevel: Double
    let textureLevel: Double
    let bellEnabled: Bool
    let inhaleDuration: Int
    let holdInDuration: Int
    let exhaleDuration: Int
    let holdOutDuration: Int
}

private struct BreathingPracticePreferencesStore {
    private let defaults = UserDefaults.standard
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    func load(for techniqueName: String) -> StoredBreathingPracticePreferences? {
        guard let data = defaults.data(forKey: key(for: techniqueName)) else { return nil }
        return try? decoder.decode(StoredBreathingPracticePreferences.self, from: data)
    }

    func save(_ preferences: StoredBreathingPracticePreferences, for techniqueName: String) {
        guard let data = try? encoder.encode(preferences) else { return }
        defaults.set(data, forKey: key(for: techniqueName))
    }

    private func key(for techniqueName: String) -> String {
        "zenengine.breathprefs.\(techniqueName)"
    }
}

@MainActor
private final class PranayamaCueGuide: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    private let synth = AVSpeechSynthesizer()
    private var mode: CueGuideMode = .off

    override init() {
        super.init()
        synth.delegate = self
    }

    func configure(mode: CueGuideMode) {
        self.mode = mode
        if mode != .voice, synth.isSpeaking {
            synth.stopSpeaking(at: .immediate)
        }
    }

    func announce(phase: PranayamaPhase, technique: BreathingTechnique, side: NostrilSide) {
        switch mode {
        case .off:
            return
        case .chime:
            playCueTone(for: phase)
        case .voice:
            let text = phrase(for: phase, technique: technique, side: side)
            let utterance = AVSpeechUtterance(string: text)
            utterance.rate = 0.42
            utterance.pitchMultiplier = 0.92
            utterance.volume = 0.6
            utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
            if synth.isSpeaking {
                synth.stopSpeaking(at: .immediate)
            }
            synth.speak(utterance)
        }
    }

    func stop() {
        if synth.isSpeaking {
            synth.stopSpeaking(at: .immediate)
        }
    }

    private func phrase(for phase: PranayamaPhase, technique: BreathingTechnique, side: NostrilSide) -> String {
        switch technique.visualStyle {
        case .leftRight:
            switch phase {
            case .inhale:
                return side == .left ? "Inhale left" : "Inhale right"
            case .holdIn:
                return "Hold softly"
            case .exhale:
                return side == .left ? "Exhale right" : "Exhale left"
            case .holdOut:
                return "Rest"
            }
        default:
            switch phase {
            case .inhale: return "Inhale"
            case .holdIn: return "Hold"
            case .exhale: return "Exhale"
            case .holdOut: return "Rest"
            }
        }
    }

    private func playCueTone(for phase: PranayamaPhase) {
        let systemID: SystemSoundID
        switch phase {
        case .inhale:
            systemID = 1104
        case .holdIn, .holdOut:
            systemID = 1156
        case .exhale:
            systemID = 1103
        }
        AudioServicesPlaySystemSound(systemID)
    }
}
