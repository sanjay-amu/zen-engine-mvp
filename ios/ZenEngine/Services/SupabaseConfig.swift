import Foundation

enum SupabaseConfig {
    static var projectURL: URL? {
        sanitizedValue(for: "SUPABASE_URL").flatMap(URL.init(string:))
    }

    static var anonKey: String {
        sanitizedValue(for: "SUPABASE_ANON_KEY") ?? ""
    }

    static var recommendationEndpoint: URL? {
        if let explicit = sanitizedValue(for: "RECOMMENDATION_ENDPOINT"),
           let url = URL(string: explicit) {
            return url
        }

        guard let projectURL, !anonKey.isEmpty else {
            return nil
        }

        return projectURL
            .appending(path: "functions")
            .appending(path: "v1")
            .appending(path: "generate-session-plan")
    }

    static var isConfigured: Bool {
        anonKey.isEmpty == false && recommendationEndpoint != nil
    }

    static var modeLabel: String {
        isConfigured ? "Remote AI" : "On-device preview"
    }

    private static func sanitizedValue(for key: String) -> String? {
        guard let value = Bundle.main.object(forInfoDictionaryKey: key) as? String else {
            return nil
        }

        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false, trimmed.contains("YOUR_") == false else {
            return nil
        }

        return trimmed
    }
}
