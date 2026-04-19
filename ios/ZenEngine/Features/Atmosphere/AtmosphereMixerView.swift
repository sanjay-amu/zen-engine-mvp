import SwiftUI

struct AtmosphereMixerView: View {
    @ObservedObject var mixer: AtmosphereMixerEngine

    var body: some View {
        ZStack {
            AdaptiveBackground(mood: .indigo)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Ambient Workspace")
                            .font(.system(size: 36, weight: .semibold, design: .serif))
                            .foregroundStyle(ZenTheme.ink)
                        Text("Layer deep-work textures that can stay on beneath guided sessions or while other apps are open.")
                            .font(.system(size: 15))
                            .foregroundStyle(ZenTheme.subtleInk)
                    }
                    .padding(.top, 18)

                    ForEach(AtmosphereLayer.allCases) { layer in
                        Button {
                            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                            mixer.toggle(layer)
                        } label: {
                            FrostedCard {
                                HStack(spacing: 16) {
                                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                                        .fill(ZenTheme.gradient(for: mood(for: layer)))
                                        .frame(width: 64, height: 64)
                                        .overlay(
                                            Image(systemName: layer.icon)
                                                .font(.system(size: 24, weight: .semibold))
                                                .foregroundStyle(.white)
                                        )

                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(layer.title)
                                            .font(.system(size: 22, weight: .semibold, design: .serif))
                                            .foregroundStyle(ZenTheme.ink)
                                        Text(description(for: layer))
                                            .font(.system(size: 13))
                                            .foregroundStyle(ZenTheme.textSecondary)
                                    }

                                    Spacer()

                                    Image(systemName: mixer.isEnabled(layer) ? "checkmark.circle.fill" : "circle")
                                        .font(.system(size: 24, weight: .semibold))
                                        .foregroundStyle(mixer.isEnabled(layer) ? ZenTheme.sunsetGlow : ZenTheme.subtleInk.opacity(0.45))
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }

                    Button {
                        mixer.stopAll()
                    } label: {
                        Text("Silence All Layers")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundStyle(ZenTheme.subtleInk)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.white.opacity(0.28))
                            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 4)
                }
                .padding(20)
                .padding(.bottom, 120)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private func description(for layer: AtmosphereLayer) -> String {
        switch layer {
        case .rain:
            return "Rain on a quiet roofline for cognitive masking."
        case .wind:
            return "Open-air movement with soft gusts and distance."
        case .whiteNoise:
            return "Even broadband texture for busy rooms."
        case .brownNoise:
            return "Heavier low-end wash for deep focus."
        case .templeChants:
            return "Low ritual drone with warm harmonic bloom."
        }
    }

    private func mood(for layer: AtmosphereLayer) -> SessionMood {
        switch layer {
        case .rain:
            return .indigo
        case .wind:
            return .mint
        case .whiteNoise:
            return .dawn
        case .brownNoise:
            return .amber
        case .templeChants:
            return .indigo
        }
    }
}
