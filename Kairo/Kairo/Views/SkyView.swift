import SwiftUI

struct SkyView: View {
    var events: [KairoEvent]
    @Environment(KairoSession.self) private var session
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var zoom: CGFloat = 1
    @State private var offset: CGSize = .zero
    @State private var selected: Date?

    var body: some View {
        @Bindable var session = session
        let days = Calendar.current.daysInYear(session.visibleYear)
        VStack(spacing: 12) {
            HStack {
                YearStepper(year: $session.visibleYear)
                Spacer()
                Button("sky.today") {
                    session.visibleYear = Calendar.current.component(.year, from: .now)
                    session.selectedDay = Date.now.startOfDay
                    selected = session.selectedDay
                    withAnimation(.snappy) {
                        zoom = 1
                        offset = .zero
                    }
                }
                .font(.subheadline.weight(.medium))
            }
            .padding(.horizontal, 20)

            GeometryReader { geo in
                let size = geo.size
                ZStack {
                    ForEach(days, id: \.self) { day in
                        star(for: day, in: size)
                    }
                    if session.showSolarTerms {
                        ForEach(SolarTerm.all(in: session.visibleYear)) { term in
                            termLabel(term, in: size)
                        }
                    }
                }
                .scaleEffect(zoom)
                .offset(offset)
                .contentShape(Rectangle())
                .gesture(panZoom)
                .onTapGesture {
                    selected = nil
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .padding(.horizontal, 12)

            if let selected {
                dayCard(selected)
                    .padding(.horizontal, 16)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            } else {
                Text("sky.hint")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.bottom, 4)
            }
        }
        .animation(reduceMotion ? nil : .snappy, value: selected)
    }

    private var panZoom: some Gesture {
        SimultaneousGesture(
            MagnificationGesture().onChanged { value in
                zoom = min(2.4, max(0.7, value))
            },
            DragGesture().onChanged { value in
                offset = value.translation
            }
        )
    }

    private func star(for day: Date, in size: CGSize) -> some View {
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: day) ?? 1
        let point = TimeMath.goldenStarPosition(dayOfYear: dayOfYear, in: size)
        let dayEvents = events.filter { $0.occurs(on: day) }
        let weather = DayWeather.measure(events: events, on: day)
        let isToday = Calendar.current.isDateInToday(day)
        let isTerm = SolarTerm.term(on: day) != nil
        let magnitude = 3.0 + weather.load * 7 + (isTerm ? 2 : 0) + (isToday ? 3 : 0)
        return Circle()
            .fill(starColor(weather: weather, isToday: isToday, isTerm: isTerm))
            .frame(width: magnitude, height: magnitude)
            .shadow(color: isToday ? KairoTheme.gold.opacity(0.8) : .clear, radius: 8)
            .position(point)
            .accessibilityLabel(starLabel(day, count: dayEvents.count, weather: weather))
            .onTapGesture {
                KairoHaptics.light()
                selected = day
                session.selectedDay = day
            }
    }

    private func termLabel(_ term: SolarTerm, in size: CGSize) -> some View {
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: term.date) ?? 1
        let point = TimeMath.goldenStarPosition(dayOfYear: dayOfYear, in: size, inset: 18)
        return Text(term.name)
            .font(.system(size: 8, weight: .medium, design: .serif))
            .foregroundStyle(KairoTheme.goldSoft.opacity(0.85))
            .position(x: point.x, y: point.y - 10)
            .allowsHitTesting(false)
    }

    private func starColor(weather: DayWeather, isToday: Bool, isTerm: Bool) -> Color {
        if isToday { return KairoTheme.gold }
        if isTerm { return KairoTheme.goldSoft }
        switch weather.kind {
        case .storm: return Color.orange.opacity(0.9)
        case .tide: return KairoTheme.aurora
        case .aurora: return Color.mint
        case .mist: return KairoTheme.mist
        case .clear: return Color.white.opacity(0.28)
        }
    }

    private func starLabel(_ day: Date, count: Int, weather: DayWeather) -> Text {
        Text(day, format: .dateTime.month().day()) + Text(" · \(count)") + Text(" · ") + Text(weather.kind.title)
    }

    @ViewBuilder
    private func dayCard(_ day: Date) -> some View {
        let dayEvents = events.filter { $0.occurs(on: day) }
        let weather = DayWeather.measure(events: events, on: day)
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(day, format: .dateTime.month(.wide).day().weekday(.wide))
                            .font(.headline)
                        if let term = SolarTerm.term(on: day) {
                            Text(term.verse)
                                .font(.system(.footnote, design: .serif))
                                .foregroundStyle(KairoTheme.gold)
                        }
                    }
                    Spacer()
                    WeatherChip(weather: weather)
                }
                if dayEvents.isEmpty {
                    Text("sky.emptyDay")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(dayEvents.prefix(4)) { event in
                        HStack {
                            Circle()
                                .fill(KairoTheme.eventColor(hue: event.hue, scheme: .dark))
                                .frame(width: 7, height: 7)
                            Text(event.title)
                                .lineLimit(1)
                            Spacer()
                            if !event.isAllDay {
                                Text(event.start, style: .time)
                                    .foregroundStyle(.secondary)
                                    .monospacedDigit()
                            }
                        }
                        .font(.subheadline)
                    }
                }
                Button("sky.openOrbit") {
                    session.selectedDay = day
                    session.tab = .orbit
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(KairoTheme.gold)
            }
        }
    }
}
