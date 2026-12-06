@preconcurrency import AVFoundation
import CoreImage
import CoreMedia
import Foundation

/// Immutable configuration passed across actor boundaries to `ShareVideoMovieWriter`.
struct ShareVideoWriterConfig: Sendable {
    let size: CGSize
    let fps: Int32
    let backdropCG: CGImage
    let coverRestCG: CGImage
    let insideLeftCG: CGImage
    let insideRightCG: CGImage
    let isFoldable: Bool
}

/// Frame-level 3D choreography state for the 9:16 open/close showcase loop.
struct MockupAnimationState: Sendable {
    /// 0...1 light sweep over closed cover during Phase 1.
    let sweepProgress: Double
    /// 0 = closed cover, 1 = fully unfolded (180° Duo / open door Slab).
    let unfoldProgress: Double
    /// Gentle vertical hover offset in pixels.
    let floatOffsetY: Double
    /// Subtle zoom-in during open Inside hold.
    let heroScale: Double

    static func evaluate(frame: Int, totalFrames: Int) -> MockupAnimationState {
        let t = Double(frame) / Double(max(totalFrames - 1, 1))
        let hover = sin(t * .pi * 2) * 14.0

        // Phase 1 (0.00...0.28): Closed Cover + Per-Skin Live Light Sweep
        if t < 0.28 {
            let local = t / 0.28
            let sweep = local > 0.02 && local < 0.98 ? smoothstep(local) : 0
            return MockupAnimationState(sweepProgress: sweep, unfoldProgress: 0, floatOffsetY: hover, heroScale: 1.0)
        }
        // Phase 2 (0.28...0.50): Smooth 3D Hinge Unfold (0° -> 180°) / Door Open
        if t < 0.50 {
            let local = (t - 0.28) / 0.22
            let u = smoothstep(local)
            return MockupAnimationState(sweepProgress: 0, unfoldProgress: u, floatOffsetY: hover, heroScale: 1.0 + 0.02 * u)
        }
        // Phase 3 (0.50...0.76): Wide Inside Showcase Hero Hold
        if t < 0.76 {
            let local = (t - 0.50) / 0.26
            let pulse = sin(local * .pi)
            return MockupAnimationState(
                sweepProgress: 0, unfoldProgress: 1.0, floatOffsetY: hover, heroScale: 1.02 + 0.015 * pulse
            )
        }
        // Phase 4 (0.76...0.95): Smooth 3D Fold / Door Close back to Cover
        if t < 0.95 {
            let local = (t - 0.76) / 0.19
            let u = 1.0 - smoothstep(local)
            return MockupAnimationState(sweepProgress: 0, unfoldProgress: u, floatOffsetY: hover, heroScale: 1.0 + 0.02 * u)
        }
        // Phase 5 (0.95...1.00): Rest pose for seamless loop
        return MockupAnimationState(sweepProgress: 0, unfoldProgress: 0, floatOffsetY: hover, heroScale: 1.0)
    }

    private static func smoothstep(_ x: Double) -> Double {
        let clamped = min(max(x, 0), 1)
        return clamped * clamped * (3 - 2 * clamped)
    }
}

/// CoreImage 3D perspective compositor + streaming HEVC/H.264 MP4 encoder.
actor ShareVideoMovieWriter {
    private let writer: AVAssetWriter
    private let videoInput: AVAssetWriterInput
    private let adaptor: AVAssetWriterInputPixelBufferAdaptor
    private let ciContext: CIContext
    private let colorSpace: CGColorSpace
    private let size: CGSize
    private let fps: Int32
    private let isFoldable: Bool

    private let backdropCI: CIImage
    private let coverRestCI: CIImage
    private let insideLeftCI: CIImage
    private let insideRightCI: CIImage

    private init(
        writer: AVAssetWriter,
        videoInput: AVAssetWriterInput,
        adaptor: AVAssetWriterInputPixelBufferAdaptor,
        config: ShareVideoWriterConfig
    ) {
        self.writer = writer
        self.videoInput = videoInput
        self.adaptor = adaptor
        self.ciContext = CIContext(options: [.useSoftwareRenderer: false])
        self.colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        self.size = config.size
        self.fps = config.fps
        self.isFoldable = config.isFoldable
        self.backdropCI = CIImage(cgImage: config.backdropCG)
        self.coverRestCI = CIImage(cgImage: config.coverRestCG)
        self.insideLeftCI = CIImage(cgImage: config.insideLeftCG)
        self.insideRightCI = CIImage(cgImage: config.insideRightCG)
    }

    static func start(outputURL: URL, config: ShareVideoWriterConfig) async throws -> ShareVideoMovieWriter {
        let codecs: [AVVideoCodecType] = [.hevc, .h264]
        var lastError = "Encoder unavailable"

        for codec in codecs {
            try? FileManager.default.removeItem(at: outputURL)
            do {
                let writer = try AVAssetWriter(outputURL: outputURL, fileType: .mp4)
                let settings = VideoCodecConfig.settings(
                    codec: codec, size: config.size, fps: config.fps, bitRate: 12_000_000
                )
                guard writer.canApply(outputSettings: settings, forMediaType: .video) else {
                    throw ExportError.videoExportFailed("Unsupported codec \(codec.rawValue)")
                }
                let input = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
                input.expectsMediaDataInRealTime = false
                let adaptor = AVAssetWriterInputPixelBufferAdaptor(
                    assetWriterInput: input,
                    sourcePixelBufferAttributes: [
                        kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
                        kCVPixelBufferWidthKey as String: Int(config.size.width),
                        kCVPixelBufferHeightKey as String: Int(config.size.height),
                        kCVPixelBufferIOSurfacePropertiesKey as String: [String: Any](),
                    ]
                )
                writer.add(input)
                guard writer.startWriting() else {
                    throw ExportError.videoExportFailed(writer.error?.localizedDescription ?? "startWriting failed")
                }
                writer.startSession(atSourceTime: .zero)
                return ShareVideoMovieWriter(writer: writer, videoInput: input, adaptor: adaptor, config: config)
            } catch {
                lastError = error.localizedDescription
            }
        }
        throw ExportError.videoExportFailed(lastError)
    }

    func appendFrame(coverOverride: CGImage?, state: MockupAnimationState, frameIndex: Int) async throws {
        while !videoInput.isReadyForMoreMediaData {
            if writer.status == .failed {
                throw ExportError.videoExportFailed(writer.error?.localizedDescription ?? "writer failed")
            }
            try await Task.sleep(for: .milliseconds(3))
        }
        guard let pool = adaptor.pixelBufferPool else {
            throw ExportError.videoExportFailed("Missing pixel buffer pool")
        }
        var buffer: CVPixelBuffer?
        guard CVPixelBufferPoolCreatePixelBuffer(kCFAllocatorDefault, pool, &buffer) == kCVReturnSuccess,
              let pixelBuffer = buffer else {
            throw ExportError.videoExportFailed("Could not allocate pixel buffer")
        }

        let coverCI = coverOverride.map { CIImage(cgImage: $0) } ?? coverRestCI
        let frameCI = isFoldable
            ? compositeDuoFrame(coverCI: coverCI, state: state)
            : compositeSlabFrame(coverCI: coverCI, state: state)

        let canvasRect = CGRect(origin: .zero, size: size)
        ciContext.render(frameCI.cropped(to: canvasRect), to: pixelBuffer, bounds: canvasRect, colorSpace: colorSpace)

        let pts = CMTime(value: CMTimeValue(frameIndex), timescale: fps)
        guard adaptor.append(pixelBuffer, withPresentationTime: pts) else {
            throw ExportError.videoExportFailed(writer.error?.localizedDescription ?? "append frame failed")
        }
    }

    func finish() async throws {
        videoInput.markAsFinished()
        await writer.finishWriting()
        if writer.status != .completed {
            throw ExportError.videoExportFailed(writer.error?.localizedDescription ?? "writer did not complete")
        }
    }

    // MARK: - 3D Foldable Hinge Kinematics (Duo: 0° -> 180°)

    private func compositeDuoFrame(coverCI: CIImage, state: MockupAnimationState) -> CIImage {
        let scale = state.heroScale
        let leafW = 468.0 * scale
        let leafH = 668.0 * scale
        let centerY = size.height * 0.50 + state.floatOffsetY
        let halfH = leafH * 0.5
        let u = state.unfoldProgress
        let theta = u * .pi
        let focal = 1850.0

        let hingeX = size.width * 0.5 - leafW * 0.5 * (1.0 - u)

        var canvas = compositeFloorShadow(
            on: backdropCI,
            centerX: size.width * 0.5,
            centerY: centerY - halfH - 72,
            radiusX: leafW * (0.62 + 0.52 * u),
            radiusY: 42
        )

        if u > 0.002 {
            let rightBase = warpPerspective(
                insideRightCI,
                topLeft: CGPoint(x: hingeX, y: centerY + halfH),
                topRight: CGPoint(x: hingeX + leafW, y: centerY + halfH),
                bottomRight: CGPoint(x: hingeX + leafW, y: centerY - halfH),
                bottomLeft: CGPoint(x: hingeX, y: centerY - halfH)
            )
            let shade = -0.22 * max(0, cos(theta))
            canvas = applyBrightness(rightBase, delta: shade).composited(over: canvas)
        }

        let xPrime = leafW * cos(theta)
        let zPrime = leafW * sin(theta)
        let persp = focal / max(focal - zPrime, 240)
        let farX = hingeX + xPrime * persp
        let farHalfH = halfH * persp

        if abs(farX - hingeX) > 3.0 {
            let shade = -0.16 * sin(theta)
            if theta < .pi * 0.5 {
                let warpedCover = warpPerspective(
                    coverCI,
                    topLeft: CGPoint(x: hingeX, y: centerY + halfH),
                    topRight: CGPoint(x: farX, y: centerY + farHalfH),
                    bottomRight: CGPoint(x: farX, y: centerY - farHalfH),
                    bottomLeft: CGPoint(x: hingeX, y: centerY - halfH)
                )
                canvas = applyBrightness(warpedCover, delta: shade).composited(over: canvas)
            } else {
                let warpedLeft = warpPerspective(
                    insideLeftCI,
                    topLeft: CGPoint(x: farX, y: centerY + farHalfH),
                    topRight: CGPoint(x: hingeX, y: centerY + halfH),
                    bottomRight: CGPoint(x: hingeX, y: centerY - halfH),
                    bottomLeft: CGPoint(x: farX, y: centerY - farHalfH)
                )
                canvas = applyBrightness(warpedLeft, delta: shade).composited(over: canvas)
            }
        }
        return canvas
    }

    // MARK: - 3D Slab Cabinet Door-Open Kinematics (0° -> 117°)

    private func compositeSlabFrame(coverCI: CIImage, state: MockupAnimationState) -> CIImage {
        let scale = state.heroScale
        let panelW = 540.0 * scale
        let panelH = 1170.0 * scale
        let centerX = size.width * 0.5
        let centerY = size.height * 0.50 + state.floatOffsetY
        let halfH = panelH * 0.5
        let hingeX = centerX - panelW * 0.5
        let u = state.unfoldProgress
        let theta = u * (.pi * 0.65)
        let focal = 2100.0

        var canvas = compositeFloorShadow(
            on: backdropCI,
            centerX: centerX,
            centerY: centerY - halfH - 58,
            radiusX: panelW * 0.62,
            radiusY: 36
        )

        if u > 0.002 {
            let insidePanel = warpPerspective(
                insideRightCI,
                topLeft: CGPoint(x: hingeX, y: centerY + halfH),
                topRight: CGPoint(x: hingeX + panelW, y: centerY + halfH),
                bottomRight: CGPoint(x: hingeX + panelW, y: centerY - halfH),
                bottomLeft: CGPoint(x: hingeX, y: centerY - halfH)
            )
            let interiorShade = -0.24 * (1.0 - u)
            canvas = applyBrightness(insidePanel, delta: interiorShade).composited(over: canvas)
        }

        let doorAlpha = u < 0.72 ? 1.0 : max(0, 1.0 - (u - 0.72) / 0.28)
        let xPrime = panelW * cos(theta)
        let zPrime = panelW * sin(theta)
        let persp = focal / max(focal - zPrime, 320)
        let farX = hingeX + xPrime * persp
        let farHalfH = halfH * persp

        if doorAlpha > 0.01 && abs(farX - hingeX) > 3.0 {
            let warpedDoor = warpPerspective(
                coverCI,
                topLeft: CGPoint(x: hingeX, y: centerY + halfH),
                topRight: CGPoint(x: farX, y: centerY + farHalfH),
                bottomRight: CGPoint(x: farX, y: centerY - farHalfH),
                bottomLeft: CGPoint(x: hingeX, y: centerY - halfH)
            )
            let shaded = applyBrightness(warpedDoor, delta: -0.18 * sin(min(theta, .pi * 0.5)))
            let faded = doorAlpha < 0.99 ? applyOpacity(shaded, alpha: doorAlpha) : shaded
            canvas = faded.composited(over: canvas)
        }
        return canvas
    }

    // MARK: - CoreImage Helpers

    private func warpPerspective(
        _ image: CIImage,
        topLeft: CGPoint,
        topRight: CGPoint,
        bottomRight: CGPoint,
        bottomLeft: CGPoint
    ) -> CIImage {
        image.applyingFilter("CIPerspectiveTransform", parameters: [
            "inputTopLeft": CIVector(cgPoint: topLeft),
            "inputTopRight": CIVector(cgPoint: topRight),
            "inputBottomRight": CIVector(cgPoint: bottomRight),
            "inputBottomLeft": CIVector(cgPoint: bottomLeft),
        ])
    }

    private func applyBrightness(_ image: CIImage, delta: Double) -> CIImage {
        guard abs(delta) > 0.005 else { return image }
        return image.applyingFilter("CIColorControls", parameters: [
            kCIInputBrightnessKey: delta,
        ])
    }

    private func applyOpacity(_ image: CIImage, alpha: Double) -> CIImage {
        image.applyingFilter("CIColorMatrix", parameters: [
            "inputAVector": CIVector(x: 0, y: 0, z: 0, w: alpha),
        ])
    }

    private func compositeFloorShadow(
        on background: CIImage,
        centerX: Double,
        centerY: Double,
        radiusX: Double,
        radiusY: Double
    ) -> CIImage {
        guard let radial = CIFilter(name: "CIRadialGradient", parameters: [
            "inputCenter": CIVector(x: 0, y: 0),
            "inputRadius0": 0.0,
            "inputRadius1": 1.0,
            "inputColor0": CIColor(red: 0, green: 0, blue: 0, alpha: 0.62),
            "inputColor1": CIColor(red: 0, green: 0, blue: 0, alpha: 0.0),
        ])?.outputImage else {
            return background
        }
        let transform = CGAffineTransform(translationX: centerX, y: centerY)
            .scaledBy(x: radiusX, y: radiusY)
        let ellipse = radial
            .cropped(to: CGRect(x: -1.1, y: -1.1, width: 2.2, height: 2.2))
            .transformed(by: transform)
        return ellipse.composited(over: background)
    }
}
