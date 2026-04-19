import Foundation

struct RemoteRecommendationService: RecommendationServicing {
    let endpoint: URL
    let anonKey: String
    let fallback: RecommendationServicing

    func recommendSession(
        input: CheckInInput,
        profile: UserProfile,
        recentSessions: [CompletedSession],
        recentCheckIns: [PersistedCheckIn]
    ) async -> SessionRecommendation {
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(anonKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(anonKey)", forHTTPHeaderField: "Authorization")

        let payload = RecommendationRequest(
            input: .init(
                energy: input.energy,
                stress: input.stress,
                note: input.note,
                bodyFlags: input.bodyFlags.map(\.rawValue),
                source: input.source.rawValue,
                breathTechnique: input.breathTechnique.rawValue
            ),
            profile: .init(
                firstName: profile.firstName,
                stressBaseline: profile.stressBaseline,
                energyBaseline: profile.energyBaseline,
                goals: profile.goals.map(\.rawValue),
                streak: profile.currentStreak,
                preferredSessionWindow: profile.preferredSessionWindow.rawValue
            ),
            recentSessions: recentSessions.prefix(5).map {
                .init(title: $0.title, durationMinutes: $0.durationMinutes, feedback: $0.feedback, intent: $0.intent.rawValue)
            },
            recentCheckIns: recentCheckIns.prefix(5).map {
                .init(createdAt: ISO8601DateFormatter().string(from: $0.createdAt), note: $0.input.note, bodyFlags: $0.input.bodyFlags.map(\.rawValue), recommendedTitle: $0.recommendedTitle)
            }
        )

        do {
            request.httpBody = try JSONEncoder().encode(payload)
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse, 200..<300 ~= httpResponse.statusCode else {
                return await fallback.recommendSession(input: input, profile: profile, recentSessions: recentSessions, recentCheckIns: recentCheckIns)
            }

            let decoded = try JSONDecoder().decode(RecommendationResponse.self, from: data)
            return decoded.toDomain()
        } catch {
            return await fallback.recommendSession(input: input, profile: profile, recentSessions: recentSessions, recentCheckIns: recentCheckIns)
        }
    }
}

private struct RecommendationRequest: Encodable {
    let input: InputPayload
    let profile: ProfilePayload
    let recentSessions: [SessionPayload]
    let recentCheckIns: [CheckInPayload]

    struct InputPayload: Encodable {
        let energy: Double
        let stress: Double
        let note: String
        let bodyFlags: [String]
        let source: String
        let breathTechnique: String
    }

    struct ProfilePayload: Encodable {
        let firstName: String
        let stressBaseline: Int
        let energyBaseline: Int
        let goals: [String]
        let streak: Int
        let preferredSessionWindow: String
    }

    struct SessionPayload: Encodable {
        let title: String
        let durationMinutes: Int
        let feedback: Int
        let intent: String
    }

    struct CheckInPayload: Encodable {
        let createdAt: String
        let note: String
        let bodyFlags: [String]
        let recommendedTitle: String?
    }
}

private struct RecommendationResponse: Decodable {
    let title: String
    let subtitle: String
    let durationMinutes: Int
    let primaryIntent: String
    let format: String
    let coachPrompt: String
    let mood: String
    let defaultSoundscape: String
    let steps: [StepResponse]

    struct StepResponse: Decodable {
        let title: String
        let detail: String
        let durationSeconds: Int
        let kind: String
        let breathPattern: BreathPattern?
    }

    func toDomain() -> SessionRecommendation {
        SessionRecommendation(
            id: UUID(),
            title: title,
            subtitle: subtitle,
            durationMinutes: durationMinutes,
            primaryIntent: WellnessIntent(rawValue: primaryIntent) ?? .stressRelief,
            format: SessionFormat(rawValue: format) ?? .mixed,
            coachPrompt: coachPrompt,
            steps: steps.map {
                SessionStep(
                    title: $0.title,
                    detail: $0.detail,
                    durationSeconds: $0.durationSeconds,
                    kind: StepKind(rawValue: $0.kind) ?? .mindfulness,
                    breathPattern: $0.breathPattern
                )
            },
            mood: SessionMood(rawValue: mood) ?? .amber
            ,
            defaultSoundscape: SoundscapeMode(rawValue: defaultSoundscape) ?? .off
        )
    }
}
