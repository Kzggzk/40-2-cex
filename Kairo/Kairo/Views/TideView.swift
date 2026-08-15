import SwiftUI

struct TideView: View {
    var events: [KairoEvent]
    var onAdd: (Date) -> Void
    @Environment(KairoSession.self) private var session
    @State private var weekAnchor: Date = Date.now

    private var days: [Date] {
        Calendar.current.weekDays(containing: weekAnchor, startsOnMonday: session.weekStartsOnMonday)
    }

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Button {
                    shiftWeek(-1)
                } label: {
                    Image(systemName: "chevron.left")
                }
                Spacer()
                VStack(spacing: 4) {
                    Text(days[0], format: .dateTime.month(.abbreviated).day())
                    + Text(" – ")
                    + Text(days[6], format: .dateTime.month(.abbreviated).day())
                    Text("tide.subtitle")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .font(.system(.title3, design: .serif).weight(.semibold))
                Spacer()
                Button {
                    shiftWeek(1)
                } label: {
                    Image(systemName: "chevron.right")
                }
            }
            .buttonStyle(.plain)
            .foregroundStyle(KairoTheme.gold)
            .padding(.horizontal, 20)

            GeometryReader { geo in
                let loads = days.map { TimeMath.tideLoad(events: events, on: $0) }
                TimelineView(.periodic(from: .now, by: 60)) { context in
                    ZStack {
                        TideWave(loads: loads, now: context.date)
                        HStack(spacing: 0) {
                            ForEach(Array(days.enumerated()), id: \.offset) { index, day in
                                TideColumn(
                                    day: day,
                                    load: loads[index],
                                    events: events.filter { $0.occurs(on: day) },
                                    selected: Calendar.current.isDate(day, inSameDayAs: session.selectedDay)
                                )
                                .onTapGesture {
                                    KairoHaptics.light()
                                    session.selectedDay = day
                                    weekAnchor = day
                                }
                                .onLongPressGesture {
                                    onAdd(day)
                                }
                            }
                        }
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
            .padding(.horizontal, 8)

            selectedDayStrip
                .padding(.horizontal, 16)
        }
        .onAppear { weekAnchor = session.selectedDay }
        .onChange(of: session.selectedDay) { _, new in
            weekAnchor = new
        }
    }

    private var selectedDayStrip: some View {
        let day = session.selectedDay
        let dayEvents = events.filter { $0.occurs(on: day) }
        let weather = DayWeather.measure(events: events, on: day)
        return GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    NowRibbon(date: day, showTerms: session.showSolarTerms)
                    WeatherChip(weather: weather)
                }
                if dayEvents.isEmpty {
                    Text("tide.empty")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(dayEvents) { event in
                        HStack(alignment: .firstTextBaseline) {
                            Text(event.isAllDay ? String(localized: "event.allDay") : event.start.formatted(date: .omitted, time: .shortened))
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                                .frame(width: 56, alignment: .leading)
                            Text(event.title)
                                .font(.subheadline)
                            Spacer()
                        }
                    }
                }
                HStack {
                    Button("tide.openOrbit") { session.tab = .orbit }
                    Spacer()
                    Button("tide.add") { onAdd(day) }
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(KairoTheme.gold)
            }
        }
    }

    private func shiftWeek(_ value: Int) {
        if let next = Calendar.current.date(byAdding: .day, value: value * 7, to: weekAnchor) {
            weekAnchor = next
            session.selectedDay = next
            KairoHaptics.soft()
        }
    }
}

private struct TideColumn: View {
    var day: Date
    var load: Double
    var events: [KairoEvent]
    var selected: Bool

    var body: some View {
        VStack(spacing: 8) {
            Text(day, format: .dateTime.weekday(.narrow))
                .font(.caption.weight(.semibold))
                .foregroundStyle(selected ? KairoTheme.gold : .secondary)
            Spacer()
            VStack(spacing: 6) {
                ForEach(events.prefix(5)) { event in
                    Circle()
                        .fill(KairoTheme.eventColor(hue: event.hue, scheme: .dark))
                        .frame(width: 7, height: 7)
                }
            }
            Text(day, format: .dateTime.day())
                .font(.system(.headline, design: .serif))
                .foregroundStyle(Calendar.current.isDateInToday(day) ? KairoTheme.gold : .primary)
                .padding(.bottom, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            if selected {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(KairoTheme.gold.opacity(0.08))
            }
        }
        .accessibilityLabel(Text(day, format: .dateTime.weekday().month().day()) + Text(", \(events.count)"))
    }
}

private struct TideWave: View {
    var loads: [Double]
    var now: Date

    var body: some View {
        Canvas { context, size in
            guard loads.count == 7 else { return }
            let step = size.width / 6
            let points: [CGPoint] = loads.enumerated().map { index, load in
                CGPoint(
                    x: CGFloat(index) * step,
                    y: size.height * (0.72 - CGFloat(load) * 0.48)
                )
            }
            var path = Path()
            path.move(to: CGPoint(x: 0, y: size.height))
            path.addLine(to: CGPoint(x: points[0].x, y: points[0].y))
            for index in 0..<(points.count - 1) {
                let current = points[index]
                let next = points[index + 1]
                let mid = CGPoint(x: (current.x + next.x) / 2, y: (current.y + next.y) / 2)
                path.addQuadCurve(to: mid, control: current)
            }
            if let last = points.last {
                path.addLine(to: last)
                path.addLine(to: CGPoint(x: size.width, y: size.height))
            }
            path.closeSubpath()

            let gradient = Gradient(colors: [
                KairoTheme.gold.opacity(0.22),
                KairoTheme.aurora.opacity(0.18),
                KairoTheme.indigo.opacity(0.05)
            ])
            context.fill(
                path,
                with: .linearGradient(gradient, startPoint: CGPoint(x: 0, y: 0), endPoint: CGPoint(x: 0, y: size.height))
            )

            var stroke = Path()
            stroke.move(to: points[0])
            for index in 0..<(points.count - 1) {
                let current = points[index]
                let next = points[index + 1]
                let mid = CGPoint(x: (current.x + next.x) / 2, y: (current.y + next.y) / 2)
                stroke.addQuadCurve(to: mid, control: current)
            }
            if let last = points.last { stroke.addLine(to: last) }
            context.stroke(stroke, with: .color(KairoTheme.gold.opacity(0.55)), lineWidth: 1.5)

            let pulse = 0.5 + 0.5 * sin(now.timeIntervalSinceReferenceDate / 2.2)
            for point in points {
                let rect = CGRect(x: point.x - 3, y: point.y - 3, width: 6, height: 6)
                context.fill(Path(ellipseIn: rect), with: .color(KairoTheme.gold.opacity(0.35 + 0.25 * pulse)))
            }
        }
        .allowsHitTesting(false)
    }
}
