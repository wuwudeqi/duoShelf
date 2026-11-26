import SwiftUI
import ThemeCanvasCore

/// Edits a sticky note: handwritten text, paper, fastener and a light
/// three-color doodle.
struct NoteEditorView: View {
    let editor: EditorModel
    let elementID: UUID

    private enum Mode: Hashable {
        case write, draw
    }

    @Environment(\.dismiss) private var dismiss
    @State private var draft = NoteContent()
    @State private var mode: Mode = .write
    @State private var ink: InkColor = .charcoal
    @State private var strokeWidth: StrokeWidth = .fine
    @State private var currentStroke: [NormPoint] = []
    @FocusState private var textFocused: Bool

    private let previewWidth: CGFloat = 230

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                preview
                    .frame(maxWidth: .infinity)
                    .padding(.top, 28)

                Picker("Mode", selection: $mode) {
                    Label("Write", systemImage: "character.cursor.ibeam").tag(Mode.write)
                    Label("Draw", systemImage: "scribble").tag(Mode.draw)
                }
                .pickerStyle(.segmented)
                .onChange(of: mode) { _, newMode in textFocused = newMode == .write }

                switch mode {
                case .write:
                    TextField("Write something…", text: $draft.text, axis: .vertical)
                        .lineLimit(2...5)
                        .textFieldStyle(.roundedBorder)
                        .focused($textFocused)
                        .accessibilityIdentifier("noteText")
                case .draw:
                    drawTools
                }

                paperOptions
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 20)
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

    // MARK: - Preview and drawing surface

    /// The note as it will look, with the in-progress stroke drawn on top.
    private var previewNote: NoteContent {
        var note = draft
        if currentStroke.count > 1 {
            note.strokes.append(DoodleStroke(ink: ink, width: strokeWidth, points: currentStroke))
        }
        return note
    }

    private var preview: some View {
        NoteElementView(note: previewNote, width: previewWidth)
            .overlay {
                if mode == .draw {
                    GeometryReader { proxy in
                        Color.clear
                            .contentShape(Rectangle())
                            .gesture(drawGesture(in: proxy.size))
                    }
                }
            }
            .accessibilityIdentifier("notePreview")
    }

    private func drawGesture(in size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                let point = NormPoint(
                    x: min(max(value.location.x / size.width, 0), 1),
                    y: min(max(value.location.y / size.height, 0), 1)
                )
                currentStroke.append(point)
            }
            .onEnded { _ in
                if currentStroke.count > 1 {
                    draft.strokes.append(DoodleStroke(ink: ink, width: strokeWidth, points: currentStroke))
                }
                currentStroke = []
            }
    }

    // MARK: - Tools

    private var drawTools: some View {
        HStack(spacing: 14) {
            ForEach(InkColor.allCases, id: \.self) { color in
                Button {
                    ink = color
                } label: {
                    Circle()
                        .fill(color.color)
                        .frame(width: 30, height: 30)
                        .overlay(Circle().strokeBorder(.white.opacity(0.35), lineWidth: 1))
                        .overlay(Circle().strokeBorder(.white, lineWidth: ink == color ? 3 : 0))
                }
                .accessibilityLabel(Text(color.accessibilityName))
                .accessibilityAddTraits(ink == color ? .isSelected : [])
            }

            Divider().frame(height: 26)

            ForEach(StrokeWidth.allCases, id: \.self) { width in
                Button {
                    strokeWidth = width
                } label: {
                    Capsule()
                        .fill(strokeWidth == width ? Color.white : Color.white.opacity(0.35))
                        .frame(width: 26, height: width == .fine ? 3 : 8)
                        .frame(width: 30, height: 30)
                }
                .accessibilityLabel(Text(width == .fine ? "Fine pen" : "Bold pen"))
            }

            Spacer()

            Button {
                _ = draft.strokes.popLast()
            } label: {
                Image(systemName: "arrow.uturn.backward")
            }
            .disabled(draft.strokes.isEmpty)
            .accessibilityLabel(Text("Undo stroke"))

            Button(role: .destructive) {
                draft.strokes.removeAll()
            } label: {
                Image(systemName: "trash")
            }
            .disabled(draft.strokes.isEmpty)
            .accessibilityLabel(Text("Clear drawing"))
        }
        .font(.title3)
    }

    private var paperOptions: some View {
        VStack(spacing: 10) {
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
}

extension InkColor {
    var accessibilityName: LocalizedStringKey {
        switch self {
        case .charcoal: "Charcoal ink"
        case .vintageRed: "Red ink"
        case .markerBlue: "Blue ink"
        }
    }
}
