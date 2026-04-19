import Foundation

enum DailyIntent: String, CaseIterable, Codable, Identifiable {
    case sleep
    case stress
    case focus
    case calm

    var id: String { rawValue }

    var title: String {
        switch self {
        case .sleep: return "Better Sleep"
        case .stress: return "Reduce Stress"
        case .focus: return "Sharpen Focus"
        case .calm: return "Find Calm"
        }
    }

    var subtitle: String {
        switch self {
        case .sleep: return "Slow the mind and soften the body."
        case .stress: return "Downshift the nervous system."
        case .focus: return "Get clear without adding pressure."
        case .calm: return "Create a quieter emotional baseline."
        }
    }
}
