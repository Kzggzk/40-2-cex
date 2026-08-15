import SwiftData
import SwiftUI

struct RootView: View {
    @AppStorage("kairo.didOnboard") private var didOnboard = false
    @Environment(CalendarService.self) private var calendar
    @Environment(KairoSession.self) private var session
    @Environment(\.modelContext) private var modelContext
    @Query private var localEvents: [LocalEvent]
    @State private var showSettings = false
    @State private var editor: EventDraft?
    @State private var alert: String?

    var body: some View {
        Group {
            if didOnboard {
                appShell
            } else {
                OnboardingView {
                    didOnboard = true
                    Task { await calendar.requestAccess() }
                }
            }
        }
        .task { calendar.refreshAccess() }
        .sheet(isPresented: $showSettings) {
            SettingsView()
                .environment(calendar)
                .environment(session)
        }
        .sheet(item: $editor) { draft in
            EventEditorView(
                draft: draft,
                onSave: persist,
                onDelete: remove
            )
        }
        .alert("error.title", isPresented: Binding(
            get: { alert != nil },
            set: { if !$0 { alert = nil } }
        )) {
            Button("common.ok", role: .cancel) {}
        } message: {
            Text(alert ?? "")
        }
    }

    private var appShell: some View {
        ZStack {
            VoidBackground()
            VStack(spacing: 0) {
                header
                Group {
                    switch session.tab {
                    case .sky:
                        SkyView(events: visibleEvents)
                    case .tide:
                        TideView(events: visibleEvents, onAdd: { day in
                            editor = .new(on: day)
                        })
                    case .orbit:
                        OrbitView(
                            events: visibleEvents,
                            onEdit: { editor = .from($0) },
                            onCreate: { editor = $0 }
                        )
                    case .seeds:
                        SeedsView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                FloatingTabBar(tab: Binding(
                    get: { session.tab },
                    set: { session.tab = $0 }
                ))
            }
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            NowRibbon(date: session.tab == .orbit ? session.selectedDay : .now, showTerms: session.showSolarTerms)
            Button {
                showSettings = true
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.title3)
                    .foregroundStyle(KairoTheme.gold)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(Text("settings.title"))
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    private var visibleEvents: [KairoEvent] {
        let calendar = Calendar.current
        let yearStart = calendar.date(from: DateComponents(year: session.visibleYear, month: 1, day: 1)) ?? Date.now
        let yearEnd = calendar.date(from: DateComponents(year: session.visibleYear + 1, month: 1, day: 1)) ?? Date.now
        let week = calendar.weekDays(containing: session.selectedDay, startsOnMonday: session.weekStartsOnMonday)
        let start = min(yearStart, week.first ?? session.selectedDay)
        let end = max(yearEnd, (week.last ?? session.selectedDay).addingTimeInterval(86_400))
        return self.calendar.events(
            from: start,
            to: end,
            local: localEvents,
            includeDemo: session.useDemoConstellation,
            around: session.selectedDay
        )
    }

    private func persist(_ draft: EventDraft) {
        do {
            try calendar.save(draft, modelContext: modelContext)
            KairoHaptics.success()
        } catch {
            alert = error.localizedDescription
        }
    }

    private func remove(_ event: KairoEvent) {
        do {
            try calendar.delete(event, modelContext: modelContext)
        } catch {
            alert = error.localizedDescription
        }
    }
}
