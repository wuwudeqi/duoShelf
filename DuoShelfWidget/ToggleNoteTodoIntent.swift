import AppIntents
import Foundation
import ThemeCanvasCore
import WidgetKit

// MARK: - Widget Slot Configuration Enum

/// AppIntents mirror of `WidgetSlotPosition` for Home Screen sticky-note placement.
enum WidgetSlotAppEnum: String, AppEnum, Sendable {
    case topLeft
    case topRight
    case middleLeft
    case middleRight
    case bottomLeft
    case bottomRight
    case topWide
    case middleWide
    case bottomWide

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Shelf Slot"

    static let caseDisplayRepresentations: [WidgetSlotAppEnum: DisplayRepresentation] = [
        .topLeft: DisplayRepresentation(title: "Top Left", subtitle: "Small widget"),
        .topRight: DisplayRepresentation(title: "Top Right", subtitle: "Small widget"),
        .middleLeft: DisplayRepresentation(title: "Middle Left", subtitle: "Small widget"),
        .middleRight: DisplayRepresentation(title: "Middle Right", subtitle: "Small widget"),
        .bottomLeft: DisplayRepresentation(title: "Bottom Left", subtitle: "Small widget"),
        .bottomRight: DisplayRepresentation(title: "Bottom Right", subtitle: "Small widget"),
        .topWide: DisplayRepresentation(title: "Top Wide", subtitle: "Medium widget"),
        .middleWide: DisplayRepresentation(title: "Middle Wide", subtitle: "Medium widget"),
        .bottomWide: DisplayRepresentation(title: "Bottom Wide", subtitle: "Medium widget"),
    ]

    var slotPosition: WidgetSlotPosition {
        switch self {
        case .topLeft: .topLeft
        case .topRight: .topRight
        case .middleLeft: .middleLeft
        case .middleRight: .middleRight
        case .bottomLeft: .bottomLeft
        case .bottomRight: .bottomRight
        case .topWide: .topWide
        case .middleWide: .middleWide
        case .bottomWide: .bottomWide
        }
    }
}

/// Configuration intent allowing users to align a pseudo-transparent sticky-note
/// widget to its exact Home Screen slot (and optional iPhone Duo outer screen).
struct ConfigureStickyNoteWidgetIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Configure Sticky Note"
    static let description = IntentDescription(
        "Align the sticky-note widget background to its Home Screen shelf slot."
    )

    @Parameter(title: "Shelf Slot", default: .topLeft)
    var slot: WidgetSlotAppEnum

    @Parameter(title: "Outer Screen (Duo)", default: false)
    var useOuterScreen: Bool

    init() {}

    init(slot: WidgetSlotAppEnum, useOuterScreen: Bool = false) {
        self.slot = slot
        self.useOuterScreen = useOuterScreen
    }
}

// MARK: - Interactive Todo Toggle Intent

/// Atomically toggles a single sticky-note checklist item inside the shared
/// App Group project store and refreshes all WidgetKit timelines.
struct ToggleNoteTodoIntent: AppIntent {
    static let title: LocalizedStringResource = "Toggle Sticky Note Todo"
    static let description = IntentDescription(
        "Check or uncheck a todo item on your DuoShelf sticky note without opening the app."
    )
    static let openAppWhenRun: Bool = false

    @Parameter(title: "Project ID")
    var projectIDString: String

    @Parameter(title: "Note Element ID")
    var elementIDString: String

    @Parameter(title: "Todo Item ID")
    var todoIDString: String

    init() {
        projectIDString = ""
        elementIDString = ""
        todoIDString = ""
    }

    init(projectID: UUID, elementID: UUID, todoID: UUID) {
        projectIDString = projectID.uuidString
        elementIDString = elementID.uuidString
        todoIDString = todoID.uuidString
    }

    func perform() async throws -> some IntentResult {
        guard let projectID = UUID(uuidString: projectIDString),
              let elementID = UUID(uuidString: elementIDString),
              let todoID = UUID(uuidString: todoIDString) else {
            return .result()
        }

        let appGroupID = WidgetAppGroup.resolvedID
        let store = FileProjectStore.appGroup(id: appGroupID)
        _ = try? await store.toggleTodo(
            projectID: projectID,
            elementID: elementID,
            todoID: todoID
        )
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

// MARK: - Deep Link Route Intent

enum DuoShelfDeepLinkRoute: String, AppEnum, Sendable {
    case newNote = "new-note"
    case openInside = "open-inside"
    case standby = "standby"

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "DuoShelf Destination"

    static let caseDisplayRepresentations: [DuoShelfDeepLinkRoute: DisplayRepresentation] = [
        .newNote: DisplayRepresentation(title: "New Sticky Note"),
        .openInside: DisplayRepresentation(title: "Open Shelf"),
        .standby: DisplayRepresentation(title: "StandBy Desk Frame"),
    ]

    var url: URL {
        switch self {
        case .newNote:
            URL(string: "duoshelf://new-note") ?? URL(filePath: "/")
        case .openInside:
            URL(string: "duoshelf://open-inside") ?? URL(filePath: "/")
        case .standby:
            URL(string: "duoshelf://standby") ?? URL(filePath: "/")
        }
    }
}

/// Shared UserDefaults mailbox for passing widget/control deep-link routes to the
/// main DuoShelf app on both iOS 17 and iOS 18+.
enum WidgetDeepLinkRelay {
    static let pendingRouteKey = "duoshelf.pendingDeepLinkURL"

    static func record(_ route: DuoShelfDeepLinkRoute) {
        let defaults = UserDefaults(suiteName: WidgetAppGroup.resolvedID)
        defaults?.set(route.url.absoluteString, forKey: pendingRouteKey)
    }
}

/// Launches DuoShelf directly to a named route (`duoshelf://new-note`,
/// `duoshelf://open-inside`, or `duoshelf://standby`).
struct OpenDuoShelfRouteIntent: AppIntent {
    static let title: LocalizedStringResource = "Open DuoShelf"
    static let description = IntentDescription("Open a DuoShelf workspace destination.")
    static let openAppWhenRun: Bool = true

    @Parameter(title: "Destination", default: .openInside)
    var route: DuoShelfDeepLinkRoute

    init() {
        route = .openInside
    }

    init(route: DuoShelfDeepLinkRoute) {
        self.route = route
    }

    func perform() async throws -> some IntentResult {
        WidgetDeepLinkRelay.record(route)
        return .result()
    }
}
