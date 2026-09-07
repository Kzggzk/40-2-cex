import SwiftUI

struct EventEditorView: View {
    @Environment(\.dismiss) private var dismiss
    var draft: EventDraft
    var onSave: (EventDraft) -> Void
    var onDelete: ((KairoEvent) -> Void)?

    @State private var working: EventDraft

    init(draft: EventDraft, onSave: @escaping (EventDraft) -> Void, onDelete: ((KairoEvent) -> Void)? = nil) {
        self.draft = draft
        self.onSave = onSave
        self.onDelete = onDelete
        _working = State(initialValue: draft)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("event.title", text: $working.title)
                    TextField("event.notes", text: $working.notes, axis: .vertical)
                }
                Section {
                    Toggle("event.allDay", isOn: $working.isAllDay)
                    DatePicker("event.starts", selection: $working.start, displayedComponents: working.isAllDay ? [.date] : [.date, .hourAndMinute])
                    if !working.isAllDay {
                        DatePicker("event.ends", selection: $working.end, displayedComponents: [.date, .hourAndMinute])
                    }
                }
                if let existing = working.existing, existing.source != .demo, let onDelete {
                    Section {
                        Button("event.delete", role: .destructive) {
                            onDelete(existing)
                            dismiss()
                        }
                    }
                }
            }
            .navigationTitle(working.existing == nil ? "event.new" : "event.edit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("common.cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("common.save") {
                        if working.end <= working.start {
                            working.end = working.start.addingTimeInterval(3600)
                        }
                        onSave(working)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .tint(KairoTheme.gold)
    }
}
