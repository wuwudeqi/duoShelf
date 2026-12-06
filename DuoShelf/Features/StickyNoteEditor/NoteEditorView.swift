import SwiftUI
import ThemeCanvasCore

/// Edits a sticky note: handwritten text, interactive checklist todos, paper,
/// fastener and a light three-color doodle.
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
    @State private var newTodoText = ""
    @FocusState private var textFocused: Bool

    private let previewWidth: CGFloat = 216

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    studioMat

                    Picker("Mode", selection: $mode) {
                        Label("Write", systemImage: "character.cursor.ibeam").tag(Mode.write)
                        Label("Draw", systemImage: "scribble").tag(Mode.draw)
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: mode) { _, newMode in textFocused = newMode == .write }

                    switch mode {
                    case .write:
                        writeComposer
                        todoChecklistSection
                    case .draw:
                        drawTools
                    }

                    paperAndFastenerSection
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
            .background(Color(hex: 0x141417).ignoresSafeArea())
            .navigationTitle("Note Studio")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        commitPendingTodoIfNeeded()
                        editor.updateContent(of: elementID, to: .note(draft))
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .accessibilityIdentifier("noteEditor.done")
                }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            if let element = editor.element(withID: elementID), case let .note(note) = element.content {
                draft = note
            }
        }
    }

    // MARK: - Studio mat & preview

    private var studioMat: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    RadialGradient(
                        colors: [Color(hex: 0x26262C), Color(hex: 0x1A1A1E)],
                        center: .center,
                        startRadius: 16,
                        endRadius: 220
                    )
                )
                .overlay(StudioDotGrid().opacity(0.18).clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous)))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .strokeBorder(.white.opacity(0.1), lineWidth: 0.75)
                )

            VStack(spacing: 12) {
                preview
                    .shadow(color: .black.opacity(0.35), radius: 18, x: 0, y: 12)

                if mode == .draw {
                    Label("Draw directly on the note", systemImage: "hand.draw")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.white.opacity(0.55))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(.black.opacity(0.32)))
                }
            }
            .padding(.vertical, 26)
        }
        .frame(maxWidth: .infinity)
    }

    /// The note as it will look, with the in-progress stroke drawn on top.
    private var previewNote: NoteContent {
        var note = draft
        if currentStroke.count > 1 {
            note.strokes.append(DoodleStroke(ink: ink, width: strokeWidth, points: currentStroke))
        }
        return note
    }

    private var preview: some View {
        let toggleHandler: ((UUID) -> Void)? = mode == .write ? { toggleTodo(id: $0) } : nil
        return NoteElementView(
            note: previewNote,
            width: previewWidth,
            onToggleTodo: toggleHandler
        )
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

    // MARK: - Write, Todos & Draw tools

    private var writeComposer: some View {
        VStack(alignment: .leading, spacing: 6) {
            TextField("Write something…", text: $draft.text, axis: .vertical)
                .lineLimit(2...5)
                .font(.body)
                .foregroundStyle(.white)
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(.white.opacity(0.07))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(textFocused ? .white.opacity(0.35) : .white.opacity(0.1), lineWidth: 1)
                )
                .focused($textFocused)
                .accessibilityIdentifier("noteText")
        }
    }

    private var todoChecklistSection: some View {
        let completedCount = draft.todos.filter(\.isCompleted).count
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Checklist", systemImage: "checklist")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.65))
                    .textCase(.uppercase)
                Spacer()
                if !draft.todos.isEmpty {
                    Text(verbatim: "\(completedCount)/\(draft.todos.count)")
                        .font(.caption2.weight(.semibold).monospacedDigit())
                        .foregroundStyle(Color(hex: 0xF3D27A))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(Color(hex: 0xF3D27A).opacity(0.14)))
                }
            }

            if !draft.todos.isEmpty {
                VStack(spacing: 8) {
                    ForEach($draft.todos) { $item in
                        HStack(spacing: 10) {
                            Button {
                                withAnimation(.snappy(duration: 0.2)) {
                                    item.isCompleted.toggle()
                                }
                            } label: {
                                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                                    .font(.title3)
                                    .foregroundStyle(item.isCompleted ? Color(hex: 0xF3D27A) : .white.opacity(0.45))
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(Text(item.isCompleted ? "Mark incomplete" : "Mark complete"))

                            TextField("Task", text: $item.text)
                                .font(.subheadline)
                                .foregroundStyle(item.isCompleted ? .white.opacity(0.45) : .white)
                                .strikethrough(item.isCompleted)

                            Button(role: .destructive) {
                                withAnimation(.snappy(duration: 0.2)) {
                                    draft.todos.removeAll { $0.id == item.id }
                                }
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .font(.subheadline)
                                    .foregroundStyle(.white.opacity(0.35))
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(Text("Delete task"))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(.white.opacity(0.06)))
                    }
                }
            }

            HStack(spacing: 10) {
                TextField("Add checklist item…", text: $newTodoText)
                    .font(.subheadline)
                    .foregroundStyle(.white)
                    .submitLabel(.done)
                    .onSubmit { appendTodo() }
                    .accessibilityIdentifier("noteTodoInput")

                Button(action: appendTodo) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundStyle(newTodoText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                            ? .white.opacity(0.28)
                            : Color(hex: 0xF3D27A))
                }
                .buttonStyle(.plain)
                .disabled(newTodoText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .accessibilityLabel(Text("Add task"))
                .accessibilityIdentifier("noteTodoAddButton")
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(.white.opacity(0.06)))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(.white.opacity(0.1), lineWidth: 0.75))
        }
    }

    private func toggleTodo(id: UUID) {
        guard let index = draft.todos.firstIndex(where: { $0.id == id }) else { return }
        withAnimation(.snappy(duration: 0.2)) {
            draft.todos[index].isCompleted.toggle()
        }
    }

    private func appendTodo() {
        let trimmed = newTodoText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        withAnimation(.snappy(duration: 0.22)) {
            draft.todos.append(NoteTodoItem(text: trimmed))
        }
        newTodoText = ""
    }

    private func commitPendingTodoIfNeeded() {
        let trimmed = newTodoText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            draft.todos.append(NoteTodoItem(text: trimmed))
            newTodoText = ""
        }
    }

    private var drawTools: some View {
        HStack(spacing: 12) {
            HStack(spacing: 10) {
                ForEach(InkColor.allCases, id: \.self) { color in
                    let isSelected = ink == color
                    Button {
                        withAnimation(.snappy(duration: 0.2)) { ink = color }
                    } label: {
                        Circle()
                            .fill(color.color)
                            .frame(width: 28, height: 28)
                            .overlay(
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [.white.opacity(0.35), .clear],
                                            startPoint: .topLeading,
                                            endPoint: .center
                                        )
                                    )
                            )
                            .overlay(Circle().strokeBorder(.white.opacity(0.35), lineWidth: 1))
                            .padding(3)
                            .overlay(
                                Circle().strokeBorder(isSelected ? .white : .clear, lineWidth: 2)
                            )
                            .scaleEffect(isSelected ? 1.06 : 1)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text(color.accessibilityName))
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }

            Divider()
                .frame(height: 24)
                .overlay(.white.opacity(0.16))

            HStack(spacing: 8) {
                ForEach(StrokeWidth.allCases, id: \.self) { width in
                    let isSelected = strokeWidth == width
                    Button {
                        withAnimation(.snappy(duration: 0.2)) { strokeWidth = width }
                    } label: {
                        Capsule()
                            .fill(isSelected ? Color.white : Color.white.opacity(0.45))
                            .frame(width: 20, height: width == .fine ? 3 : 7)
                            .frame(width: 34, height: 34)
                            .background(
                                Circle().fill(isSelected ? .white.opacity(0.18) : .white.opacity(0.05))
                            )
                            .overlay(
                                Circle().strokeBorder(isSelected ? .white.opacity(0.6) : .clear, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text(width == .fine ? "Fine pen" : "Bold pen"))
                }
            }

            Spacer(minLength: 0)

            HStack(spacing: 8) {
                Button {
                    _ = draft.strokes.popLast()
                } label: {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.subheadline.weight(.semibold))
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(.white.opacity(0.08)))
                }
                .buttonStyle(.plain)
                .disabled(draft.strokes.isEmpty)
                .opacity(draft.strokes.isEmpty ? 0.35 : 1)
                .accessibilityLabel(Text("Undo stroke"))

                Button(role: .destructive) {
                    draft.strokes.removeAll()
                } label: {
                    Image(systemName: "trash")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(draft.strokes.isEmpty ? Color.white : Color(hex: 0xFF6B6B))
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(.white.opacity(0.08)))
                }
                .buttonStyle(.plain)
                .disabled(draft.strokes.isEmpty)
                .opacity(draft.strokes.isEmpty ? 0.35 : 1)
                .accessibilityLabel(Text("Clear drawing"))
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.white.opacity(0.07))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(.white.opacity(0.12), lineWidth: 0.75)
        )
    }

    // MARK: - Paper & fastener chips

    private var paperAndFastenerSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Paper")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.55))
                    .textCase(.uppercase)

                HStack(spacing: 8) {
                    ForEach(PaperStyle.allCases, id: \.self) { paper in
                        PaperChip(
                            paper: paper,
                            isSelected: draft.paper == paper,
                            onSelect: {
                                withAnimation(.snappy(duration: 0.2)) { draft.paper = paper }
                            }
                        )
                    }
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Fastener")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.55))
                    .textCase(.uppercase)

                HStack(spacing: 10) {
                    ForEach(NoteFastener.allCases, id: \.self) { fastener in
                        FastenerChip(
                            fastener: fastener,
                            isSelected: draft.fastener == fastener,
                            onSelect: {
                                withAnimation(.snappy(duration: 0.2)) { draft.fastener = fastener }
                            }
                        )
                    }
                }
            }
        }
    }
}

// MARK: - Visual Chips & Studio Mat Grid

private struct PaperChip: View {
    let paper: PaperStyle
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: 6) {
                swatch
                    .frame(height: 30)
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(.black.opacity(0.14), lineWidth: 0.5)
                    )

                Text(paper.chipTitle)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(isSelected ? .white : .white.opacity(0.7))
            }
            .padding(8)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isSelected ? .white.opacity(0.13) : .white.opacity(0.05))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(isSelected ? .white.opacity(0.85) : .white.opacity(0.1), lineWidth: isSelected ? 1.5 : 0.75)
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var swatch: some View {
        switch paper {
        case .kraft:
            Color(hex: 0xD2B48C)
        case .grid:
            Color(hex: 0xF8F7F2)
                .overlay(GridPattern(spacing: 8).stroke(Color.blue.opacity(0.18), lineWidth: 0.6))
        case .stickyNote:
            LinearGradient(colors: [Color(hex: 0xFFEB8A), Color(hex: 0xFAD964)], startPoint: .top, endPoint: .bottom)
        case .receipt:
            Color(hex: 0xF3F2EE)
                .overlay(alignment: .bottom) {
                    Text(verbatim: "- - - -")
                        .font(.system(size: 7, design: .monospaced))
                        .foregroundStyle(.gray)
                        .padding(.bottom, 2)
                }
        }
    }
}

private struct FastenerChip: View {
    let fastener: NoteFastener
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 8) {
                fastenerPreview
                Text(fastener == .tape ? "Washi Tape" : "Magnet Pin")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(isSelected ? .white : .white.opacity(0.75))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Spacer(minLength: 4)
                Image(systemName: "checkmark.circle.fill")
                    .font(.subheadline)
                    .foregroundStyle(.white)
                    .opacity(isSelected ? 1 : 0)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isSelected ? .white.opacity(0.13) : .white.opacity(0.05))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(isSelected ? .white.opacity(0.85) : .white.opacity(0.1), lineWidth: isSelected ? 1.5 : 0.75)
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var fastenerPreview: some View {
        switch fastener {
        case .tape:
            RoundedRectangle(cornerRadius: 2)
                .fill(Color(hex: 0xF4E3C1).opacity(0.9))
                .frame(width: 24, height: 9)
                .rotationEffect(.degrees(-8))
        case .magnet:
            Circle()
                .fill(Color(hex: 0xE5484D).gradient)
                .frame(width: 16, height: 16)
                .overlay(
                    Circle()
                        .fill(.white.opacity(0.45))
                        .frame(width: 5, height: 5)
                        .offset(x: -2.5, y: -2.5)
                )
        }
    }
}

private struct StudioDotGrid: View {
    var body: some View {
        Canvas { context, size in
            let step: CGFloat = 18
            var y: CGFloat = step
            while y < size.height {
                var x: CGFloat = step
                while x < size.width {
                    let rect = CGRect(x: x - 1, y: y - 1, width: 2, height: 2)
                    context.fill(Path(ellipseIn: rect), with: .color(.white))
                    x += step
                }
                y += step
            }
        }
        .allowsHitTesting(false)
    }
}

private extension PaperStyle {
    var chipTitle: LocalizedStringKey {
        switch self {
        case .kraft: "Kraft"
        case .grid: "Grid"
        case .stickyNote: "Sticky"
        case .receipt: "Receipt"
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
