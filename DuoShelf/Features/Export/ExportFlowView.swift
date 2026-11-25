import SwiftUI
import ThemeCanvasCore

/// Save flow: pick a format, hit the Pro gate if needed, then see the setup guide.
///
/// Stage 1 placeholder: the real still / Live Photo export engine arrives in
/// stage 3 and StoreKit purchasing in stage 4. Nothing is written to Photos yet.
struct ExportFlowView: View {
    let editor: EditorModel
    var isProUnlocked = false

    @Environment(\.dismiss) private var dismiss
    @State private var quality: ExportQuality = .stillImages
    @State private var stage: Stage = .choose

    private enum Stage {
        case choose, paywall, saved
    }

    private let osMajorVersion = ProcessInfo.processInfo.operatingSystemVersion.majorVersion

    var body: some View {
        NavigationStack {
            Group {
                switch stage {
                case .choose: chooser
                case .paywall: paywall
                case .saved: guide
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .animation(.snappy, value: stage)
        }
    }

    private var title: LocalizedStringKey {
        switch stage {
        case .choose: "Save Wallpaper"
        case .paywall: "DuoShelf Pro"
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

            if ProGate.requiresPro(editor.project, quality: .stillImages) {
                Label("This work uses Pro items. You can try them freely; unlocking is needed to save.", systemImage: "info.circle")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                let needsPro = ProGate.requiresPro(editor.project, quality: quality)
                stage = needsPro && !isProUnlocked ? .paywall : .saved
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
                stage = .saved
            }
            .accessibilityIdentifier("paywall.useFree")
        }
        .padding()
    }

    // MARK: - Setup guide

    private var guide: some View {
        VStack(alignment: .leading, spacing: 18) {
            Label("2 wallpapers saved to Photos (demo)", systemImage: "checkmark.seal.fill")
                .font(.headline)
                .foregroundStyle(.green)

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
