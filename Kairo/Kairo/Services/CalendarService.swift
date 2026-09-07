import EventKit
import Foundation
import SwiftData
import SwiftUI
import UIKit

@MainActor
@Observable
final class CalendarService {
    enum Access: Equatable {
        case unknown
        case notDetermined
        case denied
        case writeOnly
        case full
    }

    private let store = EKEventStore()
    var access: Access = .unknown
    var lastError: String?

    var canRead: Bool { access == .full }
    var canWrite: Bool { access == .full || access == .writeOnly }

    init() {
        refreshAccess()
    }

    func refreshAccess() {
        switch EKEventStore.authorizationStatus(for: .event) {
        case .fullAccess:
            access = .full
        case .writeOnly:
            access = .writeOnly
        case .denied, .restricted:
            access = .denied
        case .notDetermined:
            access = .notDetermined
        @unknown default:
            access = .unknown
        }
    }

    func requestAccess() async {
        do {
            if try await store.requestFullAccessToEvents() {
                access = .full
                return
            }
            if try await store.requestWriteOnlyAccessToEvents() {
                access = .writeOnly
                return
            }
            access = .denied
        } catch {
            lastError = error.localizedDescription
            refreshAccess()
        }
    }

    func events(in interval: DateInterval) -> [KairoEvent] {
        guard canRead else { return [] }
        let predicate = store.predicateForEvents(withStart: interval.start, end: interval.end, calendars: nil)
        return store.events(matching: predicate).map(Self.map)
    }

    func events(from start: Date, to end: Date, local: [LocalEvent], includeDemo: Bool, around selected: Date) -> [KairoEvent] {
        let interval = DateInterval(start: start, end: end)
        var items = events(in: interval)
        items += local
            .filter { $0.start < end && $0.end > start }
            .map(\.asKairoEvent)
        if includeDemo && items.filter({ $0.source != .demo }).isEmpty {
            items += Self.demoEvents(around: selected)
        }
        return items.sorted { $0.start < $1.start }
    }

    func save(_ draft: EventDraft, modelContext: ModelContext) throws {
        lastError = nil
        if let existing = draft.existing, existing.source == .eventKit, let identifier = existing.ekEventIdentifier {
            guard let ek = store.event(withIdentifier: identifier) else {
                throw ServiceError.missingEvent
            }
            apply(draft, to: ek)
            try store.save(ek, span: .thisEvent)
            return
        }
        if let existing = draft.existing, existing.source == .local {
            let target = existing.id.replacingOccurrences(of: "local-", with: "")
            if let uuid = UUID(uuidString: target) {
                let all = try modelContext.fetch(FetchDescriptor<LocalEvent>())
                if let match = all.first(where: { $0.id == uuid }) {
                    match.title = draft.title.trimmed
                    match.notes = draft.notes
                    match.start = draft.start
                    match.end = draft.isAllDay ? TimeMath.allDayEnd(from: draft.start) : draft.end
                    match.isAllDay = draft.isAllDay
                    try modelContext.save()
                    return
                }
            }
        }
        if canWrite {
            let ek = EKEvent(eventStore: store)
            ek.calendar = store.defaultCalendarForNewEvents ?? store.calendars(for: .event).first
            apply(draft, to: ek)
            try store.save(ek, span: .thisEvent)
            return
        }
        let local = LocalEvent(
            title: draft.title.trimmed,
            notes: draft.notes,
            start: draft.start,
            end: draft.isAllDay ? TimeMath.allDayEnd(from: draft.start) : draft.end,
            isAllDay: draft.isAllDay,
            hue: Double.random(in: 0.08...0.18)
        )
        modelContext.insert(local)
        try modelContext.save()
    }

    func delete(_ event: KairoEvent, modelContext: ModelContext) throws {
        lastError = nil
        switch event.source {
        case .eventKit:
            guard let identifier = event.ekEventIdentifier, let ek = store.event(withIdentifier: identifier) else {
                throw ServiceError.missingEvent
            }
            try store.remove(ek, span: .thisEvent)
        case .local:
            let target = event.id.replacingOccurrences(of: "local-", with: "")
            guard let uuid = UUID(uuidString: target) else { return }
            let all = try modelContext.fetch(FetchDescriptor<LocalEvent>())
            if let match = all.first(where: { $0.id == uuid }) {
                modelContext.delete(match)
                try modelContext.save()
            }
        case .demo:
            break
        }
    }

    private func apply(_ draft: EventDraft, to event: EKEvent) {
        event.title = draft.title.trimmed
        event.notes = draft.notes.isEmpty ? nil : draft.notes
        event.isAllDay = draft.isAllDay
        event.startDate = draft.start
        event.endDate = draft.isAllDay ? TimeMath.allDayEnd(from: draft.start) : max(draft.end, draft.start.addingTimeInterval(15 * 60))
    }

    private static func map(_ event: EKEvent) -> KairoEvent {
        let cg = event.calendar.cgColor
        let ui = UIColor(cgColor: cg)
        var hue: CGFloat = 0.12
        var saturation: CGFloat = 0
        var brightness: CGFloat = 0
        var alpha: CGFloat = 1
        ui.getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha)
        return KairoEvent(
            id: event.eventIdentifier ?? UUID().uuidString,
            title: event.title ?? String(localized: "event.untitled"),
            notes: event.notes ?? "",
            start: event.startDate,
            end: event.endDate,
            isAllDay: event.isAllDay,
            calendarTitle: event.calendar.title,
            hue: Double(hue),
            source: .eventKit,
            ekEventIdentifier: event.eventIdentifier
        )
    }

    static func demoEvents(around day: Date, calendar: Calendar = .current) -> [KairoEvent] {
        let catalog: [(id: String, title: String, notes: String, dayOffset: Int, hour: Int, minute: Int, length: TimeInterval, hue: Double)] = [
            ("demo-write", String(localized: "demo.write"), "", 0, 7, 30, 45 * 60, 0.12),
            ("demo-talk", String(localized: "demo.talk"), "", 0, 10, 0, 90 * 60, 0.62),
            ("demo-walk", String(localized: "demo.walk"), "", 0, 18, 40, 50 * 60, 0.55),
            ("demo-blank", String(localized: "demo.blank"), String(localized: "demo.blank.note"), 0, 21, 0, 40 * 60, 0.08),
            ("demo-review", String(localized: "demo.review"), "", 2, 14, 0, 60 * 60, 0.70),
            ("demo-tea", String(localized: "demo.tea"), "", -1, 16, 20, 40 * 60, 0.10),
            ("demo-focus", String(localized: "demo.focus"), "", 4, 9, 0, 120 * 60, 0.58)
        ]
        return catalog.compactMap { item in
            guard let base = calendar.date(byAdding: .day, value: item.dayOffset, to: day.startOfDay),
                  let start = calendar.date(bySettingHour: item.hour, minute: item.minute, second: 0, of: base)
            else { return nil }
            return KairoEvent(
                id: item.id,
                title: item.title,
                notes: item.notes,
                start: start,
                end: start.addingTimeInterval(item.length),
                isAllDay: false,
                calendarTitle: String(localized: "calendar.demo"),
                hue: item.hue,
                source: .demo
            )
        }
    }

    enum ServiceError: LocalizedError {
        case missingEvent
        var errorDescription: String? { String(localized: "error.missingEvent") }
    }
}

private extension String {
    var trimmed: String {
        let value = trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? String(localized: "event.untitled") : value
    }
}
