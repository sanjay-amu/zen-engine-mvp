import SwiftUI

struct AdaptiveBackground: View {
    let mood: SessionMood

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 24, paused: false)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            let driftA = CGFloat(sin(t * 0.10))
            let driftB = CGFloat(cos(t * 0.08))
            let shimmer = 0.14 + (0.04 * (sin(t * 0.16) + 1))

            ZStack {
                ZenTheme.gradient(for: mood)
                    .ignoresSafeArea()

                Circle()
                    .fill(Color.white.opacity(0.30))
                    .frame(width: 300, height: 300)
                    .blur(radius: 56)
                    .offset(x: -150 + (driftA * 28), y: -250 + (driftB * 18))

                Circle()
                    .fill(Color.white.opacity(0.18))
                    .frame(width: 380, height: 380)
                    .blur(radius: 62)
                    .offset(x: 180 + (driftB * 24), y: 280 + (driftA * 20))

                RoundedRectangle(cornerRadius: 120, style: .continuous)
                    .fill(Color.white.opacity(shimmer))
                    .frame(width: 280, height: 88)
                    .blur(radius: 22)
                    .offset(x: -80 + (driftB * 20), y: -60 + (driftA * 8))

                RoundedRectangle(cornerRadius: 140, style: .continuous)
                    .fill(Color.white.opacity(0.10))
                    .frame(width: 220, height: 72)
                    .blur(radius: 18)
                    .offset(x: 110 + (driftA * 18), y: 160 + (driftB * 10))

                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.16), Color.clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .ignoresSafeArea()
            }
        }
    }
}
