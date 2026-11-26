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

    var errorDescription: String? {
        switch self {
        case .photoAccessDenied:
            "Please allow DuoShelf to add photos in Settings → Privacy → Photos."
        case .renderFailed:
            "Could not render wallpaper image."
        case let .livePhotoAssemblyFailed(reason):
            "Live Photo export failed: \(reason)"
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

/// Synthesizes a zero-jump Live Photo (paired JPEG with MakerApple[17] and
/// 1.8s 30fps HEVC `.mov` with `content.identifier` + `still-image-time` track).
@MainActor
enum LivePhotoSynthesizer {
    static let fps: Int32 = 30
    static let durationSeconds: Double = 1.8
    static let videoWidth: Int = 720

    static func synthesize(
        project: DuoProject,
        device: DeviceProfile,
        assetURL: @escaping (String) -> URL,
        onProgress: @escaping (Double) -> Void
    ) async throws -> LivePhotoBundle {
        let assetID = UUID().uuidString
        let tempDir = FileManager.default.temporaryDirectory
        let stillURL = tempDir.appending(path: "duoshelf_\(assetID).jpg")
        let movieURL = tempDir.appending(path: "duoshelf_\(assetID).mov")

        // 1. Render full-resolution still keyframe (sweep = 0) and embed MakerApple["17"]
        guard let stillImage = WallpaperRenderer.renderCover(
            project: project, device: device, assetURL: assetURL, sweep: 0
        ), let stillCG = stillImage.cgImage else {
            throw ExportError.renderFailed
        }
        try writeStillWithAssetID(cgImage: stillCG, assetID: assetID, to: stillURL)
        onProgress(0.15)

        // 2. Render 54 frames (1.8s @ 30fps) with sweep 0 -> 1 (strictly 0 at ends)
        let screen = device.coverScreen
        let targetW = videoWidth
        let rawH = Int(round(Double(targetW) / screen.aspectRatio))
        let targetH = rawH.isMultiple(of: 2) ? rawH : rawH + 1
        let videoSize = CGSize(width: targetW, height: targetH)
        let frameCount = Int(Double(fps) * durationSeconds)

        var frames: [CGImage] = []
        frames.reserveCapacity(frameCount)
        for idx in 0..<frameCount {
            let progress = Double(idx) / Double(max(frameCount - 1, 1))
            if let img = WallpaperRenderer.renderCover(
                project: project, device: device, assetURL: assetURL, pixelSize: videoSize, sweep: progress
            ), let cg = img.cgImage {
                frames.append(cg)
            }
            if idx.isMultiple(of: 6) {
                onProgress(0.15 + 0.65 * (Double(idx) / Double(frameCount)))
                await Task.yield()
            }
        }
        guard !frames.isEmpty else { throw ExportError.renderFailed }

        // 3. Encode QuickTime movie with Live Photo metadata on a background thread
        try await encodeMovie(
            frames: frames, size: videoSize, fps: fps, assetID: assetID, to: movieURL
        )
        onProgress(1.0)
        return LivePhotoBundle(stillURL: stillURL, movieURL: movieURL, assetIdentifier: assetID)
    }

    /// Writes a JPEG with Apple's Live Photo pairing tag (`MakerApple["17"]`).
    nonisolated static func writeStillWithAssetID(cgImage: CGImage, assetID: String, to url: URL) throws {
        guard let dest = CGImageDestinationCreateWithURL(
            url as CFURL, UTType.jpeg.identifier as CFString, 1, nil
        ) else {
            throw ExportError.livePhotoAssemblyFailed("Could not create image destination")
        }
        let properties: [CFString: Any] = [
            kCGImageDestinationLossyCompressionQuality: 0.94,
            kCGImagePropertyMakerAppleDictionary: ["17": assetID],
        ]
        CGImageDestinationAddImage(dest, cgImage, properties as CFDictionary)
        guard CGImageDestinationFinalize(dest) else {
            throw ExportError.livePhotoAssemblyFailed("Could not finalize still image")
        }
    }

    nonisolated private static func encodeMovie(
        frames: [CGImage], size: CGSize, fps: Int32, assetID: String, to url: URL
    ) async throws {
        try? FileManager.default.removeItem(at: url)
        let writer = try AVAssetWriter(outputURL: url, fileType: .mov)

        // File-level content identifier matching MakerApple["17"]
        let idItem = AVMutableMetadataItem()
        idItem.key = "com.apple.quicktime.content.identifier" as NSString
        idItem.keySpace = .quickTimeMetadata
        idItem.value = assetID as NSString
        idItem.dataType = kCMMetadataBaseDataType_UTF8 as String
        writer.metadata = [idItem]

        let videoSettings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: Int(size.width),
            AVVideoHeightKey: Int(size.height),
        ]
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

        // Still-image-time timed metadata track anchored to frame 0
        let spec: [[String: Any]] = [[
            kCMMetadataFormatDescriptionMetadataSpecificationKey_Identifier as String: "mdta/com.apple.quicktime.still-image-time",
            kCMMetadataFormatDescriptionMetadataSpecificationKey_DataType as String: kCMMetadataBaseDataType_SInt8 as String,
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
        let metaAdaptor = AVAssetWriterInputMetadataAdaptor(assetWriterInput: metaInput)
        writer.add(metaInput)

        guard writer.startWriting() else {
            throw ExportError.livePhotoAssemblyFailed(writer.error?.localizedDescription ?? "startWriting failed")
        }
        writer.startSession(atSourceTime: .zero)

        // Write still-image-time metadata sample at t = 0
        let stillTimeItem = AVMutableMetadataItem()
        stillTimeItem.key = "com.apple.quicktime.still-image-time" as NSString
        stillTimeItem.keySpace = .quickTimeMetadata
        stillTimeItem.value = 0 as NSNumber
        stillTimeItem.dataType = kCMMetadataBaseDataType_SInt8 as String
        let metaGroup = AVTimedMetadataGroup(
            items: [stillTimeItem],
            timeRange: CMTimeRange(start: .zero, duration: CMTime(value: 1, timescale: fps))
        )
        metaAdaptor.append(metaGroup)
        metaInput.markAsFinished()

        // Write video frames
        for (index, cgImage) in frames.enumerated() {
            while !videoInput.isReadyForMoreMediaData {
                try await Task.sleep(for: .milliseconds(5))
            }
            guard let pool = adaptor.pixelBufferPool,
                  let pixelBuffer = makePixelBuffer(from: cgImage, size: size, pool: pool) else {
                throw ExportError.livePhotoAssemblyFailed("Could not allocate pixel buffer")
            }
            let pts = CMTime(value: CMTimeValue(index), timescale: fps)
            adaptor.append(pixelBuffer, withPresentationTime: pts)
        }
        videoInput.markAsFinished()

        await writer.finishWriting()
        if writer.status != .completed {
            throw ExportError.livePhotoAssemblyFailed(writer.error?.localizedDescription ?? "writer did not complete")
        }
    }

    nonisolated private static func makePixelBuffer(
        from cgImage: CGImage, size: CGSize, pool: CVPixelBufferPool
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
        ctx.draw(cgImage, in: CGRect(origin: .zero, size: size))
        return pixelBuffer
    }
}

/// Saves rendered stills and paired Live Photos to the user's Photos library.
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
}
