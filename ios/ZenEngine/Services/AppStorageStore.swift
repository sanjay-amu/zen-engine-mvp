import Foundation

final class AppStorageStore {
    private enum Keys {
        static let sessionHistory = "zenengine.sessionHistory"
        static let checkIns = "zenengine.checkIns"
        static let activeRecommendation = "zenengine.activeRecommendation"
        static let selectedIntent = "zenengine.selectedIntent"
        static let onboardingComplete = "zenengine.onboardingComplete"
        static let lastBreathingTechnique = "zenengine.lastBreathingTechnique"
    }

    private let defaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
    }

    func loadSessionHistory() -> [CompletedSession] {
        load([CompletedSession].self, forKey: Keys.sessionHistory) ?? CompletedSession.sample
    }

    func saveSessionHistory(_ value: [CompletedSession]) {
        save(value, forKey: Keys.sessionHistory)
    }

    func loadCheckIns() -> [PersistedCheckIn] {
        load([PersistedCheckIn].self, forKey: Keys.checkIns) ?? []
    }

    func saveCheckIns(_ value: [PersistedCheckIn]) {
        save(value, forKey: Keys.checkIns)
    }

    func loadActiveRecommendation() -> SessionRecommendation? {
        load(SessionRecommendation.self, forKey: Keys.activeRecommendation)
    }

    func saveActiveRecommendation(_ value: SessionRecommendation?) {
        if let value {
            save(value, forKey: Keys.activeRecommendation)
        } else {
            defaults.removeObject(forKey: Keys.activeRecommendation)
        }
    }

    func loadSelectedIntent() -> DailyIntent? {
        guard let raw = defaults.string(forKey: Keys.selectedIntent) else {
            return nil
        }
        return DailyIntent(rawValue: raw)
    }

    func saveSelectedIntent(_ value: DailyIntent?) {
        defaults.setValue(value?.rawValue, forKey: Keys.selectedIntent)
    }

    func loadOnboardingComplete() -> Bool {
        defaults.bool(forKey: Keys.onboardingComplete)
    }

    func saveOnboardingComplete(_ value: Bool) {
        defaults.setValue(value, forKey: Keys.onboardingComplete)
    }

    func loadLastBreathingTechniqueName() -> String? {
        defaults.string(forKey: Keys.lastBreathingTechnique)
    }

    func saveLastBreathingTechniqueName(_ value: String?) {
        defaults.setValue(value, forKey: Keys.lastBreathingTechnique)
    }

    private func load<T: Decodable>(_ type: T.Type, forKey key: String) -> T? {
        guard let data = defaults.data(forKey: key) else {
            return nil
        }

        return try? decoder.decode(type, from: data)
    }

    private func save<T: Encodable>(_ value: T, forKey key: String) {
        guard let data = try? encoder.encode(value) else {
            return
        }

        defaults.set(data, forKey: key)
    }
}
