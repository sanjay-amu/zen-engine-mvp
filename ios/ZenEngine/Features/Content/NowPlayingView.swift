import SwiftUI
import UIKit

struct NowPlayingView: View {
    @ObservedObject var player: AudioPlaybackController
    let session: AudioSessionContent
    @Environment(\.dismiss) private var dismiss
    @GestureState private var dragOffset: CGFloat = 0
    @State private var isClosing = false

    var body: some View {
        CalmModalContainer {
            AdaptiveBackground(mood: session.artworkMood)
        } content: {
            VStack(spacing: 26) {
                capsuleHandle

                Spacer()

                artwork

                VStack(spacing: 8) {
                    Text(session.title)
                        .font(.system(size: 34, weight: .semibold, design: .serif))
                        .foregroundStyle(ZenTheme.ink)
                    Text(session.categoryTitle)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(ZenTheme.subtleInk)
                    Text(player.isPreviewMode ? "Preview mode: add bundled .mp3 files to enable local playback." : session.subtitle)
                        .font(.system(size: 14))
                        .foregroundStyle(ZenTheme.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 28)
                }

                progressRing

                Button {
                    UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                    player.togglePlayback()
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.42))
                            .frame(width: 90, height: 90)
                        Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 32, weight: .semibold))
                            .foregroundStyle(ZenTheme.ink)
                    }
                }
                .buttonStyle(.plain)

                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 18)
        }
        .opacity(isClosing ? 0 : 1)
        .scaleEffect(isClosing ? 1.02 : 1)
        .blur(radius: isClosing ? 10 : 0)
        .offset(y: dragOffset)
        .gesture(
            DragGesture()
                .updating($dragOffset) { value, state, _ in
                    if value.translation.height > 0 {
                        state = value.translation.height
                    }
                }
                .onEnded { value in
                    if value.translation.height > 120 {
                        dismissAnimated()
                    }
                }
        )
        .onAppear {
            player.load(session)
        }
        .onDisappear {
            player.stop()
        }
    }

    private func dismissAnimated() {
        guard isClosing == false else { return }
        withAnimation(.easeInOut(duration: 0.35)) {
            isClosing = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            dismiss()
        }
    }

    private var capsuleHandle: some View {
        Capsule()
            .fill(Color.white.opacity(0.6))
            .frame(width: 48, height: 6)
            .padding(.top, 6)
    }

    private var artwork: some View {
        ZStack {
            Circle()
                .fill(ZenTheme.gradient(for: session.artworkMood))
                .frame(width: 220, height: 220)
                .overlay(
                    Image(systemName: session.icon)
                        .font(.system(size: 68, weight: .medium))
                        .foregroundStyle(.white)
                )
                .shadow(color: Color.white.opacity(0.26), radius: 22)
        }
    }

    private var progressRing: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.25), lineWidth: 10)
                .frame(width: 128, height: 128)

            Circle()
                .trim(from: 0, to: player.progress)
                .stroke(
                    ZenTheme.sunsetGlow,
                    style: StrokeStyle(lineWidth: 10, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .frame(width: 128, height: 128)

            VStack(spacing: 4) {
                Text(timeString(player.currentTime))
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(ZenTheme.ink)
                Text(timeString(session.duration))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(ZenTheme.subtleInk)
            }
        }
    }

    private func timeString(_ value: TimeInterval) -> String {
        let total = Int(value.rounded(.down))
        let minutes = total / 60
        let seconds = total % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
