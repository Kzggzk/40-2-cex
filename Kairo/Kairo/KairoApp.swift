import SwiftData
import SwiftUI

@main
struct KairoApp: App {
    @State private var calendar = CalendarService()
    @State private var session = KairoSession()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(calendar)
                .environment(session)
                .preferredColorScheme(session.preferredScheme)
        }
        .modelContainer(for: [Seed.self, LocalEvent.self])
    }
}
