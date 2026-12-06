import SwiftUI
import ThemeCanvasCore
import UIKit

/// Exported wallpaper image with its role label for the 2-step setup guide.
struct RenderedWallpaper: Identifiable {
    let id = UUID()
    let title: LocalizedStringKey
    let image: UIImage
    let isCover: Bool
}

/// Renders cover and inside canvases offscreen at exact target device pixel
/// dimensions, sharing the exact same SwiftUI views as the live editor.
@MainActor
enum WallpaperRenderer {
    /// Renders a cover (lock screen) wallpaper at `pixelSize`.
    /// `sweep` is 0 for stills and animates 0...1 for Live Photo frames.
    /// `spatial3DBoost` deepens drop shadows for iOS 26+ Spatial Scene separation.
    static func renderCover(
        project: DuoProject,
        device: DeviceProfile,
        assetURL: @escaping (String) -> URL,
        pixelSize: CGSize? = nil,
        sweep: Double = 0,
        spatial3DBoost: Bool = false
    ) -> UIImage? {
        let screen = device.coverScreen
        let target = pixelSize ?? CGSize(width: screen.pixelWidth, height: screen.pixelHeight)
        let view = ExportCoverCanvas(
            project: project,
            grid: device.insideScreen.homeGrid,
            assetURL: assetURL,
            sweep: sweep,
            spatial3DBoost: spatial3DBoost
        )
        .frame(width: target.width, height: target.height)
        return snapshot(view, pixelSize: target)
    }

    /// Renders an inside (home screen) wallpaper for `screen` at exact pixel size
    /// (or at `pixelSize` when provided, e.g. for mockup showcase video frames).
    /// When `includeDecorItems` is false, produces a clean base image for V1.1 widgets.
    static func renderInside(
        project: DuoProject,
        screen: ScreenSpec,
        isFoldable: Bool,
        assetURL: @escaping (String) -> URL,
        includeDecorItems: Bool = true,
        pixelSize: CGSize? = nil
    ) -> UIImage? {
        let target = pixelSize ?? CGSize(width: screen.pixelWidth, height: screen.pixelHeight)
        let view = ExportInsideCanvas(
            project: project,
            grid: screen.homeGrid,
            showCenterDivider: isFoldable,
            includeDecorItems: includeDecorItems,
            assetURL: assetURL
        )
        .frame(width: target.width, height: target.height)
        return snapshot(view, pixelSize: target)
    }

    /// Saves clean (decor-free) inside base wallpapers into App Group storage so
    /// V1.1 pseudo-transparent widgets can crop from either inner or Duo outer Home Screen.
    static func cacheCleanInsideBase(
        project: DuoProject,
        device: DeviceProfile,
        assetURL: @escaping (String) -> URL,
        appGroupID: String?,
        includeOuterHome: Bool = false
    ) {
        let dir = StorageLocation.projectsDirectory(appGroupID: appGroupID)
            .appending(path: project.id.uuidString, directoryHint: .isDirectory)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)

        if let image = renderInside(
            project: project,
            screen: device.insideScreen,
            isFoldable: device.isFoldable,
            assetURL: assetURL,
            includeDecorItems: false
        ), let data = image.jpegData(compressionQuality: 0.9) {
            try? data.write(to: dir.appending(path: "clean_inside_base.jpg"), options: .atomic)
        }

        if device.isFoldable && includeOuterHome,
           let outerImage = renderInside(
               project: project,
               screen: device.coverScreen,
               isFoldable: false,
               assetURL: assetURL,
               includeDecorItems: false
           ), let outerData = outerImage.jpegData(compressionQuality: 0.9) {
            try? outerData.write(to: dir.appending(path: "clean_outer_home_base.jpg"), options: .atomic)
        }
    }

    private static func snapshot<V: View>(_ view: V, pixelSize: CGSize) -> UIImage? {
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1
        renderer.proposedSize = ProposedViewSize(pixelSize)
        return renderer.uiImage
    }
}

private struct ExportCoverCanvas: View {
    let project: DuoProject
    let grid: HomeGridMetrics
    let assetURL: (String) -> URL
    let sweep: Double
    let spatial3DBoost: Bool

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                CoverArchitectureView(
                    skin: project.skin,
                    grid: grid,
                    iconMode: project.inside.iconGridMode,
                    offset: project.inside.shelfYOffset,
                    sweep: sweep
                )
                ForEach(project.cover) { element in
                    let width = element.baseWidth * min(size.width, size.height)
                    ElementContentView(content: element.content, width: width, assetURL: assetURL)
                        .shadow(
                            color: .black.opacity(spatial3DBoost ? 0.34 : 0),
                            radius: spatial3DBoost ? width * 0.08 : 0,
                            x: 0,
                            y: spatial3DBoost ? width * 0.06 : 0
                        )
                        .scaleEffect(element.transform.scale)
                        .rotationEffect(.radians(element.transform.rotation))
                        .position(
                            x: element.transform.center.x * size.width,
                            y: element.transform.center.y * size.height
                        )
                }
            }
        }
    }
}

private struct ExportInsideCanvas: View {
    let project: DuoProject
    let grid: HomeGridMetrics
    let showCenterDivider: Bool
    let includeDecorItems: Bool
    let assetURL: (String) -> URL

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                Cabinet3DCavityView(
                    skin: project.skin,
                    grid: grid,
                    iconMode: project.inside.iconGridMode,
                    offset: project.inside.shelfYOffset,
                    density: project.inside.shelfDensity,
                    showCenterDivider: showCenterDivider
                )
                Color.black.opacity(project.inside.homeDimming)
                if includeDecorItems {
                    ForEach(project.inside.decorItems) { element in
                        let width = element.baseWidth * min(size.width, size.height)
                        ElementContentView(content: element.content, width: width, assetURL: assetURL)
                            .scaleEffect(element.transform.scale)
                            .rotationEffect(.radians(element.transform.rotation))
                            .position(
                                x: element.transform.center.x * size.width,
                                y: element.transform.center.y * size.height
                            )
                    }
                }
            }
        }
    }
}
