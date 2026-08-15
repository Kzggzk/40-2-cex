import SwiftUI

struct OrbitView: View {
    var events: [KairoEvent]
    var onEdit: (KairoEvent) -> Void
    var onCreate: (EventDraft) -> Void
    @Environment(KairoSession.self) private var session
    @Environment(\.colorScheme) private var scheme
    private var dayEvents: [KairoEvent] {
        events.filter { $0.occurs(on: session.selectedDay) && !$0.isAllDay }
    }

    private var allDayEvents: [KairoEvent] {
        events.filter { $0.occurs(on: session.selectedDay) && $0.isAllDay }
    }

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Button {
                    shiftDay(-1)
                } label: {
                    Image(systemName: "chevron.left")
                }
                Spacer()
                VStack(spacing: 2) {
                    Text(session.selectedDay, format: .dateTime.month(.wide).day().weekday(.wide))
                        .font(.system(.title3, design: .serif).weight(.semibold))
                    if Calendar.current.isDateInToday(session.selectedDay) {
                        Text("orbit.today")
                            .font(.caption)
                            .foregroundStyle(KairoTheme.gold)
                    }
                }
                Spacer()
                Button {
                    shiftDay(1)
                } label: {
                    Image(systemName: "chevron.right")
                }
            }
            .buttonStyle(.plain)
            .foregroundStyle(KairoTheme.gold)
            .padding(.horizontal, 20)

            if !allDayEvents.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(allDayEvents) { event in
                            Text(event.title)
                                .font(.caption.weight(.medium))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(KairoTheme.gold.opacity(0.14), in: Capsule())
                                .onTapGesture { onEdit(event) }
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }

            GeometryReader { geo in
                let side = min(geo.size.width, geo.size.height)
                TimelineView(.periodic(from: .now, by: 15)) { context in
                    ZStack {
                        OrbitRing()
                        hourMarks
                        ForEach(dayEvents) { event in
                            planet(event, side: side)
                        }
                        nowComet(at: context.date, side: side)
                        centerDial(at: context.date)
                    }
                    .frame(width: side, height: side)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }

            HStack {
                Button("orbit.todayJump") {
                    session.selectedDay = Date.now.startOfDay
                }
                Spacer()
                Button("orbit.add") {
                    onCreate(.new(on: session.selectedDay))
                }
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(KairoTheme.gold)
            .padding(.horizontal, 24)
            .padding(.bottom, 4)
        }
    }

    private var hourMarks: some View {
        ZStack {
            ForEach(0..<24, id: \.self) { hour in
                let angle = Angle.degrees(Double(hour) / 24 * 360 - 90)
                VStack {
                    Text(session.showDoubleHours && hour % 2 == 1 ? DoubleHour.at(hour: hour).name : String(format: "%02d", hour))
                        .font(.system(size: hour % 6 == 0 ? 11 : 8, design: .rounded))
                        .foregroundStyle(hour % 6 == 0 ? KairoTheme.goldSoft : .secondary)
                    Spacer()
                }
                .rotationEffect(angle)
            }
        }
        .padding(10)
        .allowsHitTesting(false)
    }

    private func planet(_ event: KairoEvent, side: CGFloat) -> some View {
        let radius = side * 0.36
        let angle = TimeMath.hourAngle(event.start)
        let size = min(28, 12 + event.durationHours * 4)
        return Circle()
            .fill(KairoTheme.eventColor(hue: event.hue, scheme: scheme))
            .frame(width: size, height: size)
            .shadow(color: KairoTheme.eventColor(hue: event.hue, scheme: scheme).opacity(0.45), radius: 8)
            .overlay {
                Text(event.title.prefix(1))
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.black.opacity(0.7))
            }
            .offset(x: cos(angle.radians) * radius, y: sin(angle.radians) * radius)
            .accessibilityLabel("\(event.title), \(event.start.formatted(date: .omitted, time: .shortened))")
            .onTapGesture { onEdit(event) }
            .gesture(
                DragGesture()
                    .onEnded { value in
                        let ang = Angle.radians(
                            atan2(
                                value.translation.height + sin(angle.radians) * radius,
                                value.translation.width + cos(angle.radians) * radius
                            )
                        )
                        let newStart = TimeMath.date(on: session.selectedDay, from: ang)
                        var draft = EventDraft.from(event)
                        let span = event.end.timeIntervalSince(event.start)
                        draft.start = newStart
                        draft.end = newStart.addingTimeInterval(span)
                        onCreate(draft)
                    }
            )
    }

    private func nowComet(at date: Date, side: CGFloat) -> some View {
        let radius = side * 0.36
        let angle = TimeMath.hourAngle(date)
        return Capsule()
            .fill(KairoTheme.gold)
            .frame(width: 16, height: 4)
            .offset(x: cos(angle.radians) * radius, y: sin(angle.radians) * radius)
            .rotationEffect(angle)
            .opacity(Calendar.current.isDateInToday(session.selectedDay) ? 1 : 0.15)
            .allowsHitTesting(false)
    }

    private func centerDial(at date: Date) -> some View {
        VStack(spacing: 6) {
            Text(date, style: .time)
                .font(.system(.title2, design: .serif).weight(.semibold))
                .monospacedDigit()
            if session.showSolarTerms {
                Text(NowVerse.line(at: Calendar.current.isDateInToday(session.selectedDay) ? date : session.selectedDay))
                    .font(.system(.caption, design: .serif))
                    .foregroundStyle(KairoTheme.gold)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .frame(width: 140)
            }
        }
        .allowsHitTesting(false)
    }

    private func shiftDay(_ value: Int) {
        if let next = Calendar.current.date(byAdding: .day, value: value, to: session.selectedDay) {
            session.selectedDay = next
            session.visibleYear = Calendar.current.component(.year, from: next)
            KairoHaptics.soft()
        }
    }
}

private struct OrbitRing: View {
    var body: some View {
        ZStack {
            Circle()
                .strokeBorder(KairoTheme.gold.opacity(0.18), lineWidth: 1)
                .padding(38)
            Circle()
                .strokeBorder(KairoTheme.aurora.opacity(0.12), lineWidth: 1)
                .padding(70)
            Circle()
                .fill(
                    RadialGradient(
                        colors: [KairoTheme.gold.opacity(0.16), .clear],
                        center: .center,
                        startRadius: 4,
                        endRadius: 90
                    )
                )
        }
        .allowsHitTesting(false)
    }
}
