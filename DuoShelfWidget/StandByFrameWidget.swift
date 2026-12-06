import AppIntents
import SwiftUI
import ThemeCanvasCore
import UIKit
import WidgetKit

// MARK: - Timeline Entry

struct StandByFrameEntry: TimelineEntry {
    let date: Date
    let projectID: UUID
    let noteElementID: UUID?
    let projectName: String
    let skin: SkinID
    let calendarStyle: CalendarStyle
    let note: NoteContent
    let polaroidImage: UIImage?
    let polaroidCaption: String
    let croppedBackground: UIImage?
    let isSample: Bool

    var nextUncheckedTodo: NoteTodoItem? {
        note.todos.first { !$0.isCompleted }
    }
}

// MARK: - Timeline Provider

struct StandByFrameTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> StandByFrameEntry {
        makeSampleEntry(date: Date())
    }

    func getSnapshot(in context: Context, completion: @escaping @Sendable (StandByFrameEntry) -> Void) {
        if context.isPreview {
            completion(makeSampleEntry(date: Date()))
            return
        }
        Task {
            let entry = await loadEntry(date: Date())
            completion(entry)
        }
    }

    func getTimeline(in context: Context, completion: @escaping @Sendable (Timeline<StandByFrameEntry>) -> Void) {
        Task {
            let now = Date()
            let entry = await loadEntry(date: now)
            let nextMidnight = Self.nextMidnight(after: now)
            completion(Timeline(entries: [entry], policy: .after(nextMidnight)))
        }
    }

    private func loadEntry(date: Date) async -> StandByFrameEntry {
        let loaded = await WidgetDataLoader.loadActiveData(includeProject: true)
        if loaded.isSample {
            return makeSampleEntry(date: date)
        }

        let palette = WidgetSkinPalette.forSkin(loaded.snapshot.skin)
        let store = FileProjectStore.appGroup(id: WidgetAppGroup.resolvedID)
        let allElements = (loaded.project?.cover ?? []) + (loaded.project?.inside.decorItems ?? [])

        let calendarStyle = resolveCalendarStyle(in: allElements, fallback: palette.defaultCalendarStyle)
        let resolvedPolaroid = resolvePolaroid(
            in: allElements,
            projectID: loaded.snapshot.projectID,
            projectName: loaded.snapshot.projectName,
            store: store
        )

        let backdrop = WidgetBackgroundCropping.loadCroppedBackground(
            for: loaded.snapshot,
            slot: .standby,
            useOuterScreen: false,
            maxOutputPixels: WidgetBackgroundCropping.standByMaxOutputPixelDimension
        )

        return StandByFrameEntry(
            date: date,
            projectID: loaded.snapshot.projectID,
            noteElementID: loaded.activeNoteElementID,
            projectName: loaded.snapshot.projectName,
            skin: loaded.snapshot.skin,
            calendarStyle: calendarStyle,
            note: loaded.note,
            polaroidImage: resolvedPolaroid.image,
            polaroidCaption: resolvedPolaroid.caption,
            croppedBackground: backdrop,
            isSample: false
        )
    }

    private func resolveCalendarStyle(in elements: [CanvasElement], fallback: CalendarStyle) -> CalendarStyle {
        for element in elements {
            if case let .calendar(calendarContent) = element.content {
                return calendarContent.style
            }
        }
        return fallback
    }

    private func resolvePolaroid(
        in elements: [CanvasElement],
        projectID: UUID,
        projectName: String,
        store: FileProjectStore
    ) -> (image: UIImage?, caption: String) {
        for element in elements {
            if case let .photo(photo) = element.content {
                if photo.assetName == "sample.polaroid" {
                    return (nil, "Sunday Light ♡")
                }
                let url = store.assetURL(named: photo.assetName, projectID: projectID)
                if let image = WidgetBackgroundCropping.downsampleImage(at: url, maxPixelSize: 420) {
                    return (image, projectName)
                }
            }
        }
        return (nil, "Sunday Light ♡")
    }

    private func makeSampleEntry(date: Date) -> StandByFrameEntry {
        let sample = WidgetDataLoader.sampleSnapshot()
        return StandByFrameEntry(
            date: date,
            projectID: sample.snapshot.projectID,
            noteElementID: sample.activeNoteElementID,
            projectName: sample.snapshot.projectName,
            skin: sample.snapshot.skin,
            calendarStyle: .vintageCream,
            note: sample.note,
            polaroidImage: nil,
            polaroidCaption: "Sunday Light ♡",
            croppedBackground: nil,
            isSample: true
        )
    }

    private static func nextMidnight(after date: Date) -> Date {
        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: date)
        return calendar.date(byAdding: .day, value: 1, to: startOfToday)
            ?? date.addingTimeInterval(3_600)
    }
}

// MARK: - StandBy Frame Widget View

struct StandByFrameWidgetView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.widgetRenderingMode) private var renderingMode
    @Environment(\.showsWidgetContainerBackground) private var showsContainerBackground

    let entry: StandByFrameEntry

    /// True in StandBy Night Mode (red tint) and iOS 18 Tinted Home Screen rendering.
    private var isAccentedOrNightMode: Bool {
        renderingMode != .fullColor
    }

    var body: some View {
        Group {
            switch family {
            case .systemSmall:
                smallStandByLayout
            case .systemLarge:
                largeDeskFrameLayout
            default:
                mediumDeskFrameLayout
            }
        }
        .padding(showsContainerBackground ? outerPadding : 4)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .widgetURL(DuoShelfDeepLinkRoute.standby.url)
        .containerBackground(for: .widget) {
            standByBackdrop
        }
    }

    private var outerPadding: CGFloat {
        switch family {
        case .systemSmall: 10
        case .systemLarge: 14
        default: 12
        }
    }

    @ViewBuilder
    private var standByBackdrop: some View {
        if let image = entry.croppedBackground {
            ZStack {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                LinearGradient(
                    colors: [.black.opacity(0.08), .clear, .black.opacity(0.24)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        } else {
            let palette = WidgetSkinPalette.forSkin(entry.skin)
            ZStack(alignment: .bottom) {
                palette.fallbackGradient
                RadialGradient(
                    colors: [.clear, .black.opacity(palette.isDark ? 0.34 : 0.08)],
                    center: .center,
                    startRadius: 30,
                    endRadius: 240
                )
                Rectangle()
                    .fill(palette.shelfAccent.opacity(0.55))
                    .frame(height: 8)
                    .overlay(alignment: .top) {
                        Rectangle()
                            .fill(.white.opacity(0.32))
                            .frame(height: 1)
                    }
            }
        }
    }

    // MARK: Small (StandBy Dual-Slot Hero)

    private var smallStandByLayout: some View {
        VStack(spacing: showsContainerBackground ? 7 : 6) {
            HStack(alignment: .center, spacing: 7) {
                StandByFlipCalendarCard(
                    date: entry.date,
                    style: entry.calendarStyle,
                    compact: true,
                    accentedMode: isAccentedOrNightMode
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                StandByPolaroidCard(
                    image: entry.polaroidImage,
                    caption: nil,
                    accentedMode: isAccentedOrNightMode
                )
                .frame(width: 58, height: 74)
                .rotationEffect(.degrees(3.0))
            }
            .frame(maxHeight: .infinity)

            nextTodoStrip(compact: true)
        }
    }

    // MARK: Medium (Horizontal 3-Piece Desk Frame Triptych)

    private var mediumDeskFrameLayout: some View {
        HStack(spacing: 10) {
            StandByFlipCalendarCard(
                date: entry.date,
                style: entry.calendarStyle,
                compact: false,
                accentedMode: isAccentedOrNightMode
            )
            .frame(width: 92)

            StandByPolaroidCard(
                image: entry.polaroidImage,
                caption: entry.polaroidCaption,
                accentedMode: isAccentedOrNightMode
            )
            .frame(width: 92)
            .rotationEffect(.degrees(-2.2))

            standByStickyNotePanel(maxTodos: 2)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    // MARK: Large (Full Editorial Desk Tableau)

    private var largeDeskFrameLayout: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                StandByFlipCalendarCard(
                    date: entry.date,
                    style: entry.calendarStyle,
                    compact: false,
                    accentedMode: isAccentedOrNightMode
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                StandByPolaroidCard(
                    image: entry.polaroidImage,
                    caption: entry.polaroidCaption,
                    accentedMode: isAccentedOrNightMode
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .rotationEffect(.degrees(1.8))
            }
            .frame(height: 162)

            standByStickyNotePanel(maxTodos: 3)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    // MARK: Sticky Note & Next Todo Subviews

    @ViewBuilder
    private func nextTodoStrip(compact: Bool) -> some View {
        let isDarkSurface = !showsContainerBackground || WidgetSkinPalette.forSkin(entry.skin).isDark
        let inkColor: Color = isAccentedOrNightMode
            ? .primary
            : (isDarkSurface ? .white : Color(widgetHex: 0x262320))
        let pillFill: Color = isAccentedOrNightMode
            ? Color.primary.opacity(0.14)
            : (isDarkSurface ? Color.white.opacity(0.16) : Color(widgetHex: 0xFFF3A1).opacity(0.92))
        let strokeColor: Color = isAccentedOrNightMode
            ? Color.primary.opacity(0.32)
            : (isDarkSurface ? Color.white.opacity(0.2) : Color.black.opacity(0.08))

        Group {
            if let todo = entry.nextUncheckedTodo {
                todoStripButton(todo: todo, inkColor: inkColor, compact: compact)
            } else {
                let fallbackText = entry.note.text.trimmingCharacters(in: .whitespacesAndNewlines)
                let label = fallbackText.isEmpty ? String(localized: "All caught up") : fallbackText
                HStack(spacing: 5) {
                    Image(systemName: entry.note.todos.isEmpty ? "note.text" : "checkmark.seal.fill")
                        .font(.system(size: compact ? 10 : 11, weight: .semibold))
                        .widgetAccentable()
                    Text(label)
                        .font(.system(size: compact ? 10.5 : 11.5, weight: .semibold, design: .rounded))
                        .lineLimit(1)
                    Spacer(minLength: 0)
                }
                .foregroundStyle(inkColor)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, compact ? 5 : 6)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(pillFill)
                .overlay {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .strokeBorder(strokeColor, lineWidth: 0.75)
                }
        )
    }

    @ViewBuilder
    private func todoStripButton(todo: NoteTodoItem, inkColor: Color, compact: Bool) -> some View {
        if let elementID = entry.noteElementID, !entry.isSample {
            Button(intent: ToggleNoteTodoIntent(
                projectID: entry.projectID,
                elementID: elementID,
                todoID: todo.id
            )) {
                todoStripLabel(todo: todo, inkColor: inkColor, compact: compact)
            }
            .buttonStyle(.plain)
        } else {
            Button(intent: OpenDuoShelfRouteIntent(route: .standby)) {
                todoStripLabel(todo: todo, inkColor: inkColor, compact: compact)
            }
            .buttonStyle(.plain)
        }
    }

    private func todoStripLabel(todo: NoteTodoItem, inkColor: Color, compact: Bool) -> some View {
        HStack(spacing: 5) {
            Image(systemName: "circle")
                .font(.system(size: compact ? 10.5 : 11.5, weight: .semibold))
                .foregroundStyle(isAccentedOrNightMode ? .primary : Color(widgetHex: 0xD98A4E))
                .widgetAccentable()
            Text(todo.text)
                .font(.system(size: compact ? 10.5 : 11.5, weight: .semibold, design: .rounded))
                .foregroundStyle(inkColor)
                .lineLimit(1)
            Spacer(minLength: 0)
        }
    }

    private func standByStickyNotePanel(maxTodos: Int) -> some View {
        let inkPrimary: Color = isAccentedOrNightMode ? .primary : Color(widgetHex: 0x262320)
        let inkSecondary: Color = isAccentedOrNightMode ? .secondary : Color(widgetHex: 0x5E564C)
        let trimmed = entry.note.text.trimmingCharacters(in: .whitespacesAndNewlines)
        let title = trimmed.isEmpty ? entry.projectName : trimmed
        let visibleTodos = prioritizedTodos(limit: maxTodos)

        return ZStack(alignment: .topLeading) {
            WidgetNotePaperBackground(
                paper: entry.note.paper,
                isCompactAccentMode: isAccentedOrNightMode
            )

            if !entry.note.strokes.isEmpty {
                WidgetDoodleOverlay(
                    strokes: entry.note.strokes,
                    isCompactAccentMode: isAccentedOrNightMode
                )
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(WidgetTypography.noteFont(for: title, paper: entry.note.paper, size: 13))
                    .foregroundStyle(inkPrimary)
                    .lineLimit(visibleTodos.isEmpty ? 4 : 1)

                if !visibleTodos.isEmpty {
                    Divider()
                        .overlay(inkPrimary.opacity(0.15))

                    ForEach(visibleTodos) { item in
                        standByTodoRow(item, inkPrimary: inkPrimary, inkSecondary: inkSecondary)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 9)
            .padding(.top, 11)
            .padding(.bottom, 8)
        }
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(alignment: .top) {
            WidgetNoteFastenerView(
                fastener: entry.note.fastener,
                scale: 0.72,
                isCompactAccentMode: isAccentedOrNightMode
            )
            .offset(y: -5)
        }
        .shadow(color: .black.opacity(isAccentedOrNightMode ? 0 : 0.16), radius: 4, y: 2.5)
    }

    private func prioritizedTodos(limit: Int) -> [NoteTodoItem] {
        let unchecked = entry.note.todos.filter { !$0.isCompleted }
        let completed = entry.note.todos.filter(\.isCompleted)
        return Array((unchecked + completed).prefix(limit))
    }

    @ViewBuilder
    private func standByTodoRow(
        _ item: NoteTodoItem,
        inkPrimary: Color,
        inkSecondary: Color
    ) -> some View {
        let label = HStack(spacing: 5) {
            Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(
                    isAccentedOrNightMode
                        ? .primary
                        : (item.isCompleted ? Color(widgetHex: 0xB85D3B) : inkSecondary)
                )
                .widgetAccentable()
            Text(item.text)
                .font(WidgetTypography.noteFont(for: item.text, paper: entry.note.paper, size: 11.5))
                .foregroundStyle(item.isCompleted ? inkSecondary.opacity(0.72) : inkPrimary)
                .strikethrough(item.isCompleted, color: inkSecondary.opacity(0.8))
                .lineLimit(1)
            Spacer(minLength: 0)
        }

        if let elementID = entry.noteElementID, !entry.isSample {
            Button(intent: ToggleNoteTodoIntent(
                projectID: entry.projectID,
                elementID: elementID,
                todoID: item.id
            )) {
                label
            }
            .buttonStyle(.plain)
        } else {
            Button(intent: OpenDuoShelfRouteIntent(route: .standby)) {
                label
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Widget Definition

struct StandByFrameWidget: Widget {
    static let kind = "DuoShelfStandByFrameWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(
            kind: Self.kind,
            provider: StandByFrameTimelineProvider()
        ) { entry in
            StandByFrameWidgetView(entry: entry)
        }
        .configurationDisplayName("StandBy Desk Frame")
        .description("Tactile Flip Calendar, pinned Polaroid, and active sticky note for StandBy & Home Screen.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
        .contentMarginsDisabled()
    }
}
