import SwiftUI

struct PoseCueAnimationView: View {
    let flow: PoseFlow
    @State private var animate = false
    @State private var cueIndex = 0
    @State private var cueTimer: Timer?

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(Color.white.opacity(0.14))

            switch flow.id {
            case "cobra_01":
                cobraView
            case "pigeon_01":
                pigeonView
            default:
                genericView
            }

            VStack {
                Spacer()

                Text(activeCueText)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(ZenTheme.ink)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.white.opacity(0.42))
                    .clipShape(Capsule())
                    .padding(.bottom, 16)
            }
        }
        .frame(height: 280)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                animate = true
            }
            startCueTimer()
        }
        .onDisappear {
            cueTimer?.invalidate()
            cueTimer = nil
        }
    }

    private var cobraView: some View {
        ZStack {
            Path { path in
                path.move(to: CGPoint(x: 38, y: 205))
                path.addQuadCurve(to: CGPoint(x: 118, y: animate ? 125 : 145), control: CGPoint(x: 78, y: 195))
                path.addQuadCurve(to: CGPoint(x: 192, y: animate ? 108 : 128), control: CGPoint(x: 154, y: 96))
                path.addQuadCurve(to: CGPoint(x: 262, y: 158), control: CGPoint(x: 224, y: 122))
            }
            .trim(from: 0, to: 1)
            .stroke(ZenTheme.ink.opacity(0.88), style: StrokeStyle(lineWidth: 10, lineCap: .round, lineJoin: .round))
            .frame(width: 300, height: 240)
            .shadow(color: Color.orange.opacity(animate ? 0.35 : 0.08), radius: animate ? 20 : 6)

            Path { path in
                path.move(to: CGPoint(x: 124, y: 146))
                path.addLine(to: CGPoint(x: 108, y: 198))
                path.move(to: CGPoint(x: 165, y: 126))
                path.addLine(to: CGPoint(x: 154, y: 194))
            }
            .stroke(ZenTheme.ink.opacity(0.35), style: StrokeStyle(lineWidth: 8, lineCap: .round))
            .frame(width: 300, height: 240)

            Path { path in
                path.move(to: CGPoint(x: 36, y: 210))
                path.addLine(to: CGPoint(x: 264, y: 210))
            }
            .stroke(Color.orange.opacity(0.28), style: StrokeStyle(lineWidth: 2, dash: [7, 7]))
            .frame(width: 300, height: 240)

            Text("Lift through the chest")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.orange.opacity(0.9))
                .offset(x: animate ? 46 : 38, y: animate ? -84 : -72)

            energyLine(
                from: CGPoint(x: 154, y: 165),
                to: CGPoint(x: 232, y: animate ? 78 : 92),
                color: Color.orange
            )
        }
    }

    private var pigeonView: some View {
        ZStack {
            Path { path in
                path.move(to: CGPoint(x: 58, y: 166))
                path.addQuadCurve(to: CGPoint(x: 126, y: 152), control: CGPoint(x: 95, y: 178))
                path.addQuadCurve(to: CGPoint(x: 182, y: animate ? 128 : 138), control: CGPoint(x: 148, y: 126))
                path.addQuadCurve(to: CGPoint(x: 242, y: 156), control: CGPoint(x: 214, y: 146))
            }
            .stroke(Color.white.opacity(0.9), style: StrokeStyle(lineWidth: 10, lineCap: .round, lineJoin: .round))
            .stroke(ZenTheme.ink.opacity(0.88), style: StrokeStyle(lineWidth: 10, lineCap: .round, lineJoin: .round))
            .frame(width: 300, height: 240)
            .shadow(color: Color.purple.opacity(animate ? 0.35 : 0.08), radius: animate ? 20 : 6)

            Path { path in
                path.move(to: CGPoint(x: 124, y: 154))
                path.addLine(to: CGPoint(x: 84, y: 190))
                path.move(to: CGPoint(x: 160, y: 142))
                path.addLine(to: CGPoint(x: 220, y: 206))
            }
            .stroke(ZenTheme.ink.opacity(0.36), style: StrokeStyle(lineWidth: 8, lineCap: .round))
            .frame(width: 300, height: 240)

            Path { path in
                path.move(to: CGPoint(x: 108, y: 156))
                path.addLine(to: CGPoint(x: 188, y: 156))
            }
            .stroke(Color.purple.opacity(0.32), style: StrokeStyle(lineWidth: 3, dash: [8, 6]))
            .frame(width: 300, height: 240)

            Text("Keep the hips square")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.purple.opacity(0.92))
                .offset(x: animate ? 40 : 30, y: animate ? -64 : -54)

            energyLine(
                from: CGPoint(x: 146, y: 158),
                to: CGPoint(x: 206, y: animate ? 92 : 104),
                color: Color.purple
            )
        }
    }

    private var genericView: some View {
        VStack(spacing: 18) {
            Circle()
                .fill(Color.white.opacity(0.28))
                .frame(width: 84, height: 84)
                .scaleEffect(animate ? 1.08 : 0.92)
                .overlay(
                    Image(systemName: "figure.yoga")
                        .font(.system(size: 38))
                        .foregroundStyle(ZenTheme.ink.opacity(0.82))
                        .rotationEffect(.degrees(animate ? 4 : -4))
                )

            Text(flow.lineOfEnergy)
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(ZenTheme.ink)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)

            Text(flow.verbalCue)
                .font(.system(size: 14))
                .foregroundStyle(ZenTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
        }
    }

    private func energyLine(from: CGPoint, to: CGPoint, color: Color) -> some View {
        ZStack {
            Path { path in
                path.move(to: from)
                path.addLine(to: to)
            }
            .stroke(color.opacity(0.35), style: StrokeStyle(lineWidth: 4, lineCap: .round))

            Circle()
                .fill(color.opacity(0.95))
                .frame(width: 12, height: 12)
                .position(animate ? to : from)
                .shadow(color: color.opacity(0.75), radius: 10)
        }
        .frame(width: 300, height: 240)
    }

    private var activeCueText: String {
        guard flow.cues.isEmpty == false else { return flow.verbalCue }
        return flow.cues[min(cueIndex, flow.cues.count - 1)].text
    }

    private func startCueTimer() {
        cueTimer?.invalidate()
        cueIndex = 0
        guard flow.cues.count > 1 else { return }
        cueTimer = Timer.scheduledTimer(withTimeInterval: 1.6, repeats: true) { _ in
            cueIndex = (cueIndex + 1) % flow.cues.count
        }
    }
}
