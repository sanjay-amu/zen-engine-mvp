import Foundation

struct BreathingTechnique: Identifiable, Equatable {
    let id: UUID
    let name: String
    let focus: String
    let inhale: Int?
    let holdIn: Int?
    let exhale: Int?
    let holdOut: Int?
    let visualStyle: BreathingVisualStyle
    let icon: String
    let mood: SessionMood
    let rounds: Int
    let guidance: String
    let soundLabel: String

    init(
        id: UUID = UUID(),
        name: String,
        focus: String,
        inhale: Int?,
        holdIn: Int?,
        exhale: Int?,
        holdOut: Int?,
        visualStyle: BreathingVisualStyle,
        icon: String,
        mood: SessionMood,
        rounds: Int,
        guidance: String,
        soundLabel: String
    ) {
        self.id = id
        self.name = name
        self.focus = focus
        self.inhale = inhale
        self.holdIn = holdIn
        self.exhale = exhale
        self.holdOut = holdOut
        self.visualStyle = visualStyle
        self.icon = icon
        self.mood = mood
        self.rounds = rounds
        self.guidance = guidance
        self.soundLabel = soundLabel
    }
}

enum BreathingVisualStyle: String {
    case square
    case leftRight
    case pulse
    case wave
    case aura
    case cooling
}
