import Foundation

enum WellnessIntent: String, Codable, CaseIterable, Identifiable {
    case stressRelief
    case flexibility
    case focus
    case sleep
    case mobility
    case breathwork

    var id: String { rawValue }

    var title: String {
        switch self {
        case .stressRelief:
            return "Stress Relief"
        case .flexibility:
            return "Flexibility"
        case .focus:
            return "Focus"
        case .sleep:
            return "Sleep"
        case .mobility:
            return "Mobility"
        case .breathwork:
            return "Breathwork"
        }
    }
}
