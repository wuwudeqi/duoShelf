import CoreGraphics
import Foundation

/// One percentage ruler line on an Apple Store calibration grid.
public struct CalibrationGridLine: Codable, Hashable, Sendable {
    public let percentage: Int
    public let normalizedPosition: Double
    public let pixelCoordinate: Int
    public let label: String

    public init(percentage: Int, normalizedPosition: Double, pixelCoordinate: Int, label: String) {
        self.percentage = percentage
        self.normalizedPosition = normalizedPosition
        self.pixelCoordinate = pixelCoordinate
        self.label = label
    }
}

/// Pure pixel-percentage calibration geometry for verifying Lock Screen clock
/// occlusion, Dynamic Island clearance, and standard/large Home Screen shelf Y
/// alignment across every supported `DeviceProfile` (PRD §6.2.2).
public struct CalibrationGridSpec: Codable, Hashable, Sendable {
    public let deviceID: String
    public let deviceDisplayName: String
    public let layer: CanvasLayer
    public let pixelWidth: Int
    public let pixelHeight: Int
    public let horizontalLines: [CalibrationGridLine]
    public let verticalLines: [CalibrationGridLine]
    public let dynamicIslandCutout: NormRect
    public let clockSafeZone: NormRect
    public let bottomControlsSafeZone: NormRect
    public let standardIconShelfYs: [Double]
    public let largeIconShelfYs: [Double]
    public let dockSurfaceY: Double
    /// Normalized X position of the center fold axis on unfolded foldables (`0.5`), or `nil` on single-panel displays.
    public let centerFoldAxisX: Double?

    public init(
        deviceID: String,
        deviceDisplayName: String,
        layer: CanvasLayer,
        pixelWidth: Int,
        pixelHeight: Int,
        horizontalLines: [CalibrationGridLine],
        verticalLines: [CalibrationGridLine],
        dynamicIslandCutout: NormRect,
        clockSafeZone: NormRect,
        bottomControlsSafeZone: NormRect,
        standardIconShelfYs: [Double],
        largeIconShelfYs: [Double],
        dockSurfaceY: Double,
        centerFoldAxisX: Double?
    ) {
        self.deviceID = deviceID
        self.deviceDisplayName = deviceDisplayName
        self.layer = layer
        self.pixelWidth = pixelWidth
        self.pixelHeight = pixelHeight
        self.horizontalLines = horizontalLines
        self.verticalLines = verticalLines
        self.dynamicIslandCutout = dynamicIslandCutout
        self.clockSafeZone = clockSafeZone
        self.bottomControlsSafeZone = bottomControlsSafeZone
        self.standardIconShelfYs = standardIconShelfYs
        self.largeIconShelfYs = largeIconShelfYs
        self.dockSurfaceY = dockSurfaceY
        self.centerFoldAxisX = centerFoldAxisX
    }

    public var pixelSize: CGSize {
        CGSize(width: pixelWidth, height: pixelHeight)
    }

    public func pixelX(forNormalizedX x: Double) -> Int {
        Int((min(max(x, 0), 1) * Double(pixelWidth)).rounded())
    }

    public func pixelY(forNormalizedY y: Double) -> Int {
        Int((min(max(y, 0), 1) * Double(pixelHeight)).rounded())
    }

    public func pixelRect(for normalizedRect: NormRect) -> CGRect {
        normalizedRect.clamped().rect(in: pixelSize)
    }

    /// Generates a calibration grid spec for a specific device and canvas layer.
    public static func make(
        for device: DeviceProfile,
        layer: CanvasLayer,
        stepPercent: Int = 10,
        shelfYOffset: Double = 0
    ) -> CalibrationGridSpec {
        let screen = device.screen(for: layer)
        let clampedStep = min(max(stepPercent, 1), 50)
        let percentages = stride(from: clampedStep, to: 100, by: clampedStep)

        let hLines = percentages.map { pct in
            let norm = Double(pct) / 100.0
            let px = Int((norm * Double(screen.pixelHeight)).rounded())
            return CalibrationGridLine(
                percentage: pct,
                normalizedPosition: norm,
                pixelCoordinate: px,
                label: "\(pct)% (\(px)px)"
            )
        }
        let vLines = percentages.map { pct in
            let norm = Double(pct) / 100.0
            let px = Int((norm * Double(screen.pixelWidth)).rounded())
            return CalibrationGridLine(
                percentage: pct,
                normalizedPosition: norm,
                pixelCoordinate: px,
                label: "\(pct)% (\(px)px)"
            )
        }

        let zones = safeZones(for: device, layer: layer, screen: screen)
        let standardYs = ShelfLayout.shelfSurfaces(
            for: screen.homeGrid,
            mode: .standard,
            offset: shelfYOffset,
            density: .appGrid
        )
        let largeYs = ShelfLayout.shelfSurfaces(
            for: screen.homeGrid,
            mode: .large,
            offset: shelfYOffset,
            density: .appGrid
        )
        let dockY = ShelfLayout.dockSurface(for: screen.homeGrid, offset: shelfYOffset)
        let foldAxis: Double? = (device.isFoldable && layer == .inside) ? 0.5 : nil

        return CalibrationGridSpec(
            deviceID: device.id,
            deviceDisplayName: device.displayName,
            layer: layer,
            pixelWidth: screen.pixelWidth,
            pixelHeight: screen.pixelHeight,
            horizontalLines: hLines,
            verticalLines: vLines,
            dynamicIslandCutout: zones.island,
            clockSafeZone: zones.clock,
            bottomControlsSafeZone: zones.bottomControls,
            standardIconShelfYs: standardYs,
            largeIconShelfYs: largeYs,
            dockSurfaceY: dockY,
            centerFoldAxisX: foldAxis
        )
    }

    /// Canonical calibration specs covering every unique physical display across
    /// `DeviceProfile.all` (3 slab iPhones + Duo outer `1398×2034` + Duo unfolded `2853×2007`).
    public static var allDisplaySpecs: [CalibrationGridSpec] {
        var specs: [CalibrationGridSpec] = []
        for profile in DeviceProfile.all {
            if profile.isFoldable {
                specs.append(make(for: profile, layer: .cover))
                specs.append(make(for: profile, layer: .inside))
            } else {
                specs.append(make(for: profile, layer: .cover))
            }
        }
        return specs
    }

    private struct SafeZones {
        let island: NormRect
        let clock: NormRect
        let bottomControls: NormRect
    }

    private static func safeZones(for device: DeviceProfile, layer: CanvasLayer, screen: ScreenSpec) -> SafeZones {
        if device.isFoldable && layer == .inside && screen.aspectRatio > 1.0 {
            // Unfolded iPhone Duo landscape (2853x2007)
            return SafeZones(
                island: NormRect(x: 0.445, y: 0.015, width: 0.110, height: 0.032),
                clock: NormRect(x: 0.260, y: 0.070, width: 0.480, height: 0.220),
                bottomControls: NormRect(x: 0.120, y: 0.845, width: 0.760, height: 0.140)
            )
        }
        if device.isFoldable {
            // Closed iPhone Duo outer display (1398x2034)
            return SafeZones(
                island: NormRect(x: 0.390, y: 0.018, width: 0.220, height: 0.038),
                clock: NormRect(x: 0.160, y: 0.075, width: 0.680, height: 0.245),
                bottomControls: NormRect(x: 0.080, y: 0.835, width: 0.840, height: 0.150)
            )
        }
        // Standard slab iPhones (1290x2796, 1179x2556, 1320x2868)
        return SafeZones(
            island: NormRect(x: 0.3575, y: 0.014, width: 0.285, height: 0.036),
            clock: NormRect(x: 0.140, y: 0.070, width: 0.720, height: 0.220),
            bottomControls: NormRect(x: 0.080, y: 0.850, width: 0.840, height: 0.135)
        )
    }
}
