import Foundation

enum BreathingCatalog {
    static let techniques: [BreathingTechnique] = [
        BreathingTechnique(name: "Sama Vritti", focus: "Balance", inhale: 4, holdIn: 4, exhale: 4, holdOut: 4, visualStyle: .square, icon: "square.expand", mood: .dawn, rounds: 10, guidance: "Let the breath fill each side of the square evenly.", soundLabel: "Temple drone + soft bell"),
        BreathingTechnique(name: "Nadi Shodhana", focus: "Calm", inhale: 4, holdIn: 4, exhale: 8, holdOut: 0, visualStyle: .leftRight, icon: "arrow.left.and.right", mood: .indigo, rounds: 8, guidance: "Alternate left and right with slow, balanced attention.", soundLabel: "Moon-sun drone + soft bell"),
        BreathingTechnique(name: "Kapalbhati", focus: "Energy", inhale: 1, holdIn: 0, exhale: 1, holdOut: 0, visualStyle: .pulse, icon: "bolt.heart", mood: .amber, rounds: 20, guidance: "Keep the inhale passive and snap the exhale from the belly.", soundLabel: "Bright pulse + sharp bell"),
        BreathingTechnique(name: "Ujjayi", focus: "Focus", inhale: 4, holdIn: 0, exhale: 4, holdOut: 0, visualStyle: .wave, icon: "water.waves", mood: .mint, rounds: 10, guidance: "Create a soft ocean sound at the back of the throat.", soundLabel: "Ocean drone + airy exhale"),
        BreathingTechnique(name: "Bhramari", focus: "Stress", inhale: 4, holdIn: 0, exhale: 8, holdOut: 0, visualStyle: .aura, icon: "dot.radiowaves.left.and.right", mood: .indigo, rounds: 8, guidance: "Hum steadily on the exhale and feel the face soften.", soundLabel: "Honey hum + bell"),
        BreathingTechnique(name: "Sitali", focus: "Heat", inhale: 4, holdIn: 0, exhale: 6, holdOut: 0, visualStyle: .cooling, icon: "snowflake", mood: .mint, rounds: 8, guidance: "Sip the inhale in gently and let the exhale cool the body.", soundLabel: "Cool air wash + bell")
    ]
}
