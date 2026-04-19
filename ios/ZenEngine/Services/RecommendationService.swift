import Foundation

protocol RecommendationServicing {
    func recommendSession(
        input: CheckInInput,
        profile: UserProfile,
        recentSessions: [CompletedSession],
        recentCheckIns: [PersistedCheckIn]
    ) async -> SessionRecommendation
}

struct MockRecommendationService: RecommendationServicing {
    func recommendSession(
        input: CheckInInput,
        profile: UserProfile,
        recentSessions: [CompletedSession],
        recentCheckIns: [PersistedCheckIn]
    ) async -> SessionRecommendation {
        let stress = input.stress
        let energy = input.energy
        let note = input.note.lowercased()
        let recentThemes = recentCheckIns.prefix(3).map { $0.input.note.lowercased() }
        let repeatedStressTheme = recentThemes.contains { $0.contains("meeting") || $0.contains("anxious") }
        let lowFeedbackOnFocus = recentSessions.prefix(3).contains { $0.intent == .focus && $0.feedback <= 3 }
        let wantsBoxBreathing = input.breathTechnique == .box || note.contains("box breathing")
        let wantsDownshiftBreathing = input.breathTechnique == .downshift
        let wantsOceanBreathing = input.breathTechnique == .ocean || note.contains("ocean breath") || note.contains("ujjayi")
        let wantsFireBreathing = input.breathTechnique == .fire || note.contains("breath of fire") || note.contains("kapalabhati")
        let wantsAlternateNostril = input.breathTechnique == .alternateNostril || note.contains("alternate nostril") || note.contains("nadi shodhana")

        let primaryIntent: WellnessIntent
        if wantsBoxBreathing || wantsDownshiftBreathing || wantsOceanBreathing || wantsFireBreathing || wantsAlternateNostril {
            primaryIntent = .breathwork
        } else if stress > 0.72 || note.contains("anxious") || input.bodyFlags.contains(.anxiousChest) {
            primaryIntent = .stressRelief
        } else if input.bodyFlags.contains(.tightHips) || input.bodyFlags.contains(.lowBack) || note.contains("stiff") {
            primaryIntent = .mobility
        } else if energy < 0.35 {
            primaryIntent = .breathwork
        } else {
            primaryIntent = .focus
        }

        let duration: Int
        if stress > 0.8 {
            duration = 4
        } else if energy < 0.35 {
            duration = 6
        } else {
            duration = 8
        }

        switch primaryIntent {
        case .stressRelief:
            return SessionRecommendation(
                id: UUID(),
                title: repeatedStressTheme ? "Ground Before the Next Meeting" : "Meeting Reset",
                subtitle: repeatedStressTheme ? "You have been carrying this stress pattern for a few check-ins." : "A short downshift for elevated stress.",
                durationMinutes: duration,
                primaryIntent: .stressRelief,
                format: .mixed,
                coachPrompt: repeatedStressTheme ? "The user has repeated work-related stress. Start with longer exhales and grounding before adding movement." : "The user sounds activated. Decrease speed, extend exhales, and use reassuring language.",
                steps: [
                    SessionStep(title: "Settle", detail: "One hand on chest, one on belly, longer exhale than inhale.", durationSeconds: 60, kind: .breath, breathPattern: BreathPattern(inhaleSeconds: 4, holdAfterInhaleSeconds: 0, exhaleSeconds: 6, holdAfterExhaleSeconds: 0)),
                    SessionStep(title: "Release", detail: "Shoulder rolls and side-body opening to soften upper tension.", durationSeconds: 120, kind: .movement),
                    SessionStep(title: "Steady", detail: "Mountain pose with a soft gaze and slow count.", durationSeconds: 60, kind: .movement),
                    SessionStep(title: "Reset", detail: "Name one clear intention before your next task.", durationSeconds: 60, kind: .mindfulness)
                ],
                mood: .indigo,
                defaultSoundscape: .drone
            )
        case .mobility:
            return SessionRecommendation(
                id: UUID(),
                title: "Desk-Worker's Release",
                subtitle: "Open the hips, lengthen the spine, clear the static.",
                durationMinutes: duration,
                primaryIntent: .mobility,
                format: .movement,
                coachPrompt: "The user has physical stiffness from sedentary work. Build heat gently and cue posture often.",
                steps: [
                    SessionStep(title: "Unwind", detail: "Neck circles and shoulder sweeps to drop upper-body tension.", durationSeconds: 120, kind: .movement),
                    SessionStep(title: "Lengthen", detail: "Half lift and standing fold with slow breathing.", durationSeconds: 120, kind: .movement),
                    SessionStep(title: "Stability", detail: "Mountain to low lunge with careful knee stacking.", durationSeconds: 180, kind: .movement),
                    SessionStep(title: "Arrive", detail: "Three long breaths with eyes softened.", durationSeconds: 60, kind: .mindfulness)
                ],
                mood: .amber,
                defaultSoundscape: .shore
            )
        case .focus:
            return SessionRecommendation(
                id: UUID(),
                title: "Clarity Sprint",
                subtitle: "Sharpen attention without overloading the nervous system.",
                durationMinutes: duration,
                primaryIntent: .focus,
                format: .mixed,
                coachPrompt: lowFeedbackOnFocus ? "Recent focus sessions were not landing well. Make this one shorter, less verbal, and more body-led." : "The user needs focus, not sedation. Use upright posture, crisp breath, and concise cues.",
                steps: [
                    SessionStep(title: "Align", detail: "Tall seat and measured nasal breathing.", durationSeconds: 60, kind: .breath, breathPattern: BreathPattern(inhaleSeconds: 4, holdAfterInhaleSeconds: 1, exhaleSeconds: 4, holdAfterExhaleSeconds: 1)),
                    SessionStep(title: "Activate", detail: "Standing flow with a stable horizon gaze.", durationSeconds: 180, kind: .movement),
                    SessionStep(title: "Lock In", detail: "Forty seconds of stillness with a single-point focus cue.", durationSeconds: 60, kind: .mindfulness)
                ],
                mood: .mint,
                defaultSoundscape: .wind
            )
        case .sleep, .flexibility, .breathwork:
            let isBox = wantsBoxBreathing || (input.breathTechnique == .auto && stress > 0.7 && energy > 0.35)
            let isOcean = wantsOceanBreathing
            let isFire = wantsFireBreathing
            let isAlternate = wantsAlternateNostril
            return SessionRecommendation(
                id: UUID(),
                title: breathTitle(isBox: isBox, isOcean: isOcean, isFire: isFire, isAlternate: isAlternate),
                subtitle: breathSubtitle(isBox: isBox, isOcean: isOcean, isFire: isFire, isAlternate: isAlternate),
                durationMinutes: duration,
                primaryIntent: .breathwork,
                format: .breath,
                coachPrompt: breathCoachPrompt(isBox: isBox, isOcean: isOcean, isFire: isFire, isAlternate: isAlternate),
                steps: breathSteps(isBox: isBox, isOcean: isOcean, isFire: isFire, isAlternate: isAlternate),
                mood: breathMood(isBox: isBox, isOcean: isOcean, isFire: isFire, isAlternate: isAlternate),
                defaultSoundscape: breathSoundscape(isBox: isBox, isOcean: isOcean, isFire: isFire, isAlternate: isAlternate)
            )
        }
    }

    private func breathTitle(isBox: Bool, isOcean: Bool, isFire: Bool, isAlternate: Bool) -> String {
        if isFire { return "Breath of Fire Charge" }
        if isOcean { return "Ocean Breath Flow" }
        if isAlternate { return "Alternate Nostril Balance" }
        if isBox { return "Box Breathing Reset" }
        return "Long Exhale"
    }

    private func breathSubtitle(isBox: Bool, isOcean: Bool, isFire: Bool, isAlternate: Bool) -> String {
        if isFire { return "Short, energizing exhales to build heat and alertness." }
        if isOcean { return "Soft throat resistance with wave-like pacing to steady attention." }
        if isAlternate { return "Balancing left and right breath to settle the mind." }
        if isBox { return "Equal inhale, hold, exhale, hold to steady your system." }
        return "Lower the tempo and reconnect with your breath."
    }

    private func breathCoachPrompt(isBox: Bool, isOcean: Bool, isFire: Bool, isAlternate: Bool) -> String {
        if isFire { return "Keep cues crisp and energizing, but remind the user to stop if dizzy." }
        if isOcean { return "Use long, wave-like pacing and encourage soft sound at the back of the throat." }
        if isAlternate { return "Keep guidance balanced and quiet, with smooth transitions between sides." }
        if isBox { return "Use precise, even pacing and a stable count to regulate the nervous system." }
        return "Energy is low. Keep language sparse and calm, with clear inhale-exhale pacing."
    }

    private func breathMood(isBox: Bool, isOcean: Bool, isFire: Bool, isAlternate: Bool) -> SessionMood {
        if isFire { return .amber }
        if isOcean { return .mint }
        if isAlternate { return .indigo }
        return .dawn
    }

    private func breathSoundscape(isBox: Bool, isOcean: Bool, isFire: Bool, isAlternate: Bool) -> SoundscapeMode {
        if isFire { return .ember }
        if isOcean { return .shore }
        if isAlternate { return .drone }
        if isBox { return .wind }
        return .rain
    }

    private func breathSteps(isBox: Bool, isOcean: Bool, isFire: Bool, isAlternate: Bool) -> [SessionStep] {
        if isFire {
            return [
                SessionStep(title: "Spark", detail: "Rapid, even pump breaths through the nose. Keep the chest relaxed.", durationSeconds: 45, kind: .breath, breathPattern: BreathPattern(inhaleSeconds: 1, holdAfterInhaleSeconds: 0, exhaleSeconds: 1, holdAfterExhaleSeconds: 0)),
                SessionStep(title: "Recover", detail: "Return to a slower breath and notice the heat in the body.", durationSeconds: 60, kind: .breath, breathPattern: BreathPattern(inhaleSeconds: 4, holdAfterInhaleSeconds: 0, exhaleSeconds: 5, holdAfterExhaleSeconds: 0)),
                SessionStep(title: "Charge Again", detail: "Repeat the quick rhythm with a steady spine.", durationSeconds: 45, kind: .breath, breathPattern: BreathPattern(inhaleSeconds: 1, holdAfterInhaleSeconds: 0, exhaleSeconds: 1, holdAfterExhaleSeconds: 0)),
                SessionStep(title: "Settle", detail: "Let the breath return to normal without forcing it.", durationSeconds: 60, kind: .mindfulness)
            ]
        }
        if isOcean {
            return [
                SessionStep(title: "Find the Sound", detail: "Lightly constrict the throat and create a soft ocean tone.", durationSeconds: 90, kind: .breath, breathPattern: BreathPattern(inhaleSeconds: 5, holdAfterInhaleSeconds: 0, exhaleSeconds: 5, holdAfterExhaleSeconds: 0)),
                SessionStep(title: "Ride the Wave", detail: "Keep the breath smooth and audible, like a wave drawing in and out.", durationSeconds: 120, kind: .breath, breathPattern: BreathPattern(inhaleSeconds: 6, holdAfterInhaleSeconds: 0, exhaleSeconds: 6, holdAfterExhaleSeconds: 0)),
                SessionStep(title: "Float", detail: "Ease into quiet stillness while the breath stays long.", durationSeconds: 60, kind: .mindfulness)
            ]
        }
        if isAlternate {
            return [
                SessionStep(title: "Set the Pattern", detail: "Alternate nostrils slowly, keeping the breath smooth and light.", durationSeconds: 120, kind: .breath, breathPattern: BreathPattern(inhaleSeconds: 4, holdAfterInhaleSeconds: 0, exhaleSeconds: 4, holdAfterExhaleSeconds: 0)),
                SessionStep(title: "Balance", detail: "Continue the side-to-side rhythm without rushing.", durationSeconds: 120, kind: .breath, breathPattern: BreathPattern(inhaleSeconds: 5, holdAfterInhaleSeconds: 0, exhaleSeconds: 5, holdAfterExhaleSeconds: 0)),
                SessionStep(title: "Notice", detail: "Drop the hand and sit quietly for a few rounds of natural breath.", durationSeconds: 60, kind: .mindfulness)
            ]
        }
        if isBox {
            return [
                SessionStep(title: "Square One", detail: "Breathe in a steady four-four-four-four pattern.", durationSeconds: 120, kind: .breath, breathPattern: BreathPattern(inhaleSeconds: 4, holdAfterInhaleSeconds: 4, exhaleSeconds: 4, holdAfterExhaleSeconds: 4)),
                SessionStep(title: "Hold the Shape", detail: "Keep the rhythm even and the jaw soft.", durationSeconds: 120, kind: .breath, breathPattern: BreathPattern(inhaleSeconds: 4, holdAfterInhaleSeconds: 4, exhaleSeconds: 4, holdAfterExhaleSeconds: 4)),
                SessionStep(title: "Still", detail: "Quiet rest with minimal guidance.", durationSeconds: 60, kind: .mindfulness)
            ]
        }
        return [
            SessionStep(title: "Pace", detail: "Follow a 4-6 breathing cadence with haptics.", durationSeconds: 120, kind: .breath, breathPattern: BreathPattern(inhaleSeconds: 4, holdAfterInhaleSeconds: 0, exhaleSeconds: 6, holdAfterExhaleSeconds: 0)),
            SessionStep(title: "Ease", detail: "Shoulders relax as the exhale extends.", durationSeconds: 120, kind: .breath, breathPattern: BreathPattern(inhaleSeconds: 4, holdAfterInhaleSeconds: 0, exhaleSeconds: 7, holdAfterExhaleSeconds: 0)),
            SessionStep(title: "Still", detail: "Quiet rest with minimal guidance.", durationSeconds: 60, kind: .mindfulness)
        ]
    }
}
