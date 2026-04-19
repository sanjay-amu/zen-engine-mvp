import SwiftUI
import UIKit

struct InteractiveAnatomyMapView: View {
    let selectedArea: BodyFocusArea?
    let onSelect: (BodyFocusArea) -> Void

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                silhouette

                ForEach(hotspots(in: proxy.size), id: \.area.id) { hotspot in
                    Button {
                        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                        onSelect(hotspot.area)
                    } label: {
                        ZStack {
                            Circle()
                                .fill(glowColor(for: hotspot.area).opacity(selectedArea == hotspot.area ? 0.38 : 0.16))
                                .frame(width: hotspot.size.width, height: hotspot.size.height)
                                .blur(radius: selectedArea == hotspot.area ? 6 : 0)

                            Circle()
                                .stroke(Color.white.opacity(selectedArea == hotspot.area ? 0.7 : 0.18), lineWidth: 1.2)
                                .frame(width: hotspot.size.width, height: hotspot.size.height)

                            Text(hotspot.area.title)
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.white)
                        }
                    }
                    .buttonStyle(.plain)
                    .position(x: hotspot.center.x, y: hotspot.center.y)
                }
            }
        }
        .frame(height: 360)
    }

    private var silhouette: some View {
        Canvas { context, size in
            let centerX = size.width / 2
            let headRect = CGRect(x: centerX - 26, y: 16, width: 52, height: 52)
            context.fill(Path(ellipseIn: headRect), with: .color(Color.white.opacity(0.08)))

            let torso = RoundedRectangle(cornerRadius: 40, style: .continuous)
                .path(in: CGRect(x: centerX - 42, y: 72, width: 84, height: 150))
            context.fill(torso, with: .linearGradient(
                Gradient(colors: [Color.white.opacity(0.12), Color.white.opacity(0.04)]),
                startPoint: CGPoint(x: centerX, y: 72),
                endPoint: CGPoint(x: centerX, y: 222)
            ))

            let shoulderLine = Path { path in
                path.move(to: CGPoint(x: centerX - 70, y: 94))
                path.addLine(to: CGPoint(x: centerX + 70, y: 94))
            }
            context.stroke(shoulderLine, with: .color(Color.white.opacity(0.18)), lineWidth: 20)

            let hipLine = Path { path in
                path.move(to: CGPoint(x: centerX - 55, y: 214))
                path.addLine(to: CGPoint(x: centerX + 55, y: 214))
            }
            context.stroke(hipLine, with: .color(Color.white.opacity(0.16)), lineWidth: 18)

            let leftLeg = Path { path in
                path.move(to: CGPoint(x: centerX - 24, y: 224))
                path.addLine(to: CGPoint(x: centerX - 44, y: 330))
            }
            let rightLeg = Path { path in
                path.move(to: CGPoint(x: centerX + 24, y: 224))
                path.addLine(to: CGPoint(x: centerX + 44, y: 330))
            }
            context.stroke(leftLeg, with: .color(Color.white.opacity(0.16)), lineWidth: 18)
            context.stroke(rightLeg, with: .color(Color.white.opacity(0.16)), lineWidth: 18)
        }
    }

    private func hotspots(in size: CGSize) -> [AnatomyHotspot] {
        let centerX = size.width / 2
        return [
            AnatomyHotspot(area: .neck, center: CGPoint(x: centerX, y: 72), size: CGSize(width: 58, height: 34)),
            AnatomyHotspot(area: .shoulders, center: CGPoint(x: centerX, y: 104), size: CGSize(width: 150, height: 40)),
            AnatomyHotspot(area: .chest, center: CGPoint(x: centerX, y: 144), size: CGSize(width: 118, height: 54)),
            AnatomyHotspot(area: .lowerBack, center: CGPoint(x: centerX, y: 208), size: CGSize(width: 112, height: 44)),
            AnatomyHotspot(area: .hips, center: CGPoint(x: centerX, y: 244), size: CGSize(width: 132, height: 48)),
            AnatomyHotspot(area: .knees, center: CGPoint(x: centerX, y: 310), size: CGSize(width: 156, height: 42))
        ]
    }

    private func glowColor(for area: BodyFocusArea) -> Color {
        switch area {
        case .neck:
            return Color(red: 0.63, green: 0.75, blue: 0.93)
        case .shoulders:
            return Color(red: 0.46, green: 0.82, blue: 0.78)
        case .chest:
            return Color(red: 0.95, green: 0.71, blue: 0.50)
        case .lowerBack:
            return Color(red: 0.96, green: 0.60, blue: 0.42)
        case .hips:
            return Color(red: 0.73, green: 0.60, blue: 0.92)
        case .knees:
            return Color(red: 0.90, green: 0.78, blue: 0.48)
        }
    }
}

private struct AnatomyHotspot {
    let area: BodyFocusArea
    let center: CGPoint
    let size: CGSize
}
