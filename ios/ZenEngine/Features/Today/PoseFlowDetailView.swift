import SwiftUI

struct PoseFlowDetailView: View {
    @Environment(\.dismiss) private var dismiss
    let flow: PoseFlow
    let miniFlow: YogaMiniFlow
    @State private var showMiniFlow = false

    var body: some View {
        NavigationStack {
            ZStack {
                AdaptiveBackground(mood: flow.accentMood)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        PoseCueAnimationView(flow: flow)

                        FrostedCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Text(flow.name)
                                    .font(.system(size: 34, weight: .semibold, design: .serif))
                                    .foregroundStyle(ZenTheme.ink)

                                Text(flow.verbalCue)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(ZenTheme.ink.opacity(0.88))

                                Text(flow.lineOfEnergy)
                                    .font(.system(size: 14))
                                    .foregroundStyle(ZenTheme.textSecondary)
                            }
                        }

                        FrostedCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Cue Timeline")
                                    .font(.system(size: 23, weight: .semibold, design: .serif))
                                    .foregroundStyle(ZenTheme.ink)

                                ForEach(flow.cues) { cue in
                                    HStack(alignment: .top, spacing: 12) {
                                        Text("\(cue.time)s")
                                            .font(.system(size: 12, weight: .bold, design: .rounded))
                                            .foregroundStyle(ZenTheme.ink.opacity(0.72))
                                            .frame(width: 34, alignment: .leading)

                                        Text(cue.text)
                                            .font(.system(size: 14))
                                            .foregroundStyle(ZenTheme.textSecondary)
                                    }
                                }
                            }
                        }

                        Button("Start Mini-Flow") {
                            showMiniFlow = true
                        }
                        .buttonStyle(PrimaryButtonStyle())
                    }
                    .padding(20)
                }
            }
            .sheet(isPresented: $showMiniFlow) {
                YogaMiniFlowPlayerView(flow: miniFlow)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundStyle(ZenTheme.ink)
                }
            }
        }
    }
}
