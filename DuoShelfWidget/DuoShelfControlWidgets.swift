import AppIntents
import SwiftUI
import WidgetKit

// MARK: - iOS 18 ControlWidget Intents

@available(iOS 18.0, *)
struct QuickNoteControlIntent: AppIntent {
    static let title: LocalizedStringResource = "New Sticky Note"
    static let description = IntentDescription("Launch DuoShelf directly into the sticky-note editor.")
    static let openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult & OpensIntent {
        WidgetDeepLinkRelay.record(.newNote)
        return .result(opensIntent: OpenURLIntent(DuoShelfDeepLinkRoute.newNote.url))
    }
}

@available(iOS 18.0, *)
struct OpenShelfControlIntent: AppIntent {
    static let title: LocalizedStringResource = "Open Shelf"
    static let description = IntentDescription("Launch DuoShelf straight to your inside shelf view.")
    static let openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult & OpensIntent {
        WidgetDeepLinkRelay.record(.openInside)
        return .result(opensIntent: OpenURLIntent(DuoShelfDeepLinkRoute.openInside.url))
    }
}

// MARK: - iOS 18 ControlWidgets

/// Lock Screen and Control Center quick action that launches `duoshelf://new-note`.
@available(iOS 18.0, *)
struct QuickNoteControlWidget: ControlWidget {
    static let kind = "DuoShelfQuickNoteControl"

    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: Self.kind) {
            ControlWidgetButton(action: QuickNoteControlIntent()) {
                Label("Quick Note", systemImage: "square.and.pencil")
            }
        }
        .displayName("Quick Sticky Note")
        .description("Open DuoShelf to jot a sticky note or checklist item.")
    }
}

/// Lock Screen and Control Center quick action that launches `duoshelf://open-inside`.
@available(iOS 18.0, *)
struct OpenShelfControlWidget: ControlWidget {
    static let kind = "DuoShelfOpenShelfControl"

    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: Self.kind) {
            ControlWidgetButton(action: OpenShelfControlIntent()) {
                Label("Open Shelf", systemImage: "tray.full")
            }
        }
        .displayName("Open DuoShelf")
        .description("Jump straight into your DuoShelf cabinet.")
    }
}
