import AVFoundation
import AVKit
import SwiftUI
import ThemeCanvasCore

/// Interactive sheet that renders the 9:16 60fps 3D open/close showcase video,
/// previews it with looping playback, and offers native `ShareLink` + Save to Photos.
struct ShareVideoSheet: View {
    let editor: EditorModel

    @Environment(\.dismiss) private var dismiss
    @State private var phase: Phase = .rendering
    @State private var progress: Double = 0.02
    @State private var statusText: LocalizedStringKey = "Preparing studio scene…"
    @State private var videoURL: URL?
    @State private var posterImage: UIImage?
    @State private var player: AVPlayer?
    @State private var loopObserver: NSObjectProtocol?
    @State private var isSavingToPhotos = false
    @State private var savedToPhotos = false
    @State private var errorMessage: String?

    private enum Phase: Equatable {
        case rendering, ready, failed
    }

    var body: some View {
        NavigationStack {
            Group {
                switch phase {
                case .rendering:
                    renderingCard
                case .ready:
                    readyView
                case .failed:
                    failedCard
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(hex: 0x141417).ignoresSafeArea())
            .navigationTitle("Share Showcase Video")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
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
        }
        .preferredColorScheme(.dark)
        .task {
            await generateVideo()
        }
        .onDisappear {
            teardownPlayer()
        }
    }

    // MARK: - Subviews

    private var renderingCard: some View {
        VStack(spacing: 22) {
            Spacer()
            VStack(spacing: 18) {
                ZStack {
                    Circle().stroke(.white.opacity(0.1), lineWidth: 6).frame(width: 82, height: 82)
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(Color(hex: 0xF3D27A).gradient, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 82, height: 82)
                        .animation(.easeOut(duration: 0.2), value: progress)
                    Text(verbatim: "\(Int(progress * 100))%")
                        .font(.headline.monospacedDigit())
                        .foregroundStyle(.white)
                }

                ProgressView(value: progress)
                    .progressViewStyle(.linear)
                    .tint(Color(hex: 0xF3D27A))
                    .frame(maxWidth: 220)

                Text(statusText)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.78))

                Text("1080×1920 · 60fps · 9:16")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.white.opacity(0.45))
            }
            .padding(28)
            .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(.white.opacity(0.06)))
            .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(.white.opacity(0.1), lineWidth: 0.75))
            Spacer()
        }
        .padding(20)
    }

    private var readyView: some View {
        VStack(spacing: 18) {
            ZStack {
                if let player {
                    VideoPlayer(player: player)
                        .aspectRatio(9.0 / 16.0, contentMode: .fit)
                } else if let posterImage {
                    Image(uiImage: posterImage)
                        .resizable()
                        .scaledToFit()
                }
            }
            .frame(maxHeight: 420)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(.white.opacity(0.16), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.45), radius: 16, y: 8)

            HStack(spacing: 10) {
                Label("1080×1920", systemImage: "aspectratio")
                Text("·").foregroundStyle(.white.opacity(0.35))
                Label("60fps", systemImage: "film")
                Text("·").foregroundStyle(.white.opacity(0.35))
                Text(editor.device.isFoldable ? "3D Hinge Unfold" : "3D Door Open")
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(.white.opacity(0.68))

            Spacer(minLength: 4)

            VStack(spacing: 10) {
                if let videoURL {
                    ShareLink(
                        item: videoURL,
                        preview: SharePreview("DuoShelf Showcase", icon: Image(systemName: "film.stack"))
                    ) {
                        Label("Share Showcase Video", systemImage: "square.and.arrow.up")
                            .font(.headline)
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(.white))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("shareVideo.shareLink")
                }

                Button {
                    Task { await saveVideoToPhotos() }
                } label: {
                    HStack(spacing: 8) {
                        if isSavingToPhotos {
                            ProgressView().tint(.white)
                        } else {
                            Image(systemName: savedToPhotos ? "checkmark.circle.fill" : "square.and.arrow.down")
                                .foregroundStyle(savedToPhotos ? Color(hex: 0x4CD964) : .white)
                        }
                        Text(savedToPhotos ? "Saved to Photos" : "Save to Photos")
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(.white.opacity(0.1)))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(.white.opacity(0.18), lineWidth: 0.75)
                    )
                }
                .buttonStyle(.plain)
                .disabled(isSavingToPhotos || savedToPhotos || videoURL == nil)
                .accessibilityIdentifier("shareVideo.saveToPhotos")
            }
        }
        .padding(18)
    }

    private var failedCard: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.largeTitle)
                .foregroundStyle(Color(hex: 0xF3D27A))
            Text("Could not render showcase video.")
                .font(.headline)
                .foregroundStyle(.white)
            Button("Try Again") {
                Task { await generateVideo() }
            }
            .buttonStyle(.borderedProminent)
            .tint(.white)
            .foregroundStyle(.black)
            Spacer()
        }
        .padding(24)
    }

    // MARK: - Actions

    private func generateVideo() async {
        phase = .rendering
        progress = 0.02
        savedToPhotos = false
        teardownPlayer()

        do {
            let result = try await ShareVideoExporter.exportShowcaseVideo(
                project: editor.project,
                device: editor.device,
                assetURL: editor.assetURL(named:),
                onProgress: { value, status in
                    progress = value
                    statusText = status
                }
            )
            videoURL = result.videoURL
            posterImage = result.posterImage
            configureLoopingPlayer(url: result.videoURL)
            phase = .ready
        } catch {
            errorMessage = error.localizedDescription
            phase = .failed
        }
    }

    private func saveVideoToPhotos() async {
        guard let videoURL else { return }
        isSavingToPhotos = true
        defer { isSavingToPhotos = false }
        do {
            let skipPhotos = ProcessInfo.processInfo.arguments.contains("-DuoShelfSkipPhotosWrite")
            if !skipPhotos {
                try await PhotoLibrarySaver.requestAddPermission()
                try await PhotoLibrarySaver.saveVideo(at: videoURL)
            }
            savedToPhotos = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func configureLoopingPlayer(url: URL) {
        let item = AVPlayerItem(url: url)
        let avPlayer = AVPlayer(playerItem: item)
        avPlayer.isMuted = true
        avPlayer.play()
        loopObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { [weak avPlayer] _ in
            MainActor.assumeIsolated {
                avPlayer?.seek(to: .zero)
                avPlayer?.play()
            }
        }
        player = avPlayer
    }

    private func teardownPlayer() {
        if let loopObserver {
            NotificationCenter.default.removeObserver(loopObserver)
            self.loopObserver = nil
        }
        player?.pause()
        player = nil
    }
}
