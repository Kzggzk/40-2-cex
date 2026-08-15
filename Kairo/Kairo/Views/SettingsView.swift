import SwiftUI

struct SettingsView: View {
    @Environment(CalendarService.self) private var calendar
    @Environment(KairoSession.self) private var session
    @Environment(\.openURL) private var openURL

    var body: some View {
        @Bindable var session = session
        NavigationStack {
            List {
                Section("settings.time") {
                    Picker("settings.appearance", selection: $session.appearance) {
                        ForEach(KairoSession.Appearance.allCases) { item in
                            Text(item.title).tag(item)
                        }
                    }
                    Toggle("settings.weekMonday", isOn: $session.weekStartsOnMonday)
                    Toggle("settings.solarTerms", isOn: $session.showSolarTerms)
                    Toggle("settings.doubleHours", isOn: $session.showDoubleHours)
                    Toggle("settings.demo", isOn: $session.useDemoConstellation)
                }

                Section("settings.calendar") {
                    LabeledContent("settings.access") {
                        Text(accessLabel)
                            .foregroundStyle(.secondary)
                    }
                    if calendar.access != .full {
                        Button("settings.requestAccess") {
                            Task { await calendar.requestAccess() }
                        }
                    }
                    Text("settings.calendar.help")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("settings.about") {
                    LabeledContent("settings.version", value: "1.0.0")
                    Button("settings.privacy") {
                        if let url = URL(string: "https://kzggzk.github.io/40-2-cex/privacy.html") {
                            openURL(url)
                        }
                    }
                    Button("settings.support") {
                        if let url = URL(string: "https://kzggzk.github.io/40-2-cex/support.html") {
                            openURL(url)
                        }
                    }
                    NavigationLink("settings.privacyInline") {
                        PrivacyCopyView()
                    }
                }
            }
            .navigationTitle("settings.title")
        }
    }

    private var accessLabel: LocalizedStringKey {
        switch calendar.access {
        case .full: "settings.access.full"
        case .writeOnly: "settings.access.write"
        case .denied: "settings.access.denied"
        case .notDetermined: "settings.access.none"
        case .unknown: "settings.access.unknown"
        }
    }
}

struct PrivacyCopyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("privacy.title")
                    .font(.system(.title, design: .serif).weight(.semibold))
                Text("privacy.body")
                    .font(.body)
                    .foregroundStyle(.secondary)
            }
            .padding(20)
        }
        .background(VoidBackground())
    }
}
