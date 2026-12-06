import SwiftUI
import ThemeCanvasCore
import UIKit

/// Renders a 9:16 (1080×1920) 60fps showcase MP4 video for social sharing:
/// - iPhone Duo: closed Cover with per-skin light sweep → 3D hinge unfold (0°→180°)
///   into the wide Inside showcase cabinet on a studio backdrop → smooth fold close.
/// - Standard slab iPhone: Lock Screen Cover with light sweep → 3D cabinet door-open
///   transition into the Home Screen Inside shelf → smooth door close.
@MainActor
enum ShareVideoExporter {
    nonisolated static let videoSize = CGSize(width: 1080, height: 1920)
    nonisolated static let fps: Int32 = 60
    nonisolated static let durationSeconds: Double = 4.0
    nonisolated static let frameCount: Int = 240

    struct ExportResult: Sendable {
        let videoURL: URL
        let posterImage: UIImage
        let isFoldable: Bool
    }

    static func exportShowcaseVideo(
        project: DuoProject,
        device: DeviceProfile,
        assetURL: @escaping (String) -> URL,
        onProgress: @escaping (Double, LocalizedStringKey) -> Void
    ) async throws -> ExportResult {
        cleanUpPreviousTempVideos()
        let outputURL = FileManager.default.temporaryDirectory
            .appending(path: "duoshelf_showcase_\(UUID().uuidString).mp4")

        onProgress(0.04, "Preparing studio scene…")
        let assets = try renderStaticMockupAssets(project: project, device: device, assetURL: assetURL)
        onProgress(0.14, "Animating light sweep…")

        let writerConfig = ShareVideoWriterConfig(
            size: videoSize,
            fps: fps,
            backdropCG: assets.backdropCG,
            coverRestCG: assets.coverRestCG,
            insideLeftCG: assets.insideLeftCG,
            insideRightCG: assets.insideRightCG,
            isFoldable: device.isFoldable
        )
        let writer = try await ShareVideoMovieWriter.start(outputURL: outputURL, config: writerConfig)

        do {
            for idx in 0..<frameCount {
                let state = MockupAnimationState.evaluate(frame: idx, totalFrames: frameCount)
                var coverOverride: CGImage?
                if state.sweepProgress > 0 {
                    coverOverride = renderBezeledCover(
                        project: project,
                        device: device,
                        assetURL: assetURL,
                        panelSize: assets.coverPanelSize,
                        sweep: state.sweepProgress
                    )
                }

                try await writer.appendFrame(coverOverride: coverOverride, state: state, frameIndex: idx)

                if idx.isMultiple(of: 6) || idx == frameCount - 1 {
                    let fraction = 0.14 + 0.80 * (Double(idx + 1) / Double(frameCount))
                    onProgress(fraction, statusLabel(for: state, isFoldable: device.isFoldable))
                    await Task.yield()
                }
            }
            onProgress(0.96, "Finalizing 60fps video…")
            try await writer.finish()
        } catch {
            try? FileManager.default.removeItem(at: outputURL)
            throw error
        }

        onProgress(1.0, "Ready to share")
        return ExportResult(
            videoURL: outputURL,
            posterImage: assets.posterImage,
            isFoldable: device.isFoldable
        )
    }

    // MARK: - Static Asset Pre-Rendering

    private struct MockupAssets {
        let backdropCG: CGImage
        let coverRestCG: CGImage
        let insideLeftCG: CGImage
        let insideRightCG: CGImage
        let coverPanelSize: CGSize
        let posterImage: UIImage
    }

    private static func renderStaticMockupAssets(
        project: DuoProject,
        device: DeviceProfile,
        assetURL: @escaping (String) -> URL
    ) throws -> MockupAssets {
        let backdropView = StudioBackdropCanvas(skin: project.skin, deviceName: device.displayName)
            .frame(width: videoSize.width, height: videoSize.height)
        guard let backdropCG = snapshotCG(backdropView, size: videoSize) else {
            throw ExportError.renderFailed
        }

        let coverPanelSize = device.isFoldable
            ? CGSize(width: 468, height: 668)
            : CGSize(width: 540, height: 1170)

        guard let coverRestCG = renderBezeledCover(
            project: project, device: device, assetURL: assetURL, panelSize: coverPanelSize, sweep: 0
        ) else {
            throw ExportError.renderFailed
        }

        let insideRenderSize = device.isFoldable
            ? CGSize(width: 936, height: 668)
            : coverPanelSize
        guard let insideImage = WallpaperRenderer.renderInside(
            project: project,
            screen: device.insideScreen,
            isFoldable: device.isFoldable,
            assetURL: assetURL,
            includeDecorItems: true,
            pixelSize: insideRenderSize
        ) else {
            throw ExportError.renderFailed
        }

        let (insideLeftCG, insideRightCG): (CGImage, CGImage)
        if device.isFoldable {
            guard let fullCG = insideImage.cgImage else { throw ExportError.renderFailed }
            let halfW = fullCG.width / 2
            let leftRect = CGRect(x: 0, y: 0, width: halfW, height: fullCG.height)
            let rightRect = CGRect(x: halfW, y: 0, width: fullCG.width - halfW, height: fullCG.height)
            guard let rawLeft = fullCG.cropping(to: leftRect),
                  let rawRight = fullCG.cropping(to: rightRect),
                  let framedLeft = renderHalfBezel(cgImage: rawLeft, size: coverPanelSize, isLeftHalf: true),
                  let framedRight = renderHalfBezel(cgImage: rawRight, size: coverPanelSize, isLeftHalf: false) else {
                throw ExportError.renderFailed
            }
            insideLeftCG = framedLeft
            insideRightCG = framedRight
        } else {
            guard let framedInside = renderFullBezel(image: insideImage, size: coverPanelSize) else {
                throw ExportError.renderFailed
            }
            insideLeftCG = framedInside
            insideRightCG = framedInside
        }

        return MockupAssets(
            backdropCG: backdropCG,
            coverRestCG: coverRestCG,
            insideLeftCG: insideLeftCG,
            insideRightCG: insideRightCG,
            coverPanelSize: coverPanelSize,
            posterImage: insideImage
        )
    }

    private static func renderBezeledCover(
        project: DuoProject,
        device: DeviceProfile,
        assetURL: @escaping (String) -> URL,
        panelSize: CGSize,
        sweep: Double
    ) -> CGImage? {
        guard let coverImg = WallpaperRenderer.renderCover(
            project: project,
            device: device,
            assetURL: assetURL,
            pixelSize: panelSize,
            sweep: sweep
        ) else { return nil }
        return renderFullBezel(image: coverImg, size: panelSize, showHingeBar: device.isFoldable)
    }

    private static func renderFullBezel(
        image: UIImage,
        size: CGSize,
        showHingeBar: Bool = false
    ) -> CGImage? {
        let bezel: CGFloat = 12
        let outerRadius: CGFloat = 52
        let innerRadius: CGFloat = 42
        let view = ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: outerRadius, style: .continuous)
                .fill(LinearGradient(
                    colors: [Color(hex: 0x3A3D45), Color(hex: 0x15161A), Color(hex: 0x2C2E35)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ))
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: size.width - bezel * 2, height: size.height - bezel * 2)
                .clipShape(RoundedRectangle(cornerRadius: innerRadius, style: .continuous))
                .position(x: size.width / 2, y: size.height / 2)
            if showHingeBar {
                Rectangle()
                    .fill(LinearGradient(
                        colors: [Color(hex: 0x5C606B), Color(hex: 0x1D1F24), Color(hex: 0x454852)],
                        startPoint: .leading, endPoint: .trailing
                    ))
                    .frame(width: 9, height: size.height - outerRadius)
                    .clipShape(Capsule())
                    .padding(.leading, 2)
            }
            RoundedRectangle(cornerRadius: outerRadius, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [.white.opacity(0.45), .white.opacity(0.12), .white.opacity(0.28)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 2
                )
        }
        .frame(width: size.width, height: size.height)
        return snapshotCG(view, size: size)
    }

    private static func renderHalfBezel(cgImage: CGImage, size: CGSize, isLeftHalf: Bool) -> CGImage? {
        let bezel: CGFloat = 11
        let outerR: CGFloat = 46
        let innerR: CGFloat = 36
        let outerShape = UnevenRoundedRectangle(
            topLeadingRadius: isLeftHalf ? outerR : 0,
            bottomLeadingRadius: isLeftHalf ? outerR : 0,
            bottomTrailingRadius: isLeftHalf ? 0 : outerR,
            topTrailingRadius: isLeftHalf ? 0 : outerR
        )
        let innerShape = UnevenRoundedRectangle(
            topLeadingRadius: isLeftHalf ? innerR : 0,
            bottomLeadingRadius: isLeftHalf ? innerR : 0,
            bottomTrailingRadius: isLeftHalf ? 0 : innerR,
            topTrailingRadius: isLeftHalf ? 0 : innerR
        )

        let view = ZStack {
            outerShape
                .fill(LinearGradient(
                    colors: [Color(hex: 0x3A3D45), Color(hex: 0x15161A)],
                    startPoint: .top, endPoint: .bottom
                ))
            Image(decorative: cgImage, scale: 1)
                .resizable()
                .scaledToFill()
                .frame(width: size.width - bezel, height: size.height - bezel * 2)
                .clipShape(innerShape)
                .offset(x: isLeftHalf ? bezel * 0.5 : -bezel * 0.5)
            outerShape
                .strokeBorder(.white.opacity(0.26), lineWidth: 1.8)
            HStack {
                if isLeftHalf { Spacer() }
                LinearGradient(
                    colors: isLeftHalf ? [.clear, .black.opacity(0.32)] : [.black.opacity(0.32), .clear],
                    startPoint: .leading, endPoint: .trailing
                )
                .frame(width: 14)
                if !isLeftHalf { Spacer() }
            }
            .clipShape(outerShape)
        }
        .frame(width: size.width, height: size.height)
        return snapshotCG(view, size: size)
    }

    private static func snapshotCG<V: View>(_ view: V, size: CGSize) -> CGImage? {
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1
        renderer.proposedSize = ProposedViewSize(size)
        return renderer.cgImage
    }

    private static func statusLabel(for state: MockupAnimationState, isFoldable: Bool) -> LocalizedStringKey {
        if state.sweepProgress > 0 {
            return "Animating light sweep…"
        }
        if state.unfoldProgress > 0 && state.unfoldProgress < 1 {
            return isFoldable ? "Animating 3D unfold…" : "Animating 3D door open…"
        }
        return "Rendering showcase frames…"
    }

    private static func cleanUpPreviousTempVideos() {
        let dir = FileManager.default.temporaryDirectory
        guard let urls = try? FileManager.default.contentsOfDirectory(
            at: dir, includingPropertiesForKeys: nil
        ) else { return }
        for url in urls where url.lastPathComponent.hasPrefix("duoshelf_showcase_") {
            try? FileManager.default.removeItem(at: url)
        }
    }
}

// MARK: - Studio Backdrop

private struct StudioBackdropCanvas: View {
    let skin: SkinID
    let deviceName: String

    var body: some View {
        let accent = skin.theme3D.ledGlow
        ZStack {
            LinearGradient(
                colors: [Color(hex: 0x0B0C10), Color(hex: 0x151720), Color(hex: 0x090A0E)],
                startPoint: .top, endPoint: .bottom
            )

            RadialGradient(
                colors: [accent.opacity(0.28), accent.opacity(0.08), .clear],
                center: UnitPoint(x: 0.5, y: 0.44),
                startRadius: 40,
                endRadius: 720
            )

            RadialGradient(
                colors: [Color.white.opacity(0.07), .clear],
                center: UnitPoint(x: 0.5, y: 0.80),
                startRadius: 20,
                endRadius: 520
            )

            VStack {
                VStack(spacing: 12) {
                    Text(verbatim: "DUOSHELF")
                        .font(.system(size: 32, weight: .semibold, design: .rounded))
                        .tracking(8)
                        .foregroundStyle(.white.opacity(0.88))
                    Text(skin.displayName)
                        .font(.system(size: 24, weight: .medium))
                        .foregroundStyle(accent.opacity(0.92))
                }
                .padding(.top, 118)

                Spacer()

                HStack(spacing: 14) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(accent)
                    Text(verbatim: deviceName)
                        .font(.system(size: 22, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.75))
                }
                .padding(.horizontal, 30)
                .padding(.vertical, 14)
                .background(Capsule().fill(.white.opacity(0.07)))
                .overlay(Capsule().strokeBorder(.white.opacity(0.14), lineWidth: 1.5))
                .padding(.bottom, 118)
            }
        }
    }
}
