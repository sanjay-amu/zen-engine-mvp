import Foundation

struct PoseFlowLibrary {
    let flows: [PoseFlow] = [
        PoseFlow(
            id: "thread_needle_01",
            name: "Thread the Needle",
            focusAreas: [.shoulders, .chest, .neck],
            difficulty: .beginner,
            lineOfEnergy: "A diagonal line from the grounded shoulder across the upper back.",
            verbalCue: "Soften the jaw and melt the shoulder toward the mat.",
            accentMood: .indigo,
            cues: [
                PoseCue(time: 0, text: "Come to tabletop and slide one arm under the other."),
                PoseCue(time: 3, text: "Rest the side of your head lightly down."),
                PoseCue(time: 6, text: "Breathe into the back of the shoulder.")
            ]
        ),
        PoseFlow(
            id: "eagle_arms_01",
            name: "Eagle Arms",
            focusAreas: [.shoulders, .neck],
            difficulty: .beginner,
            lineOfEnergy: "Lift through the elbows while the shoulders drop away from the ears.",
            verbalCue: "Wrap, lift, then soften the shoulder blades down.",
            accentMood: .mint,
            cues: [
                PoseCue(time: 0, text: "Bring the arms forward and cross one elbow under the other."),
                PoseCue(time: 3, text: "Lift the elbows slightly while keeping the ribs soft."),
                PoseCue(time: 6, text: "Breathe into the upper back.")
            ]
        ),
        PoseFlow(
            id: "cobra_01",
            name: "Cobra Pose",
            focusAreas: [.lowerBack, .chest, .shoulders],
            difficulty: .beginner,
            lineOfEnergy: "Draw from the breastbone forward while the tail lengthens back.",
            verbalCue: "Lift your chest with your back, not by jamming the hands.",
            accentMood: .amber,
            cues: [
                PoseCue(time: 0, text: "Lie on your belly and place the hands beneath the shoulders."),
                PoseCue(time: 3, text: "Press the tops of your feet into the mat."),
                PoseCue(time: 6, text: "Lift the chest using your back muscles.")
            ]
        ),
        PoseFlow(
            id: "happy_baby_01",
            name: "Happy Baby",
            focusAreas: [.hips, .lowerBack],
            difficulty: .beginner,
            lineOfEnergy: "Tailbone heavy, knees dropping wide and down.",
            verbalCue: "Let the low back spread broad across the floor.",
            accentMood: .dawn,
            cues: [
                PoseCue(time: 0, text: "Lie on your back and draw the knees toward the chest."),
                PoseCue(time: 3, text: "Hold the outer feet or shins."),
                PoseCue(time: 6, text: "Guide the knees wide without pulling harshly.")
            ]
        ),
        PoseFlow(
            id: "pigeon_01",
            name: "Pigeon Prep",
            focusAreas: [.hips, .lowerBack, .knees],
            difficulty: .intermediate,
            lineOfEnergy: "Square the hips and lengthen from pelvis through crown.",
            verbalCue: "Keep the hips level rather than forcing depth.",
            accentMood: .indigo,
            cues: [
                PoseCue(time: 0, text: "From all fours, bring one knee toward the same-side wrist."),
                PoseCue(time: 3, text: "Slide the back leg long and square the pelvis."),
                PoseCue(time: 6, text: "Stay lifted if the hips feel uneven.")
            ]
        ),
        PoseFlow(
            id: "legs_wall_01",
            name: "Legs Up the Wall",
            focusAreas: [.lowerBack, .hips, .knees],
            difficulty: .beginner,
            lineOfEnergy: "Let the back ribs sink as the legs rise effortlessly.",
            verbalCue: "Do less here; let gravity drain the legs.",
            accentMood: .mint,
            cues: [
                PoseCue(time: 0, text: "Sit close to the wall and turn onto your back."),
                PoseCue(time: 3, text: "Slide the legs up and arms wide."),
                PoseCue(time: 6, text: "Let the jaw and belly soften.")
            ]
        )
    ]

    func flows(for area: BodyFocusArea) -> [PoseFlow] {
        flows.filter { $0.focusAreas.contains(area) }
    }

    func miniFlow(for area: BodyFocusArea, highlighted flow: PoseFlow? = nil) -> YogaMiniFlow {
        let candidates = flows(for: area)
        var ordered: [PoseFlow] = []

        if let flow {
            ordered.append(flow)
        }

        for candidate in candidates where ordered.contains(candidate) == false {
            ordered.append(candidate)
        }

        let selected = Array(ordered.prefix(3))
        return YogaMiniFlow(
            title: "\(area.title) Release",
            subtitle: flowSubtitle(for: area),
            focusArea: area,
            poses: selected
        )
    }

    private func flowSubtitle(for area: BodyFocusArea) -> String {
        switch area {
        case .neck:
            return "Soften the jaw, unwind the upper spine, and restore head-neck balance."
        case .shoulders:
            return "Open the upper back and create space across the collarbones."
        case .chest:
            return "Broaden the front body without forcing the ribs."
        case .lowerBack:
            return "Lengthen the waist and ease compression through the lumbar spine."
        case .hips:
            return "Square the pelvis and create room around the hip joints."
        case .knees:
            return "Support alignment above and below the joint before deepening."
        }
    }
}
