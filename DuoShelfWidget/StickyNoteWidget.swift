import AppIntents
import SwiftUI
import ThemeCanvasCore
import UIKit
import WidgetKit

// MARK: - Timeline Entry

struct StickyNoteEntry: TimelineEntry {
    let date: Date
    let projectID: UUID
    let elementID: UUID?
    let projectName: String
    let skin: SkinID
    let note: NoteContent
    let slot: WidgetSlotPosition
    let useOuterScreen: Bool
    let croppedBackground: UIImage?
    let isSample: Bool
}

// MARK: - Timeline Provider

struct StickyNoteTimelineProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> StickyNoteEntry {
        let sample = WidgetDataLoader.sampleSnapshot()
        let defaultSlot: WidgetSlotPosition = context.family == .systemMedium ? .topWide : .topLeft
        return StickyNoteEntry(
            date: Date(),
            projectID: sample.snapshot.projectID,
            elementID: sample.activeNoteElementID,
            projectName: sample.snapshot.projectName,
            skin: sample.snapshot.skin,
            note: sample.note,
            slot: defaultSlot,
            useOuterScreen: false,
            croppedBackground: nil,
            isSample: true
        )
    }

    func snapshot(
        for configuration: ConfigureStickyNoteWidgetIntent,
        in context: Context
    ) async -> StickyNoteEntry {
        await buildEntry(for: configuration, family: context.family, isPreview: context.isPreview)
    }

    func timeline(
        for configuration: ConfigureStickyNoteWidgetIntent,
        in context: Context
    ) async -> Timeline<StickyNoteEntry> {
        let entry = await buildEntry(
            for: configuration,
            family: context.family,
            isPreview: context.isPreview
        )
        let nextRefresh = Date().addingTimeInterval(3_600)
        return Timeline(entries: [entry], policy: .after(nextRefresh))
    }

    private func buildEntry(
        for configuration: ConfigureStickyNoteWidgetIntent,
        family: WidgetFamily,
        isPreview: Bool
    ) async -> StickyNoteEntry {
        let loaded = await WidgetDataLoader.loadActiveData(includeProject: false)
        let slot = resolvedSlot(for: configuration, family: family, isPreview: isPreview)
        let cropped: UIImage? = loaded.isSample
            ? nil
            : WidgetBackgroundCropping.loadCroppedBackground(
                for: loaded.snapshot,
                slot: slot,
                useOuterScreen: configuration.useOuterScreen,
                maxOutputPixels: WidgetBackgroundCropping.defaultMaxOutputPixelDimension
            )

        return StickyNoteEntry(
            date: Date(),
            projectID: loaded.snapshot.projectID,
            elementID: loaded.activeNoteElementID,
            projectName: loaded.snapshot.projectName,
            skin: loaded.snapshot.skin,
            note: loaded.note,
            slot: slot,
            useOuterScreen: configuration.useOuterScreen,
            croppedBackground: cropped,
            isSample: loaded.isSample
        )
    }

    private func resolvedSlot(
        for configuration: ConfigureStickyNoteWidgetIntent,
        family: WidgetFamily,
        isPreview: Bool
    ) -> WidgetSlotPosition {
        if isPreview, family == .systemMedium, configuration.slot == .topLeft {
            return .topWide
        }
        return configuration.slot.slotPosition
    }
}

// MARK: - Widget View

struct StickyNoteWidgetView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.widgetRenderingMode) private var renderingMode

    let entry: StickyNoteEntry

    private var isAccentedOrVibrant: Bool {
        renderingMode != .fullColor
    }

    private var inkPrimary: Color {
        isAccentedOrVibrant ? .primary : Color(widgetHex: 0x262320)
    }

    private var inkSecondary: Color {
        isAccentedOrVibrant ? .secondary : Color(widgetHex: 0x5E564C)
    }

    var body: some View {
        noteCard
            .padding(.horizontal, family == .systemMedium ? 12 : 9)
            .padding(.top, 14)
            .padding(.bottom, 10)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .widgetURL(DuoShelfDeepLinkRoute.openInside.url)
            .containerBackground(for: .widget) {
                widgetBackground
            }
    }

    @ViewBuilder
    private var widgetBackground: some View {
        if let image = entry.croppedBackground {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
        } else {
            let palette = WidgetSkinPalette.forSkin(entry.skin)
            ZStack(alignment: .bottom) {
                palette.fallbackGradient
                Rectangle()
                    .fill(palette.shelfAccent.opacity(0.45))
                    .frame(height: 6)
                    .overlay(alignment: .top) {
                        Rectangle()
                            .fill(.white.opacity(0.35))
                            .frame(height: 1)
                    }
            }
        }
    }

    private var noteCard: some View {
        let cornerRadius: CGFloat = entry.note.paper == .receipt ? 0 : 8
        let tiltDegrees: Double = family == .systemMedium ? -0.45 : -0.85

        return ZStack(alignment: .topLeading) {
            WidgetNotePaperBackground(
                paper: entry.note.paper,
                isCompactAccentMode: isAccentedOrVibrant
            )

            if !entry.note.strokes.isEmpty {
                WidgetDoodleOverlay(
                    strokes: entry.note.strokes,
                    isCompactAccentMode: isAccentedOrVibrant
                )
            }

            noteContent
                .padding(.horizontal, family == .systemMedium ? 12 : 9)
                .padding(.top, entry.note.paper == .receipt ? 14 : 12)
                .padding(.bottom, entry.note.paper == .receipt ? 14 : 9)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .mask {
            if entry.note.paper == .receipt {
                WidgetTornEdgeShape()
            } else {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            }
        }
        .overlay {
            if entry.note.paper != .receipt, !isAccentedOrVibrant {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [.white.opacity(0.6), .black.opacity(0.1)],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 0.8
                    )
            }
        }
        .overlay(alignment: .top) {
            WidgetNoteFastenerView(
                fastener: entry.note.fastener,
                scale: family == .systemMedium ? 0.92 : 0.78,
                isCompactAccentMode: isAccentedOrVibrant
            )
            .offset(y: -7)
        }
        .rotationEffect(.degrees(tiltDegrees))
        .shadow(
            color: .black.opacity(isAccentedOrVibrant ? 0 : 0.16),
            radius: 5,
            x: 0,
            y: 3
        )
    }

    @ViewBuilder
    private var noteContent: some View {
        if entry.note.todos.isEmpty {
            plainNoteLayout
        } else if family == .systemMedium {
            mediumChecklistLayout
        } else {
            smallChecklistLayout
        }
    }

    private var plainNoteLayout: some View {
        let trimmed = entry.note.text.trimmingCharacters(in: .whitespacesAndNewlines)
        let displayText = trimmed.isEmpty ? entry.projectName : trimmed

        return VStack(alignment: .leading, spacing: 4) {
            Text(displayText)
                .font(WidgetTypography.noteFont(
                    for: displayText,
                    paper: entry.note.paper,
                    size: family == .systemMedium ? 17 : 15
                ))
                .foregroundStyle(inkPrimary)
                .multilineTextAlignment(.leading)
                .lineLimit(family == .systemMedium ? 4 : 5)
            Spacer(minLength: 0)
            if family == .systemMedium {
                HStack(spacing: 4) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 9, weight: .semibold))
                        .widgetAccentable()
                    Text(entry.projectName)
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .lineLimit(1)
                }
                .foregroundStyle(inkSecondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var smallChecklistLayout: some View {
        let trimmed = entry.note.text.trimmingCharacters(in: .whitespacesAndNewlines)
        let title = trimmed.isEmpty ? entry.projectName : trimmed
        let completedCount = entry.note.todos.filter(\.isCompleted).count
        let visibleTodos = Array(entry.note.todos.prefix(3))

        return VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(title)
                    .font(WidgetTypography.noteFont(for: title, paper: entry.note.paper, size: 13))
                    .foregroundStyle(inkPrimary)
                    .lineLimit(1)
                Spacer(minLength: 2)
                Text("\(completedCount)/\(entry.note.todos.count)")
                    .font(.system(size: 9.5, weight: .bold, design: .rounded))
                    .foregroundStyle(inkSecondary)
                    .widgetAccentable()
            }

            Divider()
                .overlay(inkPrimary.opacity(0.14))

            VStack(alignment: .leading, spacing: 4) {
                ForEach(visibleTodos) { item in
                    todoRow(item, fontSize: 11.5)
                }
            }

            Spacer(minLength: 0)
        }
    }

    private var mediumChecklistLayout: some View {
        let trimmed = entry.note.text.trimmingCharacters(in: .whitespacesAndNewlines)
        let title = trimmed.isEmpty ? entry.projectName : trimmed
        let completedCount = entry.note.todos.filter(\.isCompleted).count
        let visibleTodos = Array(entry.note.todos.prefix(4))
        let overflowCount = max(0, entry.note.todos.count - visibleTodos.count)

        return HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(WidgetTypography.noteFont(for: title, paper: entry.note.paper, size: 16))
                    .foregroundStyle(inkPrimary)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)

                Spacer(minLength: 0)

                Label("\(completedCount)/\(entry.note.todos.count)", systemImage: "checklist")
                    .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                    .foregroundStyle(inkSecondary)
                    .widgetAccentable()
            }
            .frame(maxWidth: 98, maxHeight: .infinity, alignment: .topLeading)

            Rectangle()
                .fill(inkPrimary.opacity(0.14))
                .frame(width: 1)
                .padding(.vertical, 2)

            VStack(alignment: .leading, spacing: 5) {
                ForEach(visibleTodos) { item in
                    todoRow(item, fontSize: 12)
                }
                if overflowCount > 0 {
                    Text("+\(overflowCount) more")
                        .font(.system(size: 9.5, weight: .medium, design: .rounded))
                        .foregroundStyle(inkSecondary)
                        .padding(.leading, 18)
                }
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }

    @ViewBuilder
    private func todoRow(_ item: NoteTodoItem, fontSize: CGFloat) -> some View {
        if let elementID = entry.elementID, !entry.isSample {
            Button(intent: ToggleNoteTodoIntent(
                projectID: entry.projectID,
                elementID: elementID,
                todoID: item.id
            )) {
                todoRowLabel(item, fontSize: fontSize)
            }
            .buttonStyle(.plain)
        } else {
            Button(intent: OpenDuoShelfRouteIntent(route: .openInside)) {
                todoRowLabel(item, fontSize: fontSize)
            }
            .buttonStyle(.plain)
        }
    }

    private func todoRowLabel(_ item: NoteTodoItem, fontSize: CGFloat) -> some View {
        let useSquareBox = entry.note.paper == .receipt || entry.note.paper == .grid
        let iconName = item.isCompleted
            ? (useSquareBox ? "checkmark.square.fill" : "checkmark.circle.fill")
            : (useSquareBox ? "square" : "circle")
        let checkTint: Color = isAccentedOrVibrant
            ? .primary
            : (item.isCompleted ? Color(widgetHex: 0xB85D3B) : inkSecondary)

        return HStack(alignment: .center, spacing: 6) {
            Image(systemName: iconName)
                .font(.system(size: fontSize, weight: .semibold))
                .foregroundStyle(checkTint)
                .widgetAccentable()

            Text(item.text)
                .font(WidgetTypography.noteFont(for: item.text, paper: entry.note.paper, size: fontSize))
                .foregroundStyle(item.isCompleted ? inkSecondary.opacity(0.75) : inkPrimary)
                .strikethrough(item.isCompleted, color: inkSecondary.opacity(0.8))
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .contentShape(Rectangle())
    }
}

// MARK: - Widget Definition

struct StickyNoteWidget: Widget {
    static let kind = "DuoShelfStickyNoteWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: Self.kind,
            intent: ConfigureStickyNoteWidgetIntent.self,
            provider: StickyNoteTimelineProvider()
        ) { entry in
            StickyNoteWidgetView(entry: entry)
        }
        .configurationDisplayName("Sticky Note")
        .description("Pseudo-transparent sticky note & interactive checklist synced with your shelf.")
        .supportedFamilies([.systemSmall, .systemMedium])
        .contentMarginsDisabled()
    }
}
