import SwiftUI

struct FloatingNowPlayingBar: View {
    let title: String
    let subtitle: String
    let selectedTab: RootTab
    let onOpen: () -> Void
    let onTabSelect: (RootTab) -> Void

    var body: some View {
        VStack(spacing: 12) {
            Button(action: onOpen) {
                HStack(spacing: 14) {
                    Circle()
                        .fill(ZenTheme.sunsetGlow)
                        .frame(width: 42, height: 42)
                        .overlay(
                            Image(systemName: "play.fill")
                                .foregroundStyle(ZenTheme.ink)
                        )

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Now Playing")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(ZenTheme.subtleInk)
                        Text(title)
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundStyle(ZenTheme.ink)
                            .lineLimit(1)
                        Text(subtitle)
                            .font(.system(size: 12))
                            .foregroundStyle(ZenTheme.subtleInk)
                            .lineLimit(1)
                    }

                    Spacer()
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .background(.ultraThinMaterial.opacity(0.85))
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(Color.white.opacity(0.55), lineWidth: 0.5)
                )
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            }
            .buttonStyle(.plain)

            HStack(spacing: 10) {
                navButton(tab: .sanctuary, title: "Sanctuary", systemImage: "sparkles", isSelected: selectedTab == .sanctuary)
                navButton(tab: .library, title: "Library", systemImage: "books.vertical", isSelected: selectedTab == .library)
                navButton(tab: .practice, title: "Practice", systemImage: "figure.mind.and.body", isSelected: selectedTab == .practice)
                navButton(tab: .rest, title: "Rest", systemImage: "moon.stars", isSelected: selectedTab == .rest)
            }
            .padding(8)
            .background(.ultraThinMaterial.opacity(0.82))
            .overlay(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .stroke(Color.white.opacity(0.5), lineWidth: 0.5)
            )
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        }
        .padding(.horizontal, 18)
    }

    private func navButton(tab: RootTab, title: String, systemImage: String, isSelected: Bool) -> some View {
        Button {
            onTabSelect(tab)
        } label: {
            HStack(spacing: 8) {
                Image(systemName: systemImage)
                Text(title)
            }
            .font(.system(size: 14, weight: .semibold, design: .rounded))
            .foregroundStyle(isSelected ? ZenTheme.ink : ZenTheme.subtleInk)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(isSelected ? Color.white.opacity(0.46) : Color.clear)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
