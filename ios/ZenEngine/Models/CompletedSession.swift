import Foundation

struct CompletedSession: Identifiable, Codable {
    let id: UUID
    let title: String
    let durationMinutes: Int
    let completedAt: Date
    let feedback: Int
    let intent: WellnessIntent

    init(
        id: UUID = UUID(),
        title: String,
        durationMinutes: Int,
        completedAt: Date,
        feedback: Int,
        intent: WellnessIntent
    ) {
        self.id = id
        self.title = title
        self.durationMinutes = durationMinutes
        self.completedAt = completedAt
        self.feedback = feedback
        self.intent = intent
    }

    static let sample: [CompletedSession] = [
        CompletedSession(title: "Morning Drop-In", durationMinutes: 6, completedAt: .now.addingTimeInterval(-86_400), feedback: 5, intent: .focus),
        CompletedSession(title: "Hip Unwind", durationMinutes: 10, completedAt: .now.addingTimeInterval(-172_800), feedback: 4, intent: .mobility),
        CompletedSession(title: "Evening Exhale", durationMinutes: 5, completedAt: .now.addingTimeInterval(-259_200), feedback: 5, intent: .sleep)
    ]
}
