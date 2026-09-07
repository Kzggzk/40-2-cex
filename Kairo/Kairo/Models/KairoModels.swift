import Foundation
import SwiftData
import SwiftUI

enum KairoTab: String, CaseIterable, Identifiable {
    case sky
    case tide
    case orbit
    case seeds

    var id: String { rawValue }

    var title: LocalizedStringKey {
        switch self {
        case .sky: "tab.sky"
        case .tide: "tab.tide"
        case .orbit: "tab.orbit"
        case .seeds: "tab.seeds"
        }
    }

    var symbol: String {
        switch self {
        case .sky: "sparkle"
        case .tide: "water.waves"
        case .orbit: "circle.dotted"
        case .seeds: "leaf.fill"
        }
    }
}

@Observable
final class KairoSession {
    var selectedDay: Date = Date.now.startOfDay
    var visibleYear: Int = Calendar.current.component(.year, from: .now)
    var tab: KairoTab = .orbit
    var appearance: Appearance {
        didSet { UserDefaults.standard.set(appearance.rawValue, forKey: "kairo.appearance") }
    }
    var weekStartsOnMonday: Bool {
        didSet { UserDefaults.standard.set(weekStartsOnMonday, forKey: "kairo.weekMonday") }
    }
    var showSolarTerms: Bool {
        didSet { UserDefaults.standard.set(showSolarTerms, forKey: "kairo.solarTerms") }
    }
    var showDoubleHours: Bool {
        didSet { UserDefaults.standard.set(showDoubleHours, forKey: "kairo.doubleHours") }
    }
    var useDemoConstellation: Bool {
        didSet { UserDefaults.standard.set(useDemoConstellation, forKey: "kairo.demo") }
    }

    init() {
        let defaults = UserDefaults.standard
        appearance = Appearance(rawValue: defaults.string(forKey: "kairo.appearance") ?? "") ?? .void
        weekStartsOnMonday = defaults.object(forKey: "kairo.weekMonday") as? Bool ?? true
        showSolarTerms = defaults.object(forKey: "kairo.solarTerms") as? Bool ?? true
        showDoubleHours = defaults.object(forKey: "kairo.doubleHours") as? Bool ?? true
        useDemoConstellation = defaults.object(forKey: "kairo.demo") as? Bool ?? true
    }

    var preferredScheme: ColorScheme? {
        switch appearance {
        case .void: .dark
        case .dawn: .light
        case .system: nil
        }
    }

    enum Appearance: String, CaseIterable, Identifiable {
        case void, dawn, system
        var id: String { rawValue }
        var title: LocalizedStringKey {
            switch self {
            case .void: "settings.appearance.void"
            case .dawn: "settings.appearance.dawn"
            case .system: "settings.appearance.system"
            }
        }
    }
}

enum EventSource: String, Codable, Hashable {
    case eventKit
    case local
    case demo
}

struct KairoEvent: Identifiable, Hashable {
    var id: String
    var title: String
    var notes: String
    var start: Date
    var end: Date
    var isAllDay: Bool
    var calendarTitle: String
    var hue: Double
    var source: EventSource
    var ekEventIdentifier: String?

    var durationHours: Double {
        max(0.25, end.timeIntervalSince(start) / 3600)
    }

    func occurs(on day: Date, calendar: Calendar = .current) -> Bool {
        let startDay = calendar.startOfDay(for: start)
        let endDay = calendar.startOfDay(for: end.addingTimeInterval(-1))
        let target = calendar.startOfDay(for: day)
        return target >= startDay && target <= endDay
    }
}

struct EventDraft: Identifiable, Hashable {
    var id = UUID()
    var title = ""
    var notes = ""
    var start = Date.now.roundedToQuarterHour()
    var end = Date.now.roundedToQuarterHour().addingTimeInterval(3600)
    var isAllDay = false
    var existing: KairoEvent?

    static func new(on day: Date, hour: Int? = nil) -> EventDraft {
        var start = day.startOfDay
        if let hour {
            start = Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: day) ?? start
        } else if Calendar.current.isDateInToday(day) {
            start = Date.now.roundedToQuarterHour()
        } else {
            start = Calendar.current.date(bySettingHour: 10, minute: 0, second: 0, of: day) ?? start
        }
        return EventDraft(start: start, end: start.addingTimeInterval(3600))
    }

    static func from(_ event: KairoEvent) -> EventDraft {
        EventDraft(
            title: event.title,
            notes: event.notes,
            start: event.start,
            end: event.end,
            isAllDay: event.isAllDay,
            existing: event
        )
    }
}

@Model
final class Seed {
    var id: UUID
    var text: String
    var note: String
    var plantedAt: Date
    var bloomsOn: Date
    var isBloomed: Bool
    var linkedEventId: String?

    init(
        id: UUID = UUID(),
        text: String,
        note: String = "",
        plantedAt: Date = .now,
        bloomsOn: Date,
        isBloomed: Bool = false,
        linkedEventId: String? = nil
    ) {
        self.id = id
        self.text = text
        self.note = note
        self.plantedAt = plantedAt
        self.bloomsOn = bloomsOn
        self.isBloomed = isBloomed
        self.linkedEventId = linkedEventId
    }

    var stage: GrowthStage {
        if isBloomed { return .bloomed }
        let days = Calendar.current.dateComponents([.day], from: Date.now.startOfDay, to: bloomsOn.startOfDay).day ?? 0
        if days <= 0 { return .blooming }
        if days <= 3 { return .bud }
        if days <= 14 { return .sprout }
        return .seed
    }

    enum GrowthStage: String {
        case seed, sprout, bud, blooming, bloomed

        var symbol: String {
            switch self {
            case .seed: "circle.hexagongrid.fill"
            case .sprout: "leaf"
            case .bud: "camera.macro"
            case .blooming: "sparkle"
            case .bloomed: "checkmark.circle.fill"
            }
        }

        var title: LocalizedStringKey {
            switch self {
            case .seed: "seed.stage.seed"
            case .sprout: "seed.stage.sprout"
            case .bud: "seed.stage.bud"
            case .blooming: "seed.stage.blooming"
            case .bloomed: "seed.stage.bloomed"
            }
        }
    }
}

@Model
final class LocalEvent {
    var id: UUID
    var title: String
    var notes: String
    var start: Date
    var end: Date
    var isAllDay: Bool
    var hue: Double

    init(
        id: UUID = UUID(),
        title: String,
        notes: String = "",
        start: Date,
        end: Date,
        isAllDay: Bool = false,
        hue: Double = 0.12
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.start = start
        self.end = end
        self.isAllDay = isAllDay
        self.hue = hue
    }

    var asKairoEvent: KairoEvent {
        KairoEvent(
            id: "local-\(id.uuidString)",
            title: title,
            notes: notes,
            start: start,
            end: end,
            isAllDay: isAllDay,
            calendarTitle: String(localized: "calendar.local"),
            hue: hue,
            source: .local
        )
    }
}

struct DayWeather: Hashable {
    enum Kind: String {
        case clear, mist, tide, storm, aurora

        var title: LocalizedStringKey {
            switch self {
            case .clear: "weather.clear"
            case .mist: "weather.mist"
            case .tide: "weather.tide"
            case .storm: "weather.storm"
            case .aurora: "weather.aurora"
            }
        }

        var symbol: String {
            switch self {
            case .clear: "sun.min"
            case .mist: "cloud.fog"
            case .tide: "water.waves"
            case .storm: "cloud.bolt"
            case .aurora: "sparkles"
            }
        }
    }

    var kind: Kind
    var load: Double
    var eventCount: Int

    static func measure(events: [KairoEvent], on day: Date) -> DayWeather {
        let dayEvents = events.filter { $0.occurs(on: day) }
        let hours = dayEvents.reduce(0.0) { partial, event in
            partial + min(12, event.durationHours)
        }
        let load = min(1, hours / 8)
        let kind: Kind
        if dayEvents.contains(where: { $0.title.contains("★") || $0.notes.localizedCaseInsensitiveContains("aurora") }) {
            kind = .aurora
        } else if load >= 0.85 || dayEvents.count >= 6 {
            kind = .storm
        } else if load >= 0.45 {
            kind = .tide
        } else if dayEvents.isEmpty {
            kind = .clear
        } else {
            kind = .mist
        }
        return DayWeather(kind: kind, load: load, eventCount: dayEvents.count)
    }
}

enum TimeMath {
    static func tideLoad(events: [KairoEvent], on day: Date) -> Double {
        DayWeather.measure(events: events, on: day).load
    }

    static func hourAngle(_ date: Date, calendar: Calendar = .current) -> Angle {
        let h = calendar.component(.hour, from: date)
        let m = calendar.component(.minute, from: date)
        let hours = Double(h) + Double(m) / 60
        return Angle.degrees(hours / 24 * 360 - 90)
    }

    static func date(on day: Date, from angle: Angle, calendar: Calendar = .current) -> Date {
        var hours = (angle.degrees + 90) / 360 * 24
        while hours < 0 { hours += 24 }
        while hours >= 24 { hours -= 24 }
        let h = Int(hours)
        let m = Int((hours - Double(h)) * 60)
        return calendar.date(bySettingHour: h, minute: m, second: 0, of: day) ?? day
    }

    static func goldenStarPosition(dayOfYear: Int, in size: CGSize, inset: CGFloat = 28) -> CGPoint {
        let golden = 2.399963229728653
        let angle = Double(dayOfYear) * golden
        let t = sqrt(Double(max(dayOfYear, 1)) / 366.0)
        let radius = t * (min(size.width, size.height) / 2 - inset)
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        return CGPoint(
            x: center.x + CGFloat(cos(angle)) * radius,
            y: center.y + CGFloat(sin(angle)) * radius
        )
    }
}

extension Date {
    var startOfDay: Date { Calendar.current.startOfDay(for: self) }

    func roundedToQuarterHour() -> Date {
        let calendar = Calendar.current
        let minute = calendar.component(.minute, from: self)
        let rounded = Int((Double(minute) / 15).rounded() * 15) % 60
        let hourBump = minute >= 53 ? 1 : 0
        let hour = calendar.component(.hour, from: self) + hourBump
        return calendar.date(bySettingHour: hour % 24, minute: rounded, second: 0, of: self) ?? self
    }
}

extension Calendar {
    func daysInYear(_ year: Int) -> [Date] {
        guard let start = date(from: DateComponents(year: year, month: 1, day: 1)),
              let next = date(from: DateComponents(year: year + 1, month: 1, day: 1))
        else { return [] }
        var days: [Date] = []
        var cursor = start
        while cursor < next {
            days.append(cursor)
            cursor = date(byAdding: .day, value: 1, to: cursor) ?? next
        }
        return days
    }

    func weekDays(containing day: Date, startsOnMonday: Bool) -> [Date] {
        var cal = self
        cal.firstWeekday = startsOnMonday ? 2 : 1
        let start = cal.date(from: cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: day)) ?? day.startOfDay
        return (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: start) }
    }
}

enum L10n {
    static var isChinese: Bool {
        Locale.current.language.languageCode?.identifier.hasPrefix("zh") == true
    }
}
