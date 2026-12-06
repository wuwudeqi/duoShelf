import CoreGraphics
import Foundation

/// Home Screen or StandBy placement slot used to crop a pseudo-transparent
/// widget background from the cached clean inside wallpaper.
public enum WidgetSlotPosition: String, Codable, CaseIterable, Hashable, Sendable {
    case topLeft
    case topRight
    case middleLeft
    case middleRight
    case bottomLeft
    case bottomRight
    case topWide
    case middleWide
    case bottomWide
    case standby

    /// True for medium (`4x2`) and StandBy horizontal widgets.
    public var isWide: Bool {
        switch self {
        case .topWide, .middleWide, .bottomWide, .standby: true
        case .topLeft, .topRight, .middleLeft, .middleRight, .bottomLeft, .bottomRight: false
        }
    }

    public var isStandBy: Bool {
        self == .standby
    }

    /// Computes the normalized (`0...1`) crop rectangle for this slot on `screen`.
    public func cropRect(for screen: ScreenSpec) -> NormRect {
        if self == .standby {
            if screen.aspectRatio > 1.0 {
                return NormRect(x: 0.0, y: 0.0, width: 1.0, height: 1.0)
            }
            return NormRect(x: 0.0, y: 0.16, width: 1.0, height: 0.68)
        }

        let grid = screen.homeGrid
        let sideMargin = screen.aspectRatio > 1.0 ? 0.065 : 0.075
        let usableWidth = 1.0 - sideMargin * 2.0
        let columnGutter = screen.aspectRatio > 1.0 ? 0.036 : 0.048
        let halfWidth = (usableWidth - columnGutter) / 2.0

        let x: Double
        let width: Double
        switch self {
        case .topLeft, .middleLeft, .bottomLeft:
            x = sideMargin
            width = halfWidth
        case .topRight, .middleRight, .bottomRight:
            x = sideMargin + halfWidth + columnGutter
            width = halfWidth
        case .topWide, .middleWide, .bottomWide:
            x = sideMargin
            width = usableWidth
        case .standby:
            x = 0
            width = 1
        }

        let startRow: Int
        switch self {
        case .topLeft, .topRight, .topWide:
            startRow = 0
        case .middleLeft, .middleRight, .middleWide:
            startRow = max(1, (grid.rows - 2) / 2)
        case .bottomLeft, .bottomRight, .bottomWide:
            startRow = max(0, grid.rows - 2)
        case .standby:
            startRow = 0
        }

        let y = grid.firstRowTop + Double(startRow) * grid.rowPitch
        let desiredHeight = grid.rowPitch + grid.iconHeight
        let maxHeight = max(0.05, grid.dockTop - 0.01 - y)
        return NormRect(x: x, y: y, width: width, height: min(desiredHeight, maxHeight)).clamped()
    }

    /// Convenience helper resolving `insideScreen` (or `coverScreen` when
    /// `useOuterScreen` is true on foldable devices like iPhone Duo).
    public func cropRect(for device: DeviceProfile, useOuterScreen: Bool = false) -> NormRect {
        let screen = (useOuterScreen && device.isFoldable) ? device.coverScreen : device.insideScreen
        return cropRect(for: screen)
    }
}

/// Lightweight shared state written to `widget_snapshot.json` in the App Group
/// container so WidgetKit extensions and StandBy views render in sync with the
/// main app without scanning all project folders.
public struct WidgetSharedSnapshot: Codable, Hashable, Sendable {
    public static let currentSchemaVersion = 1

    public var schemaVersion: Int
    public var projectID: UUID
    public var projectName: String
    public var skin: SkinID
    public var deviceID: String
    public var iconGridMode: IconGridMode
    public var shelfYOffset: Double
    public var shelfDensity: ShelfDensity
    public var homeDimming: Double
    public var activeNoteElementID: UUID?
    public var note: NoteContent?
    public var cleanInsideBaseFileName: String
    public var cleanOuterHomeBaseFileName: String?
    public var updatedAt: Date

    public init(
        schemaVersion: Int = Self.currentSchemaVersion,
        projectID: UUID,
        projectName: String,
        skin: SkinID,
        deviceID: String,
        iconGridMode: IconGridMode = .standard,
        shelfYOffset: Double = 0,
        shelfDensity: ShelfDensity = .appGrid,
        homeDimming: Double = 0.1,
        activeNoteElementID: UUID? = nil,
        note: NoteContent? = nil,
        cleanInsideBaseFileName: String = FileProjectStore.cleanInsideBaseFileName,
        cleanOuterHomeBaseFileName: String? = nil,
        updatedAt: Date = Date()
    ) {
        self.schemaVersion = schemaVersion
        self.projectID = projectID
        self.projectName = projectName
        self.skin = skin
        self.deviceID = deviceID
        self.iconGridMode = iconGridMode
        self.shelfYOffset = shelfYOffset
        self.shelfDensity = shelfDensity
        self.homeDimming = homeDimming
        self.activeNoteElementID = activeNoteElementID
        self.note = note
        self.cleanInsideBaseFileName = cleanInsideBaseFileName
        self.cleanOuterHomeBaseFileName = cleanOuterHomeBaseFileName
        self.updatedAt = updatedAt
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        schemaVersion = try container.decodeIfPresent(Int.self, forKey: .schemaVersion) ?? Self.currentSchemaVersion
        projectID = try container.decode(UUID.self, forKey: .projectID)
        projectName = try container.decodeIfPresent(String.self, forKey: .projectName) ?? "My Shelf"
        skin = try container.decodeIfPresent(SkinID.self, forKey: .skin) ?? .creamWhite
        deviceID = try container.decodeIfPresent(String.self, forKey: .deviceID) ?? DeviceProfile.iPhone15ProMax.id
        iconGridMode = try container.decodeIfPresent(IconGridMode.self, forKey: .iconGridMode) ?? .standard
        shelfYOffset = try container.decodeIfPresent(Double.self, forKey: .shelfYOffset) ?? 0
        shelfDensity = try container.decodeIfPresent(ShelfDensity.self, forKey: .shelfDensity) ?? .appGrid
        homeDimming = try container.decodeIfPresent(Double.self, forKey: .homeDimming) ?? 0.1
        activeNoteElementID = try container.decodeIfPresent(UUID.self, forKey: .activeNoteElementID)
        note = try container.decodeIfPresent(NoteContent.self, forKey: .note)
        cleanInsideBaseFileName = try container.decodeIfPresent(String.self, forKey: .cleanInsideBaseFileName)
            ?? FileProjectStore.cleanInsideBaseFileName
        cleanOuterHomeBaseFileName = try container.decodeIfPresent(String.self, forKey: .cleanOuterHomeBaseFileName)
        updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt) ?? Date()
    }

    /// Resolves `deviceID` to a `DeviceProfile` (falling back to `.iPhone15ProMax`).
    public var deviceProfile: DeviceProfile {
        DeviceProfile.all.first { $0.id == deviceID } ?? .iPhone15ProMax
    }

    /// Computes the normalized (`0...1`) crop rectangle for `slot` on this snapshot's device.
    public func cropRect(for slot: WidgetSlotPosition, useOuterScreen: Bool = false) -> NormRect {
        slot.cropRect(for: deviceProfile, useOuterScreen: useOuterScreen)
    }

    /// Builds a shared widget snapshot from a `DuoProject` and target `DeviceProfile`.
    public static func make(
        from project: DuoProject,
        device: DeviceProfile,
        noteElementID: UUID? = nil,
        includeOuterHomeBase: Bool = false
    ) -> WidgetSharedSnapshot {
        let selectedNote = resolveNote(in: project, preferredElementID: noteElementID)
        return WidgetSharedSnapshot(
            projectID: project.id,
            projectName: project.name,
            skin: project.skin,
            deviceID: device.id,
            iconGridMode: project.inside.iconGridMode,
            shelfYOffset: project.inside.shelfYOffset,
            shelfDensity: project.inside.shelfDensity,
            homeDimming: project.inside.homeDimming,
            activeNoteElementID: selectedNote?.id,
            note: selectedNote?.note,
            cleanInsideBaseFileName: FileProjectStore.cleanInsideBaseFileName,
            cleanOuterHomeBaseFileName: includeOuterHomeBase ? FileProjectStore.cleanOuterHomeBaseFileName : nil,
            updatedAt: project.updatedAt
        )
    }

    private static func resolveNote(
        in project: DuoProject,
        preferredElementID: UUID?
    ) -> (id: UUID, note: NoteContent)? {
        let allElements = project.inside.decorItems + project.cover
        if let preferredElementID,
           let match = allElements.first(where: { $0.id == preferredElementID }),
           case let .note(note) = match.content {
            return (match.id, note)
        }
        // Prefer a note that has interactive todo items.
        for element in allElements {
            if case let .note(note) = element.content, !note.todos.isEmpty {
                return (element.id, note)
            }
        }
        for element in allElements {
            if case let .note(note) = element.content {
                return (element.id, note)
            }
        }
        return nil
    }
}
