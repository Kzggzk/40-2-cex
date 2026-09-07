import SwiftUI

struct OnboardingView: View {
    var onFinish: () -> Void
    @State private var page = 0

    private let pages: [(symbol: String, title: LocalizedStringKey, body: LocalizedStringKey)] = [
        ("sparkle", "onboard.welcome.title", "onboard.welcome.body"),
        ("sparkles", "onboard.sky.title", "onboard.sky.body"),
        ("water.waves", "onboard.tide.title", "onboard.tide.body"),
        ("circle.dotted", "onboard.orbit.title", "onboard.orbit.body")
    ]

    var body: some View {
        ZStack {
            VoidBackground()
            VStack(spacing: 28) {
                Spacer()
                Image(systemName: pages[page].symbol)
                    .font(.system(size: 44, weight: .light))
                    .foregroundStyle(KairoTheme.gold)
                    .symbolEffect(.pulse, isActive: true)
                Text("Kairo")
                    .font(.system(size: 18, weight: .semibold, design: .serif))
                    .foregroundStyle(.secondary)
                Text(pages[page].title)
                    .font(.system(.largeTitle, design: .serif).weight(.semibold))
                    .multilineTextAlignment(.center)
                Text(pages[page].body)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
                Spacer()
                HStack(spacing: 8) {
                    ForEach(pages.indices, id: \.self) { index in
                        Capsule()
                            .fill(index == page ? KairoTheme.gold : Color.secondary.opacity(0.3))
                            .frame(width: index == page ? 18 : 7, height: 7)
                    }
                }
                Button {
                    if page < pages.count - 1 {
                        page += 1
                    } else {
                        onFinish()
                    }
                } label: {
                    Text(page < pages.count - 1 ? "onboard.next" : "onboard.begin")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                }
                .buttonStyle(.borderedProminent)
                .tint(KairoTheme.gold)
                .foregroundStyle(KairoTheme.void)
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
            }
        }
    }
}

#Preview {
    OnboardingView(onFinish: {})
}
