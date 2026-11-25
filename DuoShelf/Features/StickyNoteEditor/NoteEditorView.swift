import SwiftUI
import ThemeCanvasCore

/// Edits a sticky note's text, paper and fastener. Doodling arrives in stage 2.
struct NoteEditorView: View {
    let editor: EditorModel
    let elementID: UUID
    @Environment(\.dismiss) private var dismiss
    @State private var draft = NoteContent()

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    NoteElementView(note: draft, width: 180)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                }
                Section("Text") {
                    TextField("Write something…", text: $draft.text, axis: .vertical)
                        .lineLimit(2...6)
                        .accessibilityIdentifier("noteText")
                }
                Section("Paper") {
                    Picker("Paper", selection: $draft.paper) {
                        Text("Kraft").tag(PaperStyle.kraft)
                        Text("Grid").tag(PaperStyle.grid)
                        Text("Sticky").tag(PaperStyle.stickyNote)
                        Text("Receipt").tag(PaperStyle.receipt)
                    }
                    .pickerStyle(.segmented)
                    Picker("Fastener", selection: $draft.fastener) {
                        Text("Tape").tag(NoteFastener.tape)
                        Text("Magnet").tag(NoteFastener.magnet)
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        editor.updateContent(of: elementID, to: .note(draft))
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            if let element = editor.element(withID: elementID), case let .note(note) = element.content {
                draft = note
            }
        }
    }
}
