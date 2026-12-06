import Foundation

/// One item placed on a canvas layer: a photo, a sticky note or a sticker.
///
/// Elements are stored in back-to-front order; the last element in an array
/// is drawn on top.
public struct CanvasElement: Identifiable, Codable, Hashable, Sendable {
    public var id: UUID
    public var content: ElementContent
    public var transform: ElementTransform
    /// Width of the element at scale 1, as a fraction of the canvas width.
    public var baseWidth: Double

    public init(
        id: UUID = UUID(),
        content: ElementContent,
        transform: ElementTransform = ElementTransform(),
        baseWidth: Double? = nil
    ) {
        self.id = id
        self.content = content
        self.transform = transform
        self.baseWidth = baseWidth ?? content.defaultBaseWidth
    }
}

public enum ElementContent: Codable, Hashable, Sendable {
    case photo(PhotoContent)
    case note(NoteContent)
    case sticker(StickerContent)
    case calendar(CalendarContent)
    case cdDisc(CDContent)

    public var defaultBaseWidth: Double {
        switch self {
        case .photo: 0.42
        case .note: 0.38
        case .sticker: 0.18
        case .calendar: 0.34
        case .cdDisc: 0.32
        }
    }
}

// MARK: - Calendar & CD hero props

public enum CalendarStyle: String, Codable, CaseIterable, Sendable {
    case classicWhite
    case vintageCream
    case obsidianDark
}

public struct CalendarContent: Codable, Hashable, Sendable {
    public var style: CalendarStyle

    public init(style: CalendarStyle = .classicWhite) {
        self.style = style
    }
}

public enum CDStyle: String, Codable, CaseIterable, Sendable {
    case holographic
    case sunsetChrome
    case cyberNeon
}

public struct CDContent: Codable, Hashable, Sendable {
    public var style: CDStyle
    public var label: String

    public init(style: CDStyle = .holographic, label: String = "DUO MIX") {
        self.style = style
        self.label = label
    }
}

// MARK: - Photo

public enum PhotoFrameStyle: String, Codable, CaseIterable, Sendable {
    case polaroid
    case film
    case tornPaper
    case plain
}

public struct PhotoContent: Codable, Hashable, Sendable {
    /// File name of the image inside the project's asset folder.
    public var assetName: String
    public var frame: PhotoFrameStyle
    /// Width divided by height of the source image.
    public var aspectRatio: Double

    public init(assetName: String, frame: PhotoFrameStyle = .polaroid, aspectRatio: Double) {
        self.assetName = assetName
        self.frame = frame
        self.aspectRatio = aspectRatio
    }
}

// MARK: - Sticky note

public enum PaperStyle: String, Codable, CaseIterable, Sendable {
    case kraft
    case grid
    case stickyNote
    case receipt
}

public enum NoteFastener: String, Codable, CaseIterable, Sendable {
    case tape
    case magnet
}

public enum InkColor: String, Codable, CaseIterable, Sendable {
    case charcoal
    case vintageRed
    case markerBlue
}

public enum StrokeWidth: String, Codable, CaseIterable, Sendable {
    case fine
    case bold
}

/// A freehand stroke. Points are normalized to the note's own bounds so the
/// doodle scales with the note.
public struct DoodleStroke: Identifiable, Codable, Hashable, Sendable {
    public var id: UUID
    public var ink: InkColor
    public var width: StrokeWidth
    public var points: [NormPoint]

    public init(id: UUID = UUID(), ink: InkColor, width: StrokeWidth, points: [NormPoint]) {
        self.id = id
        self.ink = ink
        self.width = width
        self.points = points
    }
}

/// One checkable task row attached to a sticky note (V1.1 interactive widgets).
public struct NoteTodoItem: Identifiable, Codable, Hashable, Sendable {
    public var id: UUID
    public var text: String
    public var isCompleted: Bool

    public init(id: UUID = UUID(), text: String, isCompleted: Bool = false) {
        self.id = id
        self.text = text
        self.isCompleted = isCompleted
    }
}

public struct NoteContent: Codable, Hashable, Sendable {
    public var paper: PaperStyle
    public var fastener: NoteFastener
    public var text: String
    public var strokes: [DoodleStroke]
    public var todos: [NoteTodoItem]

    public init(
        paper: PaperStyle = .stickyNote,
        fastener: NoteFastener = .tape,
        text: String = "",
        strokes: [DoodleStroke] = [],
        todos: [NoteTodoItem] = []
    ) {
        self.paper = paper
        self.fastener = fastener
        self.text = text
        self.strokes = strokes
        self.todos = todos
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        paper = try container.decodeIfPresent(PaperStyle.self, forKey: .paper) ?? .stickyNote
        fastener = try container.decodeIfPresent(NoteFastener.self, forKey: .fastener) ?? .tape
        text = try container.decodeIfPresent(String.self, forKey: .text) ?? ""
        strokes = try container.decodeIfPresent([DoodleStroke].self, forKey: .strokes) ?? []
        todos = try container.decodeIfPresent([NoteTodoItem].self, forKey: .todos) ?? []
    }
}

// MARK: - Sticker

public struct StickerContent: Codable, Hashable, Sendable {
    public var stickerID: String

    public init(stickerID: String) {
        self.stickerID = stickerID
    }
}
