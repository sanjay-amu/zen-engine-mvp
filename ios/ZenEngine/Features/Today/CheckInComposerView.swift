import SwiftUI

struct CheckInComposerView: View {
    @Binding var checkIn: CheckInInput
    let isLoading: Bool
    let onSubmit: () -> Void
    @StateObject private var voiceController = VoiceCheckInController()

    var body: some View {
        FrostedCard {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Quick check-in")
                        .font(.system(size: 28, weight: .semibold, design: .serif))
                        .foregroundStyle(ZenTheme.ink)

                    Text("Type what is going on, add body signals, and tune the sliders if needed.")
                        .font(.system(size: 14))
                        .foregroundStyle(ZenTheme.textSecondary)
                }

                Picker("Input source", selection: $checkIn.source) {
                    ForEach(CheckInSource.allCases) { source in
                        Text(source.rawValue.capitalized).tag(source)
                    }
                }
                .pickerStyle(.segmented)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Breath mode")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(ZenTheme.ink)

                    Picker("Breath mode", selection: $checkIn.breathTechnique) {
                        ForEach(BreathTechnique.allCases) { technique in
                            Text(technique.title).tag(technique)
                        }
                    }
                    .pickerStyle(.menu)
                }

                if checkIn.source == .voice {
                    voiceCapture
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Stress")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(ZenTheme.ink)
                    Slider(value: $checkIn.stress, in: 0...1)
                        .tint(Color(red: 0.92, green: 0.56, blue: 0.42))

                    Text("Energy")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(ZenTheme.ink)
                    Slider(value: $checkIn.energy, in: 0...1)
                        .tint(Color(red: 0.59, green: 0.86, blue: 0.82))
                }

                bodyFlags

                TextField("A bit stiff from sitting all day.", text: $checkIn.note, axis: .vertical)
                    .lineLimit(3...6)
                    .padding(14)
                    .background(Color.white.opacity(0.22))
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .foregroundStyle(ZenTheme.ink)
                    .onChange(of: voiceController.transcript) { _, newValue in
                        if checkIn.source == .voice, newValue.isEmpty == false {
                            checkIn.note = newValue
                        }
                    }

                Button(isLoading ? "Building..." : "Build My Session") {
                    onSubmit()
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(isLoading)
            }
        }
    }

    private var voiceCapture: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Button(voiceController.state.actionTitle) {
                    toggleVoiceCapture()
                }
                .buttonStyle(SecondaryButtonStyle())

                if voiceController.transcript.isEmpty == false {
                    Button("Clear") {
                        voiceController.clear()
                        checkIn.note = ""
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }
            }

            Text(voiceController.errorMessage ?? voiceController.state.helperText)
                .font(.system(size: 13))
                .foregroundStyle(voiceController.errorMessage == nil ? ZenTheme.textSecondary : Color.orange)

            if voiceController.transcript.isEmpty == false {
                Text(voiceController.transcript)
                    .font(.system(size: 14))
                    .foregroundStyle(ZenTheme.ink)
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.white.opacity(0.22))
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            }
        }
    }

    private var bodyFlags: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Body signals")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(ZenTheme.ink)

            FlowLayout(items: BodyFlag.allCases) { flag in
                let isSelected = checkIn.bodyFlags.contains(flag)
                Button(flag.title) {
                    toggle(flag)
                }
                .font(.system(size: 13, weight: .medium))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(isSelected ? ZenTheme.sunsetGlow.opacity(0.55) : Color.white.opacity(0.22))
                .overlay(
                    Capsule()
                        .stroke(Color.white.opacity(isSelected ? 0.55 : 0.25), lineWidth: 0.8)
                )
                .clipShape(Capsule())
                .foregroundStyle(ZenTheme.ink)
            }
        }
    }

    private func toggle(_ flag: BodyFlag) {
        if let index = checkIn.bodyFlags.firstIndex(of: flag) {
            checkIn.bodyFlags.remove(at: index)
        } else {
            checkIn.bodyFlags.append(flag)
        }
    }

    private func toggleVoiceCapture() {
        if voiceController.state == .recording {
            voiceController.stop()
        } else {
            Task {
                await voiceController.start()
            }
        }
    }
}
