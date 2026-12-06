import SwiftUI
import ThemeCanvasCore

/// Full wallpaper export flow: pick tier (Standard / 3D / Live), pass Pro gate
/// if needed, render at exact device resolution, write to Photos, and display
/// the 2-step setup guide with real thumbnails.
struct ExportFlowView: View {
    let editor: EditorModel
    var isProUnlocked = false

    @Environment(\.dismiss) private var dismiss
    @Environment(StoreKitEntitlementManager.self) private var entitlements
    @State private var quality: ExportQuality = .stillImages
    @State private var includeOuterHome = false
    @State private var stage: Stage = .choose
    @State private var renderedWallpapers: [RenderedWallpaper] = []
    @State private var progressValue: Double = 0
    @State private var progressStatus: LocalizedStringKey = "Rendering wallpapers…"
    @State private var errorMessage: String?
    @State private var showShareVideo = false

    private enum Stage: Equatable {
        case choose, paywall, exporting, saved
    }

    private var hasProAccess: Bool { isProUnlocked || entitlements.isPro }

    /// On `< iOS 26`, Spatial 3D is completely hidden per PRD §2.3 (never dimmed).
    private var availableQualities: [ExportQuality] {
        let major = ProcessInfo.processInfo.operatingSystemVersion.majorVersion
        return ExportQuality.allCases.filter { option in
            if option == .spatial3D {
                if #available(iOS 26.0, *) {
                    return option.isAvailable(onMajorOSVersion: major)
                } else {
                    return false
                }
            }
            return option.isAvailable(onMajorOSVersion: major)
        }
    }

    private var wallpaperCount: Int {
        (editor.device.isFoldable && includeOuterHome) ? 3 : 2
    }

    var body: some View {
        NavigationStack {
            Group {
                switch stage {
                case .choose: chooser
                case .paywall:
                    ExportPaywallView(
                        onUnlocked: { startExport() },
                        onUseFree: {
                            editor.convertToFreeVersion()
                            quality = .stillImages
                            startExport()
                        }
                    )
                case .exporting:
                    ExportProgressCard(value: progressValue, status: progressStatus)
                case .saved:
                    ExportGuideView(
                        wallpapers: renderedWallpapers,
                        lockScreenStep: lockScreenStep,
                        onShareVideo: { showShareVideo = true },
                        onDone: { dismiss() }
                    )
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(hex: 0x141417).ignoresSafeArea())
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
            .sheet(isPresented: $showShareVideo) {
                ShareVideoSheet(editor: editor)
            }
            .onAppear {
                if !availableQualities.contains(quality) {
                    quality = .stillImages
                }
            }
            .animation(.snappy, value: stage)
        }
        .preferredColorScheme(.dark)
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
            exportSummaryHeader

            VStack(spacing: 10) {
                ForEach(availableQualities, id: \.self) { option in
                    tierRow(option)
                }
            }

            if editor.device.isFoldable {
                Toggle("Also save outer Home Screen (3rd image)", isOn: $includeOuterHome)
                    .font(.subheadline)
                    .padding(14)
                    .exportCard(radius: 14)
            }

            if ProGate.requiresPro(editor.project, quality: .stillImages) && !hasProAccess {
                HStack(spacing: 10) {
                    Image(systemName: "crown.fill")
                        .font(.subheadline)
                        .foregroundStyle(Color(hex: 0xF3D27A))
                    Text("This work uses Pro items. You can try them freely; unlocking is needed to save.")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.75))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .exportCard(radius: 14, fill: Color(hex: 0xF3D27A).opacity(0.1), stroke: Color(hex: 0xF3D27A).opacity(0.28))
            }

            Spacer()

            VStack(spacing: 10) {
                Button {
                    let needsPro = ProGate.requiresPro(editor.project, quality: quality)
                    if needsPro && !hasProAccess { stage = .paywall } else { startExport() }
                } label: {
                    Label("Save to Photos", systemImage: "square.and.arrow.down")
                        .font(.headline).foregroundStyle(.black)
                        .frame(maxWidth: .infinity).padding(.vertical, 14)
                        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(.white))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("export.save")

                Button {
                    showShareVideo = true
                } label: {
                    Label("Share Showcase Video", systemImage: "film.stack")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.92))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .exportCard(radius: 16, fill: .white.opacity(0.08), stroke: .white.opacity(0.16))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("export.shareVideo")
            }
        }
        .padding(18)
    }

    private var exportSummaryHeader: some View {
        HStack(spacing: 14) {
            HStack(spacing: 4) {
                miniLayerThumb(isCover: true)
                miniLayerThumb(isCover: false)
            }
            .frame(width: 64, height: 52)

            VStack(alignment: .leading, spacing: 3) {
                Text(editor.project.skin.displayName)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text("\(editor.device.displayName) · \(wallpaperCount) wallpapers")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))
            }

            Spacer()
        }
        .padding(12)
        .exportCard(radius: 16)
    }

    private func miniLayerThumb(isCover: Bool) -> some View {
        Color.clear
            .frame(width: 28, height: 50)
            .overlay {
                if isCover, let image = BackdropCatalog.coverImage(for: editor.project.skin) {
                    image.resizable().scaledToFill()
                } else if !isCover, let image = BackdropCatalog.insideImage(for: editor.project.skin) {
                    image.resizable().scaledToFill()
                } else {
                    MaterialSurface(spec: isCover ? editor.project.skin.doorMaterial : editor.project.skin.interiorMaterial)
                }
            }
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous).strokeBorder(.white.opacity(0.18), lineWidth: 0.5))
    }

    private func tierRow(_ option: ExportQuality) -> some View {
        let isSelected = quality == option
        return Button {
            withAnimation(.snappy(duration: 0.2)) { quality = option }
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(.white.opacity(isSelected ? 0.16 : 0.07))
                        .frame(width: 44, height: 44)
                    Image(systemName: option.symbolName)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(isSelected ? Color(hex: 0xF3D27A) : .white.opacity(0.85))
                }

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(option.displayName).font(.headline).foregroundStyle(.white)
                        if option.requiresPro { ProBadge() }
                    }
                    Text(option.detail)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.6))
                        .multilineTextAlignment(.leading)
                }

                Spacer()

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? Color(hex: 0xF3D27A) : .white.opacity(0.3))
            }
            .padding(14)
            .exportCard(
                radius: 18,
                fill: .white.opacity(isSelected ? 0.11 : 0.05),
                stroke: isSelected ? Color(hex: 0xF3D27A).opacity(0.85) : .white.opacity(0.1),
                lineWidth: isSelected ? 1.5 : 0.75
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("export.tier.\(option.rawValue)")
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
            project: project,
            device: device,
            assetURL: assetLookup,
            appGroupID: AppEnvironment.appGroupID,
            includeOuterHome: includeOuterHome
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

// MARK: - Progress & Guide

private struct ExportProgressCard: View {
    let value: Double
    let status: LocalizedStringKey

    var body: some View {
        VStack(spacing: 22) {
            Spacer()
            VStack(spacing: 18) {
                ZStack {
                    Circle().stroke(.white.opacity(0.1), lineWidth: 6).frame(width: 78, height: 78)
                    Circle()
                        .trim(from: 0, to: value)
                        .stroke(Color(hex: 0xF3D27A).gradient, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 78, height: 78)
                        .animation(.easeOut(duration: 0.25), value: value)
                    Text(verbatim: "\(Int(value * 100))%").font(.headline.monospacedDigit()).foregroundStyle(.white)
                }

                ProgressView(value: value).progressViewStyle(.linear).tint(Color(hex: 0xF3D27A)).frame(maxWidth: 220)
                Text(status).font(.subheadline).foregroundStyle(.white.opacity(0.75))
            }
            .padding(28)
            .exportCard(radius: 24)
            Spacer()
        }
        .padding()
    }
}

private struct ExportGuideView: View {
    let wallpapers: [RenderedWallpaper]
    let lockScreenStep: LocalizedStringKey
    let onShareVideo: () -> Void
    let onDone: () -> Void

    private var hasOuterHome: Bool { wallpapers.count >= 3 }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 10) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.title3)
                            .foregroundStyle(Color(hex: 0x4CD964))
                        Text("\(wallpapers.count) wallpapers saved to Photos")
                            .font(.headline)
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .exportCard(radius: 14, fill: Color(hex: 0x4CD964).opacity(0.12), stroke: Color(hex: 0x4CD964).opacity(0.28))

                    HStack(spacing: hasOuterHome ? 10 : 14) {
                        ForEach(Array(wallpapers.enumerated()), id: \.element.id) { index, item in
                            VStack(spacing: 8) {
                                Image(uiImage: item.image)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: hasOuterHome ? 132 : 156)
                                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                    .padding(4)
                                    .exportCard(radius: 20, fill: Color(hex: 0x0B0B0D), stroke: .white.opacity(0.2), lineWidth: 1)
                                    .shadow(color: .black.opacity(0.4), radius: 10, x: 0, y: 6)
                                    .overlay(alignment: .topLeading) {
                                        Text(verbatim: "\(index + 1)")
                                            .font(.caption.bold())
                                            .frame(width: 24, height: 24)
                                            .background(Circle().fill(.black.opacity(0.78)))
                                            .overlay(Circle().strokeBorder(.white.opacity(0.3), lineWidth: 0.75))
                                            .foregroundStyle(.white)
                                            .padding(10)
                                    }
                                Text(item.title)
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(.white.opacity(0.78))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)

                    VStack(alignment: .leading, spacing: 14) {
                        GuideStep(number: 1, text: lockScreenStep)
                        Divider().overlay(.white.opacity(0.1))
                        GuideStep(number: 2, text: "Tap Add, choose Customize Home Screen, pick image ②, turn off Blur, then Done.")
                        if hasOuterHome {
                            Divider().overlay(.white.opacity(0.1))
                            GuideStep(
                                number: 3,
                                text: "Fold your iPhone Duo, customize the outer Home Screen, pick image ③ Outer Home, and turn off Blur."
                            )
                        }
                    }
                    .padding(16)
                    .exportCard(radius: 18)
                }
            }

            VStack(spacing: 10) {
                Button(action: onShareVideo) {
                    Label("Share Showcase Video", systemImage: "film.stack")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.92))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .exportCard(radius: 16, fill: .white.opacity(0.08), stroke: .white.opacity(0.16))
                }
                .buttonStyle(.plain)

                Button(action: onDone) {
                    Text("Done").font(.headline).foregroundStyle(.black)
                        .frame(maxWidth: .infinity).padding(.vertical, 14)
                        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(.white))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("guide.done")
            }
        }
        .padding(18)
    }
}

private struct GuideStep: View {
    let number: Int
    let text: LocalizedStringKey

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(verbatim: "\(number)")
                .font(.subheadline.bold())
                .foregroundStyle(.black)
                .frame(width: 26, height: 26)
                .background(Circle().fill(.white))
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.9))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

private extension View {
    func exportCard(
        radius: CGFloat,
        fill: Color = .white.opacity(0.06),
        stroke: Color = .white.opacity(0.1),
        lineWidth: CGFloat = 0.75
    ) -> some View {
        background(RoundedRectangle(cornerRadius: radius, style: .continuous).fill(fill))
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(stroke, lineWidth: lineWidth))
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
