#!/usr/bin/env swift
// Generates pixel-percentage Apple Store calibration grid PNGs for all 4 DuoShelf
// DeviceProfiles (1290x2796, 1179x2556, 1320x2868, 1398x2034, 2853x2007).
//
// Usage:
//   swift tools/generate_calibration_grids.swift <output-dir>
//   ./tools/generate_calibration_grids.swift /tmp/cal_grids

import CoreGraphics
import CoreText
import Foundation
import ImageIO
import UniformTypeIdentifiers

struct GridMetrics {
    let rows: Int
    let columns: Int
    let firstRowTop: Double
    let rowPitch: Double
    let iconHeight: Double
    let labelHeight: Double
    let dockTop: Double
}

enum SheetKind: String {
    case lock
    case home
}

struct CalibrationTarget {
    let fileStem: String
    let deviceLabel: String
    let width: Int
    let height: Int
    let grid: GridMetrics
    let kind: SheetKind
    let hasCenterHinge: Bool
}

let surfaceGap = 0.006
let largeIconScale = 1.22

let standardGrid = GridMetrics(
    rows: 6, columns: 4,
    firstRowTop: 0.082, rowPitch: 0.118, iconHeight: 0.073, labelHeight: 0.019, dockTop: 0.885
)
let proMaxGrid = GridMetrics(
    rows: 6, columns: 4,
    firstRowTop: 0.080, rowPitch: 0.116, iconHeight: 0.070, labelHeight: 0.018, dockTop: 0.888
)
let duoOuterGrid = GridMetrics(
    rows: 5, columns: 4,
    firstRowTop: 0.090, rowPitch: 0.140, iconHeight: 0.090, labelHeight: 0.022, dockTop: 0.870
)
let duoInnerGrid = GridMetrics(
    rows: 4, columns: 6,
    firstRowTop: 0.120, rowPitch: 0.175, iconHeight: 0.102, labelHeight: 0.025, dockTop: 0.858
)

let targets: [CalibrationTarget] = [
    CalibrationTarget(
        fileStem: "iphone-15-pro-max_1290x2796_lock",
        deviceLabel: "iPhone 15 Pro Max · Lock Screen",
        width: 1290, height: 2796, grid: proMaxGrid, kind: .lock, hasCenterHinge: false
    ),
    CalibrationTarget(
        fileStem: "iphone-15-pro-max_1290x2796_home",
        deviceLabel: "iPhone 15 Pro Max · Home Screen",
        width: 1290, height: 2796, grid: proMaxGrid, kind: .home, hasCenterHinge: false
    ),
    CalibrationTarget(
        fileStem: "iphone-6.1_1179x2556_lock",
        deviceLabel: "iPhone 6.1\" · Lock Screen",
        width: 1179, height: 2556, grid: standardGrid, kind: .lock, hasCenterHinge: false
    ),
    CalibrationTarget(
        fileStem: "iphone-6.1_1179x2556_home",
        deviceLabel: "iPhone 6.1\" · Home Screen",
        width: 1179, height: 2556, grid: standardGrid, kind: .home, hasCenterHinge: false
    ),
    CalibrationTarget(
        fileStem: "iphone-6.9_1320x2868_lock",
        deviceLabel: "iPhone 6.9\" · Lock Screen",
        width: 1320, height: 2868, grid: proMaxGrid, kind: .lock, hasCenterHinge: false
    ),
    CalibrationTarget(
        fileStem: "iphone-6.9_1320x2868_home",
        deviceLabel: "iPhone 6.9\" · Home Screen",
        width: 1320, height: 2868, grid: proMaxGrid, kind: .home, hasCenterHinge: false
    ),
    CalibrationTarget(
        fileStem: "iphone-duo-outer_1398x2034_lock",
        deviceLabel: "iPhone Duo Outer · Lock Screen",
        width: 1398, height: 2034, grid: duoOuterGrid, kind: .lock, hasCenterHinge: false
    ),
    CalibrationTarget(
        fileStem: "iphone-duo-outer_1398x2034_home",
        deviceLabel: "iPhone Duo Outer · Home Screen",
        width: 1398, height: 2034, grid: duoOuterGrid, kind: .home, hasCenterHinge: false
    ),
    CalibrationTarget(
        fileStem: "iphone-duo-inner_2853x2007_home",
        deviceLabel: "iPhone Duo Unfolded · Inside Home",
        width: 2853, height: 2007, grid: duoInnerGrid, kind: .home, hasCenterHinge: true
    ),
]

func rgba(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> CGColor {
    CGColor(colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!, components: [r, g, b, a])!
}

/// Converts normalized top-down Y (0 = top, 1 = bottom) to CoreGraphics Y (0 = bottom, H = top).
func cgY(_ normY: Double, height: CGFloat) -> CGFloat {
    height * CGFloat(1.0 - normY)
}

func drawText(
    _ string: String,
    in ctx: CGContext,
    at point: CGPoint,
    fontSize: CGFloat,
    color: CGColor,
    bold: Bool = false,
    centered: Bool = false,
    badgeColor: CGColor? = nil
) {
    let fontName: CFString = bold ? "Menlo-Bold" as CFString : "Menlo-Regular" as CFString
    let font = CTFontCreateWithName(fontName, fontSize, nil)
    let attrs: [CFString: Any] = [
        kCTFontAttributeName: font,
        kCTForegroundColorAttributeName: color,
    ]
    let attrString = CFAttributedStringCreate(kCFAllocatorDefault, string as CFString, attrs as CFDictionary)!
    let line = CTLineCreateWithAttributedString(attrString)
    let bounds = CTLineGetBoundsWithOptions(line, .useOpticalBounds)

    var drawX = point.x
    var drawY = point.y
    if centered {
        drawX -= bounds.width * 0.5
        drawY -= bounds.height * 0.35
    }

    if let badgeColor {
        let padX: CGFloat = fontSize * 0.45
        let padY: CGFloat = fontSize * 0.25
        let rect = CGRect(
            x: drawX - padX,
            y: drawY - padY + bounds.minY,
            width: bounds.width + padX * 2,
            height: bounds.height + padY * 2
        )
        ctx.saveGState()
        ctx.setFillColor(badgeColor)
        ctx.addPath(CGPath(roundedRect: rect, cornerWidth: 8, cornerHeight: 8, transform: nil))
        ctx.fillPath()
        ctx.restoreGState()
    }

    ctx.saveGState()
    ctx.textMatrix = .identity
    ctx.textPosition = CGPoint(x: drawX, y: drawY)
    CTLineDraw(line, ctx)
    ctx.restoreGState()
}

func drawBaseGrid(in ctx: CGContext, target: CalibrationTarget) {
    let w = CGFloat(target.width)
    let h = CGFloat(target.height)

    // High-contrast blueprint background so white iOS clock/icons stand out in Apple Store photos
    ctx.setFillColor(rgba(0.07, 0.08, 0.11, 1))
    ctx.fill(CGRect(x: 0, y: 0, width: w, height: h))

    // 1% ruler ticks along all 4 borders
    ctx.setStrokeColor(rgba(0.36, 0.90, 1.0, 0.35))
    ctx.setLineWidth(1.5)
    for step in 1..<100 {
        let frac = Double(step) / 100.0
        let tickLen: CGFloat = step.isMultiple(of: 10) ? 32 : (step.isMultiple(of: 5) ? 20 : 10)
        let x = w * CGFloat(frac)
        let y = cgY(frac, height: h)
        ctx.move(to: CGPoint(x: x, y: h))
        ctx.addLine(to: CGPoint(x: x, y: h - tickLen))
        ctx.move(to: CGPoint(x: x, y: 0))
        ctx.addLine(to: CGPoint(x: x, y: tickLen))
        ctx.move(to: CGPoint(x: 0, y: y))
        ctx.addLine(to: CGPoint(x: tickLen, y: y))
        ctx.move(to: CGPoint(x: w, y: y))
        ctx.addLine(to: CGPoint(x: w - tickLen, y: y))
    }
    ctx.strokePath()

    // 5% minor gridlines
    ctx.setStrokeColor(rgba(0.36, 0.90, 1.0, 0.15))
    ctx.setLineWidth(1.5)
    for step in stride(from: 5, through: 95, by: 5) where !step.isMultiple(of: 10) {
        let frac = Double(step) / 100.0
        let x = w * CGFloat(frac)
        let y = cgY(frac, height: h)
        ctx.move(to: CGPoint(x: x, y: 0))
        ctx.addLine(to: CGPoint(x: x, y: h))
        ctx.move(to: CGPoint(x: 0, y: y))
        ctx.addLine(to: CGPoint(x: w, y: y))
    }
    ctx.strokePath()

    // 10% major gridlines + coordinate labels
    let labelSize = max(min(w, h) * 0.017, 22)
    for step in stride(from: 10, through: 90, by: 10) {
        let frac = Double(step) / 100.0
        let isMid = step == 50
        ctx.setStrokeColor(isMid ? rgba(1.0, 0.24, 0.67, 0.72) : rgba(0.36, 0.90, 1.0, 0.48))
        ctx.setLineWidth(isMid ? 3.5 : 2.2)

        let x = w * CGFloat(frac)
        let y = cgY(frac, height: h)
        ctx.move(to: CGPoint(x: x, y: 0))
        ctx.addLine(to: CGPoint(x: x, y: h))
        ctx.move(to: CGPoint(x: 0, y: y))
        ctx.addLine(to: CGPoint(x: w, y: y))
        ctx.strokePath()

        let py = Int(round(Double(target.height) * frac))
        let px = Int(round(Double(target.width) * frac))
        drawText(
            "\(step)% (\(py)px)",
            in: ctx,
            at: CGPoint(x: 42, y: y + 8),
            fontSize: labelSize,
            color: rgba(0.65, 0.95, 1.0),
            bold: isMid,
            badgeColor: rgba(0.05, 0.06, 0.09, 0.82)
        )
        drawText(
            "\(step)% (\(px))",
            in: ctx,
            at: CGPoint(x: x, y: h - 56),
            fontSize: labelSize * 0.85,
            color: rgba(0.65, 0.95, 1.0),
            bold: isMid,
            centered: true,
            badgeColor: rgba(0.05, 0.06, 0.09, 0.82)
        )
    }

    // Perimeter 2px safe border
    ctx.setStrokeColor(rgba(1, 1, 1, 0.35))
    ctx.setLineWidth(4)
    ctx.stroke(CGRect(x: 2, y: 2, width: w - 4, height: h - 4))
}

func drawLockScreenGuides(in ctx: CGContext, target: CalibrationTarget) {
    let w = CGFloat(target.width)
    let h = CGFloat(target.height)
    let aspect = Double(target.width) / Double(target.height)
    let isCompactCover = aspect > 0.56

    // Dynamic Island cutout box
    let islandW = min(w * 0.285, h * 0.145)
    let islandH = h * 0.031
    let islandTopY = cgY(0.017, height: h)
    let islandRect = CGRect(x: (w - islandW) * 0.5, y: islandTopY - islandH, width: islandW, height: islandH)
    ctx.setFillColor(rgba(0, 0, 0, 0.85))
    ctx.setStrokeColor(rgba(1, 1, 1, 0.65))
    ctx.setLineWidth(3)
    let islandPath = CGPath(roundedRect: islandRect, cornerWidth: islandH * 0.5, cornerHeight: islandH * 0.5, transform: nil)
    ctx.addPath(islandPath)
    ctx.drawPath(using: .fillStroke)
    drawText(
        "DYNAMIC ISLAND",
        in: ctx,
        at: CGPoint(x: w * 0.5, y: islandRect.minY - 26),
        fontSize: 22,
        color: rgba(1, 1, 1, 0.9),
        bold: true,
        centered: true,
        badgeColor: rgba(0, 0, 0, 0.72)
    )

    // Clock Safe Zone band
    let clockTopNorm = 0.068
    let clockBottomNorm = isCompactCover ? 0.278 : 0.263
    let clockRect = CGRect(
        x: w * 0.08,
        y: cgY(clockBottomNorm, height: h),
        width: w * 0.84,
        height: h * CGFloat(clockBottomNorm - clockTopNorm)
    )
    ctx.saveGState()
    ctx.setFillColor(rgba(0.95, 0.82, 0.48, 0.16))
    ctx.setStrokeColor(rgba(0.95, 0.82, 0.48, 0.92))
    ctx.setLineWidth(3.5)
    ctx.setLineDash(phase: 0, lengths: [16, 10])
    ctx.addRect(clockRect)
    ctx.drawPath(using: .fillStroke)
    ctx.restoreGState()
    drawText(
        String(format: "CLOCK SAFE ZONE (%.1f%% - %.1f%%)", clockTopNorm * 100, clockBottomNorm * 100),
        in: ctx,
        at: CGPoint(x: w * 0.5, y: clockRect.midY),
        fontSize: 28,
        color: rgba(0.08, 0.07, 0.05),
        bold: true,
        centered: true,
        badgeColor: rgba(0.95, 0.82, 0.48, 0.95)
    )

    // Bottom Flashlight & Camera quick controls
    let controlD = min(w * 0.125, h * 0.062)
    let controlCenterY = cgY(0.918, height: h)
    let leftX = w * 0.11 + controlD * 0.5
    let rightX = w - leftX
    for (cx, label) in [(leftX, "FLASHLIGHT"), (rightX, "CAMERA")] {
        let rect = CGRect(x: cx - controlD * 0.5, y: controlCenterY - controlD * 0.5, width: controlD, height: controlD)
        ctx.setFillColor(rgba(1.0, 0.54, 0.50, 0.22))
        ctx.setStrokeColor(rgba(1.0, 0.54, 0.50, 0.9))
        ctx.setLineWidth(3)
        ctx.addEllipse(in: rect)
        ctx.drawPath(using: .fillStroke)
        drawText(
            label,
            in: ctx,
            at: CGPoint(x: cx, y: rect.maxY + 26),
            fontSize: 20,
            color: rgba(1.0, 0.72, 0.68),
            bold: true,
            centered: true,
            badgeColor: rgba(0.05, 0.06, 0.09, 0.85)
        )
    }
}

func drawHomeScreenGuides(in ctx: CGContext, target: CalibrationTarget) {
    let w = CGFloat(target.width)
    let h = CGFloat(target.height)
    let grid = target.grid
    let sidePad = w * 0.075
    let usableW = w - sidePad * 2
    let colPitch = usableW / CGFloat(grid.columns)
    let iconH = h * CGFloat(grid.iconHeight)

    // Icon boxes & Standard/Large shelf lines for every row
    for row in 0..<grid.rows {
        let rowTopNorm = grid.firstRowTop + Double(row) * grid.rowPitch
        let stdShelfNorm = rowTopNorm + grid.iconHeight + grid.labelHeight + surfaceGap
        let largeShelfNorm = rowTopNorm + grid.iconHeight * largeIconScale + surfaceGap

        // Faint icon grid slots
        ctx.setStrokeColor(rgba(1, 1, 1, 0.28))
        ctx.setLineWidth(2)
        for col in 0..<grid.columns {
            let cx = sidePad + colPitch * (CGFloat(col) + 0.5)
            let boxTopY = cgY(rowTopNorm, height: h)
            let rect = CGRect(x: cx - iconH * 0.5, y: boxTopY - iconH, width: iconH, height: iconH)
            ctx.addPath(CGPath(roundedRect: rect, cornerWidth: iconH * 0.23, cornerHeight: iconH * 0.23, transform: nil))
        }
        ctx.strokePath()

        // Standard icon shelf surface line (solid bright cyan)
        let stdY = cgY(stdShelfNorm, height: h)
        ctx.setStrokeColor(rgba(0.32, 0.94, 1.0, 0.95))
        ctx.setLineWidth(4)
        ctx.move(to: CGPoint(x: sidePad * 0.7, y: stdY))
        ctx.addLine(to: CGPoint(x: w - sidePad * 0.7, y: stdY))
        ctx.strokePath()
        drawText(
            String(format: "STD R%d %.1f%% (%dpx)", row + 1, stdShelfNorm * 100, Int(round(Double(target.height) * stdShelfNorm))),
            in: ctx,
            at: CGPoint(x: w - 340, y: stdY + 12),
            fontSize: 22,
            color: rgba(0.05, 0.06, 0.09),
            bold: true,
            badgeColor: rgba(0.32, 0.94, 1.0, 0.95)
        )

        // Large icon shelf surface line (dashed amber gold)
        let largeY = cgY(largeShelfNorm, height: h)
        ctx.saveGState()
        ctx.setStrokeColor(rgba(0.96, 0.82, 0.45, 0.95))
        ctx.setLineWidth(3.5)
        ctx.setLineDash(phase: 0, lengths: [18, 10])
        ctx.move(to: CGPoint(x: sidePad * 0.7, y: largeY))
        ctx.addLine(to: CGPoint(x: w - sidePad * 0.7, y: largeY))
        ctx.strokePath()
        ctx.restoreGState()
        drawText(
            String(format: "LRG R%d %.1f%%", row + 1, largeShelfNorm * 100),
            in: ctx,
            at: CGPoint(x: sidePad + 14, y: largeY - 30),
            fontSize: 20,
            color: rgba(0.08, 0.07, 0.05),
            bold: true,
            badgeColor: rgba(0.96, 0.82, 0.45, 0.92)
        )
    }

    // Dock top surface line (magenta)
    let dockY = cgY(grid.dockTop, height: h)
    ctx.setStrokeColor(rgba(1.0, 0.24, 0.67, 0.95))
    ctx.setLineWidth(5)
    ctx.move(to: CGPoint(x: w * 0.04, y: dockY))
    ctx.addLine(to: CGPoint(x: w * 0.96, y: dockY))
    ctx.strokePath()
    drawText(
        String(format: "DOCK TOP %.1f%% (%dpx)", grid.dockTop * 100, Int(round(Double(target.height) * grid.dockTop))),
        in: ctx,
        at: CGPoint(x: w * 0.5, y: dockY + 18),
        fontSize: 26,
        color: rgba(1, 1, 1),
        bold: true,
        centered: true,
        badgeColor: rgba(1.0, 0.24, 0.67, 0.95)
    )

    if target.hasCenterHinge {
        ctx.saveGState()
        ctx.setStrokeColor(rgba(1.0, 0.24, 0.67, 0.95))
        ctx.setLineWidth(5)
        ctx.setLineDash(phase: 0, lengths: [22, 14])
        ctx.move(to: CGPoint(x: w * 0.5, y: 0))
        ctx.addLine(to: CGPoint(x: w * 0.5, y: h))
        ctx.strokePath()
        ctx.restoreGState()
        drawText(
            "HINGE CREASE 50% (\(target.width / 2)px)",
            in: ctx,
            at: CGPoint(x: w * 0.5, y: h * 0.5),
            fontSize: 28,
            color: rgba(1, 1, 1),
            bold: true,
            centered: true,
            badgeColor: rgba(1.0, 0.24, 0.67, 0.92)
        )
    }
}

func drawPlaque(in ctx: CGContext, target: CalibrationTarget) {
    let w = CGFloat(target.width)
    let h = CGFloat(target.height)
    let plaqueW = min(w * 0.82, 1080)
    let plaqueH: CGFloat = 190
    let plaqueY = target.kind == .lock ? h * 0.44 : h * 0.025
    let rect = CGRect(x: (w - plaqueW) * 0.5, y: plaqueY, width: plaqueW, height: plaqueH)

    ctx.setFillColor(rgba(0.05, 0.06, 0.09, 0.88))
    ctx.setStrokeColor(rgba(0.36, 0.90, 1.0, 0.72))
    ctx.setLineWidth(3)
    let path = CGPath(roundedRect: rect, cornerWidth: 24, cornerHeight: 24, transform: nil)
    ctx.addPath(path)
    ctx.drawPath(using: .fillStroke)

    let ratio = String(format: "%.3f:1", Double(target.width) / Double(target.height))
    drawText(
        "DUOSHELF CALIBRATION GRID · \(target.deviceLabel)",
        in: ctx,
        at: CGPoint(x: rect.midX, y: rect.maxY - 46),
        fontSize: 24,
        color: rgba(1, 1, 1),
        bold: true,
        centered: true
    )
    drawText(
        "\(target.width) × \(target.height) px  |  Aspect \(ratio)  |  Grid \(target.grid.rows)R × \(target.grid.columns)C",
        in: ctx,
        at: CGPoint(x: rect.midX, y: rect.midY),
        fontSize: 22,
        color: rgba(0.65, 0.95, 1.0),
        centered: true
    )
    let legend = target.kind == .lock
        ? "Cyan = 10% Grid  |  Gold = Clock Safe Zone  |  Coral = Lock Controls"
        : "Cyan = Standard Shelf  |  Gold Dash = Large Shelf  |  Magenta = Dock"
    drawText(
        legend,
        in: ctx,
        at: CGPoint(x: rect.midX, y: rect.minY + 38),
        fontSize: 19,
        color: rgba(0.85, 0.88, 0.92),
        centered: true
    )
}

func renderTarget(_ target: CalibrationTarget, to directory: URL) throws {
    let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
    guard let ctx = CGContext(
        data: nil,
        width: target.width,
        height: target.height,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else {
        throw NSError(domain: "CalibrationGrid", code: 1, userInfo: [NSLocalizedDescriptionKey: "CGContext failed"])
    }

    drawBaseGrid(in: ctx, target: target)
    switch target.kind {
    case .lock: drawLockScreenGuides(in: ctx, target: target)
    case .home: drawHomeScreenGuides(in: ctx, target: target)
    }
    drawPlaque(in: ctx, target: target)

    guard let image = ctx.makeImage() else {
        throw NSError(domain: "CalibrationGrid", code: 2, userInfo: [NSLocalizedDescriptionKey: "makeImage failed"])
    }

    let outURL = directory.appendingPathComponent("\(target.fileStem).png")
    guard let dest = CGImageDestinationCreateWithURL(outURL as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        throw NSError(domain: "CalibrationGrid", code: 3, userInfo: [NSLocalizedDescriptionKey: "CGImageDestination failed"])
    }
    CGImageDestinationAddImage(dest, image, nil)
    guard CGImageDestinationFinalize(dest) else {
        throw NSError(domain: "CalibrationGrid", code: 4, userInfo: [NSLocalizedDescriptionKey: "Finalize PNG failed"])
    }
    print("✔ \(outURL.lastPathComponent) (\(target.width)×\(target.height))")
}

// MARK: - CLI Entry Point

let args = Array(CommandLine.arguments.dropFirst())
if args.contains("-h") || args.contains("--help") {
    print("Usage: swift tools/generate_calibration_grids.swift [output-dir]")
    exit(0)
}

let outputPath = args.first ?? "./calibration_grids"
let outputDir = URL(fileURLWithPath: outputPath, isDirectory: true)
try FileManager.default.createDirectory(at: outputDir, withIntermediateDirectories: true)

for target in targets {
    try renderTarget(target, to: outputDir)
}
print("Generated \(targets.count) calibration grids in \(outputDir.path)")
