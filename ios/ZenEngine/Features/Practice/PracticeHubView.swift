import SwiftUI

struct PracticeHubView: View {
    let techniques: [BreathingTechnique]
    let lastTechnique: BreathingTechnique?
    @ObservedObject var atmosphereMixer: AtmosphereMixerEngine
    let onSelectTechnique: (BreathingTechnique) -> Void

    var body: some View {
        NavigationStack {
            ZStack {
                AdaptiveBackground(mood: .amber)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 24) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Practice")
                                .font(.system(size: 38, weight: .semibold, design: .serif))
                                .foregroundStyle(ZenTheme.ink)
                            Text("Breath, skill, and active tools for the body and working mind.")
                                .font(.system(size: 15))
                                .foregroundStyle(ZenTheme.subtleInk)
                        }
                        .padding(.top, 18)

                        if let lastTechnique {
                            VStack(alignment: .leading, spacing: 16) {
                                sectionTitle("Continue Your Breath", "Return to the practice you used most recently.")
                                Button {
                                    onSelectTechnique(lastTechnique)
                                } label: {
                                    ZStack(alignment: .bottomLeading) {
                                        RoundedRectangle(cornerRadius: 32, style: .continuous)
                                            .fill(
                                                LinearGradient(
                                                    colors: continueGradient(for: lastTechnique),
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                            .frame(height: 214)

                                        Circle()
                                            .fill(Color.white.opacity(0.18))
                                            .frame(width: 140, height: 140)
                                            .blur(radius: 20)
                                            .offset(x: 120, y: -44)

                                        HStack(spacing: 18) {
                                            VStack(alignment: .leading, spacing: 8) {
                                                Text("Last practice")
                                                    .font(.system(size: 12, weight: .semibold))
                                                    .foregroundStyle(.white.opacity(0.78))
                                                Text(lastTechnique.name)
                                                    .font(.system(size: 31, weight: .semibold, design: .serif))
                                                    .foregroundStyle(.white)
                                                Text(lastTechnique.guidance)
                                                    .font(.system(size: 14))
                                                    .foregroundStyle(.white.opacity(0.84))
                                                    .lineLimit(3)
                                            }

                                            Spacer()

                                            Circle()
                                                .fill(Color.white.opacity(0.20))
                                                .frame(width: 86, height: 86)
                                                .overlay(
                                                    Image(systemName: lastTechnique.icon)
                                                        .font(.system(size: 30, weight: .semibold))
                                                        .foregroundStyle(.white)
                                                )
                                        }
                                        .padding(22)
                                        .background(.ultraThinMaterial.opacity(0.18))
                                        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                                        .padding(12)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        VStack(alignment: .leading, spacing: 16) {
                            sectionTitle("Breath Lab", "Every pranayama with its own visual rhythm.")
                            ForEach(techniques) { technique in
                                Button {
                                    onSelectTechnique(technique)
                                } label: {
                                    FrostedCard {
                                        HStack(spacing: 16) {
                                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                                .fill(ZenTheme.gradient(for: technique.mood))
                                                .frame(width: 64, height: 64)
                                                .overlay(
                                                    Image(systemName: technique.icon)
                                                        .font(.system(size: 22, weight: .semibold))
                                                        .foregroundStyle(.white)
                                                )

                                            VStack(alignment: .leading, spacing: 6) {
                                                Text(technique.name)
                                                    .font(.system(size: 22, weight: .semibold, design: .serif))
                                                    .foregroundStyle(ZenTheme.ink)
                                                Text(technique.guidance)
                                                    .font(.system(size: 13))
                                                    .foregroundStyle(ZenTheme.textSecondary)
                                                    .lineLimit(2)
                                            }
                                            Spacer()
                                        }
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        VStack(alignment: .leading, spacing: 16) {
                            sectionTitle("Creative Flows", "Focused tools that turn stress into regulation.")

                            NavigationLink {
                                FlowTimerView()
                            } label: {
                                PracticeFeatureCard(
                                    title: "Flow State Pomodoro",
                                    subtitle: "Work block, singing bowl, then cognitive reset.",
                                    icon: "timer",
                                    mood: .mint
                                )
                            }
                            .buttonStyle(.plain)

                            NavigationLink {
                                BioPulseView()
                            } label: {
                                PracticeFeatureCard(
                                    title: "Bio-Pulse",
                                    subtitle: "Fingertip camera biofeedback with color calming.",
                                    icon: "heart.text.square",
                                    mood: .amber
                                )
                            }
                            .buttonStyle(.plain)
                        }

                        VStack(alignment: .leading, spacing: 16) {
                            sectionTitle("Ambient Work", "Soundscapes that can keep running beneath your day.")

                            NavigationLink {
                                AtmosphereMixerView(mixer: atmosphereMixer)
                            } label: {
                                PracticeFeatureCard(
                                    title: "Atmosphere Mixer",
                                    subtitle: "Rain, wind, white noise, brown noise, and temple chants.",
                                    icon: "slider.horizontal.3",
                                    mood: .indigo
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

    private func sectionTitle(_ title: String, _ subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 28, weight: .semibold, design: .serif))
                .foregroundStyle(ZenTheme.ink)
            Text(subtitle)
                .font(.system(size: 14))
                .foregroundStyle(ZenTheme.subtleInk)
        }
    }

    private func continueGradient(for technique: BreathingTechnique) -> [Color] {
        switch technique.mood {
        case .dawn:
            return [Color(red: 0.96, green: 0.80, blue: 0.68), Color(red: 0.78, green: 0.65, blue: 0.76)]
        case .amber:
            return [Color(red: 0.96, green: 0.74, blue: 0.48), Color(red: 0.68, green: 0.45, blue: 0.34)]
        case .indigo:
            return [Color(red: 0.58, green: 0.62, blue: 0.88), Color(red: 0.36, green: 0.36, blue: 0.58)]
        case .mint:
            return [Color(red: 0.61, green: 0.78, blue: 0.72), Color(red: 0.34, green: 0.49, blue: 0.49)]
        }
    }
}

private struct PracticeFeatureCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let mood: SessionMood

    var body: some View {
        FrostedCard {
            HStack(spacing: 16) {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(ZenTheme.gradient(for: mood))
                    .frame(width: 70, height: 70)
                    .overlay(
                        Image(systemName: icon)
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundStyle(.white)
                    )

                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.system(size: 24, weight: .semibold, design: .serif))
                        .foregroundStyle(ZenTheme.ink)
                    Text(subtitle)
                        .font(.system(size: 13))
                        .foregroundStyle(ZenTheme.textSecondary)
                }
                Spacer()
            }
        }
    }
}
