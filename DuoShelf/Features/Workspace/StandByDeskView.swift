import SwiftUI
import ThemeCanvasCore

/// V1.2 In-App StandBy Horizontal Frame: a tactile nightstand / desk vignette
/// combining a live Flip Calendar, pinned Polaroid photo, and interactive
/// Sticky Note checklist synced with the active project and WidgetKit.
struct StandByDeskView: View {
    let editor: EditorModel
    var onEditNote: (UUID) -> Void = { _ in }
    var onClose: () -> Void

    @State private var nightMode = false
    @State private var showControls = true
    @State private var quickTodoText = ""
    @State private var todoToggleCount = 0

    private var activeCalendarStyle: CalendarStyle {
        let all = editor.project.cover + editor.project.inside.decorItems
        for element in all {
            if case let .calendar(cal) = element.content {
                return cal.style
            }
        }
        return nightMode ? .obsidianDark : .vintageCream
    }

    private var pinnedPhoto: PhotoContent {
        let all = editor.project.cover + editor.project.inside.decorItems
        for element in all {
            if case let .photo(photo) = element.content {
                return photo
            }
        }
        return PhotoContent(assetName: "sample.polaroid", frame: .polaroid, aspectRatio: 1.0)
    }

    private var activeNoteTarget: (id: UUID, note: NoteContent)? {
        let all = editor.project.inside.decorItems + editor.project.cover
        for element in all {
            if case let .note(note) = element.content, !note.todos.isEmpty {
                return (element.id, note)
            }
        }
        for element in all {
            if case let .note(note) = element.content {
                return (element.id, note)
            }
        }
        return nil
    }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 30)) { context in
            GeometryReader { proxy in
                let isLandscape = proxy.size.width >= proxy.size.height
                ZStack {
                    deskBackdrop
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.22)) {
                                showControls.toggle()
                            }
                        }

                    if isLandscape {
                        deskTriptych(date: context.date, size: proxy.size)
                            .padding(.horizontal, 28)
                            .padding(.vertical, 20)
                    } else {
                        VStack(spacing: 18) {
                            Spacer(minLength: 48)
                            deskTriptych(
                                date: context.date,
                                size: CGSize(width: proxy.size.width - 28, height: min(proxy.size.width * 0.64, 270))
                            )
                            .frame(height: min(proxy.size.width * 0.64, 270))
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 28, style: .continuous)
                                    .fill(nightMode ? Color(hex: 0x120607) : Color(hex: 0x16161B))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 28, style: .continuous)
                                    .strokeBorder(
                                        nightMode ? Color(hex: 0xFF453A).opacity(0.32) : .white.opacity(0.14),
                                        lineWidth: 1
                                    )
                            )
                            .shadow(color: .black.opacity(0.55), radius: 24, y: 12)
                            .padding(.horizontal, 14)

                            Label("Rotate horizontal for full-screen StandBy desk", systemImage: "iphone.landscape")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(nightMode ? Color(hex: 0xFF6961).opacity(0.75) : .white.opacity(0.55))

                            Spacer()
                        }
                    }
                }
                .overlay(alignment: .top) {
                    if showControls {
                        standByTopBar
                            .padding(.horizontal, 18)
                            .padding(.top, 10)
                            .transition(.opacity)
                    }
                }
            }
        }
        .statusBarHidden(true)
        .preferredColorScheme(.dark)
        .sensoryFeedback(.impact(flexibility: .soft, intensity: 0.55), trigger: todoToggleCount)
    }

    // MARK: - Backdrop & Top Bar

    private var deskBackdrop: some View {
        let palette = editor.project.skin.palette
        return ZStack {
            Color(hex: nightMode ? 0x050202 : 0x0A0A0D)
            if !nightMode {
                RadialGradient(
                    colors: [palette.doorTop.opacity(0.22), .clear],
                    center: UnitPoint(x: 0.22, y: 0.24),
                    startRadius: 24,
                    endRadius: 360
                )
                .blur(radius: 50)
                RadialGradient(
                    colors: [palette.lightStrip.opacity(0.16), .clear],
                    center: UnitPoint(x: 0.82, y: 0.78),
                    startRadius: 20,
                    endRadius: 340
                )
                .blur(radius: 56)
            } else {
                RadialGradient(
                    colors: [Color(hex: 0x7A1214).opacity(0.28), .clear],
                    center: .center,
                    startRadius: 30,
                    endRadius: 420
                )
                .blur(radius: 48)
            }
        }
    }

    private var standByTopBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "clock.badge.checkmark")
                    .font(.caption.weight(.semibold))
                Text("StandBy Desk")
                    .font(.caption.weight(.semibold))
                Text(verbatim: "·")
                    .opacity(0.4)
                Text(verbatim: editor.project.name)
                    .font(.caption)
                    .lineLimit(1)
            }
            .foregroundStyle(nightMode ? Color(hex: 0xFF6961) : .white.opacity(0.88))
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .studioGlassCapsule()

            Spacer()

            Button {
                withAnimation(.easeInOut(duration: 0.28)) {
                    nightMode.toggle()
                }
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: nightMode ? "moon.fill" : "moon")
                        .font(.caption.weight(.semibold))
                    Text("Night")
                        .font(.caption.weight(.semibold))
                }
                .foregroundStyle(nightMode ? Color(hex: 0xFF6961) : .white)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .studioGlassCapsule(highlighted: nightMode)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("standby.nightModeToggle")

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(nightMode ? Color(hex: 0xFF6961) : .white)
                    .frame(width: 34, height: 34)
                    .studioGlassCapsule()
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("Close StandBy"))
            .accessibilityIdentifier("standby.close")
        }
    }

    // MARK: - Horizontal 3-Panel Desk Triptych

    private func deskTriptych(date: Date, size: CGSize) -> some View {
        let cardWidth = max(min(size.width * 0.27, size.height * 0.72), 92)
        return HStack(spacing: max(size.width * 0.032, 12)) {
            calendarColumn(date: date, cardWidth: cardWidth)
                .frame(maxWidth: .infinity)

            polaroidColumn(cardWidth: cardWidth)
                .frame(maxWidth: .infinity)

            todoNoteColumn(cardWidth: min(cardWidth * 1.18, size.width * 0.34))
                .frame(maxWidth: .infinity)
        }
        .colorMultiply(nightMode ? Color(hex: 0xFF6E63) : .white)
        .saturation(nightMode ? 0.42 : 1.0)
    }

    private func calendarColumn(date: Date, cardWidth: CGFloat) -> some View {
        VStack(spacing: 10) {
            Text(date, format: .dateTime.hour().minute())
                .font(.system(size: max(cardWidth * 0.26, 22), weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(nightMode ? Color(hex: 0xFF5A4E) : .white.opacity(0.94))

            CalendarElementView(
                calendar: CalendarContent(style: nightMode ? .obsidianDark : activeCalendarStyle),
                width: cardWidth * 0.84,
                referenceDate: date
            )
            .rotationEffect(.degrees(-2))
        }
    }

    private func polaroidColumn(cardWidth: CGFloat) -> some View {
        VStack(spacing: 8) {
            PhotoElementView(
                photo: pinnedPhoto,
                width: cardWidth * 0.94,
                url: editor.assetURL(named: pinnedPhoto.assetName)
            )
            .rotationEffect(.degrees(2.2))
        }
    }

    @ViewBuilder
    private func todoNoteColumn(cardWidth: CGFloat) -> some View {
        if let target = activeNoteTarget {
            VStack(spacing: 8) {
                NoteElementView(
                    note: target.note,
                    width: cardWidth,
                    onToggleTodo: { todoID in
                        withAnimation(.snappy(duration: 0.2)) {
                            editor.toggleTodo(elementID: target.id, todoID: todoID)
                            todoToggleCount += 1
                        }
                    }
                )
                .rotationEffect(.degrees(-1.4))

                if target.note.todos.isEmpty {
                    Button {
                        onEditNote(target.id)
                    } label: {
                        Label("Add Todos", systemImage: "checklist")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.85))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Capsule().fill(.white.opacity(0.12)))
                    }
                    .buttonStyle(.plain)
                } else {
                    HStack(spacing: 6) {
                        TextField("Quick todo…", text: $quickTodoText)
                            .font(.caption2)
                            .foregroundStyle(.white)
                            .submitLabel(.done)
                            .onSubmit { addQuickTodo(to: target.id) }
                        Button {
                            addQuickTodo(to: target.id)
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.caption)
                                .foregroundStyle(Color(hex: 0xF3D27A))
                        }
                        .buttonStyle(.plain)
                        .disabled(quickTodoText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(.white.opacity(0.09)))
                    .frame(maxWidth: cardWidth)
                }
            }
        } else {
            VStack(spacing: 10) {
                Image(systemName: "note.text.badge.plus")
                    .font(.title2)
                    .foregroundStyle(.white.opacity(0.6))
                Button {
                    let noteID = editor.add(.note(NoteContent(
                        paper: .stickyNote,
                        fastener: .magnet,
                        text: "",
                        todos: [NoteTodoItem(text: String(localized: "Desk check-in"))]
                    )), to: .cover)
                    onEditNote(noteID)
                } label: {
                    Text("New Sticky Note")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.black)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Capsule().fill(.white))
                }
                .buttonStyle(.plain)
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(.white.opacity(0.06)))
        }
    }

    private func addQuickTodo(to elementID: UUID) {
        let trimmed = quickTodoText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        withAnimation(.snappy(duration: 0.2)) {
            editor.appendTodo(to: elementID, text: trimmed)
            todoToggleCount += 1
        }
        quickTodoText = ""
    }
}
