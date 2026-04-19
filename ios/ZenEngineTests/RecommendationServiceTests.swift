import XCTest
@testable import ZenEngine

final class RecommendationServiceTests: XCTestCase {
    func testStressfulCheckInReturnsStressReliefRecommendation() async {
        let service = MockRecommendationService()
        let input = CheckInInput(
            energy: 0.42,
            stress: 0.91,
            note: "I am anxious about a meeting",
            bodyFlags: [.anxiousChest],
            source: .text
        )

        let result = await service.recommendSession(
            input: input,
            profile: .sample,
            recentSessions: [],
            recentCheckIns: []
        )

        XCTAssertEqual(result.primaryIntent, .stressRelief)
        XCTAssertEqual(result.title, "Meeting Reset")
    }

    func testStiffnessCheckInReturnsMobilityRecommendation() async {
        let service = MockRecommendationService()
        let input = CheckInInput(
            energy: 0.60,
            stress: 0.50,
            note: "A bit stiff from sitting all day",
            bodyFlags: [.tightHips],
            source: .text
        )

        let result = await service.recommendSession(
            input: input,
            profile: .sample,
            recentSessions: [],
            recentCheckIns: []
        )

        XCTAssertEqual(result.primaryIntent, .mobility)
        XCTAssertEqual(result.title, "Desk-Worker's Release")
    }

    func testRepeatedMeetingStressChangesStressReliefTitle() async {
        let service = MockRecommendationService()
        let input = CheckInInput(
            energy: 0.42,
            stress: 0.91,
            note: "I am anxious about another meeting",
            bodyFlags: [.anxiousChest],
            source: .text
        )

        let result = await service.recommendSession(
            input: input,
            profile: .sample,
            recentSessions: [],
            recentCheckIns: [
                PersistedCheckIn(
                    input: CheckInInput(
                        energy: 0.48,
                        stress: 0.82,
                        note: "Stressed about a meeting again",
                        bodyFlags: [.anxiousChest],
                        source: .text
                    ),
                    recommendedTitle: "Meeting Reset"
                )
            ]
        )

        XCTAssertEqual(result.title, "Ground Before the Next Meeting")
    }

    func testBoxBreathingPreferenceReturnsBoxBreathingSession() async {
        let service = MockRecommendationService()
        let input = CheckInInput(
            energy: 0.58,
            stress: 0.71,
            note: "",
            bodyFlags: [],
            source: .text,
            breathTechnique: .box
        )

        let result = await service.recommendSession(
            input: input,
            profile: .sample,
            recentSessions: [],
            recentCheckIns: []
        )

        XCTAssertEqual(result.primaryIntent, .breathwork)
        XCTAssertEqual(result.title, "Box Breathing Reset")
        XCTAssertEqual(result.steps.first?.breathPattern?.holdAfterInhaleSeconds, 4)
    }

    func testOceanBreathingPreferenceReturnsOceanSession() async {
        let service = MockRecommendationService()
        let input = CheckInInput(
            energy: 0.63,
            stress: 0.56,
            note: "",
            bodyFlags: [],
            source: .text,
            breathTechnique: .ocean
        )

        let result = await service.recommendSession(
            input: input,
            profile: .sample,
            recentSessions: [],
            recentCheckIns: []
        )

        XCTAssertEqual(result.title, "Ocean Breath Flow")
        XCTAssertEqual(result.defaultSoundscape, .shore)
    }

    func testFireBreathingPreferenceReturnsFireSession() async {
        let service = MockRecommendationService()
        let input = CheckInInput(
            energy: 0.52,
            stress: 0.48,
            note: "",
            bodyFlags: [],
            source: .text,
            breathTechnique: .fire
        )

        let result = await service.recommendSession(
            input: input,
            profile: .sample,
            recentSessions: [],
            recentCheckIns: []
        )

        XCTAssertEqual(result.title, "Breath of Fire Charge")
        XCTAssertEqual(result.defaultSoundscape, .ember)
        XCTAssertEqual(result.steps.first?.breathPattern?.inhaleSeconds, 1)
    }
}
