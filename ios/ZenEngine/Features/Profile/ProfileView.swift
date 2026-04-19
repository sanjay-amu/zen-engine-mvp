import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        ZStack {
            AdaptiveBackground(mood: .dawn)

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Profile")
                            .font(.system(size: 38, weight: .semibold, design: .serif))
                            .foregroundStyle(ZenTheme.ink)
                        Text("Keep the settings quiet, clear, and supportive.")
                            .font(.system(size: 15))
                            .foregroundStyle(ZenTheme.subtleInk)
                    }

                    FrostedCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(appState.userProfile.firstName)
                                .font(.system(size: 30, weight: .semibold, design: .serif))
                                .foregroundStyle(ZenTheme.ink)

                            Text("Goals: \(appState.userProfile.goals.map(\.title).joined(separator: ", "))")
                                .foregroundStyle(ZenTheme.textSecondary)

                            Text("Recommendation mode: \(SupabaseConfig.modeLabel)")
                                .foregroundStyle(SupabaseConfig.isConfigured ? ZenTheme.accent : Color.orange)
                        }
                    }

                    FrostedCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Launch scope")
                                .font(.system(size: 23, weight: .semibold, design: .serif))
                                .foregroundStyle(ZenTheme.ink)

                            Text("Supported poses: \(appState.sessionLibrary.supportedPoses.joined(separator: ", "))")
                                .foregroundStyle(ZenTheme.textSecondary)

                            Text("Breath modes: \(appState.sessionLibrary.supportedBreathTechniques.joined(separator: ", "))")
                                .foregroundStyle(ZenTheme.textSecondary)
                        }
                    }

                    FrostedCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Daily intention")
                                .font(.system(size: 23, weight: .semibold, design: .serif))
                                .foregroundStyle(ZenTheme.ink)

                            Text(appState.selectedIntent?.title ?? "No intention selected yet")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundStyle(ZenTheme.ink)

                            Text(appState.selectedIntent?.subtitle ?? "Choose one during onboarding to shape the tone of the day.")
                                .foregroundStyle(ZenTheme.textSecondary)
                        }
                    }
                }
                .padding(20)
            }
        }
    }
}
