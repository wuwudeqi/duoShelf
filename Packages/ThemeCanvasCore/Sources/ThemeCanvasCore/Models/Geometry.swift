import CoreGraphics
import Foundation

/// A point in normalized canvas space, where (0, 0) is the top-left corner
/// and (1, 1) is the bottom-right corner of the canvas.
public struct NormPoint: Codable, Hashable, Sendable {
    public var x: Double
    public var y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }

    public static let center = NormPoint(x: 0.5, y: 0.5)
}

/// A rectangle in normalized canvas space (`0...1` along both axes, top-left origin).
public struct NormRect: Codable, Hashable, Sendable {
    public var x: Double
    public var y: Double
    public var width: Double
    public var height: Double

    public init(x: Double, y: Double, width: Double, height: Double) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }

    public var minX: Double { x }
    public var minY: Double { y }
    public var maxX: Double { x + width }
    public var maxY: Double { y + height }
    public var midX: Double { x + width / 2 }
    public var midY: Double { y + height / 2 }

    public var cgRect: CGRect {
        CGRect(x: x, y: y, width: width, height: height)
    }

    /// Converts normalized coordinates into pixel/point space for a target canvas size.
    public func rect(in size: CGSize) -> CGRect {
        CGRect(
            x: x * size.width,
            y: y * size.height,
            width: width * size.width,
            height: height * size.height
        )
    }

    /// Returns a rectangle clamped strictly inside `0...1` along both axes.
    public func clamped() -> NormRect {
        let clampedX = min(max(x, 0), 1)
        let clampedY = min(max(y, 0), 1)
        let maxW = max(0, 1 - clampedX)
        let maxH = max(0, 1 - clampedY)
        return NormRect(
            x: clampedX,
            y: clampedY,
            width: min(max(width, 0), maxW),
            height: min(max(height, 0), maxH)
        )
    }
}

/// Position, scale and rotation of a canvas element.
///
/// All values are resolution independent so a project renders identically
/// on any device and at any export size.
public struct ElementTransform: Codable, Hashable, Sendable {
    public static let scaleRange: ClosedRange<Double> = 0.25...4.0

    /// Normalized center of the element on the canvas.
    public var center: NormPoint
    /// Multiplier applied to the element's base width.
    public var scale: Double
    /// Rotation in radians, clockwise.
    public var rotation: Double

    public init(center: NormPoint = .center, scale: Double = 1, rotation: Double = 0) {
        self.center = center
        self.scale = scale
        self.rotation = rotation
        self = clamped()
    }

    /// Returns a copy with the center kept on the canvas and the scale kept in range.
    public func clamped() -> ElementTransform {
        var copy = self
        copy.center.x = min(max(center.x, 0), 1)
        copy.center.y = min(max(center.y, 0), 1)
        copy.scale = min(max(scale, Self.scaleRange.lowerBound), Self.scaleRange.upperBound)
        return copy
    }

    /// Moves the element by a delta expressed as a fraction of the canvas size.
    public func translated(dx: Double, dy: Double) -> ElementTransform {
        var copy = self
        copy.center.x += dx
        copy.center.y += dy
        return copy.clamped()
    }

    public func scaled(by factor: Double) -> ElementTransform {
        var copy = self
        copy.scale *= factor
        return copy.clamped()
    }

    public func rotated(by radians: Double) -> ElementTransform {
        var copy = self
        copy.rotation += radians
        return copy
    }
}
