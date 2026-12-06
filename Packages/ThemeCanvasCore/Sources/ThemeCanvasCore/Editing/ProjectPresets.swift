import Foundation

/// Ready-made starting points backed by bundled `ThemePack` manifests so a new
/// user never faces an empty canvas.
public enum ProjectPresets {
    private static let cachedPacks: [ThemePackManifest] = {
        (try? BundledThemePackProvider.shared.loadPacksSync()) ?? []
    }()

    /// All bundled ThemePacks decoded from `Bundle.module`.
    public static var packs: [ThemePackManifest] {
        cachedPacks
    }

    /// Every curated preset across all bundled ThemePacks (flagship + expansion packs).
    public static var allPresets: [ThemePackPresetSpec] {
        cachedPacks.flatMap(\.presets)
    }

    /// Curated presets for a specific skin.
    ///
    /// By default returns the flagship `shelf` pack presets (4 per skin). Pass
    /// `includeAdditionalPacks: true` to include presets from expansion packs
    /// that map onto the same underlying `SkinID`.
    public static func presets(
        for skin: SkinID,
        includeAdditionalPacks: Bool = false
    ) -> [ThemePackPresetSpec] {
        if !includeAdditionalPacks,
           let flagship = cachedPacks.first(where: { $0.id == BundledThemePackProvider.flagshipPackID }) {
            return flagship.presets(for: skin)
        }
        return cachedPacks.flatMap { $0.presets(for: skin) }
    }

    /// Curated presets belonging to a specific ThemePack (e.g. `"shelf"`, `"retro-fridge"`, `"tokyo-desk"`).
    public static func presets(inPack packID: String) -> [ThemePackPresetSpec] {
        cachedPacks.first { $0.id == packID }?.presets ?? []
    }

    /// Looks up a single preset specification by its unique identifier.
    public static func preset(id: String) -> ThemePackPresetSpec? {
        allPresets.first { $0.id == id }
    }

    /// Instantiates a fresh `DuoProject` from a `ThemePackPresetSpec`.
    public static func project(from preset: ThemePackPresetSpec, name: String? = nil) -> DuoProject {
        preset.makeProject(name: name)
    }

    /// Default starter project for a skin (defaults to the free `.creamWhite` skin).
    public static func starter(name: String = "My Shelf", skin: SkinID = .creamWhite) -> DuoProject {
        let skinPresets = presets(for: skin)
        if let chosen = skinPresets.first(where: \.isDefault) ?? skinPresets.first {
            return chosen.makeProject(name: name, skin: skin)
        }
        return fallbackStarter(name: name, skin: skin)
    }

    private static func fallbackStarter(name: String, skin: SkinID) -> DuoProject {
        let cover: [CanvasElement] = [
            CanvasElement(
                content: .calendar(CalendarContent(style: .vintageCream)),
                transform: ElementTransform(center: NormPoint(x: 0.28, y: 0.42), scale: 0.94, rotation: -0.04)
            ),
            CanvasElement(
                content: .cdDisc(CDContent(style: .holographic, label: "MORNING MIX")),
                transform: ElementTransform(center: NormPoint(x: 0.72, y: 0.44), scale: 0.90, rotation: 0.05)
            ),
            CanvasElement(
                content: .note(NoteContent(
                    paper: .stickyNote,
                    fastener: .magnet,
                    text: "1. Coffee date\n2. Play music\n3. Stay happy"
                )),
                transform: ElementTransform(center: NormPoint(x: 0.33, y: 0.69), scale: 0.96, rotation: -0.05)
            ),
            CanvasElement(
                content: .sticker(StickerContent(stickerID: "couple.heart")),
                transform: ElementTransform(center: NormPoint(x: 0.73, y: 0.65), scale: 0.92, rotation: 0.11)
            ),
            CanvasElement(
                content: .sticker(StickerContent(stickerID: "desk.coffee")),
                transform: ElementTransform(center: NormPoint(x: 0.71, y: 0.81), scale: 0.86, rotation: -0.08)
            ),
        ]
        return DuoProject(name: name, skin: skin, cover: cover, inside: InsideState())
    }
}
