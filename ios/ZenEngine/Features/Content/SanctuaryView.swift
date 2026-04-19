import SwiftUI

struct SanctuaryView: View {
    let selectedIntent: DailyIntent?
    let intentCards: [AudioSessionContent]
    let todaysPick: AudioSessionContent
    let recentSessions: [AudioSessionContent]
    let onPlay: (AudioSessionContent) -> Void
    let onChangeIntent: () -> Void
    let onOpenLibrary: () -> Void
    let onOpenRest: () -> Void

    @State private var pulse = false

    var body: some View {
        NavigationStack {
            ZStack {
                AdaptiveBackground(mood: .dawn)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 30) {
                        heroHeader
                        intentSection
                        todaysPickSection
                        recentSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 18)
                    .padding(.bottom, 120)
                }
            }
            .navigationBarHidden(true)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 3.8).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }

    private var heroHeader: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 38, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.98, green: 0.90, blue: 0.82),
                            Color(red: 0.88, green: 0.77, blue: 0.69),
                            Color(red: 0.78, green: 0.72, blue: 0.84)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 258)

            Circle()
                .fill(Color.white.opacity(0.24))
                .frame(width: 170, height: 170)
                .blur(radius: 22)
                .offset(x: 128, y: -86)

            RoundedRectangle(cornerRadius: 80, style: .continuous)
                .fill(Color.white.opacity(0.16))
                .frame(width: 250, height: 70)
                .blur(radius: 14)
                .offset(x: -36, y: -88)

            VStack(alignment: .leading, spacing: 12) {
                Text("Sanctuary")
                    .font(.system(size: 42, weight: .semibold, design: .serif))
                    .foregroundStyle(ZenTheme.ink)

                Text("Only what you need now.")
                    .font(.system(size: 15))
                    .foregroundStyle(ZenTheme.subtleInk)

                HStack(spacing: 10) {
                    if let selectedIntent {
                        Button {
                            onChangeIntent()
                        } label: {
                            HStack(spacing: 8) {
                                Text(selectedIntent.title)
                                Image(systemName: "arrow.clockwise.circle.fill")
                            }
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(ZenTheme.ink)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(Color.white.opacity(0.44))
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }

                    Button("Library", action: onOpenLibrary)
                        .buttonStyle(SanctuaryPillButtonStyle())

                    Button("Rest", action: onOpenRest)
                        .buttonStyle(SanctuaryPillButtonStyle())
                }
            }
            .padding(24)
        }
    }

    private var intentSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("The Intent")
                .font(.system(size: 30, weight: .semibold, design: .serif))
                .foregroundStyle(ZenTheme.ink)

            Text(sectionPrompt)
                .font(.system(size: 14))
                .foregroundStyle(ZenTheme.subtleInk)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(intentCards) { item in
                        SanctuaryIntentCard(item: item) {
                            onPlay(item)
                        }
                    }
                }
                .padding(.vertical, 4)
            }
        }
    }

    private var todaysPickSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Today's Pick")
                .font(.system(size: 30, weight: .semibold, design: .serif))
                .foregroundStyle(ZenTheme.ink)

            Button {
                onPlay(todaysPick)
            } label: {
                ZStack(alignment: .bottomLeading) {
                    RoundedRectangle(cornerRadius: 34, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.95, green: 0.88, blue: 0.78),
                                    Color(red: 0.86, green: 0.78, blue: 0.72),
                                    Color(red: 0.78, green: 0.72, blue: 0.83)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(height: 220)

                    Circle()
                        .fill(Color.white.opacity(0.24))
                        .frame(width: 150, height: 150)
                        .blur(radius: 16)
                        .offset(x: 120, y: -40)

                    HStack(spacing: 18) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(todaysPick.categoryTitle)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(ZenTheme.subtleInk)
                            Text(todaysPick.title)
                                .font(.system(size: 32, weight: .semibold, design: .serif))
                                .foregroundStyle(ZenTheme.ink)
                            Text(todaysPick.subtitle)
                                .font(.system(size: 15))
                                .foregroundStyle(ZenTheme.textSecondary)
                                .frame(maxWidth: 220, alignment: .leading)
                        }

                        Spacer()

                        Circle()
                            .fill(ZenTheme.sunsetGlow.opacity(0.94))
                            .frame(width: 92, height: 92)
                            .scaleEffect(pulse ? 1.06 : 0.94)
                            .overlay(
                                Image(systemName: "play.fill")
                                    .font(.system(size: 30, weight: .semibold))
                                    .foregroundStyle(ZenTheme.ink)
                            )
                    }
                    .padding(22)
                    .background(.ultraThinMaterial.opacity(0.18))
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .padding(12)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 34, style: .continuous)
                        .stroke(Color.white.opacity(0.26), lineWidth: 0.8)
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Recent")
                .font(.system(size: 30, weight: .semibold, design: .serif))
                .foregroundStyle(ZenTheme.ink)

            if recentSessions.isEmpty {
                FrostedCard {
                    Text("Your jump-back row will appear here after you play a session.")
                        .font(.system(size: 14))
                        .foregroundStyle(ZenTheme.textSecondary)
                }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(recentSessions) { session in
                            Button {
                                onPlay(session)
                            } label: {
                                VStack(spacing: 12) {
                                    ZStack {
                                        Circle()
                                            .fill(
                                                LinearGradient(
                                                    colors: recentGradient(for: session.artworkMood),
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                            .frame(width: 74, height: 74)

                                        Circle()
                                            .fill(Color.white.opacity(0.16))
                                            .frame(width: 46, height: 46)
                                            .blur(radius: 10)

                                        Image(systemName: session.icon)
                                            .font(.system(size: 24, weight: .semibold))
                                            .foregroundStyle(.white)
                                    }

                                    Text(session.title)
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(ZenTheme.ink)
                                        .frame(width: 82)
                                        .multilineTextAlignment(.center)
                                        .lineLimit(2)
                                }
                                .padding(.vertical, 6)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    private var sectionPrompt: String {
        let hour = Calendar.current.component(.hour, from: .now)
        if hour < 11 { return "Morning Focus" }
        if hour < 17 { return "Afternoon Calm" }
        return "Evening Sleep"
    }

    private func recentGradient(for mood: SessionMood) -> [Color] {
        switch mood {
        case .dawn:
            return [Color(red: 0.95, green: 0.80, blue: 0.70), Color(red: 0.80, green: 0.67, blue: 0.74)]
        case .amber:
            return [Color(red: 0.95, green: 0.76, blue: 0.53), Color(red: 0.76, green: 0.54, blue: 0.40)]
        case .indigo:
            return [Color(red: 0.62, green: 0.64, blue: 0.88), Color(red: 0.43, green: 0.45, blue: 0.68)]
        case .mint:
            return [Color(red: 0.62, green: 0.77, blue: 0.71), Color(red: 0.41, green: 0.58, blue: 0.56)]
        }
    }
}

private struct SanctuaryIntentCard: View {
    let item: AudioSessionContent
    let onTap: () -> Void

    var body: some View {
        GeometryReader { proxy in
            let metrics = metrics(for: proxy)

            Button(action: onTap) {
                ZStack(alignment: .bottomLeading) {
                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .fill(cardGradient)

                    Circle()
                        .fill(Color.white.opacity(0.18))
                        .frame(width: 120, height: 120)
                        .blur(radius: 18)
                        .offset(x: 98, y: -72 - (metrics.focus * 10))

                    RoundedRectangle(cornerRadius: 80, style: .continuous)
                        .fill(Color.white.opacity(0.12))
                        .frame(width: 180, height: 60)
                        .blur(radius: 14)
                        .offset(x: -24, y: -54 + (metrics.focus * 4))

                    VStack(alignment: .leading, spacing: 8) {
                        Text(item.categoryTitle)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.8))
                        Text(item.title)
                            .font(.system(size: 25, weight: .semibold, design: .serif))
                            .foregroundStyle(.white)
                            .lineLimit(2)
                        Text(item.subtitle)
                            .font(.system(size: 13))
                            .foregroundStyle(.white.opacity(0.88))
                            .lineLimit(3)
                    }
                    .padding(18)
                    .background(.ultraThinMaterial.opacity(0.22))
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .padding(14)

                    Image(systemName: item.icon)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.9))
                        .padding(18)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .stroke(Color.white.opacity(0.18 + (metrics.focus * 0.16)), lineWidth: 0.8)
                )
                .shadow(color: Color.black.opacity(0.08 + (metrics.focus * 0.08)), radius: 16 + (metrics.focus * 12), y: 10)
                .scaleEffect(1 + (metrics.focus * 0.05))
                .rotation3DEffect(.degrees(metrics.tilt), axis: (x: 0, y: 1, z: 0))
                .offset(y: -(metrics.focus * 6))
            }
            .buttonStyle(.plain)
        }
        .frame(width: 248, height: 258)
    }

    private var cardGradient: LinearGradient {
        switch item.artworkMood {
        case .dawn:
            return LinearGradient(
                colors: [Color(red: 0.96, green: 0.80, blue: 0.68), Color(red: 0.83, green: 0.64, blue: 0.61), Color(red: 0.73, green: 0.62, blue: 0.78)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .amber:
            return LinearGradient(
                colors: [Color(red: 0.95, green: 0.74, blue: 0.50), Color(red: 0.77, green: 0.54, blue: 0.39), Color(red: 0.60, green: 0.44, blue: 0.35)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .indigo:
            return LinearGradient(
                colors: [Color(red: 0.60, green: 0.63, blue: 0.87), Color(red: 0.45, green: 0.47, blue: 0.70), Color(red: 0.34, green: 0.36, blue: 0.58)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .mint:
            return LinearGradient(
                colors: [Color(red: 0.63, green: 0.79, blue: 0.73), Color(red: 0.45, green: 0.61, blue: 0.58), Color(red: 0.33, green: 0.49, blue: 0.49)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    private func metrics(for proxy: GeometryProxy) -> SanctuaryCardMetrics {
        let frame = proxy.frame(in: .global)
        let screenMid = UIScreen.main.bounds.midX
        let distance = abs(screenMid - frame.midX)
        let normalized = max(0, 1 - (distance / 300))
        let tilt = Double(min(max((frame.midX - screenMid) / 35, -6), 6))
        return SanctuaryCardMetrics(focus: normalized, tilt: tilt)
    }
}

private struct SanctuaryCardMetrics {
    let focus: CGFloat
    let tilt: Double
}

private struct SanctuaryPillButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .semibold, design: .rounded))
            .foregroundStyle(ZenTheme.ink)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color.white.opacity(configuration.isPressed ? 0.56 : 0.34))
            .clipShape(Capsule())
    }
}
