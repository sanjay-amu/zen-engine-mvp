import SwiftUI

struct CheckInOrbView: View {
    let stress: Double
    let energy: Double
    @State private var pulse = false

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.white.opacity(0.85),
                            orbColor.opacity(0.75),
                            orbColor.opacity(0.18)
                        ],
                        center: .center,
                        startRadius: 12,
                        endRadius: 120
                    )
                )
                .frame(width: 180, height: 180)
                .blur(radius: 1.5)
                .scaleEffect(pulse ? 1.02 : 0.96)

            Circle()
                .stroke(Color.white.opacity(0.25), lineWidth: 1)
                .frame(width: 210, height: 210)
                .scaleEffect((1 + (stress * 0.06)) * (pulse ? 1.03 : 0.98))
        }
        .padding(.vertical, 16)
        .onAppear {
            withAnimation(.easeInOut(duration: 3.2).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }

    private var orbColor: Color {
        if stress > 0.72 {
            return Color(red: 0.53, green: 0.46, blue: 0.88)
        }
        if energy < 0.35 {
            return Color(red: 0.92, green: 0.64, blue: 0.40)
        }
        return Color(red: 0.55, green: 0.83, blue: 0.78)
    }
}
