import Foundation

struct PersistedCheckIn: Identifiable, Codable {
    let id: UUID
    let createdAt: Date
    let input: CheckInInput
    let recommendedTitle: String?

    init(id: UUID = UUID(), createdAt: Date = .now, input: CheckInInput, recommendedTitle: String?) {
        self.id = id
        self.createdAt = createdAt
        self.input = input
        self.recommendedTitle = recommendedTitle
    }
}
