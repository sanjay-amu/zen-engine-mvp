import Foundation

struct UserProfile: Identifiable, Codable {
    let id: UUID
    var firstName: String
    var stressBaseline: Int
    var energyBaseline: Int
    var goals: [WellnessIntent]
    var currentStreak: Int
    var preferredSessionWindow: SessionWindow

    static let sample = UserProfile(
        id: UUID(),
        firstName: "Sanjay",
        stressBaseline: 6,
        energyBaseline: 5,
        goals: [.stressRelief, .mobility, .focus],
        currentStreak: 4,
        preferredSessionWindow: .morning
    )
}

enum SessionWindow: String, CaseIterable, Codable {
    case morning
    case midday
    case evening
}
