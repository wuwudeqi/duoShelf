import Observation
import SwiftUI
import ThemeCanvasCore

/// Supported `duoshelf://` deep links triggered by Control Widgets, StandBy, or Home Screen widgets.
enum AppDeepLink: Equatable, Sendable {
    case newNote
    case openInside
    case standBy

    init?(url: URL) {
        guard url.scheme?.lowercased() == "duoshelf" else { return nil }
        let host = url.host?.lowercased() ?? ""
        let path = url.path.trimmingCharacters(in: CharacterSet(charactersIn: "/")).lowercased()
        let route = host.isEmpty ? path : host
        switch route {
        case "new-note", "newnote":
            self = .newNote
        case "open-inside", "openinside", "inside":
            self = .openInside
        case "standby", "stand-by":
            self = .standBy
        default:
            return nil
        }
    }
}

/// Shared deep-link trigger observed by `RootView` and `WorkspaceView`.
@MainActor
@Observable
final class DeepLinkRouter {
    struct Request: Identifiable, Equatable {
        let id = UUID()
        let link: AppDeepLink
    }

    var pendingRequest: Request?

    func handle(url: URL) {
        guard let link = AppDeepLink(url: url) else { return }
        pendingRequest = Request(link: link)
    }

    func consume(_ request: Request) {
        if pendingRequest?.id == request.id {
            pendingRequest = nil
        }
    }

    /// Consumes a pending deep-link URL written by iOS 17 WidgetKit `OpenDuoShelfRouteIntent`.
    func consumeSharedRelayIfPresent() {
        let suiteID = AppEnvironment.appGroupID ?? StorageLocation.defaultAppGroupID
        let candidates = suiteID == StorageLocation.defaultAppGroupID
            ? [suiteID]
            : [suiteID, StorageLocation.defaultAppGroupID]
        let relayKey = "duoshelf.pendingDeepLinkURL"
        for suite in candidates {
            guard let defaults = UserDefaults(suiteName: suite),
                  let rawURL = defaults.string(forKey: relayKey)
            else { continue }
            defaults.removeObject(forKey: relayKey)
            if let url = URL(string: rawURL) {
                handle(url: url)
                return
            }
        }
    }
}

@main
struct DuoShelfApp: App {
    @State private var library = ProjectLibrary(store: AppEnvironment.makeProjectStore())
    @State private var entitlements = StoreKitEntitlementManager()
    @State private var deepLinkRouter = DeepLinkRouter()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(library)
                .environment(entitlements)
                .environment(deepLinkRouter)
                .onOpenURL { url in
                    deepLinkRouter.handle(url: url)
                }
                .task {
                    await entitlements.start()
                }
        }
    }
}

enum AppEnvironment {
    /// App Group identifier injected through Info.plist from `project.yml`.
    static var appGroupID: String? {
        Bundle.main.object(forInfoDictionaryKey: "DuoShelfAppGroupID") as? String
    }

    static func makeProjectStore() -> any ProjectStore {
        #if DEBUG
        // UI tests and demos start from a fresh, throwaway library.
        if ProcessInfo.processInfo.arguments.contains("-DuoShelfUseTemporaryStore") {
            let root = FileManager.default.temporaryDirectory.appending(path: "DuoShelfDemo-\(UUID().uuidString)")
            return FileProjectStore(rootURL: root)
        }
        #endif
        return FileProjectStore(rootURL: StorageLocation.projectsDirectory(appGroupID: appGroupID))
    }
}
