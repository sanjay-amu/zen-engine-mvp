import SwiftUI
import UIKit

struct LaunchCinematicView: View {
    let onFinish: () -> Void

    @State private var pressStartedAt: Date?
    @State private var progress: CGFloat = 0
    @State private var timer: Timer?
    @State private var showInstruction = false
    @State private var birdGlow = false
    @State private var isCompleting = false

    var body: some View {
        ZStack {
            MorningSkyHeroView()
                .scaleEffect(isCompleting ? 1.06 : 1)
                .blur(radius: isCompleting ? 18 : 0)

            LinearGradient(
                colors: [Color.white.opacity(0.04), Color.black.opacity(0.08)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                Text("Transition Gate")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.82))

                Text("Place your thumb here and breathe")
                    .font(.system(size: 32, weight: .semibold, design: .serif))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)

                Text(showInstruction ? "Take a deep breath..." : "Hold for one slow breath.")
                    .font(.system(size: 17, weight: .medium, design: .serif))
                    .foregroundStyle(.white.opacity(0.86))

                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.22), lineWidth: 12)
                        .frame(width: 152, height: 152)

                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(Color.white.opacity(0.92), style: StrokeStyle(lineWidth: 12, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 152, height: 152)

                    Circle()
                        .fill(Color.white.opacity(birdGlow ? 0.32 : 0.18))
                        .frame(width: 116, height: 116)
                        .overlay(
                            Image(systemName: "bird.fill")
                                .font(.system(size: 34, weight: .medium))
                                .foregroundStyle(.white)
                        )
                        .shadow(color: Color.white.opacity(birdGlow ? 0.36 : 0.08), radius: birdGlow ? 24 : 8)
                        .scaleEffect(birdGlow ? 1.02 + (progress * 0.08) : 0.96)
                }
                .contentShape(Circle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { _ in
                            beginIfNeeded()
                        }
                        .onEnded { _ in
                            endPress()
                        }
                )

                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 60)
        }
        .opacity(isCompleting ? 0 : 1)
        .onDisappear {
            timer?.invalidate()
            timer = nil
        }
    }

    private func beginIfNeeded() {
        guard timer == nil else { return }
        pressStartedAt = .now
        showInstruction = true
        birdGlow = true
        timer = Timer.scheduledTimer(withTimeInterval: 0.03, repeats: true) { _ in
            guard let pressStartedAt else { return }
            let elapsed = Date().timeIntervalSince(pressStartedAt)
            progress = min(elapsed / 3.0, 1.0)
            if elapsed >= 3.0 {
                timer?.invalidate()
                timer = nil
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                withAnimation(.easeInOut(duration: 0.7)) {
                    isCompleting = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                    onFinish()
                }
            }
        }
    }

    private func endPress() {
        timer?.invalidate()
        timer = nil
        pressStartedAt = nil
        if progress < 1 {
            withAnimation(.easeInOut(duration: 0.3)) {
                progress = 0
                birdGlow = false
                showInstruction = false
            }
        }
    }
}
