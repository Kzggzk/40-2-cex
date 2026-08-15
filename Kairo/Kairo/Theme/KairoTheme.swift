import SwiftUI
import UIKit

enum KairoTheme {
    static let gold = Color(red: 0.925, green: 0.722, blue: 0.353)
    static let goldSoft = Color(red: 0.93, green: 0.80, blue: 0.52)
    static let void = Color(red: 0.027, green: 0.043, blue: 0.078)
    static let voidLift = Color(red: 0.055, green: 0.08, blue: 0.14)
    static let indigo = Color(red: 0.22, green: 0.30, blue: 0.52)
    static let aurora = Color(red: 0.40, green: 0.52, blue: 0.78)
    static let mist = Color(red: 0.74, green: 0.78, blue: 0.88)
    static let paper = Color(red: 0.96, green: 0.94, blue: 0.89)
    static let ink = Color(red: 0.12, green: 0.10, blue: 0.08)

    static func eventColor(hue: Double, scheme: ColorScheme) -> Color {
        Color(hue: hue, saturation: scheme == .dark ? 0.42 : 0.48, brightness: scheme == .dark ? 0.86 : 0.62)
    }
}

struct VoidBackground: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        ZStack {
            (scheme == .dark ? KairoTheme.void : KairoTheme.paper)
            RadialGradient(
                colors: scheme == .dark
                    ? [KairoTheme.indigo.opacity(0.45), .clear]
                    : [KairoTheme.gold.opacity(0.16), .clear],
                center: .top,
                startRadius: 20,
                endRadius: 420
            )
            LinearGradient(
                colors: scheme == .dark
                    ? [KairoTheme.gold.opacity(0.08), .clear, KairoTheme.aurora.opacity(0.12)]
                    : [KairoTheme.gold.opacity(0.10), .clear],
                startPoint: .bottom,
                endPoint: .top
            )
        }
        .ignoresSafeArea()
    }
}

struct GlassCard<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    var padding: CGFloat = 16
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(
                        (scheme == .dark ? Color.white : Color.black).opacity(0.08),
                        lineWidth: 1
                    )
            }
    }
}

enum KairoHaptics {
    static func light() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func soft() {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
    }

    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}
