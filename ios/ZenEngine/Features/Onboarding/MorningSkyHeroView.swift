import CoreMotion
import SwiftUI

struct MorningSkyHeroView: View {
    @StateObject private var motion = SkyParallaxController()
    @State private var animateBirds = false
    @State private var revealSky = false

    private let birds: [SkyBird] = [
        SkyBird(startOffset: 0.18, y: 0.18, scale: 1.0, duration: 20, drift: -14, opacity: 0.50),
        SkyBird(startOffset: 0.30, y: 0.29, scale: 0.78, duration: 24, drift: 12, opacity: 0.34),
        SkyBird(startOffset: 0.22, y: 0.11, scale: 0.62, duration: 18, drift: -10, opacity: 0.26),
        SkyBird(startOffset: 0.35, y: 0.36, scale: 0.92, duration: 28, drift: 18, opacity: 0.22)
    ]

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.73, green: 0.86, blue: 0.98),
                        Color(red: 0.88, green: 0.93, blue: 0.98),
                        Color(red: 0.98, green: 0.91, blue: 0.73)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )

                Circle()
                    .fill(Color.white.opacity(0.34))
                    .frame(width: 380, height: 380)
                    .blur(radius: 48)
                    .offset(x: -geometry.size.width * 0.22, y: -geometry.size.height * 0.2)

                Circle()
                    .fill(Color(red: 1.0, green: 0.94, blue: 0.76).opacity(0.42))
                    .frame(width: 300, height: 300)
                    .blur(radius: 44)
                    .offset(x: geometry.size.width * 0.24, y: -geometry.size.height * 0.12)

                cloudLayer(size: geometry.size, offsetMultiplier: 0.55)
                birdLayer(size: geometry.size)
            }
            .overlay(
                Rectangle()
                    .fill(Color.white.opacity(revealSky ? 0.04 : 0.24))
                    .blur(radius: revealSky ? 0 : 20)
                    .animation(.easeInOut(duration: 2.0), value: revealSky)
            )
            .ignoresSafeArea()
        }
        .onAppear {
            motion.start()
            revealSky = true
            animateBirds = true
        }
        .onDisappear {
            motion.stop()
        }
    }

    private func cloudLayer(size: CGSize, offsetMultiplier: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 90, style: .continuous)
                .fill(Color.white.opacity(0.18))
                .frame(width: size.width * 0.64, height: 120)
                .blur(radius: 18)
                .offset(x: -size.width * 0.2 + (motion.offset.width * offsetMultiplier), y: size.height * 0.03 + (motion.offset.height * 0.4))

            RoundedRectangle(cornerRadius: 90, style: .continuous)
                .fill(Color.white.opacity(0.14))
                .frame(width: size.width * 0.52, height: 88)
                .blur(radius: 16)
                .offset(x: size.width * 0.26 + (motion.offset.width * offsetMultiplier * 1.2), y: size.height * 0.14 + (motion.offset.height * 0.35))
        }
    }

    private func birdLayer(size: CGSize) -> some View {
        ZStack {
            ForEach(Array(birds.enumerated()), id: \.offset) { index, bird in
                SkyBirdShape()
                    .stroke(Color.white.opacity(bird.opacity), style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
                    .frame(width: 64 * bird.scale, height: 28 * bird.scale)
                    .offset(
                        x: animateBirds ? size.width * 0.58 + (motion.offset.width * (0.8 + CGFloat(index) * 0.1)) : birdStartX(bird, size: size),
                        y: size.height * bird.y + (animateBirds ? bird.drift : 0) + (motion.offset.height * CGFloat(0.45 + Double(index) * 0.08))
                    )
                    .animation(.linear(duration: bird.duration).repeatForever(autoreverses: false), value: animateBirds)
            }
        }
    }

    private func birdStartX(_ bird: SkyBird, size: CGSize) -> CGFloat {
        -(size.width * (0.62 + bird.startOffset))
    }
}

struct ZenFaceView: View {
    @State private var wake = false
    @State private var breathe = false
    @State private var showText = false

    var body: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.18))
                    .frame(width: 146, height: 146)
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.28), lineWidth: 1)
                    )

                VStack(spacing: 20) {
                    HStack(spacing: 22) {
                        faceEye(scaleX: wake ? 1.0 : 0.78, scaleY: wake ? -1.0 : 0.12)
                        faceEye(scaleX: wake ? 1.0 : 0.78, scaleY: wake ? -1.0 : 0.12)
                    }

                    SmileCurve(curvature: wake ? 0.62 : 0.08)
                        .stroke(Color.white.opacity(0.8), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .frame(width: 54, height: 24)
                }
            }
            .scaleEffect(breathe ? 1.05 : 0.98)
            .animation(.easeInOut(duration: 3.8).repeatForever(autoreverses: true), value: breathe)

            Text("Take a deep breath...")
                .font(.system(size: 18, weight: .medium, design: .serif))
                .foregroundStyle(Color.white.opacity(showText ? 0.94 : 0))
                .animation(.easeInOut(duration: 0.8), value: showText)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5)) {
                wake = true
            }
            breathe = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
                showText = true
            }
        }
    }

    private func faceEye(scaleX: CGFloat, scaleY: CGFloat) -> some View {
        ArcEye()
            .stroke(Color.white.opacity(0.86), style: StrokeStyle(lineWidth: 4, lineCap: .round))
            .frame(width: 28, height: 14)
            .scaleEffect(x: scaleX, y: scaleY)
    }
}

private struct SkyBird {
    let startOffset: CGFloat
    let y: CGFloat
    let scale: CGFloat
    let duration: Double
    let drift: CGFloat
    let opacity: Double
}

private struct SkyBirdShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.05, y: rect.midY))
        path.addQuadCurve(
            to: CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.1),
            control: CGPoint(x: rect.width * 0.22, y: rect.minY - rect.height * 0.1)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX - rect.width * 0.05, y: rect.midY),
            control: CGPoint(x: rect.maxX - rect.width * 0.22, y: rect.minY - rect.height * 0.1)
        )
        return path
    }
}

private struct ArcEye: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addArc(
            center: CGPoint(x: rect.midX, y: rect.maxY),
            radius: rect.width * 0.5,
            startAngle: .degrees(200),
            endAngle: .degrees(340),
            clockwise: false
        )
        return path
    }
}

private struct SmileCurve: Shape {
    let curvature: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.midY),
            control: CGPoint(x: rect.midX, y: rect.midY + (rect.height * curvature))
        )
        return path
    }
}

@MainActor
private final class SkyParallaxController: ObservableObject {
    @Published var offset: CGSize = .zero

    private let motionManager = CMMotionManager()

    func start() {
        guard motionManager.isDeviceMotionAvailable else { return }
        motionManager.deviceMotionUpdateInterval = 1 / 40
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self, let motion else { return }
            let x = CGFloat(motion.attitude.roll) * -18
            let y = CGFloat(motion.attitude.pitch) * -12
            offset = CGSize(width: x, height: y)
        }
    }

    func stop() {
        motionManager.stopDeviceMotionUpdates()
        offset = .zero
    }
}
