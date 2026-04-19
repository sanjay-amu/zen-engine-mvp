import SwiftUI

struct ProgressViewScreen: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        ZStack {
            AdaptiveBackground(mood: .mint)

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Progress")
                            .font(.system(size: 38, weight: .semibold, design: .serif))
                            .foregroundStyle(ZenTheme.ink)
                        Text("A gentle read on consistency, not a performance dashboard.")
                            .font(.system(size: 15))
                            .foregroundStyle(ZenTheme.subtleInk)
                    }

                    FrostedCard {
                        HStack(alignment: .bottom) {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Current streak")
                                    .foregroundStyle(ZenTheme.textSecondary)
                                Text("\(appState.userProfile.currentStreak) days")
                                    .font(.system(size: 38, weight: .bold, design: .rounded))
                                    .foregroundStyle(ZenTheme.ink)
                            }
                            Spacer()
                            Text("steady rhythm")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(ZenTheme.subtleInk)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color.white.opacity(0.22))
                                .clipShape(Capsule())
                        }
                    }

                    FrostedCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("Recent sessions")
                                .font(.system(size: 23, weight: .semibold, design: .serif))
                                .foregroundStyle(ZenTheme.ink)

                            ForEach(appState.sessionHistory) { session in
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(session.title)
                                            .foregroundStyle(ZenTheme.ink)
                                        Text(session.intent.title)
                                            .foregroundStyle(ZenTheme.textSecondary)
                                            .font(.system(size: 13))
                                    }

                                    Spacer()

                                    Text("\(session.durationMinutes)m")
                                        .foregroundStyle(ZenTheme.accent)
                                }
                            }
                        }
                    }

                    FrostedCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("Recent check-ins")
                                .font(.system(size: 23, weight: .semibold, design: .serif))
                                .foregroundStyle(ZenTheme.ink)

                            if appState.recentCheckIns.isEmpty {
                                Text("No check-ins yet.")
                                    .foregroundStyle(ZenTheme.textSecondary)
                            } else {
                                ForEach(appState.recentCheckIns.prefix(5)) { item in
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(item.recommendedTitle ?? "No recommendation")
                                            .foregroundStyle(ZenTheme.ink)
                                        Text(item.input.note.isEmpty ? item.input.bodyFlags.map(\.title).joined(separator: ", ") : item.input.note)
                                            .foregroundStyle(ZenTheme.textSecondary)
                                            .font(.system(size: 13))
                                    }
                                    .padding(.bottom, 6)
                                }
                            }
                        }
                    }
                }
                .padding(20)
            }
        }
    }
}
