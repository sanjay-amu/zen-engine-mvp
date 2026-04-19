import Foundation

@MainActor
final class AppState: ObservableObject {
    @Published var userProfile = UserProfile.sample
    @Published var activeRecommendation: SessionRecommendation? {
        didSet {
            storage.saveActiveRecommendation(activeRecommendation)
        }
    }
    @Published var sessionHistory: [CompletedSession] {
        didSet {
            storage.saveSessionHistory(sessionHistory)
        }
    }
    @Published var recentCheckIns: [PersistedCheckIn] {
        didSet {
            storage.saveCheckIns(recentCheckIns)
        }
    }
    @Published var selectedTab: RootTab = .sanctuary
    @Published var isVisionModeUnlocked = true
    @Published var isUsingRemoteRecommendations = SupabaseConfig.isConfigured
    @Published var hasCompletedOnboarding: Bool {
        didSet {
            storage.saveOnboardingComplete(hasCompletedOnboarding)
        }
    }
    @Published var selectedIntent: DailyIntent? {
        didSet {
            storage.saveSelectedIntent(selectedIntent)
        }
    }
    @Published var currentAudioSession: AudioSessionContent?
    @Published var isShowingNowPlaying = false
    @Published var currentBreathingTechnique: BreathingTechnique?
    @Published var isShowingPranayamaPlayer = false
    @Published var isShowingIntentSelector = false
    @Published var recentAudioSessions: [AudioSessionContent] = []
    @Published var lastBreathingTechniqueName: String? {
        didSet {
            storage.saveLastBreathingTechniqueName(lastBreathingTechniqueName)
        }
    }

    let recommendationService: RecommendationServicing
    let sessionLibrary: SessionLibrary
    let audioPlaybackController = AudioPlaybackController()
    let atmosphereMixer = AtmosphereMixerEngine()

    private let storage: AppStorageStore

    init(
        recommendationService: RecommendationServicing = AppServices.makeRecommendationService(),
        sessionLibrary: SessionLibrary = SessionLibrary(),
        storage: AppStorageStore = AppStorageStore()
    ) {
        self.recommendationService = recommendationService
        self.sessionLibrary = sessionLibrary
        self.storage = storage
        self.sessionHistory = storage.loadSessionHistory()
        self.recentCheckIns = storage.loadCheckIns()
        self.activeRecommendation = storage.loadActiveRecommendation()
        self.hasCompletedOnboarding = storage.loadOnboardingComplete()
        self.selectedIntent = storage.loadSelectedIntent()
        self.lastBreathingTechniqueName = storage.loadLastBreathingTechniqueName()
    }

    func refreshRecommendation(for checkIn: CheckInInput) async {
        let recommendation = await recommendationService.recommendSession(
            input: checkIn,
            profile: userProfile,
            recentSessions: sessionHistory,
            recentCheckIns: recentCheckIns
        )
        activeRecommendation = recommendation
        recentCheckIns.insert(
            PersistedCheckIn(input: checkIn, recommendedTitle: recommendation.title),
            at: 0
        )
        recentCheckIns = Array(recentCheckIns.prefix(20))
    }

    func completeSession(_ session: SessionRecommendation, feedback: Int) {
        let completed = CompletedSession(
            title: session.title,
            durationMinutes: session.durationMinutes,
            completedAt: .now,
            feedback: feedback,
            intent: session.primaryIntent
        )
        sessionHistory.insert(completed, at: 0)
        userProfile.currentStreak = max(userProfile.currentStreak, sessionHistory.count)
    }

    func completeOnboarding(with intent: DailyIntent) {
        selectedIntent = intent
        hasCompletedOnboarding = true
        isShowingIntentSelector = false
    }

    func showIntentSelector() {
        isShowingIntentSelector = true
    }

    func play(session: AudioSessionContent) {
        currentAudioSession = session
        isShowingNowPlaying = true
        recentAudioSessions.removeAll { $0.id == session.id }
        recentAudioSessions.insert(session, at: 0)
        recentAudioSessions = Array(recentAudioSessions.prefix(6))
    }

    func startBreathingTechnique(_ technique: BreathingTechnique) {
        currentBreathingTechnique = technique
        lastBreathingTechniqueName = technique.name
        isShowingPranayamaPlayer = true
    }
}
