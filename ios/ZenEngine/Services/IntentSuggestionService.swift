import Foundation

struct IntentSuggestion: Equatable {
    let affirmation: String
    let session: AudioSessionContent
}

enum IntentSuggestionService {
    static func suggestPath(for text: String) -> IntentSuggestion? {
        let normalized = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard normalized.isEmpty == false else { return nil }

        let session: AudioSessionContent
        let affirmation: String

        if containsAny(normalized, words: ["overwhelmed", "project", "deadline", "engineering", "pressure"]) {
            session = collection(named: "Empower Yourself")?.session ?? ContentLibrary.dailyPractice
            affirmation = "You already have the logic and steadiness to move this forward. Start small, breathe once, then take the next clean step."
        } else if containsAny(normalized, words: ["sleep", "insomnia", "tired", "night", "rest"]) {
            session = quickSession(named: "Moonlight") ?? ContentLibrary.dailyPractice
            affirmation = "Your system does not need to force rest. It only needs permission to soften."
        } else if containsAny(normalized, words: ["stress", "anxious", "anxiety", "meeting", "panic", "nervous"]) {
            session = collection(named: "Practice Patience")?.session ?? ContentLibrary.dailyPractice
            affirmation = "You can slow the inside of the moment even if the outside stays busy. Let the breath create room."
        } else if containsAny(normalized, words: ["confidence", "esteem", "doubt", "imposter", "not enough"]) {
            session = collection(named: "Boost Self-Esteem")?.session ?? ContentLibrary.dailyPractice
            affirmation = "You do not need a louder voice right now. You need a kinder one, and it is available."
        } else if containsAny(normalized, words: ["gratitude", "resentful", "compare", "jealous"]) {
            session = collection(named: "Practice Gratitude")?.session ?? ContentLibrary.dailyPractice
            affirmation = "Attention can be retrained. Start with one thing that is already supporting you."
        } else if containsAny(normalized, words: ["identity", "recognize", "stuck", "confused", "lost"]) {
            session = collection(named: "Recognize Yourself")?.session ?? ContentLibrary.dailyPractice
            affirmation = "Clarity arrives when you stop wrestling for it. Notice what is true before you decide what is next."
        } else {
            session = collection(named: "5 Mins Mindful Mins")?.session ?? ContentLibrary.dailyPractice
            affirmation = "You do not need the whole answer right now. Five grounded minutes is enough to reset your direction."
        }

        return IntentSuggestion(affirmation: affirmation, session: session)
    }

    private static func containsAny(_ text: String, words: [String]) -> Bool {
        words.contains { text.contains($0) }
    }

    private static func collection(named title: String) -> ContentCollection? {
        ContentLibrary.collections.first { $0.title == title }
    }

    private static func quickSession(named title: String) -> AudioSessionContent? {
        ContentLibrary.quickGroups.flatMap(\.items).first { $0.title == title }
    }
}
