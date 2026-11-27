import Foundation

/// Computes where shelf boards go so that home screen icons appear to stand on them.
///
/// The cabinet is assembled from layers (back panel, one board per icon row,
/// top light strip) instead of a single stretched image, so boards line up on
/// every screen size and icon mode.
public enum ShelfLayout {
    /// Gap between the bottom of an icon (or its label) and the shelf surface.
    public static let surfaceGap = 0.006
    /// How much taller large-mode icons are than standard icons.
    public static let largeIconScale = 1.22

    /// Normalized y of the top surface of every shelf board, from top to bottom.
    public static func shelfSurfaces(
        for grid: HomeGridMetrics,
        mode: IconGridMode,
        offset: Double = 0,
        density: ShelfDensity = .appGrid
    ) -> [Double] {
        let allRows: [Double] = (0..<grid.rows).map { row in
            let iconTop = grid.firstRowTop + Double(row) * grid.rowPitch
            let occupied: Double = switch mode {
            case .standard: grid.iconHeight + grid.labelHeight
            case .large: grid.iconHeight * largeIconScale
            }
            return iconTop + occupied + surfaceGap + offset
        }
        switch density {
        case .appGrid:
            return allRows
        case .showcase:
            // Pick every second row (3 spacious shelves) for airy gallery feel.
            return allRows.enumerated().compactMap { $0.offset.isMultiple(of: 2) ? $0.element : nil }
        }
    }

    /// Normalized y of the dock platform surface.
    public static func dockSurface(for grid: HomeGridMetrics, offset: Double = 0) -> Double {
        grid.dockTop + offset
    }
}
