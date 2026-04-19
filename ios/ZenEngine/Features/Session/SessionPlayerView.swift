import SwiftUI

struct SessionPlayerView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var appState: AppState

    let recommendation: SessionRecommendation

    @State private var currentStepIndex = 0
    @State private var feedback = 5
    @StateObject private var soundscape = SoundscapeEngine()

    var body: some View {
        NavigationStack {
            ZStack {
                AdaptiveBackground(mood: recommendation.mood)

                VStack(alignment: .leading, spacing: 22) {
                    FrostedCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(recommendation.title)
                                .font(.system(size: 34, weight: .semibold, design: .serif))
                                .foregroundStyle(ZenTheme.ink)

                            Text(recommendation.coachPrompt)
                                .font(.system(size: 14))
                                .foregroundStyle(ZenTheme.textSecondary)

                            Text("Step \(currentStepIndex + 1) of \(recommendation.steps.count)")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(ZenTheme.textSecondary)
                        }
                    }

                    FrostedCard {
                        let step = recommendation.steps[currentStepIndex]
                        VStack(alignment: .leading, spacing: 12) {
                            Text(step.title)
                                .font(.system(size: 28, weight: .semibold, design: .serif))
                                .foregroundStyle(ZenTheme.ink)

                            Text(step.detail)
                                .font(.system(size: 16))
                                .foregroundStyle(ZenTheme.textSecondary)

                            if let pattern = step.breathPattern, step.kind == .breath {
                                ambientControls
                                BreathPacingView(pattern: pattern)
                            } else {
                                Text("\(step.durationSeconds) sec")
                                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                                    .foregroundStyle(ZenTheme.accent)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    HStack(spacing: 12) {
                        Button("Previous") {
                            currentStepIndex = max(currentStepIndex - 1, 0)
                        }
                        .buttonStyle(SecondaryButtonStyle())
                        .disabled(currentStepIndex == 0)

                        Button(currentStepIndex == recommendation.steps.count - 1 ? "Finish" : "Next") {
                            if currentStepIndex == recommendation.steps.count - 1 {
                                appState.completeSession(recommendation, feedback: feedback)
                                dismiss()
                            } else {
                                currentStepIndex += 1
                            }
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    }

                    FrostedCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("How did that feel?")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(ZenTheme.ink)

                            Slider(value: Binding(
                                get: { Double(feedback) },
                                set: { feedback = Int($0.rounded()) }
                            ), in: 1...5, step: 1)
                            .tint(ZenTheme.accent)

                            Text("Feedback: \(feedback)/5")
                                .foregroundStyle(ZenTheme.textSecondary)
                        }
                    }

                    Spacer()
                }
                .padding(20)
            }
            .onAppear {
                soundscape.selectedMode = recommendation.defaultSoundscape
                soundscape.start()
            }
            .onDisappear {
                soundscape.stop()
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundStyle(ZenTheme.ink)
                }
            }
        }
    }

    private var ambientControls: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Ambient sound")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(ZenTheme.ink)

            Picker("Ambient sound", selection: $soundscape.selectedMode) {
                ForEach(SoundscapeMode.allCases) { mode in
                    Text(mode.title).tag(mode)
                }
            }
            .pickerStyle(.segmented)

            Text("Generated on-device for now. Richer AI soundscapes can be layered in later.")
                .font(.system(size: 12))
                .foregroundStyle(ZenTheme.textSecondary)
        }
    }
}
