import CoreGraphics
import Foundation
import ImageIO
import ThemeCanvasCore
import UIKit

/// Resolves the shared App Group identifier configured for the widget extension.
enum WidgetAppGroup {
    static var resolvedID: String {
        if let configured = Bundle.main.object(forInfoDictionaryKey: "DuoShelfAppGroupID") as? String,
           !configured.isEmpty,
           !configured.contains("$(") {
            return configured
        }
        return StorageLocation.defaultAppGroupID
    }
}

extension FileProjectStore {
    /// Creates a `FileProjectStore` backed by the shared App Group container.
    static func appGroup(id: String? = WidgetAppGroup.resolvedID) -> FileProjectStore {
        FileProjectStore(rootURL: StorageLocation.projectsDirectory(appGroupID: id))
    }
}

/// Memory-safe wallpaper cropping and image downsampling tailored for WidgetKit's
/// strict 30 MB extension memory budget.
enum WidgetBackgroundCropping: Sendable {
    /// Caps the intermediate decoded image dimension before cropping so large
    /// iPhone Duo (2853x2007) or Pro Max (1320x2868) bases stay well below 8 MB.
    static let maxIntermediatePixelDimension: Int = 1_440
    /// Maximum pixel dimension for cropped small/medium widget backgrounds.
    static let defaultMaxOutputPixelDimension: CGFloat = 720
    /// Maximum pixel dimension for cropped StandBy / large widget backgrounds.
    static let standByMaxOutputPixelDimension: CGFloat = 960

    struct ResolvedBackdropSource: Sendable {
        let url: URL
        let usesOuterScreen: Bool
    }

    /// Resolves `clean_inside_base.jpg` (or `clean_outer_home_base.jpg` when
    /// `useOuterScreen` is enabled and present) inside the App Group container.
    static func resolveBackdropSource(
        for snapshot: WidgetSharedSnapshot,
        useOuterScreen: Bool,
        appGroupID: String? = WidgetAppGroup.resolvedID
    ) -> ResolvedBackdropSource? {
        let projectDir = StorageLocation.projectsDirectory(appGroupID: appGroupID)
            .appending(path: snapshot.projectID.uuidString, directoryHint: .isDirectory)
        let fileManager = FileManager.default

        if useOuterScreen {
            let outerName = snapshot.cleanOuterHomeBaseFileName ?? FileProjectStore.cleanOuterHomeBaseFileName
            let outerURL = projectDir.appending(path: outerName)
            if fileManager.fileExists(atPath: outerURL.path(percentEncoded: false)) {
                return ResolvedBackdropSource(url: outerURL, usesOuterScreen: true)
            }
        }

        let insideName = snapshot.cleanInsideBaseFileName.isEmpty
            ? FileProjectStore.cleanInsideBaseFileName
            : snapshot.cleanInsideBaseFileName
        let insideURL = projectDir.appending(path: insideName)
        if fileManager.fileExists(atPath: insideURL.path(percentEncoded: false)) {
            return ResolvedBackdropSource(url: insideURL, usesOuterScreen: false)
        }
        return nil
    }

    /// Loads and crops the clean wallpaper slice for `slot`, downscaling cleanly
    /// to remain safely inside WidgetKit's 30 MB memory ceiling.
    static func loadCroppedBackground(
        for snapshot: WidgetSharedSnapshot,
        slot: WidgetSlotPosition,
        useOuterScreen: Bool = false,
        maxOutputPixels: CGFloat = defaultMaxOutputPixelDimension,
        appGroupID: String? = WidgetAppGroup.resolvedID
    ) -> UIImage? {
        guard let source = resolveBackdropSource(
            for: snapshot,
            useOuterScreen: useOuterScreen,
            appGroupID: appGroupID
        ) else {
            return nil
        }
        let cropRect = snapshot.cropRect(for: slot, useOuterScreen: source.usesOuterScreen)
        return cropImage(
            at: source.url,
            normalizedRect: cropRect,
            maxOutputPixels: maxOutputPixels
        )
    }

    /// Subsamples the source file via ImageIO, crops to `normalizedRect` using
    /// CoreGraphics (`CGImage.cropping(to:)`), and downscales to `maxOutputPixels`.
    static func cropImage(
        at url: URL,
        normalizedRect: NormRect,
        maxOutputPixels: CGFloat = defaultMaxOutputPixelDimension
    ) -> UIImage? {
        autoreleasepool {
            guard FileManager.default.fileExists(atPath: url.path(percentEncoded: false)) else {
                return nil
            }
            let sourceOptions: [CFString: Any] = [
                kCGImageSourceShouldCache: false,
            ]
            guard let source = CGImageSourceCreateWithURL(url as CFURL, sourceOptions as CFDictionary) else {
                return nil
            }

            let thumbnailOptions: [CFString: Any] = [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceShouldCache: false,
                kCGImageSourceShouldCacheImmediately: false,
                kCGImageSourceThumbnailMaxPixelSize: maxIntermediatePixelDimension,
            ]
            guard let decoded = CGImageSourceCreateThumbnailAtIndex(
                source,
                0,
                thumbnailOptions as CFDictionary
            ) else {
                return nil
            }

            let imageBounds = CGRect(x: 0, y: 0, width: decoded.width, height: decoded.height)
            let clamped = normalizedRect.clamped()
            let targetRect = clamped.rect(in: imageBounds.size).integral.intersection(imageBounds)
            guard !targetRect.isNull, targetRect.width >= 2, targetRect.height >= 2,
                  let cropped = decoded.cropping(to: targetRect) else {
                return nil
            }

            let finalCGImage = downscale(cropped, maxPixelDimension: maxOutputPixels) ?? cropped
            return UIImage(cgImage: finalCGImage)
        }
    }

    /// Safely downsamples any project photo asset (such as a StandBy Polaroid)
    /// directly via ImageIO without decoding the full-resolution source bitmap.
    static func downsampleImage(at url: URL, maxPixelSize: Int = 440) -> UIImage? {
        autoreleasepool {
            guard FileManager.default.fileExists(atPath: url.path(percentEncoded: false)) else {
                return nil
            }
            let sourceOptions: [CFString: Any] = [
                kCGImageSourceShouldCache: false,
            ]
            guard let source = CGImageSourceCreateWithURL(url as CFURL, sourceOptions as CFDictionary) else {
                return nil
            }
            let options: [CFString: Any] = [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceShouldCache: false,
                kCGImageSourceShouldCacheImmediately: true,
                kCGImageSourceThumbnailMaxPixelSize: max(64, maxPixelSize),
            ]
            guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
                return nil
            }
            return UIImage(cgImage: cgImage)
        }
    }

    /// Downscales `image` into an sRGB bitmap if either edge exceeds `maxPixelDimension`.
    private static func downscale(_ image: CGImage, maxPixelDimension: CGFloat) -> CGImage? {
        let width = CGFloat(image.width)
        let height = CGFloat(image.height)
        let longest = max(width, height)
        guard longest > maxPixelDimension, maxPixelDimension > 1 else {
            return image
        }

        let scale = maxPixelDimension / longest
        let targetWidth = max(1, Int((width * scale).rounded()))
        let targetHeight = max(1, Int((height * scale).rounded()))
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()

        guard let context = CGContext(
            data: nil,
            width: targetWidth,
            height: targetHeight,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return nil
        }

        context.interpolationQuality = .high
        context.draw(image, in: CGRect(x: 0, y: 0, width: targetWidth, height: targetHeight))
        return context.makeImage()
    }
}
