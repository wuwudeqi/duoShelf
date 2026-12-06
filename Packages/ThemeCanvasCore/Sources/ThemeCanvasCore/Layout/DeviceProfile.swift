import CoreGraphics
import Foundation

/// Where the iOS home screen places icon rows, normalized to screen height.
///
/// These values are first estimates and must be calibrated against real
/// devices (see PRD, "Apple Store grid calibration").
public struct HomeGridMetrics: Hashable, Sendable {
    public let rows: Int
    public let columns: Int
    /// Top of the first icon row.
    public let firstRowTop: Double
    /// Distance between the tops of two consecutive rows.
    public let rowPitch: Double
    /// Icon height in standard mode.
    public let iconHeight: Double
    /// Height of the label under each icon in standard mode.
    public let labelHeight: Double
    /// Top of the dock platform.
    public let dockTop: Double

    public init(
        rows: Int,
        columns: Int,
        firstRowTop: Double,
        rowPitch: Double,
        iconHeight: Double,
        labelHeight: Double,
        dockTop: Double
    ) {
        self.rows = rows
        self.columns = columns
        self.firstRowTop = firstRowTop
        self.rowPitch = rowPitch
        self.iconHeight = iconHeight
        self.labelHeight = labelHeight
        self.dockTop = dockTop
    }
}

/// One physical screen the app renders for.
public struct ScreenSpec: Hashable, Sendable {
    public let pixelWidth: Int
    public let pixelHeight: Int
    public let homeGrid: HomeGridMetrics

    public init(pixelWidth: Int, pixelHeight: Int, homeGrid: HomeGridMetrics) {
        self.pixelWidth = pixelWidth
        self.pixelHeight = pixelHeight
        self.homeGrid = homeGrid
    }

    /// Width divided by height.
    public var aspectRatio: Double {
        Double(pixelWidth) / Double(pixelHeight)
    }
}

/// A device family: which screen shows the cover and which shows the inside.
public struct DeviceProfile: Identifiable, Hashable, Sendable {
    public let id: String
    public let displayName: String
    public let coverScreen: ScreenSpec
    public let insideScreen: ScreenSpec
    /// True for foldables, where cover and inside live on different displays.
    public let isFoldable: Bool

    public init(id: String, displayName: String, coverScreen: ScreenSpec, insideScreen: ScreenSpec, isFoldable: Bool) {
        self.id = id
        self.displayName = displayName
        self.coverScreen = coverScreen
        self.insideScreen = insideScreen
        self.isFoldable = isFoldable
    }

    public func screen(for layer: CanvasLayer) -> ScreenSpec {
        switch layer {
        case .cover: coverScreen
        case .inside: insideScreen
        }
    }
}

extension DeviceProfile {
    private static let standardPhoneGrid = HomeGridMetrics(
        rows: 6, columns: 4,
        firstRowTop: 0.082, rowPitch: 0.118, iconHeight: 0.073, labelHeight: 0.019, dockTop: 0.885
    )

    public static let iPhone15ProMax: DeviceProfile = {
        let grid = HomeGridMetrics(
            rows: 6, columns: 4,
            firstRowTop: 0.080, rowPitch: 0.116, iconHeight: 0.070, labelHeight: 0.018, dockTop: 0.888
        )
        let screen = ScreenSpec(pixelWidth: 1290, pixelHeight: 2796, homeGrid: grid)
        return DeviceProfile(
            id: "iphone-15-pro-max",
            displayName: "15 Pro Max",
            coverScreen: screen,
            insideScreen: screen,
            isFoldable: false
        )
    }()

    public static let iPhoneStandard: DeviceProfile = {
        let screen = ScreenSpec(pixelWidth: 1179, pixelHeight: 2556, homeGrid: standardPhoneGrid)
        return DeviceProfile(id: "iphone-6.1", displayName: "iPhone 6.1\"", coverScreen: screen, insideScreen: screen, isFoldable: false)
    }()

    public static let iPhoneMax: DeviceProfile = {
        let grid = HomeGridMetrics(
            rows: 6, columns: 4,
            firstRowTop: 0.080, rowPitch: 0.116, iconHeight: 0.070, labelHeight: 0.018, dockTop: 0.888
        )
        let screen = ScreenSpec(pixelWidth: 1320, pixelHeight: 2868, homeGrid: grid)
        return DeviceProfile(id: "iphone-6.9", displayName: "iPhone 6.9\"", coverScreen: screen, insideScreen: screen, isFoldable: false)
    }()

    public static let iPhoneDuo: DeviceProfile = {
        let outerGrid = HomeGridMetrics(
            rows: 5, columns: 4,
            firstRowTop: 0.090, rowPitch: 0.140, iconHeight: 0.090, labelHeight: 0.022, dockTop: 0.870
        )
        // Official Apple iPhone Duo (A3447 / iPhone19,4) unfolded landscape display:
        // 2007×2853 panel rotated 270° -> 2853×2007 wide (~1.42:1)
        let innerGrid = HomeGridMetrics(
            rows: 4, columns: 6,
            firstRowTop: 0.120, rowPitch: 0.175, iconHeight: 0.102, labelHeight: 0.025, dockTop: 0.858
        )
        return DeviceProfile(
            id: "iphone-duo",
            displayName: "iPhone Duo",
            coverScreen: ScreenSpec(pixelWidth: 1398, pixelHeight: 2034, homeGrid: outerGrid),
            insideScreen: ScreenSpec(pixelWidth: 2853, pixelHeight: 2007, homeGrid: innerGrid),
            isFoldable: true
        )
    }()

    public static let all: [DeviceProfile] = [.iPhone15ProMax, .iPhoneDuo, .iPhoneStandard, .iPhoneMax]

    /// Detects the best matching `DeviceProfile` from physical screen pixel dimensions
    /// in either portrait or landscape orientation.
    public static func detect(screenSizeInPixels size: CGSize) -> DeviceProfile {
        guard size.width.isFinite, size.height.isFinite, size.width > 0, size.height > 0 else {
            return .iPhone15ProMax
        }

        let shortSide = Double(min(size.width, size.height))
        let longSide = Double(max(size.width, size.height))

        // 1. Exact (or within 4px rounding tolerance) match on any known screen.
        for profile in all {
            for screen in [profile.coverScreen, profile.insideScreen] {
                let sShort = Double(min(screen.pixelWidth, screen.pixelHeight))
                let sLong = Double(max(screen.pixelWidth, screen.pixelHeight))
                if abs(shortSide - sShort) <= 4, abs(longSide - sLong) <= 4 {
                    return profile
                }
            }
        }

        // 2. Foldables have a markedly wider short/long ratio (~0.68-0.71) than slab phones (~0.46).
        let shortToLong = shortSide / longSide
        if shortToLong >= 0.58 {
            return .iPhoneDuo
        }

        // 3. Nearest slab profile by physical pixel distance.
        let slabProfiles = all.filter { !$0.isFoldable }
        return slabProfiles.min { lhs, rhs in
            pixelDistance(shortSide: shortSide, longSide: longSide, to: lhs.coverScreen)
                < pixelDistance(shortSide: shortSide, longSide: longSide, to: rhs.coverScreen)
        } ?? .iPhone15ProMax
    }

    /// True when `screenSizeInPixels` represents an unfolded iPhone Duo inner canvas.
    public static func isUnfoldedDuo(screenSizeInPixels size: CGSize) -> Bool {
        guard detect(screenSizeInPixels: size) == .iPhoneDuo else { return false }
        let longSide = Double(max(size.width, size.height))
        return longSide >= 2_400
    }

    private static func pixelDistance(shortSide: Double, longSide: Double, to screen: ScreenSpec) -> Double {
        let sShort = Double(min(screen.pixelWidth, screen.pixelHeight))
        let sLong = Double(max(screen.pixelWidth, screen.pixelHeight))
        return hypot(shortSide - sShort, longSide - sLong)
    }
}
