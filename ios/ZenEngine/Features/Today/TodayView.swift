import SwiftUI

struct TodayView: View {
    @EnvironmentObject private var appState: AppState
    @State private var checkIn = CheckInInput()
    @State private var isLoading = false
    @State private var showingPlayer = false
    @State private var showingVisionSetup = false
    @State private var selectedBodyArea: BodyFocusArea = .shoulders

    private let poseLibrary = PoseFlowLibrary()

    var currentMood: SessionMood {
        appState.activeRecommendation?.mood ?? .amber
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AdaptiveBackground(mood: currentMood)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        header
                        orbCard
                        composer
                        bodyMapCard
                        if let recommendation = appState.activeRecommendation {
                            recommendationCard(recommendation)
                        } else {
                            placeholderCard
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 40)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingPlayer) {
                if let recommendation = appState.activeRecommendation {
                    SessionPlayerView(recommendation: recommendation)
                        .environmentObject(appState)
                }
            }
            .sheet(isPresented: $showingVisionSetup) {
                VisionSetupView()
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Good \(greeting), \(appState.userProfile.firstName)")
                .font(.system(size: 38, weight: .semibold, design: .serif))
                .foregroundStyle(ZenTheme.textPrimary)

            Text(editorialLine)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(ZenTheme.textSecondary)
        }
        .padding(.top, 22)
    }

    private var orbCard: some View {
        FrostedCard {
            VStack(spacing: 18) {
                CheckInOrbView(stress: checkIn.stress, energy: checkIn.energy)

                Text(promptLine)
                    .font(.system(size: 21, weight: .semibold, design: .serif))
                    .foregroundStyle(ZenTheme.ink)
                    .multilineTextAlignment(.center)

                Text(appState.isUsingRemoteRecommendations ? "Connected to remote recommendation endpoint" : "Using local recommendation preview")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(ZenTheme.textSecondary)

                HStack(spacing: 12) {
                    statPill(title: "Stress", value: "\(Int(checkIn.stress * 100))%")
                    statPill(title: "Energy", value: "\(Int(checkIn.energy * 100))%")
                    statPill(title: "Streak", value: "\(appState.userProfile.currentStreak)d")
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var composer: some View {
        CheckInComposerView(
            checkIn: $checkIn,
            isLoading: isLoading,
            onSubmit: submitCheckIn
        )
    }

    private var bodyMapCard: some View {
        FrostedCard {
            VStack(alignment: .leading, spacing: 16) {
                Text("Body-first yoga")
                    .font(.system(size: 28, weight: .semibold, design: .serif))
                    .foregroundStyle(ZenTheme.ink)

                Text("Tap the area that feels tight. The app suggests a mini-flow instead of making you search by pose name.")
                    .font(.system(size: 14))
                    .foregroundStyle(ZenTheme.textSecondary)

                InteractiveAnatomyMapView(
                    selectedArea: selectedBodyArea,
                    onSelect: { selectedBodyArea = $0 }
                )

                PoseFlowCarouselView(
                    area: selectedBodyArea,
                    flows: poseLibrary.flows(for: selectedBodyArea)
                )
            }
        }
    }

    private func recommendationCard(_ recommendation: SessionRecommendation) -> some View {
        FrostedCard {
            VStack(alignment: .leading, spacing: 16) {
                Text("Recommended now")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(ZenTheme.textSecondary)

                Text(recommendation.title)
                    .font(.system(size: 32, weight: .semibold, design: .serif))
                    .foregroundStyle(ZenTheme.ink)

                Text(recommendation.subtitle)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(ZenTheme.textSecondary)

                ForEach(recommendation.steps.prefix(3)) { step in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(step.title)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(ZenTheme.ink)
                        Text(step.detail)
                            .font(.system(size: 14))
                            .foregroundStyle(ZenTheme.textSecondary)
                    }
                }

                HStack(spacing: 12) {
                    Button("Start Session") {
                        showingPlayer = true
                    }
                    .buttonStyle(PrimaryButtonStyle())

                    Button("Vision Mode") {
                        showingVisionSetup = true
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }
            }
        }
    }

    private var placeholderCard: some View {
        FrostedCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("No recommendation yet")
                    .font(.system(size: 28, weight: .semibold, design: .serif))
                    .foregroundStyle(ZenTheme.ink)

                Text("Start with a quick mood and body check. The first recommendation should feel obvious, not clever.")
                    .font(.system(size: 15))
                    .foregroundStyle(ZenTheme.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func statPill(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(ZenTheme.textSecondary)
            Text(value)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(ZenTheme.ink)
        }
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.22))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var promptLine: String {
        if checkIn.stress > 0.75 {
            return "Your system looks overloaded. Let’s downshift quickly."
        }
        if checkIn.energy < 0.35 {
            return "Low energy. We’ll keep this grounded and light."
        }
        return "How is your energy right now?"
    }

    private var editorialLine: String {
        if let intent = appState.selectedIntent {
            return "\(intent.title) is your intention today. Start with one small, soothing action."
        }
        return "Skip the library. Describe your state and let the app build the next 3 to 10 minutes."
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        switch hour {
        case 5..<12:
            return "morning"
        case 12..<18:
            return "afternoon"
        default:
            return "evening"
        }
    }

    private func submitCheckIn() {
        Task {
            isLoading = true
            await appState.refreshRecommendation(for: checkIn)
            isLoading = false
        }
    }
}
