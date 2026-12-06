import Foundation
import SwiftUI
import ThemeCanvasCore
import UIKit

// MARK: - Color & Skin Palettes

extension Color {
    init(widgetHex: UInt32) {
        self.init(
            .sRGB,
            red: Double((widgetHex >> 16) & 0xFF) / 255.0,
            green: Double((widgetHex >> 8) & 0xFF) / 255.0,
            blue: Double(widgetHex & 0xFF) / 255.0
        )
    }
}

struct WidgetSkinPalette: Sendable {
    let backdropTop: Color
    let backdropBottom: Color
    let shelfAccent: Color
    let frameTint: Color
    let isDark: Bool

    static func forSkin(_ skin: SkinID) -> WidgetSkinPalette {
        switch skin {
        case .creamWhite:
            WidgetSkinPalette(
                backdropTop: Color(widgetHex: 0xFBF7F0),
                backdropBottom: Color(widgetHex: 0xECE1CE),
                shelfAccent: Color(widgetHex: 0xD8CAB2),
                frameTint: Color(widgetHex: 0xC9B79A),
                isDark: false
            )
        case .walnut:
            WidgetSkinPalette(
                backdropTop: Color(widgetHex: 0x7A5236),
                backdropBottom: Color(widgetHex: 0x4E321F),
                shelfAccent: Color(widgetHex: 0x8B5E3C),
                frameTint: Color(widgetHex: 0xFFE2B0),
                isDark: true
            )
        case .matteBlack:
            WidgetSkinPalette(
                backdropTop: Color(widgetHex: 0x2C2C30),
                backdropBottom: Color(widgetHex: 0x161618),
                shelfAccent: Color(widgetHex: 0x45454A),
                frameTint: Color(widgetHex: 0xFFF1D6),
                isDark: true
            )
        case .gold24k:
            WidgetSkinPalette(
                backdropTop: Color(widgetHex: 0x332A1B),
                backdropBottom: Color(widgetHex: 0x1B160D),
                shelfAccent: Color(widgetHex: 0xD9AE4F),
                frameTint: Color(widgetHex: 0xF3D27A),
                isDark: true
            )
        case .acrylic:
            WidgetSkinPalette(
                backdropTop: Color(widgetHex: 0xF2F7FB),
                backdropBottom: Color(widgetHex: 0xD5E3EE),
                shelfAccent: Color(widgetHex: 0xA8C0D4),
                frameTint: Color(widgetHex: 0x8BA8BF),
                isDark: false
            )
        case .cyberGradient:
            WidgetSkinPalette(
                backdropTop: Color(widgetHex: 0x241447),
                backdropBottom: Color(widgetHex: 0x0C0922),
                shelfAccent: Color(widgetHex: 0x784BA0),
                frameTint: Color(widgetHex: 0x2BD2FF),
                isDark: true
            )
        }
    }

    var fallbackGradient: LinearGradient {
        LinearGradient(
            colors: [backdropTop, backdropBottom],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var defaultCalendarStyle: CalendarStyle {
        switch isDark {
        case true: .obsidianDark
        case false: .vintageCream
        }
    }
}

// MARK: - Typography

enum WidgetTypography {
    /// Uses Bradley Hand for Latin script and falls back to rounded system glyphs
    /// for CJK/non-Latin strings so Chinese, Japanese, and Korean notes stay legible.
    static func noteFont(for text: String, paper: PaperStyle, size: CGFloat) -> Font {
        if paper == .receipt {
            return .system(size: size * 0.84, weight: .medium, design: .monospaced)
        }
        if isLatinOnly(text) {
            return .custom("Bradley Hand", size: size)
        }
        return .system(size: size * 0.88, weight: .medium, design: .rounded)
    }

    private static func isLatinOnly(_ text: String) -> Bool {
        text.unicodeScalars.allSatisfy { scalar in
            scalar.value < 0x0250
                || (scalar.value >= 0x2000 && scalar.value <= 0x206F)
                || scalar.properties.isWhitespace
        }
    }
}

// MARK: - Paper & Fastener Surfaces

struct WidgetNotePaperBackground: View {
    let paper: PaperStyle
    let isCompactAccentMode: Bool

    var body: some View {
        if isCompactAccentMode {
            RoundedRectangle(cornerRadius: paper == .receipt ? 4 : 10, style: .continuous)
                .fill(.primary.opacity(0.1))
                .overlay {
                    RoundedRectangle(cornerRadius: paper == .receipt ? 4 : 10, style: .continuous)
                        .strokeBorder(.primary.opacity(0.32), lineWidth: 1)
                }
        } else {
            fullColorPaper
        }
    }

    @ViewBuilder
    private var fullColorPaper: some View {
        switch paper {
        case .stickyNote:
            ZStack {
                LinearGradient(
                    colors: [Color(widgetHex: 0xFFF3A1), Color(widgetHex: 0xFCE074), Color(widgetHex: 0xF5CF52)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                LinearGradient(
                    colors: [.white.opacity(0.24), .clear, .black.opacity(0.05)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        case .kraft:
            ZStack {
                Color(widgetHex: 0xD2B283)
                TextureAsset.kraft.image
                    .resizable(resizingMode: .tile)
                    .opacity(0.86)
                LinearGradient(
                    colors: [.white.opacity(0.08), .clear, Color(widgetHex: 0x4A3219).opacity(0.1)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        case .grid:
            ZStack {
                Color(widgetHex: 0xFAF8F3)
                TextureAsset.grid.image
                    .resizable(resizingMode: .tile)
                    .opacity(0.88)
                LinearGradient(
                    colors: [.white.opacity(0.18), .clear, .black.opacity(0.03)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        case .receipt:
            ZStack {
                Color(widgetHex: 0xFBFBF9)
                TextureAsset.receipt.image
                    .resizable(resizingMode: .tile)
                    .opacity(0.9)
                VStack {
                    Text(verbatim: "• • • • • • • • • • • •")
                        .font(.system(size: 7, weight: .regular, design: .monospaced))
                        .foregroundStyle(Color.black.opacity(0.22))
                        .padding(.top, 5)
                    Spacer()
                    Text(verbatim: "- - - - - - - - - - - -")
                        .font(.system(size: 7, design: .monospaced))
                        .foregroundStyle(Color.black.opacity(0.28))
                        .padding(.bottom, 5)
                }
            }
        }
    }
}

struct WidgetNoteFastenerView: View {
    let fastener: NoteFastener
    let scale: CGFloat
    let isCompactAccentMode: Bool

    var body: some View {
        switch fastener {
        case .tape:
            WidgetWashiTapeShape()
                .fill(tapeFill)
                .overlay {
                    WidgetWashiTapeShape()
                        .strokeBorder(.white.opacity(isCompactAccentMode ? 0.35 : 0.45), lineWidth: 0.6)
                }
                .frame(width: 54 * scale, height: 15 * scale)
                .rotationEffect(.degrees(-2.6))
                .shadow(color: .black.opacity(isCompactAccentMode ? 0 : 0.14), radius: 2, y: 1.5)
        case .magnet:
            magnetPin
        }
    }

    private var tapeFill: LinearGradient {
        if isCompactAccentMode {
            return LinearGradient(
                colors: [.primary.opacity(0.28), .primary.opacity(0.18)],
                startPoint: .leading,
                endPoint: .trailing
            )
        }
        return LinearGradient(
            colors: [
                Color(widgetHex: 0xF7ECD6).opacity(0.88),
                Color(widgetHex: 0xEEDDC0).opacity(0.78),
                Color(widgetHex: 0xF5E7CE).opacity(0.85),
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    private var magnetPin: some View {
        let diameter = 17 * scale
        return ZStack {
            if !isCompactAccentMode {
                Ellipse()
                    .fill(Color.black.opacity(0.3))
                    .frame(width: diameter * 0.95, height: diameter * 0.62)
                    .blur(radius: 1.8)
                    .offset(x: 1, y: diameter * 0.25)
            }
            Circle()
                .fill(
                    RadialGradient(
                        colors: isCompactAccentMode
                            ? [.primary.opacity(0.7), .primary.opacity(0.35)]
                            : [Color(widgetHex: 0xFF6B66), Color(widgetHex: 0xDF2D34), Color(widgetHex: 0x9E141B)],
                        center: UnitPoint(x: 0.34, y: 0.28),
                        startRadius: diameter * 0.05,
                        endRadius: diameter * 0.65
                    )
                )
            Ellipse()
                .fill(Color.white.opacity(0.75))
                .frame(width: diameter * 0.34, height: diameter * 0.22)
                .rotationEffect(.degrees(-28))
                .offset(x: -diameter * 0.16, y: -diameter * 0.18)
        }
        .frame(width: diameter, height: diameter)
    }
}

struct WidgetWashiTapeShape: InsettableShape {
    var insetAmount: CGFloat = 0

    func inset(by amount: CGFloat) -> WidgetWashiTapeShape {
        var copy = self
        copy.insetAmount += amount
        return copy
    }

    func path(in rect: CGRect) -> Path {
        let r = rect.insetBy(dx: insetAmount, dy: insetAmount)
        var path = Path()
        let teeth = 5
        let toothWidth = r.height * 0.16
        path.move(to: CGPoint(x: r.minX + toothWidth, y: r.minY))
        path.addLine(to: CGPoint(x: r.maxX - toothWidth, y: r.minY))
        for idx in 1...teeth {
            let y = r.minY + r.height * CGFloat(idx) / CGFloat(teeth)
            let x = idx.isMultiple(of: 2) ? r.maxX - toothWidth : r.maxX
            path.addLine(to: CGPoint(x: x, y: y))
        }
        path.addLine(to: CGPoint(x: r.minX + toothWidth, y: r.maxY))
        for idx in (0..<teeth).reversed() {
            let y = r.minY + r.height * CGFloat(idx) / CGFloat(teeth)
            let x = idx.isMultiple(of: 2) ? r.minX + toothWidth : r.minX
            path.addLine(to: CGPoint(x: x, y: y))
        }
        path.closeSubpath()
        return path
    }
}

struct WidgetTornEdgeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        let teeth = 14
        let depth = min(rect.width * 0.024, 6)
        for index in (0...teeth).reversed() {
            let x = rect.minX + rect.width * CGFloat(index) / CGFloat(teeth)
            let jitter = CGFloat((index * 7_919) % 5) / 4.0
            let y = rect.maxY - (index.isMultiple(of: 2) ? depth * (0.4 + jitter) : 0)
            path.addLine(to: CGPoint(x: x, y: y))
        }
        path.closeSubpath()
        return path
    }
}

/// Renders normalized freehand doodle strokes over a sticky note in a widget.
struct WidgetDoodleOverlay: View {
    let strokes: [DoodleStroke]
    let isCompactAccentMode: Bool

    var body: some View {
        Canvas { context, size in
            for stroke in strokes where stroke.points.count > 1 {
                var path = Path()
                path.move(to: CGPoint(
                    x: stroke.points[0].x * size.width,
                    y: stroke.points[0].y * size.height
                ))
                for point in stroke.points.dropFirst() {
                    path.addLine(to: CGPoint(
                        x: point.x * size.width,
                        y: point.y * size.height
                    ))
                }
                let lineWidth = max(1.0, size.width * (stroke.width == .fine ? 0.011 : 0.024))
                let color: Color = isCompactAccentMode ? .primary.opacity(0.8) : inkColor(for: stroke.ink)
                context.stroke(
                    path,
                    with: .color(color),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)
                )
            }
        }
        .allowsHitTesting(false)
    }

    private func inkColor(for ink: InkColor) -> Color {
        switch ink {
        case .charcoal: Color(widgetHex: 0x2B2B2B)
        case .vintageRed: Color(widgetHex: 0xB23A3A)
        case .markerBlue: Color(widgetHex: 0x2F5DA8)
        }
    }
}

/// Golden-hour coastal Polaroid fallback matching the main app's studio starter art.
struct WidgetSamplePolaroidArtwork: View {
    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            ZStack {
                LinearGradient(
                    colors: [Color(widgetHex: 0x8CA6C8), Color(widgetHex: 0xDFB19E), Color(widgetHex: 0xF5CFA0)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color(widgetHex: 0xFFF9E6), Color(widgetHex: 0xFFD99B).opacity(0.75), .clear],
                            center: .center,
                            startRadius: 2,
                            endRadius: w * 0.28
                        )
                    )
                    .frame(width: w * 0.52, height: w * 0.52)
                    .position(x: w * 0.62, y: h * 0.42)
                VStack(spacing: 0) {
                    Spacer()
                    LinearGradient(
                        colors: [Color(widgetHex: 0x8A9BB0), Color(widgetHex: 0x5E728A)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: h * 0.36)
                }
                RadialGradient(
                    colors: [.clear, Color(widgetHex: 0x3A2418).opacity(0.22)],
                    center: .center,
                    startRadius: w * 0.35,
                    endRadius: w * 0.85
                )
            }
        }
    }
}

// MARK: - Shared App Group Data Loader

struct WidgetLoadedSnapshot: Sendable {
    let snapshot: WidgetSharedSnapshot
    let note: NoteContent
    let activeNoteElementID: UUID?
    let project: DuoProject?
    let isSample: Bool
}

enum WidgetDataLoader {
    static let sampleProjectID = UUID(uuidString: "00000000-0000-0000-0000-00000000D005") ?? UUID()
    static let sampleElementID = UUID(uuidString: "00000000-0000-0000-0000-00000000E005") ?? UUID()

    static func sampleNote() -> NoteContent {
        NoteContent(
            paper: .stickyNote,
            fastener: .tape,
            text: "Desk Notes",
            strokes: [],
            todos: [
                NoteTodoItem(
                    id: UUID(uuidString: "00000000-0000-0000-0000-000000000001") ?? UUID(),
                    text: "Pick up iced oat latte",
                    isCompleted: true
                ),
                NoteTodoItem(
                    id: UUID(uuidString: "00000000-0000-0000-0000-000000000002") ?? UUID(),
                    text: "Print Sunday Polaroids",
                    isCompleted: false
                ),
                NoteTodoItem(
                    id: UUID(uuidString: "00000000-0000-0000-0000-000000000003") ?? UUID(),
                    text: "Tidy desk before 9pm",
                    isCompleted: false
                ),
            ]
        )
    }

    static func sampleSnapshot() -> WidgetLoadedSnapshot {
        let note = sampleNote()
        let snapshot = WidgetSharedSnapshot(
            projectID: sampleProjectID,
            projectName: "Cream Studio",
            skin: .creamWhite,
            deviceID: DeviceProfile.iPhone15ProMax.id,
            activeNoteElementID: sampleElementID,
            note: note
        )
        return WidgetLoadedSnapshot(
            snapshot: snapshot,
            note: note,
            activeNoteElementID: sampleElementID,
            project: nil,
            isSample: true
        )
    }

    /// Loads the shared widget snapshot (and optional backing `DuoProject`) from
    /// the App Group store, falling back to the most recent project or a starter sample.
    static func loadActiveData(includeProject: Bool = false) async -> WidgetLoadedSnapshot {
        let store = FileProjectStore.appGroup(id: WidgetAppGroup.resolvedID)

        if let snapshot = try? await store.loadWidgetSnapshot() {
            let project = includeProject ? (try? await store.loadProject(id: snapshot.projectID)) : nil
            if let note = snapshot.note {
                return WidgetLoadedSnapshot(
                    snapshot: snapshot,
                    note: note,
                    activeNoteElementID: snapshot.activeNoteElementID,
                    project: project,
                    isSample: false
                )
            }
            let resolvedProject: DuoProject?
            if let project {
                resolvedProject = project
            } else {
                resolvedProject = try? await store.loadProject(id: snapshot.projectID)
            }
            if let resolvedProject,
               let resolvedNote = firstNote(in: resolvedProject) {
                return WidgetLoadedSnapshot(
                    snapshot: snapshot,
                    note: resolvedNote.note,
                    activeNoteElementID: resolvedNote.id,
                    project: resolvedProject,
                    isSample: false
                )
            }
            return WidgetLoadedSnapshot(
                snapshot: snapshot,
                note: NoteContent(paper: .stickyNote, fastener: .tape, text: snapshot.projectName),
                activeNoteElementID: snapshot.activeNoteElementID,
                project: project,
                isSample: false
            )
        }

        if let projects = try? await store.listProjects(), let latest = projects.first {
            let snapshot = WidgetSharedSnapshot.make(from: latest, device: .iPhone15ProMax)
            let fallbackNote = snapshot.note ?? NoteContent(paper: .stickyNote, fastener: .tape, text: latest.name)
            return WidgetLoadedSnapshot(
                snapshot: snapshot,
                note: fallbackNote,
                activeNoteElementID: snapshot.activeNoteElementID,
                project: latest,
                isSample: false
            )
        }

        return sampleSnapshot()
    }

    private static func firstNote(in project: DuoProject) -> (id: UUID, note: NoteContent)? {
        let elements = project.inside.decorItems + project.cover
        for element in elements {
            if case let .note(note) = element.content, !note.todos.isEmpty {
                return (element.id, note)
            }
        }
        for element in elements {
            if case let .note(note) = element.content {
                return (element.id, note)
            }
        }
        return nil
    }
}
