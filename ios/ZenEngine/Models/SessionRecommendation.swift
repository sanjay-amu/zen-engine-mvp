import Foundation

struct SessionRecommendation: Identifiable, Equatable, Codable {
    let id: UUID
    let title: String
    let subtitle: String
    let durationMinutes: Int
    let primaryIntent: WellnessIntent
    let format: SessionFormat
    let coachPrompt: String
    let steps: [SessionStep]
    let mood: SessionMood
    let defaultSoundscape: SoundscapeMode

    static let sample = SessionRecommendation(
        id: UUID(),
        title: "Desk Reset",
        subtitle: "Release shoulders, deepen breath, lower stress.",
        durationMinutes: 8,
        primaryIntent: .mobility,
        format: .mixed,
        coachPrompt: "You have had a tense work block. Start with breath, then open the upper body before moving into stillness.",
        steps: [
            SessionStep(title: "Arrive", detail: "Three grounding breaths with a slow haptic pulse.", durationSeconds: 60, kind: .breath, breathPattern: BreathPattern(inhaleSeconds: 4, holdAfterInhaleSeconds: 0, exhaleSeconds: 6, holdAfterExhaleSeconds: 0)),
            SessionStep(title: "Shoulder Release", detail: "Neck rolls and shoulder sweeps to unlock desk tension.", durationSeconds: 120, kind: .movement),
            SessionStep(title: "Standing Flow", detail: "Mountain, half lift, and fold with calm pacing.", durationSeconds: 180, kind: .movement),
            SessionStep(title: "Reset", detail: "Eyes closed, long exhales, and one intention for the next hour.", durationSeconds: 120, kind: .mindfulness)
        ],
        mood: .amber,
        defaultSoundscape: .shore
    )
}

enum SessionFormat: String, Codable {
    case mindfulness
    case movement
    case breath
    case mixed
}

enum SessionMood: String, Codable {
    case dawn
    case amber
    case indigo
    case mint
}

struct SessionStep: Identifiable, Equatable, Codable {
    let id: UUID
    let title: String
    let detail: String
    let durationSeconds: Int
    let kind: StepKind
    let breathPattern: BreathPattern?

    init(id: UUID = UUID(), title: String, detail: String, durationSeconds: Int, kind: StepKind, breathPattern: BreathPattern? = nil) {
        self.id = id
        self.title = title
        self.detail = detail
        self.durationSeconds = durationSeconds
        self.kind = kind
        self.breathPattern = breathPattern
    }
}

struct BreathPattern: Codable, Equatable {
    let inhaleSeconds: Int
    let holdAfterInhaleSeconds: Int
    let exhaleSeconds: Int
    let holdAfterExhaleSeconds: Int
}

enum StepKind: String, Codable {
    case breath
    case movement
    case mindfulness
}
