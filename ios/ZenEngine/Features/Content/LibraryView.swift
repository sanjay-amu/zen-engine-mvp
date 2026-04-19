import SwiftUI

struct LibraryView: View {
    let shelves: [ContentShelf]
    let onSelect: (AudioSessionContent) -> Void

    private let columns = [
        GridItem(.flexible(), spacing: 18),
        GridItem(.flexible(), spacing: 18)
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                AdaptiveBackground(mood: .indigo)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 34) {
                        libraryHero

                        ForEach(shelves) { shelf in
                            VStack(alignment: .leading, spacing: 18) {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(shelf.title)
                                        .font(.system(size: 30, weight: .semibold, design: .serif))
                                        .foregroundStyle(ZenTheme.ink)
                                    Text(shelf.subtitle)
                                        .font(.system(size: 14))
                                        .foregroundStyle(ZenTheme.subtleInk)
                                }

                                LazyVGrid(columns: columns, spacing: 18) {
                                    ForEach(shelf.items) { collection in
                                        GalleryCard(collection: collection) {
                                            onSelect(collection.session)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 18)
                    .padding(.bottom, 120)
                }
            }
            .navigationBarHidden(true)
        }
    }

    private var libraryHero: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 38, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.93, green: 0.90, blue: 0.98),
                            Color(red: 0.78, green: 0.84, blue: 0.95),
                            Color(red: 0.94, green: 0.86, blue: 0.76)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 250)

            Circle()
                .fill(Color.white.opacity(0.26))
                .frame(width: 160, height: 160)
                .blur(radius: 18)
                .offset(x: 110, y: -70)

            RoundedRectangle(cornerRadius: 70, style: .continuous)
                .fill(Color.white.opacity(0.18))
                .frame(width: 240, height: 74)
                .blur(radius: 16)
                .offset(x: -40, y: -90)

            VStack(alignment: .leading, spacing: 12) {
                Text("Library")
                    .font(.system(size: 42, weight: .semibold, design: .serif))
                    .foregroundStyle(ZenTheme.ink)
                Text("A slower, gallery-style way to explore calm, sleep, focus, emotional healing, spirituality, and beginner paths.")
                    .font(.system(size: 15))
                    .foregroundStyle(ZenTheme.subtleInk)
                    .frame(maxWidth: 280, alignment: .leading)
            }
            .padding(24)
        }
    }
}

private struct GalleryCard: View {
    let collection: ContentCollection
    let onTap: () -> Void

    var body: some View {
        GeometryReader { proxy in
            let metrics = metrics(for: proxy)

            Button(action: onTap) {
                ZStack(alignment: .bottomLeading) {
                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .fill(cardGradient)

                    cardAtmosphere(metrics: metrics)

                    VStack(alignment: .leading, spacing: 10) {
                        Text(collection.session.categoryTitle)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.76))

                        Text(collection.title)
                            .font(.system(size: 22, weight: .semibold, design: .serif))
                            .foregroundStyle(.white)
                            .lineLimit(2)

                        Text(collection.subtitle)
                            .font(.system(size: 12))
                            .foregroundStyle(.white.opacity(0.86))
                            .lineLimit(3)
                    }
                    .padding(16)
                    .background(.ultraThinMaterial.opacity(0.20))
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .padding(12)

                    Image(systemName: collection.icon)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.88))
                        .padding(16)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .stroke(Color.white.opacity(0.2 + (metrics.focus * 0.18)), lineWidth: 0.8)
                )
                .shadow(color: Color.black.opacity(0.08 + (metrics.focus * 0.08)), radius: 18 + (metrics.focus * 12), y: 10)
                .scaleEffect(1 + (metrics.focus * 0.05))
                .rotation3DEffect(.degrees(metrics.tilt), axis: (x: 1, y: 0, z: 0))
                .offset(y: -(metrics.focus * 6))
                .opacity(0.9 + (metrics.focus * 0.1))
            }
            .buttonStyle(.plain)
        }
        .frame(height: 236)
    }

    private var cardGradient: LinearGradient {
        switch collection.mood {
        case .dawn:
            return LinearGradient(
                colors: [Color(red: 0.92, green: 0.74, blue: 0.62), Color(red: 0.79, green: 0.60, blue: 0.58), Color(red: 0.66, green: 0.57, blue: 0.74)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .amber:
            return LinearGradient(
                colors: [Color(red: 0.93, green: 0.73, blue: 0.49), Color(red: 0.74, green: 0.50, blue: 0.36), Color(red: 0.56, green: 0.42, blue: 0.33)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .indigo:
            return LinearGradient(
                colors: [Color(red: 0.56, green: 0.58, blue: 0.82), Color(red: 0.42, green: 0.46, blue: 0.68), Color(red: 0.32, green: 0.34, blue: 0.56)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .mint:
            return LinearGradient(
                colors: [Color(red: 0.57, green: 0.72, blue: 0.66), Color(red: 0.41, green: 0.58, blue: 0.56), Color(red: 0.31, green: 0.47, blue: 0.47)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    @ViewBuilder
    private func cardAtmosphere(metrics: GalleryMetrics) -> some View {
        ZStack {
            Circle()
                .fill(Color.white.opacity(0.18))
                .frame(width: 120, height: 120)
                .blur(radius: 18)
                .offset(x: 54, y: -18 - (metrics.focus * 10))

            RoundedRectangle(cornerRadius: 70, style: .continuous)
                .fill(Color.white.opacity(0.12))
                .frame(width: 180, height: 62)
                .blur(radius: 12)
                .offset(x: -34, y: -62 + (metrics.focus * 4))

            Path { path in
                path.move(to: CGPoint(x: 8, y: 158))
                path.addCurve(
                    to: CGPoint(x: 190, y: 96),
                    control1: CGPoint(x: 78, y: 124),
                    control2: CGPoint(x: 124, y: 82)
                )
            }
            .stroke(Color.white.opacity(0.12 + (metrics.focus * 0.06)), style: StrokeStyle(lineWidth: 2, lineCap: .round))
            .blur(radius: 0.4)
            .offset(y: metrics.focus * -4)
        }
        .clipped()
    }

    private func metrics(for proxy: GeometryProxy) -> GalleryMetrics {
        let frame = proxy.frame(in: .global)
        let screenMid = UIScreen.main.bounds.midY
        let distance = abs(screenMid - frame.midY)
        let normalized = max(0, 1 - (distance / 420))
        let tilt = Double(min(max((frame.midY - screenMid) / 60, -5), 5))
        return GalleryMetrics(focus: normalized, tilt: tilt)
    }
}

private struct GalleryMetrics {
    let focus: CGFloat
    let tilt: Double
}
