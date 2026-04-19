import SwiftUI

struct RestView: View {
    let sleepSounds: [AudioSessionContent]
    let kidsCorner: [AudioSessionContent]
    @ObservedObject var atmosphereMixer: AtmosphereMixerEngine
    let onPlay: (AudioSessionContent) -> Void

    @State private var twinkle = false

    var body: some View {
        NavigationStack {
            ZStack {
                RestNightBackground(twinkle: twinkle)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 24) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Rest")
                                .font(.system(size: 38, weight: .semibold, design: .serif))
                                .foregroundStyle(.white)
                            Text("Night soundscapes and softer spaces for winding down.")
                                .font(.system(size: 15))
                                .foregroundStyle(.white.opacity(0.72))
                        }
                        .padding(.top, 18)

                        VStack(alignment: .leading, spacing: 16) {
                            Text("Soundscapes")
                                .font(.system(size: 28, weight: .semibold, design: .serif))
                                .foregroundStyle(.white)

                            ForEach(sleepSounds) { item in
                                Button {
                                    onPlay(item)
                                } label: {
                                    HStack(spacing: 16) {
                                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                                            .fill(ZenTheme.gradient(for: item.artworkMood))
                                            .frame(width: 72, height: 72)
                                            .overlay(
                                                Image(systemName: item.icon)
                                                    .font(.system(size: 24, weight: .semibold))
                                                    .foregroundStyle(.white)
                                            )

                                        VStack(alignment: .leading, spacing: 6) {
                                            Text(item.title)
                                                .font(.system(size: 24, weight: .semibold, design: .serif))
                                                .foregroundStyle(.white)
                                            Text(item.subtitle)
                                                .font(.system(size: 13))
                                                .foregroundStyle(.white.opacity(0.78))
                                        }
                                        Spacer()
                                    }
                                    .padding(16)
                                    .background(.ultraThinMaterial.opacity(0.18))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                                            .stroke(Color.white.opacity(0.12), lineWidth: 0.6)
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        VStack(alignment: .leading, spacing: 16) {
                            Text("Sound Mixer")
                                .font(.system(size: 28, weight: .semibold, design: .serif))
                                .foregroundStyle(.white)

                            Text("Lift each droplet to deepen that layer in the room.")
                                .font(.system(size: 14))
                                .foregroundStyle(.white.opacity(0.72))

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(alignment: .bottom, spacing: 16) {
                                    ForEach(AtmosphereLayer.allCases) { layer in
                                        DropletMixerControl(
                                            title: layer.title,
                                            icon: layer.icon,
                                            level: atmosphereMixer.level(for: layer),
                                            accent: mixerColor(for: layer),
                                            onChange: { level in
                                                atmosphereMixer.setLevel(level, for: layer)
                                            }
                                        )
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                        }

                        VStack(alignment: .leading, spacing: 16) {
                            Text("Kids' Corner")
                                .font(.system(size: 28, weight: .semibold, design: .rounded))
                                .foregroundStyle(.white)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 16) {
                                    ForEach(kidsCorner) { item in
                                        Button {
                                            onPlay(item)
                                        } label: {
                                            ZStack(alignment: .bottomLeading) {
                                                RoundedRectangle(cornerRadius: 30, style: .continuous)
                                                    .fill(
                                                        LinearGradient(
                                                            colors: [
                                                                Color(red: 0.30, green: 0.34, blue: 0.68),
                                                                Color(red: 0.44, green: 0.35, blue: 0.73)
                                                            ],
                                                            startPoint: .topLeading,
                                                            endPoint: .bottomTrailing
                                                        )
                                                    )
                                                    .frame(width: 230, height: 230)

                                                VStack(alignment: .leading, spacing: 8) {
                                                    Text(item.title)
                                                        .font(.system(size: 24, weight: .semibold, design: .rounded))
                                                        .foregroundStyle(.white)
                                                    Text(item.subtitle)
                                                        .font(.system(size: 13, weight: .medium, design: .rounded))
                                                        .foregroundStyle(.white.opacity(0.84))
                                                        .lineLimit(3)
                                                }
                                                .padding(18)
                                            }
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }
                    }
                    .padding(20)
                    .padding(.bottom, 120)
                }
            }
            .navigationBarHidden(true)
        }
        .preferredColorScheme(.dark)
        .onAppear {
            withAnimation(.easeInOut(duration: 2.8).repeatForever(autoreverses: true)) {
                twinkle = true
            }
        }
    }
}

private struct RestNightBackground: View {
    let twinkle: Bool

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 24, paused: false)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            let driftA = CGFloat(sin(t * 0.07))
            let driftB = CGFloat(cos(t * 0.05))

            ZStack {
                LinearGradient(
                    colors: [
                        Color(red: 0.10, green: 0.12, blue: 0.23),
                        Color(red: 0.16, green: 0.17, blue: 0.34),
                        Color(red: 0.20, green: 0.17, blue: 0.30)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                Circle()
                    .fill(Color.white.opacity(0.07))
                    .frame(width: 260, height: 260)
                    .blur(radius: 48)
                    .offset(x: -140 + (driftA * 20), y: -250 + (driftB * 14))

                Circle()
                    .fill(Color.purple.opacity(0.10))
                    .frame(width: 320, height: 320)
                    .blur(radius: 60)
                    .offset(x: 150 + (driftB * 18), y: 260 + (driftA * 16))

                RoundedRectangle(cornerRadius: 140, style: .continuous)
                    .fill(Color.white.opacity(0.06))
                    .frame(width: 240, height: 64)
                    .blur(radius: 20)
                    .offset(x: -60 + (driftB * 16), y: -80 + (driftA * 8))

                StarFieldView(twinkle: twinkle)
                    .opacity(0.85)
            }
        }
    }
}

private struct DropletMixerControl: View {
    let title: String
    let icon: String
    let level: Double
    let accent: Color
    let onChange: (Double) -> Void

    var body: some View {
        VStack(spacing: 12) {
            GeometryReader { proxy in
                let height = proxy.size.height
                let fillHeight = max(CGFloat(level) * height, 26)

                ZStack(alignment: .bottom) {
                    DropletShape()
                        .fill(Color.white.opacity(0.08))
                        .overlay(
                            DropletShape()
                                .stroke(Color.white.opacity(0.14), lineWidth: 0.8)
                        )

                    DropletShape()
                        .fill(
                            LinearGradient(
                                colors: [accent.opacity(0.95), accent.opacity(0.36)],
                                startPoint: .bottom,
                                endPoint: .top
                            )
                        )
                        .frame(height: fillHeight)
                        .mask(DropletShape())

                    Image(systemName: icon)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(.white.opacity(level > 0.08 ? 0.96 : 0.54))
                        .offset(y: 12 - (CGFloat(level) * 8))
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            let position = max(min(value.location.y, height), 0)
                            let computed = 1 - (position / max(height, 1))
                            onChange(computed)
                        }
                )
            }
            .frame(width: 82, height: 156)

            VStack(spacing: 4) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                Text("\(Int((level * 100).rounded()))%")
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.66))
            }
            .frame(width: 84)
        }
    }
}

private struct DropletShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let top = CGPoint(x: rect.midX, y: rect.minY)
        path.move(to: top)
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.16, y: rect.height * 0.46),
            control: CGPoint(x: rect.minX + rect.width * 0.18, y: rect.height * 0.12)
        )
        path.addArc(
            center: CGPoint(x: rect.midX, y: rect.height * 0.62),
            radius: rect.width * 0.34,
            startAngle: .degrees(165),
            endAngle: .degrees(15),
            clockwise: true
        )
        path.addQuadCurve(
            to: top,
            control: CGPoint(x: rect.maxX - rect.width * 0.18, y: rect.height * 0.12)
        )
        return path
    }
}

private extension RestView {
    func mixerColor(for layer: AtmosphereLayer) -> Color {
        switch layer {
        case .rain:
            return Color(red: 0.48, green: 0.68, blue: 0.96)
        case .wind:
            return Color(red: 0.66, green: 0.82, blue: 0.78)
        case .whiteNoise:
            return Color(red: 0.92, green: 0.92, blue: 0.98)
        case .brownNoise:
            return Color(red: 0.72, green: 0.58, blue: 0.46)
        case .templeChants:
            return Color(red: 0.76, green: 0.60, blue: 0.90)
        }
    }
}

private struct StarFieldView: View {
    let twinkle: Bool

    private let stars: [CGPoint] = [
        CGPoint(x: 40, y: 80), CGPoint(x: 150, y: 120), CGPoint(x: 290, y: 70),
        CGPoint(x: 90, y: 220), CGPoint(x: 230, y: 180), CGPoint(x: 330, y: 250),
        CGPoint(x: 60, y: 360), CGPoint(x: 200, y: 310), CGPoint(x: 310, y: 400),
        CGPoint(x: 140, y: 480), CGPoint(x: 280, y: 540), CGPoint(x: 72, y: 610)
    ]

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                ForEach(Array(stars.enumerated()), id: \.offset) { index, point in
                    Circle()
                        .fill(Color.white.opacity(twinkle ? 0.95 : 0.35))
                        .frame(width: index.isMultiple(of: 3) ? 4 : 3, height: index.isMultiple(of: 3) ? 4 : 3)
                        .position(
                            x: min(point.x, proxy.size.width - 20),
                            y: min(point.y, proxy.size.height - 20)
                        )
                        .blur(radius: twinkle ? 0.2 : 0.8)
                }
            }
        }
        .ignoresSafeArea()
    }
}
