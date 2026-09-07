import SwiftUI

struct NowRibbon: View {
    var date: Date = .now
    var showTerms: Bool = true

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(date, format: .dateTime.weekday(.wide).month(.wide).day())
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            if showTerms {
                Text(NowVerse.line(at: date))
                    .font(.system(.title3, design: .serif))
                    .foregroundStyle(KairoTheme.gold)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

struct WeatherChip: View {
    var weather: DayWeather

    var body: some View {
        Label {
            Text(weather.kind.title)
        } icon: {
            Image(systemName: weather.kind.symbol)
        }
        .font(.caption.weight(.medium))
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(.ultraThinMaterial, in: Capsule())
    }
}

struct EmptyConstellation: View {
    var title: LocalizedStringKey
    var detail: LocalizedStringKey

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "sparkle")
                .font(.title)
                .foregroundStyle(KairoTheme.gold)
            Text(title)
                .font(.headline)
            Text(detail)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(24)
    }
}

struct YearStepper: View {
    @Binding var year: Int

    var body: some View {
        HStack(spacing: 16) {
            Button {
                year -= 1
                KairoHaptics.soft()
            } label: {
                Image(systemName: "chevron.left")
            }
            Text(String(year))
                .font(.system(.title2, design: .serif).weight(.semibold))
                .monospacedDigit()
                .frame(minWidth: 72)
            Button {
                year += 1
                KairoHaptics.soft()
            } label: {
                Image(systemName: "chevron.right")
            }
        }
        .buttonStyle(.plain)
        .foregroundStyle(KairoTheme.gold)
    }
}

struct FloatingTabBar: View {
    @Binding var tab: KairoTab

    var body: some View {
        HStack(spacing: 4) {
            ForEach(KairoTab.allCases) { item in
                Button {
                    tab = item
                    KairoHaptics.light()
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: item.symbol)
                            .font(.system(size: 16, weight: .semibold))
                        Text(item.title)
                            .font(.system(size: 10, weight: .medium))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .foregroundStyle(tab == item ? KairoTheme.gold : .secondary)
                    .background {
                        if tab == item {
                            Capsule().fill(KairoTheme.gold.opacity(0.14))
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(tab == item ? .isSelected : [])
            }
        }
        .padding(6)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay {
            Capsule().strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }
}
