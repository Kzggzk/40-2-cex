import SwiftData
import SwiftUI

struct SeedsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Seed.bloomsOn) private var seeds: [Seed]
    @State private var draftText = ""
    @State private var bloomDate = Date.now.addingTimeInterval(86_400 * 7)
    @State private var note = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("seeds.header")
                    .font(.system(.largeTitle, design: .serif).weight(.semibold))
                Text("seeds.blurb")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        TextField("seeds.placeholder", text: $draftText, axis: .vertical)
                            .textFieldStyle(.plain)
                            .font(.system(.title3, design: .serif))
                        TextField("seeds.note", text: $note, axis: .vertical)
                            .textFieldStyle(.plain)
                            .font(.footnote)
                        DatePicker("seeds.bloomOn", selection: $bloomDate, displayedComponents: .date)
                            .tint(KairoTheme.gold)
                        Button {
                            plant()
                        } label: {
                            Label("seeds.plant", systemImage: "leaf.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(KairoTheme.gold)
                        .foregroundStyle(KairoTheme.void)
                        .disabled(draftText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }

                if seeds.isEmpty {
                    EmptyConstellation(title: "seeds.empty.title", detail: "seeds.empty.detail")
                        .frame(maxWidth: .infinity)
                } else {
                    ForEach(seeds) { seed in
                        seedCard(seed)
                    }
                }
            }
            .padding(20)
            .padding(.bottom, 80)
        }
    }

    private func seedCard(_ seed: Seed) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: seed.stage.symbol)
                        .foregroundStyle(KairoTheme.gold)
                    Text(seed.stage.title)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(KairoTheme.gold)
                    Spacer()
                    Text(seed.bloomsOn, format: .dateTime.month(.abbreviated).day())
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                Text(seed.text)
                    .font(.system(.title3, design: .serif))
                if !seed.note.isEmpty {
                    Text(seed.note)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                if seed.stage == .blooming && !seed.isBloomed {
                    Button("seeds.markBloomed") {
                        seed.isBloomed = true
                        NotificationService.cancelBloom(id: seed.id)
                        KairoHaptics.success()
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(KairoTheme.gold)
                }
            }
        }
        .contextMenu {
            Button(role: .destructive) {
                NotificationService.cancelBloom(id: seed.id)
                modelContext.delete(seed)
            } label: {
                Label("seeds.delete", systemImage: "trash")
            }
        }
    }

    private func plant() {
        let text = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        let seed = Seed(text: text, note: note, bloomsOn: bloomDate.startOfDay)
        modelContext.insert(seed)
        draftText = ""
        note = ""
        bloomDate = Date.now.addingTimeInterval(86_400 * 7)
        KairoHaptics.success()
        Task {
            await NotificationService.requestIfNeeded()
            await NotificationService.scheduleBloom(for: seed)
        }
    }
}
