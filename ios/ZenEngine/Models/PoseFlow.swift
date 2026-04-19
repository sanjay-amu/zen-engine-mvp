import Foundation

enum BodyFocusArea: String, CaseIterable, Identifiable, Codable {
    case neck
    case shoulders
    case chest
    case lowerBack
    case hips
    case knees

    var id: String { rawValue }

    var title: String {
        switch self {
        case .neck: return "Neck"
        case .shoulders: return "Shoulders"
        case .chest: return "Chest"
        case .lowerBack: return "Lower Back"
        case .hips: return "Hips"
        case .knees: return "Knees"
        }
    }

    var cue: String {
        switch self {
        case .neck:
            return "Imagine a string lifting the crown of your head."
        case .shoulders:
            return "Create space between your ears and your shoulders."
        case .chest:
            return "Let the sternum widen without forcing the ribs."
        case .lowerBack:
            return "Lengthen both sides of the waist before you deepen."
        case .hips:
            return "Keep the pelvis level and heavy."
        case .knees:
            return "Micro-bend the joint and avoid locking out."
        }
    }
}

struct PoseCue: Identifiable, Codable, Equatable {
    let id: UUID
    let time: Int
    let text: String

    init(id: UUID = UUID(), time: Int, text: String) {
        self.id = id
        self.time = time
        self.text = text
    }
}

struct PoseFlow: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let focusAreas: [BodyFocusArea]
    let difficulty: PoseDifficulty
    let lineOfEnergy: String
    let verbalCue: String
    let accentMood: SessionMood
    let cues: [PoseCue]
}

struct YogaMiniFlow: Identifiable, Equatable {
    let id: UUID
    let title: String
    let subtitle: String
    let focusArea: BodyFocusArea
    let poses: [PoseFlow]

    init(
        id: UUID = UUID(),
        title: String,
        subtitle: String,
        focusArea: BodyFocusArea,
        poses: [PoseFlow]
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.focusArea = focusArea
        self.poses = poses
    }
}

enum PoseDifficulty: String, Codable {
    case beginner
    case intermediate

    var title: String {
        rawValue.capitalized
    }
}
