import CoreGraphics
import Foundation
import ImageIO

/// Shared constants and sizing helpers for DuoShelf's 60fps zero-jump Live Photo
/// export pipeline (PRD §2.3, §6.1).
public enum LivePhotoMetadataSpec {
    /// Key inside `kCGImagePropertyMakerAppleDictionary` pairing still and movie.
    public static let makerAppleAssetIdentifierKey = "17"
    /// QuickTime file-level metadata key carrying the same asset UUID.
    public static let quickTimeContentIdentifierKey = "com.apple.quicktime.content.identifier"
    /// QuickTime timed metadata key identifying the still-image anchor frame.
    public static let stillImageTimeKey = "com.apple.quicktime.still-image-time"
    /// Boxed metadata specification identifier for `CMMetadataFormatDescription`.
    public static let stillImageTimeMetadataIdentifier = "mdta/com.apple.quicktime.still-image-time"

    public static let targetFPS: Int32 = 60
    public static let durationSeconds: Double = 1.8
    public static let frameCount: Int = 108
    public static let defaultVideoWidth: Int = 720

    /// Returns normalized frame progress in `0.0...1.0`, guaranteed to be
    /// exact `0.0` for frame 0 and exact `1.0` for the last frame.
    public static func frameProgress(at index: Int, totalFrames: Int = frameCount) -> Double {
        guard totalFrames > 1 else { return 0.0 }
        if index <= 0 { return 0.0 }
        if index >= totalFrames - 1 { return 1.0 }
        return Double(index) / Double(totalFrames - 1)
    }

    /// Computes even-aligned video dimensions matching `screen.aspectRatio` for
    /// HEVC / H.264 hardware encoders.
    public static func videoPixelSize(for screen: ScreenSpec, targetWidth: Int = defaultVideoWidth) -> CGSize {
        let clampedW = max(targetWidth, 2)
        let evenW = clampedW.isMultiple(of: 2) ? clampedW : clampedW + 1
        let rawH = max(Int(round(Double(evenW) / screen.aspectRatio)), 2)
        let evenH = rawH.isMultiple(of: 2) ? rawH : rawH + 1
        return CGSize(width: evenW, height: evenH)
    }
}

/// Smooth zero-jump light-sweep envelope for Live Photo cover animations.
///
/// Guarantees exact `0.0` at both endpoints (`progress <= 0` and `progress >= 1`)
/// with zero slope at entry and exit (`sin²(π · p)`), peaking cleanly at `1.0`
/// in the middle (`progress == 0.5`).
public enum LiveSweepCurve {
    public static func intensity(at progress: Double) -> Double {
        guard progress.isFinite, progress > 0.0, progress < 1.0 else {
            return 0.0
        }
        let s = sin(.pi * progress)
        return s * s
    }

    /// Clamped linear sweep travel position across the cabinet surface (`0...1`).
    public static func travelPosition(at progress: Double) -> Double {
        guard progress.isFinite else { return 0.0 }
        return min(max(progress, 0.0), 1.0)
    }
}

/// Individual validation issues detected on a Live Photo still/movie pair.
public enum LivePhotoMetadataIssue: String, Codable, Equatable, Hashable, Sendable {
    case missingStillAssetIdentifier
    case missingMovieContentIdentifier
    case mismatchedAssetIdentifier
    case missingStillImageTimeTrack
    case unreadableStillImage
}

/// Result of verifying Live Photo pairing metadata across still and movie files.
public struct LivePhotoMetadataReport: Equatable, Sendable {
    public let isValid: Bool
    public let stillAssetIdentifier: String?
    public let movieContentIdentifier: String?
    public let hasStillImageTimeTrack: Bool
    public let issues: [LivePhotoMetadataIssue]

    public init(
        stillAssetIdentifier: String?,
        movieContentIdentifier: String?,
        hasStillImageTimeTrack: Bool,
        issues: [LivePhotoMetadataIssue]
    ) {
        self.isValid = issues.isEmpty
        self.stillAssetIdentifier = stillAssetIdentifier
        self.movieContentIdentifier = movieContentIdentifier
        self.hasStillImageTimeTrack = hasStillImageTimeTrack
        self.issues = issues
    }
}

/// Validates Apple Live Photo pairing metadata (`MakerApple["17"]`,
/// `com.apple.quicktime.content.identifier`, and `still-image-time` track)
/// as well as sweep curve endpoint invariants.
public enum LivePhotoMetadataValidator {
    public static func validate(
        stillAssetIdentifier: String?,
        movieContentIdentifier: String?,
        hasStillImageTimeTrack: Bool
    ) -> LivePhotoMetadataReport {
        var issues: [LivePhotoMetadataIssue] = []
        let normalizedStill = normalizedIdentifier(stillAssetIdentifier)
        let normalizedMovie = normalizedIdentifier(movieContentIdentifier)

        if normalizedStill == nil {
            issues.append(.missingStillAssetIdentifier)
        }
        if normalizedMovie == nil {
            issues.append(.missingMovieContentIdentifier)
        }
        if let still = normalizedStill, let movie = normalizedMovie, still != movie {
            issues.append(.mismatchedAssetIdentifier)
        }
        if !hasStillImageTimeTrack {
            issues.append(.missingStillImageTimeTrack)
        }

        return LivePhotoMetadataReport(
            stillAssetIdentifier: normalizedStill,
            movieContentIdentifier: normalizedMovie,
            hasStillImageTimeTrack: hasStillImageTimeTrack,
            issues: issues
        )
    }

    public static func validate(
        stillMakerApple: [String: Any]?,
        movieContentIdentifier: String?,
        hasStillImageTimeTrack: Bool
    ) -> LivePhotoMetadataReport {
        let stillID = stillMakerApple?[LivePhotoMetadataSpec.makerAppleAssetIdentifierKey] as? String
        return validate(
            stillAssetIdentifier: stillID,
            movieContentIdentifier: movieContentIdentifier,
            hasStillImageTimeTrack: hasStillImageTimeTrack
        )
    }

    /// Reads `MakerApple["17"]` directly from an encoded JPEG or HEIC image file.
    public static func extractStillAssetIdentifier(from imageURL: URL) -> String? {
        guard let source = CGImageSourceCreateWithURL(imageURL as CFURL, nil) else {
            return nil
        }
        return extractStillAssetIdentifier(from: source)
    }

    /// Reads `MakerApple["17"]` directly from encoded JPEG or HEIC image bytes.
    public static func extractStillAssetIdentifier(from imageData: Data) -> String? {
        guard let source = CGImageSourceCreateWithData(imageData as CFData, nil) else {
            return nil
        }
        return extractStillAssetIdentifier(from: source)
    }

    /// Validates an encoded still file against movie metadata fields.
    public static func validatePair(
        stillURL: URL,
        movieContentIdentifier: String?,
        hasStillImageTimeTrack: Bool
    ) -> LivePhotoMetadataReport {
        guard let source = CGImageSourceCreateWithURL(stillURL as CFURL, nil) else {
            return LivePhotoMetadataReport(
                stillAssetIdentifier: nil,
                movieContentIdentifier: normalizedIdentifier(movieContentIdentifier),
                hasStillImageTimeTrack: hasStillImageTimeTrack,
                issues: [.unreadableStillImage]
            )
        }
        let stillID = extractStillAssetIdentifier(from: source)
        return validate(
            stillAssetIdentifier: stillID,
            movieContentIdentifier: movieContentIdentifier,
            hasStillImageTimeTrack: hasStillImageTimeTrack
        )
    }

    /// Confirms that frame 0 and the final frame produce strict `0.0` sweep
    /// intensity while the midpoint reaches full peak (`> 0.99`).
    public static func validateZeroJumpCurve(frameCount: Int = LivePhotoMetadataSpec.frameCount) -> Bool {
        guard frameCount >= 3 else { return false }
        let first = LiveSweepCurve.intensity(at: LivePhotoMetadataSpec.frameProgress(at: 0, totalFrames: frameCount))
        let last = LiveSweepCurve.intensity(
            at: LivePhotoMetadataSpec.frameProgress(at: frameCount - 1, totalFrames: frameCount)
        )
        let mid = LiveSweepCurve.intensity(
            at: LivePhotoMetadataSpec.frameProgress(at: frameCount / 2, totalFrames: frameCount)
        )
        return first == 0.0 && last == 0.0 && mid > 0.99
    }

    private static func extractStillAssetIdentifier(from source: CGImageSource) -> String? {
        guard let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let makerApple = properties[kCGImagePropertyMakerAppleDictionary] as? [String: Any]
        else { return nil }
        return normalizedIdentifier(makerApple[LivePhotoMetadataSpec.makerAppleAssetIdentifierKey] as? String)
    }

    private static func normalizedIdentifier(_ raw: String?) -> String? {
        guard let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmed.isEmpty
        else { return nil }
        return trimmed
    }
}
