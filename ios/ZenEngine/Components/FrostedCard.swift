import SwiftUI

struct FrostedCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(22)
            .background(.ultraThinMaterial.opacity(0.72))
            .overlay(
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .stroke(ZenTheme.cardBorder, lineWidth: 0.7)
            )
            .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
    }
}
