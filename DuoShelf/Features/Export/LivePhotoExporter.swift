@preconcurrency import AVFoundation
import CoreMedia
import ImageIO
import Photos
import ThemeCanvasCore
import UIKit
import UniformTypeIdentifiers

enum ExportError: LocalizedError {
    case photoAccessDenied
    case renderFailed
    case livePhotoAssemblyFailed(String)
    case videoExportFailed(String)

    var errorDescription: String? {
        switch self {
        case .photoAccessDenied:
            String(localized: "Please allow DuoShelf to add photos in Settings → Privacy → Photos.")
        case .renderFailed:
            String(localized: "Could not render wallpaper image.")
        case let .livePhotoAssemblyFailed(reason):
            String(localized: "Live Photo export failed: \(reason)")
        case let .videoExportFailed(reason):
            String(localized: "Video export failed: \(reason)")
        }
    }
}

/// Paired still + QuickTime movie files ready for `PHAssetCreationRequest`.
struct LivePhotoBundle: Sendable {
    let stillURL: URL
    let movieURL: URL
    let assetIdentifier: String

    func cleanUp() {
        try? FileManager.default.removeItem(at: stillURL)
        try? FileManager.default.removeItem(at: movieURL)
    }
}

/// Synthesizes a zero-jump Live Photo: paired HEIC (JPEG fallback) keyframe with
/// `MakerApple["17"]` and 1.8s 60fps (108 frames) HEVC `.mov` (H.264 fallback)
/// carrying matching `com.apple.quicktime.content.identifier` + `still-image-time`.
@MainActor
enum LivePhotoSynthesizer {
    nonisolated static let fps: Int32 = 60
    nonisolated static let durationSeconds: Double = 1.8
    nonisolated static let frameCount: Int = 108
    nonisolated static let videoWidth: Int = 720

    nonisolated static let makerAppleAssetIDKey = "17"
    nonisolated static let contentIdentifierKey = "com.apple.quicktime.content.identifier"
    nonisolated static let stillImageTimeKey = "com.apple.quicktime.still-image-time"
    nonisolated static let stillImageTimeIdentifier = "mdta/com.apple.quicktime.still-image-time"

    static func synthesize(
        project: DuoProject,
        device: DeviceProfile,
        assetURL: @escaping (String) -> URL,
        onProgress: @escaping (Double) -> Void
    ) async throws -> LivePhotoBundle {
        let assetID = UUID().uuidString
        let tempDir = FileManager.default.temporaryDirectory
        let movieURL = tempDir.appending(path: "duoshelf_\(assetID).mov")

        // 1. Render full-resolution keyframe still at strict rest state (sweep = 0)
        guard let stillImage = WallpaperRenderer.renderCover(
            project: project, device: device, assetURL: assetURL, sweep: 0
        ), let stillCG = stillImage.cgImage else {
            throw ExportError.renderFailed
        }
        let stillURL = try writeStillWithAssetID(cgImage: stillCG, assetID: assetID, in: tempDir)
        onProgress(0.12)

        // 2. Compute even-dimensioned 60fps video canvas & stream all 108 frames directly into AVAssetWriter
        let screen = device.coverScreen
        let targetW = videoWidth
        let rawH = Int(round(Double(targetW) / screen.aspectRatio))
        let targetH = rawH.isMultiple(of: 2) ? rawH : rawH + 1
        let videoSize = CGSize(width: targetW, height: targetH)

        // Render rest frame (sweep = 0) once and reuse on frame 0 and frame 107 for strict zero-jump lock screen transition.
        guard let restFrameImage = WallpaperRenderer.renderCover(
            project: project, device: device, assetURL: assetURL, pixelSize: videoSize, sweep: 0
        ), let restFrameCG = restFrameImage.cgImage else {
            throw ExportError.renderFailed
        }

        let writer = try await StreamingLiveMovieWriter.start(
            outputURL: movieURL,
            size: videoSize,
            fps: fps,
            assetID: assetID
        )

        do {
            for idx in 0..<frameCount {
                let sweep = CoverSweepCurve.progress(forFrame: idx, frameCount: frameCount)
                let frameCG: CGImage
                if sweep == 0 {
                    frameCG = restFrameCG
                } else {
                    guard let rendered = WallpaperRenderer.renderCover(
                        project: project,
                        device: device,
                        assetURL: assetURL,
                        pixelSize: videoSize,
                        sweep: sweep
                    ), let cg = rendered.cgImage else {
                        throw ExportError.renderFailed
                    }
                    frameCG = cg
                }

                try await writer.append(cgImage: frameCG, frameIndex: idx)

                if idx.isMultiple(of: 6) || idx == frameCount - 1 {
                    onProgress(0.12 + 0.80 * (Double(idx + 1) / Double(frameCount)))
                    await Task.yield()
                }
            }
            try await writer.finish()
        } catch {
            try? FileManager.default.removeItem(at: stillURL)
            try? FileManager.default.removeItem(at: movieURL)
            throw error
        }

        onProgress(1.0)
        return LivePhotoBundle(stillURL: stillURL, movieURL: movieURL, assetIdentifier: assetID)
    }

    /// Writes a HEIC (falling back to JPEG if HEIC encoding is unavailable) with Apple's
    /// Live Photo pairing tag (`MakerApple["17"]`).
    nonisolated static func writeStillWithAssetID(
        cgImage: CGImage,
        assetID: String,
        in directory: URL
    ) throws -> URL {
        let supportedTypes = (CGImageDestinationCopyTypeIdentifiers() as? [String]) ?? []
        if supportedTypes.contains(UTType.heic.identifier) {
            let heicURL = directory.appending(path: "duoshelf_\(assetID).heic")
            if writeStill(cgImage: cgImage, assetID: assetID, uti: UTType.heic.identifier, to: heicURL) {
                return heicURL
            }
            try? FileManager.default.removeItem(at: heicURL)
        }
        let jpegURL = directory.appending(path: "duoshelf_\(assetID).jpg")
        guard writeStill(cgImage: cgImage, assetID: assetID, uti: UTType.jpeg.identifier, to: jpegURL) else {
            throw ExportError.livePhotoAssemblyFailed("Could not finalize still image")
        }
        return jpegURL
    }

    /// Writes a still image at `url` with `MakerApple["17"]` embedded.
    nonisolated static func writeStillWithAssetID(cgImage: CGImage, assetID: String, to url: URL) throws {
        let uti = url.pathExtension.lowercased() == "heic" ? UTType.heic.identifier : UTType.jpeg.identifier
        guard writeStill(cgImage: cgImage, assetID: assetID, uti: uti, to: url) else {
            throw ExportError.livePhotoAssemblyFailed("Could not finalize still image")
        }
    }

    nonisolated private static func writeStill(
        cgImage: CGImage,
        assetID: String,
        uti: String,
        to url: URL
    ) -> Bool {
        guard let dest = CGImageDestinationCreateWithURL(url as CFURL, uti as CFString, 1, nil) else {
            return false
        }
        let properties: [CFString: Any] = [
            kCGImageDestinationLossyCompressionQuality: 0.94,
            kCGImagePropertyMakerAppleDictionary: [makerAppleAssetIDKey: assetID],
        ]
        CGImageDestinationAddImage(dest, cgImage, properties as CFDictionary)
        return CGImageDestinationFinalize(dest)
    }
}

// MARK: - Streaming HEVC / H.264 Live Photo Movie Writer

/// Streams rendered frames directly into `AVAssetWriter` (HEVC primary, H.264 fallback)
/// without holding all 108 uncompressed frames in RAM.
private actor StreamingLiveMovieWriter {
    private let writer: AVAssetWriter
    private let videoInput: AVAssetWriterInput
    private let adaptor: AVAssetWriterInputPixelBufferAdaptor
    private let size: CGSize
    private let fps: Int32

    private init(
        writer: AVAssetWriter,
        videoInput: AVAssetWriterInput,
        adaptor: AVAssetWriterInputPixelBufferAdaptor,
        size: CGSize,
        fps: Int32
    ) {
        self.writer = writer
        self.videoInput = videoInput
        self.adaptor = adaptor
        self.size = size
        self.fps = fps
    }

    static func start(
        outputURL: URL,
        size: CGSize,
        fps: Int32,
        assetID: String
    ) async throws -> StreamingLiveMovieWriter {
        let codecs: [AVVideoCodecType] = [.hevc, .h264]
        var lastError: String = "Encoder unavailable"

        for codec in codecs {
            try? FileManager.default.removeItem(at: outputURL)
            do {
                return try makeStartedWriter(
                    outputURL: outputURL,
                    size: size,
                    fps: fps,
                    assetID: assetID,
                    codec: codec
                )
            } catch {
                lastError = error.localizedDescription
            }
        }
        throw ExportError.livePhotoAssemblyFailed(lastError)
    }

    private static func makeStartedWriter(
        outputURL: URL,
        size: CGSize,
        fps: Int32,
        assetID: String,
        codec: AVVideoCodecType
    ) throws -> StreamingLiveMovieWriter {
        let writer = try AVAssetWriter(outputURL: outputURL, fileType: .mov)

        let idItem = AVMutableMetadataItem()
        idItem.key = LivePhotoSynthesizer.contentIdentifierKey as NSString
        idItem.keySpace = .quickTimeMetadata
        idItem.value = assetID as NSString
        idItem.dataType = kCMMetadataBaseDataType_UTF8 as String
        writer.metadata = [idItem]

        let videoSettings = VideoCodecConfig.settings(codec: codec, size: size, fps: fps, bitRate: 8_000_000)
        guard writer.canApply(outputSettings: videoSettings, forMediaType: .video) else {
            throw ExportError.livePhotoAssemblyFailed("Unsupported codec \(codec.rawValue)")
        }

        let videoInput = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
        videoInput.expectsMediaDataInRealTime = false
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(
            assetWriterInput: videoInput,
            sourcePixelBufferAttributes: [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
                kCVPixelBufferWidthKey as String: Int(size.width),
                kCVPixelBufferHeightKey as String: Int(size.height),
            ]
        )
        writer.add(videoInput)

        let metaInput = makeStillImageTimeMetadataInput(writer: writer)
        let metaAdaptor = AVAssetWriterInputMetadataAdaptor(assetWriterInput: metaInput)

        guard writer.startWriting() else {
            throw ExportError.livePhotoAssemblyFailed(writer.error?.localizedDescription ?? "startWriting failed")
        }
        writer.startSession(atSourceTime: .zero)

        let stillTimeItem = AVMutableMetadataItem()
        stillTimeItem.key = LivePhotoSynthesizer.stillImageTimeKey as NSString
        stillTimeItem.keySpace = .quickTimeMetadata
        stillTimeItem.value = 0 as NSNumber
        stillTimeItem.dataType = kCMMetadataBaseDataType_SInt8 as String
        let metaGroup = AVTimedMetadataGroup(
            items: [stillTimeItem],
            timeRange: CMTimeRange(start: .zero, duration: CMTime(value: 1, timescale: fps))
        )
        metaAdaptor.append(metaGroup)
        metaInput.markAsFinished()

        return StreamingLiveMovieWriter(
            writer: writer,
            videoInput: videoInput,
            adaptor: adaptor,
            size: size,
            fps: fps
        )
    }

    private static func makeStillImageTimeMetadataInput(writer: AVAssetWriter) -> AVAssetWriterInput {
        let spec: [[String: Any]] = [[
            kCMMetadataFormatDescriptionMetadataSpecificationKey_Identifier as String:
                LivePhotoSynthesizer.stillImageTimeIdentifier,
            kCMMetadataFormatDescriptionMetadataSpecificationKey_DataType as String:
                kCMMetadataBaseDataType_SInt8 as String,
        ]]
        var formatDesc: CMFormatDescription?
        CMMetadataFormatDescriptionCreateWithMetadataSpecifications(
            allocator: kCFAllocatorDefault,
            metadataType: kCMMetadataFormatType_Boxed,
            metadataSpecifications: spec as CFArray,
            formatDescriptionOut: &formatDesc
        )
        let metaInput = AVAssetWriterInput(mediaType: .metadata, outputSettings: nil, sourceFormatHint: formatDesc)
        metaInput.expectsMediaDataInRealTime = false
        writer.add(metaInput)
        return metaInput
    }

    func append(cgImage: CGImage, frameIndex: Int) async throws {
        while !videoInput.isReadyForMoreMediaData {
            if writer.status == .failed {
                throw ExportError.livePhotoAssemblyFailed(writer.error?.localizedDescription ?? "writer failed")
            }
            try await Task.sleep(for: .milliseconds(3))
        }
        guard let pool = adaptor.pixelBufferPool,
              let pixelBuffer = PixelBufferBridge.makePixelBuffer(from: cgImage, size: size, pool: pool) else {
            throw ExportError.livePhotoAssemblyFailed("Could not allocate pixel buffer")
        }
        let pts = CMTime(value: CMTimeValue(frameIndex), timescale: fps)
        guard adaptor.append(pixelBuffer, withPresentationTime: pts) else {
            throw ExportError.livePhotoAssemblyFailed(writer.error?.localizedDescription ?? "append frame failed")
        }
    }

    func finish() async throws {
        videoInput.markAsFinished()
        await writer.finishWriting()
        if writer.status != .completed {
            throw ExportError.livePhotoAssemblyFailed(writer.error?.localizedDescription ?? "writer did not complete")
        }
    }
}

// MARK: - Shared Video Encoding Helpers

enum VideoCodecConfig {
    static func settings(
        codec: AVVideoCodecType,
        size: CGSize,
        fps: Int32,
        bitRate: Int
    ) -> [String: Any] {
        var compression: [String: Any] = [
            AVVideoAverageBitRateKey: bitRate,
            AVVideoExpectedSourceFrameRateKey: Int(fps),
            AVVideoMaxKeyFrameIntervalKey: Int(fps),
        ]
        if codec == .h264 {
            compression[AVVideoProfileLevelKey] = AVVideoProfileLevelH264HighAutoLevel
        }
        return [
            AVVideoCodecKey: codec,
            AVVideoWidthKey: Int(size.width),
            AVVideoHeightKey: Int(size.height),
            AVVideoCompressionPropertiesKey: compression,
        ]
    }
}

enum PixelBufferBridge {
    static func makePixelBuffer(
        from cgImage: CGImage,
        size: CGSize,
        pool: CVPixelBufferPool
    ) -> CVPixelBuffer? {
        var buffer: CVPixelBuffer?
        guard CVPixelBufferPoolCreatePixelBuffer(kCFAllocatorDefault, pool, &buffer) == kCVReturnSuccess,
              let pixelBuffer = buffer else { return nil }
        CVPixelBufferLockBaseAddress(pixelBuffer, [])
        defer { CVPixelBufferUnlockBaseAddress(pixelBuffer, []) }
        guard let ctx = CGContext(
            data: CVPixelBufferGetBaseAddress(pixelBuffer),
            width: Int(size.width),
            height: Int(size.height),
            bitsPerComponent: 8,
            bytesPerRow: CVPixelBufferGetBytesPerRow(pixelBuffer),
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        ) else { return nil }
        ctx.interpolationQuality = .high
        ctx.draw(cgImage, in: CGRect(origin: .zero, size: size))
        return pixelBuffer
    }
}

/// Saves rendered stills, paired Live Photos, and showcase videos to the user's Photos library.
enum PhotoLibrarySaver {
    static func requestAddPermission() async throws {
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else {
            throw ExportError.photoAccessDenied
        }
    }

    static func saveStill(_ image: UIImage) async throws {
        guard let data = image.pngData() else { throw ExportError.renderFailed }
        try await PHPhotoLibrary.shared().performChanges {
            let request = PHAssetCreationRequest.forAsset()
            request.addResource(with: .photo, data: data, options: nil)
        }
    }

    static func saveLivePhoto(_ bundle: LivePhotoBundle) async throws {
        try await PHPhotoLibrary.shared().performChanges {
            let request = PHAssetCreationRequest.forAsset()
            request.addResource(with: .photo, fileURL: bundle.stillURL, options: nil)
            request.addResource(with: .pairedVideo, fileURL: bundle.movieURL, options: nil)
        }
    }

    static func saveVideo(at url: URL) async throws {
        try await PHPhotoLibrary.shared().performChanges {
            let request = PHAssetCreationRequest.forAsset()
            request.addResource(with: .video, fileURL: url, options: nil)
        }
    }
}
