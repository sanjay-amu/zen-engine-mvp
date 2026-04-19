import SwiftUI

enum ZenTheme {
    static let paper = Color(red: 0.97, green: 0.94, blue: 0.90)
    static let cloud = Color(red: 0.99, green: 0.97, blue: 0.95)
    static let card = Color.white.opacity(0.34)
    static let cardBorder = Color.white.opacity(0.5)
    static let ink = Color(red: 0.23, green: 0.19, blue: 0.20)
    static let subtleInk = Color(red: 0.38, green: 0.33, blue: 0.35)
    static let accent = Color(red: 0.60, green: 0.73, blue: 0.69)
    static let sunsetGlow = Color(red: 0.93, green: 0.72, blue: 0.53)
    static let textPrimary = ink
    static let textSecondary = subtleInk

    static func gradient(for mood: SessionMood) -> LinearGradient {
        switch mood {
        case .dawn:
            return LinearGradient(
                colors: [Color(red: 0.98, green: 0.90, blue: 0.82), Color(red: 0.88, green: 0.77, blue: 0.69)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .amber:
            return LinearGradient(
                colors: [Color(red: 0.97, green: 0.83, blue: 0.66), Color(red: 0.90, green: 0.70, blue: 0.58)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .indigo:
            return LinearGradient(
                colors: [Color(red: 0.86, green: 0.82, blue: 0.92), Color(red: 0.73, green: 0.72, blue: 0.86)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .mint:
            return LinearGradient(
                colors: [Color(red: 0.85, green: 0.91, blue: 0.86), Color(red: 0.75, green: 0.82, blue: 0.79)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}
