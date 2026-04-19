import SwiftUI

enum RootTab: Hashable {
    case sanctuary
    case library
    case practice
    case rest
}

struct RootView: View {
    @EnvironmentObject private var appState: AppState
    @State private var isShowingLaunchCinematic = true
    @State private var appRevealScale: CGFloat = 0.96
    @State private var appRevealBlur: CGFloat = 14

    var body: some View {
        ZStack {
            if appState.hasCompletedOnboarding == false {
                IntentOnboardingView { intent in
                    appState.completeOnboarding(with: intent)
                }
            } else {
                appShell
                    .scaleEffect(isShowingLaunchCinematic ? appRevealScale : 1)
                    .blur(radius: isShowingLaunchCinematic ? appRevealBlur : 0)
            }

            if isShowingLaunchCinematic {
                LaunchCinematicView {
                    withAnimation(.easeInOut(duration: 0.85)) {
                        appRevealScale = 1
                        appRevealBlur = 0
                        isShowingLaunchCinematic = false
                    }
                }
                .transition(.opacity.combined(with: .scale(scale: 1.04)))
            }
        }
        .onAppear {
            appRevealScale = 0.96
            appRevealBlur = 14
        }
        .fullScreenCover(isPresented: $appState.isShowingIntentSelector) {
            IntentOnboardingView { intent in
                appState.completeOnboarding(with: intent)
            }
        }
        .preferredColorScheme(appState.selectedTab == .rest ? .dark : .light)
    }

    private var appShell: some View {
        ZStack(alignment: .bottom) {
            currentScreen
                .transition(.opacity.animation(.easeInOut(duration: 0.6)))

            if let session = appState.currentAudioSession {
                FloatingNowPlayingBar(
                    title: session.title,
                    subtitle: session.categoryTitle,
                    selectedTab: appState.selectedTab,
                    onOpen: {
                        appState.isShowingNowPlaying = true
                    },
                    onTabSelect: { tab in
                        withAnimation(.easeInOut(duration: 0.6)) {
                            appState.selectedTab = tab
                        }
                    }
                )
                .padding(.bottom, 10)
            } else {
                HStack(spacing: 10) {
                    tabButton(.sanctuary, "Sanctuary", "sparkles")
                    tabButton(.library, "Library", "books.vertical")
                    tabButton(.practice, "Practice", "figure.mind.and.body")
                    tabButton(.rest, "Rest", "moon.stars")
                }
                .padding(8)
                .background(.ultraThinMaterial.opacity(0.82))
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .stroke(Color.white.opacity(0.5), lineWidth: 0.5)
                )
                .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                .padding(.horizontal, 18)
                .padding(.bottom, 10)
            }
        }
        .fullScreenCover(isPresented: $appState.isShowingNowPlaying) {
            if let session = appState.currentAudioSession {
                NowPlayingView(
                    player: appState.audioPlaybackController,
                    session: session
                )
            }
        }
        .fullScreenCover(isPresented: $appState.isShowingPranayamaPlayer) {
            if let technique = appState.currentBreathingTechnique {
                PranayamaPlayerView(technique: technique)
            }
        }
    }

    @ViewBuilder
    private var currentScreen: some View {
        switch appState.selectedTab {
        case .sanctuary:
            SanctuaryView(
                selectedIntent: appState.selectedIntent,
                intentCards: ContentLibrary.dynamicIntentCards(),
                todaysPick: ContentLibrary.todaysPick(),
                recentSessions: appState.recentAudioSessions,
                onPlay: { appState.play(session: $0) },
                onChangeIntent: {
                    appState.showIntentSelector()
                },
                onOpenLibrary: {
                    withAnimation(.easeInOut(duration: 0.6)) {
                        appState.selectedTab = .library
                    }
                },
                onOpenRest: {
                    withAnimation(.easeInOut(duration: 0.6)) {
                        appState.selectedTab = .rest
                    }
                }
            )
        case .library:
            LibraryView(
                shelves: ContentLibrary.libraryShelves,
                onSelect: { appState.play(session: $0) }
            )
        case .practice:
            PracticeHubView(
                techniques: BreathingCatalog.techniques,
                lastTechnique: appState.lastBreathingTechniqueName.flatMap { name in
                    BreathingCatalog.techniques.first { $0.name == name }
                },
                atmosphereMixer: appState.atmosphereMixer,
                onSelectTechnique: { technique in
                    appState.startBreathingTechnique(technique)
                }
            )
        case .rest:
            RestView(
                sleepSounds: ContentLibrary.quickGroups.last?.items ?? [],
                kidsCorner: ContentLibrary.kidsCorner,
                atmosphereMixer: appState.atmosphereMixer,
                onPlay: { appState.play(session: $0) }
            )
        }
    }

    private func tabButton(_ tab: RootTab, _ title: String, _ icon: String) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.6)) {
                appState.selectedTab = tab
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: icon)
                Text(title)
            }
            .font(.system(size: 14, weight: .semibold, design: .rounded))
            .foregroundStyle(appState.selectedTab == tab ? ZenTheme.ink : ZenTheme.subtleInk)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(appState.selectedTab == tab ? Color.white.opacity(0.44) : Color.clear)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
