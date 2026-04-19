import Foundation

struct CheckInInput: Equatable, Codable {
    var energy: Double = 0.5
    var stress: Double = 0.5
    var note: String = ""
    var bodyFlags: [BodyFlag] = []
    var source: CheckInSource = .text
    var breathTechnique: BreathTechnique = .auto
}

enum CheckInSource: String, CaseIterable, Identifiable, Codable {
    case text
    case voice
    case slider

    var id: String { rawValue }
}

enum BodyFlag: String, CaseIterable, Identifiable, Codable {
    case stiffNeck
    case tightHips
    case tiredEyes
    case anxiousChest
    case restlessMind
    case lowBack

    var id: String { rawValue }

    var title: String {
        switch self {
        case .stiffNeck:
            return "Stiff neck"
        case .tightHips:
            return "Tight hips"
        case .tiredEyes:
            return "Tired eyes"
        case .anxiousChest:
            return "Tight chest"
        case .restlessMind:
            return "Restless mind"
        case .lowBack:
            return "Low back"
        }
    }
}

enum BreathTechnique: String, CaseIterable, Identifiable, Codable {
    case auto
    case box
    case downshift
    case ocean
    case fire
    case alternateNostril

    var id: String { rawValue }

    var title: String {
        switch self {
        case .auto:
            return "Auto"
        case .box:
            return "Box"
        case .downshift:
            return "4-6"
        case .ocean:
            return "Ocean"
        case .fire:
            return "Fire"
        case .alternateNostril:
            return "Alternate"
        }
    }
}
