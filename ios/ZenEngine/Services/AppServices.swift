import Foundation

enum AppServices {
    static func makeRecommendationService() -> RecommendationServicing {
        if SupabaseConfig.isConfigured,
           let endpoint = SupabaseConfig.recommendationEndpoint {
            return RemoteRecommendationService(
                endpoint: endpoint,
                anonKey: SupabaseConfig.anonKey,
                fallback: MockRecommendationService()
            )
        }

        return MockRecommendationService()
    }
}
