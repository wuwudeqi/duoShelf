import SwiftUI
import ThemeCanvasCore

/// Full wallpaper export flow: pick tier (Standard / 3D / Live), pass Pro gate
/// if needed, render at exact device resolution, write to Photos, and display
/// the 2-step setup guide with real thumbnails.
struct ExportFlowView: View {
    let editor: EditorModel
    var isProUnlocked = false

    @Environment(\.dismiss) private var dismiss
    @State private var quality: ExportQuality = .stillImages
    @State private var includeOuterHome = false
    @State private var stage: Stage = .choose
    @State private var renderedWallpapers: [RenderedWallpaper] = []
    @State private var progressValue: Double = 0
    @State private var progressStatus: LocalizedStringKey = "Rendering wallpapers…"
    @State private var errorMessage: String?

    private enum Stage: Equatable {
        case choose, paywall, exporting, saved
    }

    private let osMajorVersion = ProcessInfo.processInfo.operatingSystemVersion.majorVersion

    var body: some View {
        NavigationStack {
            Group {
                switch stage {
                case .choose: chooser
                case .paywall: paywall
                case .exporting: exportingView
                case .saved: guide
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if stage != .exporting {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Close") { dismiss() }
                    }
                }
            }
            .alert("Export Failed", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "")
            }
            .animation(.snappy, value: stage)
        }
    }

    private var title: LocalizedStringKey {
        switch stage {
        case .choose: "Save Wallpaper"
        case .paywall: "DuoShelf Pro"
        case .exporting: "Exporting"
        case .saved: "Saved"
        }
    }

    // MARK: - Choose format

    private var chooser: some View {
        VStack(spacing: 16) {
            VStack(spacing: 10) {
                ForEach(ExportQuality.allCases, id: \.self) { option in
                    tierRow(option)
                }
            }

            if editor.device.isFoldable {
                Toggle("Also save outer Home Screen (3rd image)", isOn: $includeOuterHome)
                    .font(.subheadline)
                    .padding(.horizontal, 6)
            }

            if ProGate.requiresPro(editor.project, quality: .stillImages) {
                Label("This work uses Pro items. You can try them freely; unlocking is needed to save.", systemImage: "info.circle")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                let needsPro = ProGate.requiresPro(editor.project, quality: quality)
                if needsPro && !isProUnlocked {
                    stage = .paywall
                } else {
                    startExport()
                }
            } label: {
                Text("Save to Photos").font(.headline).frame(maxWidth: .infinity).padding(.vertical, 6)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("export.save")
        }
        .padding()
    }

    private func tierRow(_ option: ExportQuality) -> some View {
        let available = option.isAvailable(onMajorOSVersion: osMajorVersion)
        return Button {
            quality = option
        } label: {
            HStack(spacing: 14) {
                Image(systemName: option.symbolName)
                    .font(.title2)
                    .frame(width: 36)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(option.displayName).font(.headline)
                        if option.requiresPro { ProBadge() }
                    }
                    Text(available ? option.detail : "Requires iOS 26 or later")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer()
                Image(systemName: quality == option ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(quality == option ? Color.accentColor : .secondary)
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 14).fill(.white.opacity(quality == option ? 0.12 : 0.05)))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!available)
        .opacity(available ? 1 : 0.4)
        .accessibilityIdentifier("export.tier.\(option.rawValue)")
    }

    // MARK: - Paywall

    private var paywall: some View {
        VStack(spacing: 18) {
            Image(systemName: "crown.fill")
                .font(.system(size: 48))
                .foregroundStyle(Color(hex: 0xF3D27A).gradient)
                .padding(.top, 12)
            Text("Unlock everything, once and forever").font(.title3.bold())
            VStack(alignment: .leading, spacing: 10) {
                Label("All 6 cabinet skins", systemImage: "paintpalette")
                Label("Live wallpapers with light sweeps", systemImage: "livephoto")
                Label("Pro stickers and every future theme pack", systemImage: "sparkles")
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Spacer()

            Button {} label: {
                Text("Unlock for ¥18").font(.headline).frame(maxWidth: .infinity).padding(.vertical, 6)
            }
            .buttonStyle(.borderedProminent)
            .disabled(true)
            Text("Purchasing is connected in stage 4.").font(.caption2).foregroundStyle(.secondary)

            Button("Use free skin and save still images") {
                editor.convertToFreeVersion()
                quality = .stillImages
                startExport()
            }
            .accessibilityIdentifier("paywall.useFree")
        }
        .padding()
    }

    // MARK: - Exporting progress

    private var exportingView: some View {
        VStack(spacing: 20) {
            Spacer()
            ProgressView(value: progressValue)
                .progressViewStyle(.linear)
                .frame(maxWidth: 260)
            Text(progressStatus)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding()
    }

    // MARK: - Setup guide

    private var guide: some View {
        VStack(alignment: .leading, spacing: 18) {
            Label(
                "\(renderedWallpapers.count) wallpapers saved to Photos",
                systemImage: "checkmark.seal.fill"
            )
            .font(.headline)
            .foregroundStyle(.green)

            HStack(spacing: 12) {
                ForEach(Array(renderedWallpapers.enumerated()), id: \.element.id) { index, item in
                    VStack(spacing: 6) {
                        Image(uiImage: item.image)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 140)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(alignment: .topLeading) {
                                Text(verbatim: "\(index + 1)")
                                    .font(.caption.bold())
                                    .frame(width: 22, height: 22)
                                    .background(Circle().fill(.black.opacity(0.75)))
                                    .foregroundStyle(.white)
                                    .padding(6)
                            }
                        Text(item.title)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(maxWidth: .infinity)

            GuideStep(number: 1, text: lockScreenStep)
            GuideStep(number: 2, text: "Tap Add, choose Customize Home Screen, pick image ②, turn off Blur, then Done.")

            Spacer()

            Button {
                dismiss()
            } label: {
                Text("Done").font(.headline).frame(maxWidth: .infinity).padding(.vertical, 6)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("guide.done")
        }
        .padding()
    }

    private var lockScreenStep: LocalizedStringKey {
        switch quality {
        case .stillImages: "Open image ① in Photos → Share → Use as Wallpaper."
        case .spatial3D: "Open image ① in Photos → Share → Use as Wallpaper, then tap the hexagon button to turn on Spatial Scene."
        case .livePhoto: "Open image ① in Photos → Share → Use as Wallpaper, and make sure the Live icon is on."
        }
    }

    // MARK: - Export execution

    private func startExport() {
        stage = .exporting
        progressValue = 0.05
        progressStatus = quality == .livePhoto ? "Synthesizing Live Photo…" : "Rendering wallpapers…"

        Task {
            do {
                let skipPhotos = ProcessInfo.processInfo.arguments.contains("-DuoShelfSkipPhotosWrite")
                if !skipPhotos {
                    try await PhotoLibrarySaver.requestAddPermission()
                }
                let outputs = try await renderAndSaveAll(skipPhotos: skipPhotos)
                progressValue = 1.0
                renderedWallpapers = outputs
                stage = .saved
            } catch {
                errorMessage = error.localizedDescription
                stage = .choose
            }
        }
    }

    private func renderAndSaveAll(skipPhotos: Bool) async throws -> [RenderedWallpaper] {
        let project = editor.project
        let device = editor.device
        let assetLookup = editor.assetURL(named:)
        var outputs: [RenderedWallpaper] = []

        let coverOutput = try await exportCover(
            project: project, device: device, assetLookup: assetLookup, skipPhotos: skipPhotos
        )
        outputs.append(coverOutput)

        progressStatus = "Rendering Home Screen…"
        guard let insideImage = WallpaperRenderer.renderInside(
            project: project, screen: device.insideScreen, isFoldable: device.isFoldable, assetURL: assetLookup
        ) else { throw ExportError.renderFailed }
        if !skipPhotos { try await PhotoLibrarySaver.saveStill(insideImage) }
        outputs.append(RenderedWallpaper(title: "② Home Screen", image: insideImage, isCover: false))
        progressValue = 0.8

        if device.isFoldable && includeOuterHome,
           let outerHome = WallpaperRenderer.renderInside(
               project: project, screen: device.coverScreen, isFoldable: false, assetURL: assetLookup
           ) {
            if !skipPhotos { try await PhotoLibrarySaver.saveStill(outerHome) }
            outputs.append(RenderedWallpaper(title: "③ Outer Home", image: outerHome, isCover: false))
        }

        WallpaperRenderer.cacheCleanInsideBase(
            project: project, device: device, assetURL: assetLookup, appGroupID: AppEnvironment.appGroupID
        )
        return outputs
    }

    private func exportCover(
        project: DuoProject,
        device: DeviceProfile,
        assetLookup: @escaping (String) -> URL,
        skipPhotos: Bool
    ) async throws -> RenderedWallpaper {
        if quality == .livePhoto {
            let bundle = try await LivePhotoSynthesizer.synthesize(
                project: project, device: device, assetURL: assetLookup,
                onProgress: { p in progressValue = 0.05 + p * 0.7 }
            )
            defer { bundle.cleanUp() }
            if !skipPhotos { try await PhotoLibrarySaver.saveLivePhoto(bundle) }
            guard let thumb = UIImage(contentsOfFile: bundle.stillURL.path(percentEncoded: false)) else {
                throw ExportError.renderFailed
            }
            return RenderedWallpaper(title: "① Live Lock", image: thumb, isCover: true)
        }
        guard let coverImage = WallpaperRenderer.renderCover(
            project: project, device: device, assetURL: assetLookup, spatial3DBoost: quality == .spatial3D
        ) else { throw ExportError.renderFailed }
        if !skipPhotos { try await PhotoLibrarySaver.saveStill(coverImage) }
        progressValue = 0.45
        return RenderedWallpaper(
            title: quality == .spatial3D ? "① 3D Lock" : "① Lock Screen",
            image: coverImage,
            isCover: true
        )
    }
}

private struct GuideStep: View {
    let number: Int
    let text: LocalizedStringKey

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(verbatim: "\(number)")
                .font(.headline)
                .frame(width: 28, height: 28)
                .background(Circle().fill(.white.opacity(0.15)))
            Text(text).font(.subheadline)
        }
    }
}

extension ExportQuality {
    var displayName: LocalizedStringKey {
        switch self {
        case .stillImages: "Standard"
        case .spatial3D: "3D"
        case .livePhoto: "Live"
        }
    }

    var detail: LocalizedStringKey {
        switch self {
        case .stillImages: "High resolution still images"
        case .spatial3D: "Composed for the iOS Spatial Scene 3D effect"
        case .livePhoto: "A 2-second light sweep when the screen wakes"
        }
    }

    var symbolName: String {
        switch self {
        case .stillImages: "photo"
        case .spatial3D: "cube"
        case .livePhoto: "livephoto"
        }
    }
}
