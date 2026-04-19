import SwiftUI

struct YogaMiniFlowPlayerView: View {
    @Environment(\.dismiss) private var dismiss
    let flow: YogaMiniFlow

    @State private var currentIndex = 0

    var body: some View {
        NavigationStack {
            ZStack {
                AdaptiveBackground(mood: currentPose.accentMood)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        FrostedCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Text(flow.title)
                                    .font(.system(size: 34, weight: .semibold, design: .serif))
                                    .foregroundStyle(ZenTheme.ink)

                                Text(flow.subtitle)
                                    .font(.system(size: 15))
                                    .foregroundStyle(ZenTheme.textSecondary)

                                Text("Pose \(currentIndex + 1) of \(flow.poses.count)")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(ZenTheme.subtleInk)
                            }
                        }

                        PoseCueAnimationView(flow: currentPose)

                        FrostedCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Text(currentPose.name)
                                    .font(.system(size: 28, weight: .semibold, design: .serif))
                                    .foregroundStyle(ZenTheme.ink)

                                Text(currentPose.verbalCue)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(ZenTheme.ink.opacity(0.88))

                                ForEach(currentPose.cues) { cue in
                                    HStack(alignment: .top, spacing: 10) {
                                        Text("\(cue.time)s")
                                            .font(.system(size: 12, weight: .bold, design: .rounded))
                                            .foregroundStyle(ZenTheme.ink.opacity(0.72))
                                            .frame(width: 30, alignment: .leading)

                                        Text(cue.text)
                                            .font(.system(size: 14))
                                            .foregroundStyle(ZenTheme.textSecondary)
                                    }
                                }
                            }
                        }

                        HStack(spacing: 12) {
                            Button("Previous") {
                                currentIndex = max(currentIndex - 1, 0)
                            }
                            .buttonStyle(SecondaryButtonStyle())
                            .disabled(currentIndex == 0)

                            Button(currentIndex == flow.poses.count - 1 ? "Finish Flow" : "Next Pose") {
                                if currentIndex == flow.poses.count - 1 {
                                    dismiss()
                                } else {
                                    currentIndex += 1
                                }
                            }
                            .buttonStyle(PrimaryButtonStyle())
                        }
                    }
                    .padding(20)
                }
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

    private var currentPose: PoseFlow {
        flow.poses[currentIndex]
    }
}
