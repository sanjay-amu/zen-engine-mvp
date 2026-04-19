import SwiftUI

struct PoseFlowCarouselView: View {
    let area: BodyFocusArea
    let flows: [PoseFlow]
    @State private var selectedFlow: PoseFlow?
    private let library = PoseFlowLibrary()

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(area.title) mini-flow")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text(area.cue)
                        .font(.system(size: 14))
                        .foregroundStyle(ZenTheme.textSecondary)
                }
                Spacer()
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(flows) { flow in
                        Button {
                            selectedFlow = flow
                        } label: {
                            FrostedCard {
                                VStack(alignment: .leading, spacing: 12) {
                                    capsule(flow.difficulty.title)
                                    Text(flow.name)
                                        .font(.system(size: 20, weight: .bold, design: .rounded))
                                        .foregroundStyle(.white)

                                    Text(flow.lineOfEnergy)
                                        .font(.system(size: 14))
                                        .foregroundStyle(ZenTheme.textSecondary)

                                    Divider()
                                        .overlay(Color.white.opacity(0.12))

                                    Text(flow.verbalCue)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(accent(for: flow.accentMood))

                                    VStack(alignment: .leading, spacing: 8) {
                                        ForEach(flow.cues.prefix(3)) { cue in
                                            HStack(alignment: .top, spacing: 8) {
                                                Text("\(cue.time)s")
                                                    .font(.system(size: 12, weight: .bold, design: .rounded))
                                                    .foregroundStyle(.white.opacity(0.7))
                                                Text(cue.text)
                                                    .font(.system(size: 13))
                                                    .foregroundStyle(ZenTheme.textSecondary)
                                            }
                                        }
                                    }

                                    Text("Tap to preview")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(.white.opacity(0.72))
                                }
                                .frame(width: 250, alignment: .leading)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 2)
            }
        }
        .sheet(item: $selectedFlow) { flow in
            PoseFlowDetailView(
                flow: flow,
                miniFlow: library.miniFlow(for: area, highlighted: flow)
            )
        }
    }

    private func capsule(_ label: String) -> some View {
        Text(label)
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.white.opacity(0.08))
            .clipShape(Capsule())
    }

    private func accent(for mood: SessionMood) -> Color {
        switch mood {
        case .dawn: return Color(red: 0.95, green: 0.73, blue: 0.55)
        case .amber: return Color(red: 0.95, green: 0.62, blue: 0.38)
        case .indigo: return Color(red: 0.74, green: 0.71, blue: 0.96)
        case .mint: return Color(red: 0.60, green: 0.88, blue: 0.82)
        }
    }
}
