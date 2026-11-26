// Cuts out the foreground object of each input image with Apple Vision and
// writes a transparent, square-padded PNG.
//
// Usage: swift cutout.swift <output-dir> <size> <name>=<input-path> ...
import AppKit
import CoreImage
import Foundation
import Vision

let args = CommandLine.arguments.dropFirst()
guard args.count >= 3, let size = Int(args[args.index(after: args.startIndex)]) else {
    print("usage: cutout.swift <out-dir> <size> name=path ...")
    exit(1)
}
let outDir = URL(fileURLWithPath: args.first!, isDirectory: true)
try? FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)
let context = CIContext()
let paddingRatio = 0.08

for pair in args.dropFirst(2) {
    let parts = pair.split(separator: "=", maxSplits: 1).map(String.init)
    guard parts.count == 2 else { continue }
    let (name, path) = (parts[0], parts[1])
    guard let input = CIImage(contentsOf: URL(fileURLWithPath: path)) else {
        print("✘ \(name): cannot read"); continue
    }
    let handler = VNImageRequestHandler(ciImage: input)
    let request = VNGenerateForegroundInstanceMaskRequest()
    do {
        try handler.perform([request])
        guard let result = request.results?.first else { print("✘ \(name): no foreground"); continue }
        let buffer = try result.generateMaskedImage(
            ofInstances: result.allInstances, from: handler, croppedToInstancesExtent: true
        )
        let cut = CIImage(cvPixelBuffer: buffer)
        // Pad to a square canvas with a small transparent margin, then scale.
        let side = max(cut.extent.width, cut.extent.height) * (1 + paddingRatio * 2)
        let dx = (side - cut.extent.width) / 2 - cut.extent.minX
        let dy = (side - cut.extent.height) / 2 - cut.extent.minY
        let squared = cut.transformed(by: CGAffineTransform(translationX: dx, y: dy))
            .cropped(to: CGRect(x: 0, y: 0, width: side, height: side))
        let scale = CGFloat(size) / side
        let scaled = squared.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
        let rect = CGRect(x: 0, y: 0, width: size, height: size)
        guard let cg = context.createCGImage(scaled, from: rect, format: .RGBA8, colorSpace: CGColorSpace(name: CGColorSpace.sRGB)) else {
            print("✘ \(name): render failed"); continue
        }
        let rep = NSBitmapImageRep(cgImage: cg)
        let data = rep.representation(using: .png, properties: [:])
        try data?.write(to: outDir.appendingPathComponent("\(name).png"))
        print("✔ \(name) instances=\(result.allInstances.count)")
    } catch {
        print("✘ \(name): \(error.localizedDescription)")
    }
}
