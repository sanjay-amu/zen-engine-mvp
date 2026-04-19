import SwiftUI

struct BreathingCatalogView: View {
    let techniques: [BreathingTechnique]
    let onSelect: (BreathingTechnique) -> Void

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.09, green: 0.12, blue: 0.20),
                        Color(red: 0.14, green: 0.15, blue: 0.28),
                        Color(red: 0.19, green: 0.14, blue: 0.20)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                AdaptiveBackground(mood: .indigo)
                    .opacity(0.30)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Pranayama Master")
                                .font(.system(size: 38, weight: .semibold, design: .serif))
                                .foregroundStyle(.white)
                            Text("A catalog of breathing practices with distinct rhythm, visual cue, and nervous-system effect.")
                                .font(.system(size: 15))
                                .foregroundStyle(.white.opacity(0.72))
                        }
                        .padding(.top, 18)

                        ForEach(techniques) { technique in
                            Button {
                                onSelect(technique)
                            } label: {
                                FrostedCard {
                                    HStack(spacing: 16) {
                                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                                            .fill(ZenTheme.gradient(for: technique.mood))
                                            .frame(width: 68, height: 68)
                                            .overlay(
                                                Image(systemName: technique.icon)
                                                    .font(.system(size: 24, weight: .semibold))
                                                    .foregroundStyle(.white)
                                            )

                                        VStack(alignment: .leading, spacing: 6) {
                                            Text(technique.name)
                                                .font(.system(size: 22, weight: .semibold, design: .serif))
                                                .foregroundStyle(.white)
                                            Text(technique.focus)
                                                .font(.system(size: 13, weight: .semibold))
                                                .foregroundStyle(.white.opacity(0.72))
                                            Text(ratioText(for: technique))
                                                .font(.system(size: 13))
                                                .foregroundStyle(.white.opacity(0.64))
                                        }

                                        Spacer()
                                    }
                                }
                                .overlay(
                                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                                        .stroke(Color.white.opacity(0.08), lineWidth: 0.8)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(20)
                    .padding(.bottom, 120)
                }
            }
            .navigationBarHidden(true)
        }
    }

    private func ratioText(for technique: BreathingTechnique) -> String {
        if technique.name == "Kapalbhati" {
            return "Passive In : Forceful Ex"
        }

        let inhale = technique.inhale ?? 0
        let holdIn = technique.holdIn ?? 0
        let exhale = technique.exhale ?? 0
        let holdOut = technique.holdOut ?? 0
        return "\(inhale):\(holdIn):\(exhale):\(holdOut)"
    }
}
