import SwiftUI

struct CalmModalContainer<Background: View, Content: View>: View {
    @ViewBuilder let background: () -> Background
    @ViewBuilder let content: () -> Content

    @State private var isVisible = false

    var body: some View {
        ZStack {
            background()
                .scaleEffect(isVisible ? 1 : 1.03)
                .blur(radius: isVisible ? 0 : 14)
                .overlay(
                    Rectangle()
                        .fill(Color.white.opacity(isVisible ? 0.03 : 0.14))
                        .ignoresSafeArea()
                )

            content()
                .opacity(isVisible ? 1 : 0)
                .scaleEffect(isVisible ? 1 : 0.97)
                .offset(y: isVisible ? 0 : 26)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.65)) {
                isVisible = true
            }
        }
    }
}
