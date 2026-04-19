import SwiftUI
import UIKit

struct IntentOnboardingView: View {
    let onSelect: (DailyIntent) -> Void
    @State private var selectedIntent: DailyIntent?
    @State private var showCard = false
    @State private var cardOffset: CGFloat = 120
    @State private var showFace = false
    @StateObject private var introSoundscape = OnboardingIntroSoundscape()

    var body: some View {
        ZStack {
            MorningSkyHeroView()

            LinearGradient(
                colors: [Color.white.opacity(0.04), Color.black.opacity(0.08)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer(minLength: 64)

                if showFace {
                    ZenFaceView()
                        .transition(.opacity)
                }

                Spacer()

                if showCard {
                    intentCard
                        .offset(y: cardOffset)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
            }
            .padding(24)
        }
        .onAppear {
            introSoundscape.play()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                showFace = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.15) {
                showCard = true
                withAnimation(.interpolatingSpring(stiffness: 100, damping: 15)) {
                    cardOffset = 0
                }
            }
        }
        .onDisappear {
            introSoundscape.stop()
        }
    }

    private var intentCard: some View {
        VStack(alignment: .leading, spacing: 28) {
            VStack(alignment: .leading, spacing: 12) {
                Text("What brings you here today?")
                    .font(.system(size: 38, weight: .semibold, design: .serif))
                    .foregroundStyle(ZenTheme.ink)

                Text("Choose one and let the app shape the mood, pacing, and guidance around it.")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(ZenTheme.subtleInk)
            }

            VStack(spacing: 14) {
                ForEach(DailyIntent.allCases) { intent in
                    Button {
                        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                        selectedIntent = intent
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.32) {
                            onSelect(intent)
                        }
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(intent.title)
                                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                                    .foregroundStyle(ZenTheme.ink)
                                Text(intent.subtitle)
                                    .font(.system(size: 14))
                                    .foregroundStyle(ZenTheme.subtleInk)
                            }
                            Spacer()
                            Image(systemName: "arrow.right")
                                .foregroundStyle(ZenTheme.ink.opacity(0.7))
                        }
                        .padding(22)
                        .frame(maxWidth: .infinity)
                        .background(.ultraThinMaterial.opacity(0.62))
                        .overlay(
                            RoundedRectangle(cornerRadius: 30, style: .continuous)
                                .stroke(Color.white.opacity(0.62), lineWidth: 0.8)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                        .scaleEffect(selectedIntent == intent ? 1.03 : 1.0)
                        .opacity(selectedIntent == nil || selectedIntent == intent ? 1 : 0.7)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(24)
        .background(.ultraThinMaterial.opacity(0.4))
        .overlay(
            RoundedRectangle(cornerRadius: 36, style: .continuous)
                .stroke(Color.white.opacity(0.5), lineWidth: 0.6)
        )
        .clipShape(RoundedRectangle(cornerRadius: 36, style: .continuous))
    }
}
