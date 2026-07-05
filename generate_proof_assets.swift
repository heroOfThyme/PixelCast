#!/usr/bin/env swift

import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

// why: Simple helper to create solid-color PNG images for proof-of-concept testing
func createSolidColorImage(width: Int, height: Int, red: CGFloat, green: CGFloat, blue: CGFloat) -> CGImage? {
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)

    guard let context = CGContext(
        data: nil,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: width * 4,
        space: colorSpace,
        bitmapInfo: bitmapInfo.rawValue
    ) else {
        return nil
    }

    context.setFillColor(red: red, green: green, blue: blue, alpha: 1.0)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))

    return context.makeImage()
}

// why: Create a simple blob shape for the frog - just a rough circle with slight variation
func createFrogImage(width: Int, height: Int, withDot: Bool) -> CGImage? {
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)

    guard let context = CGContext(
        data: nil,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: width * 4,
        space: colorSpace,
        bitmapInfo: bitmapInfo.rawValue
    ) else {
        return nil
    }

    // why: Core Graphics uses bottom-left origin; flip to top-left for correct rendering
    context.translateBy(x: 0, y: CGFloat(height))
    context.scaleBy(x: 1.0, y: -1.0)

    // Clear background
    context.clear(CGRect(x: 0, y: 0, width: width, height: height))

    // Draw green blob (body)
    context.setFillColor(red: 0.3, green: 0.7, blue: 0.3, alpha: 1.0)
    context.fillEllipse(in: CGRect(x: 4, y: 8, width: 24, height: 20))

    // Draw eyes (two small circles)
    context.setFillColor(red: 0.1, green: 0.5, blue: 0.1, alpha: 1.0)
    context.fillEllipse(in: CGRect(x: 10, y: 10, width: 4, height: 4))
    context.fillEllipse(in: CGRect(x: 18, y: 10, width: 4, height: 4))

    // Frame 1 has a white dot on the body (to show animation difference)
    if withDot {
        context.setFillColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0)
        context.fillEllipse(in: CGRect(x: 15, y: 20, width: 2, height: 2))
    }

    return context.makeImage()
}

func savePNG(image: CGImage, to path: String) -> Bool {
    let url = URL(fileURLWithPath: path)
    guard let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        return false
    }

    CGImageDestinationAddImage(destination, image, nil)
    return CGImageDestinationFinalize(destination)
}

// Create output directory
let assetsPath = "PixelCast/Assets.xcassets"
let proofAssets = [
    ("proof_sky.imageset", 160, 346, 0.68, 0.85, 0.90),      // Pastel blue
    ("proof_pond.imageset", 160, 80, 0.5, 0.8, 0.75)          // Pastel teal
]

// Create sky and pond images
for (imagesetName, width, height, r, g, b) in proofAssets {
    let imagesetDir = "\(assetsPath)/\(imagesetName)"
    try? FileManager.default.createDirectory(atPath: imagesetDir, withIntermediateDirectories: true)

    if let image = createSolidColorImage(width: width, height: height, red: r, green: g, blue: b) {
        let imagePath = "\(imagesetDir)/\(imagesetName.replacingOccurrences(of: ".imageset", with: ".png"))"
        if savePNG(image: image, to: imagePath) {
            print("✓ Created \(imagePath)")
        }
    }

    // Create Contents.json
    let contentsJSON = """
    {
      "images" : [
        {
          "filename" : "\(imagesetName.replacingOccurrences(of: ".imageset", with: ".png"))",
          "idiom" : "universal"
        }
      ],
      "info" : {
        "author" : "xcode",
        "version" : 1
      }
    }
    """
    try? contentsJSON.write(toFile: "\(imagesetDir)/Contents.json", atomically: true, encoding: .utf8)
}

// Create frog images
let frogAssets = [
    ("proof_frog_00.imageset", false),
    ("proof_frog_01.imageset", true)
]

for (imagesetName, withDot) in frogAssets {
    let imagesetDir = "\(assetsPath)/\(imagesetName)"
    try? FileManager.default.createDirectory(atPath: imagesetDir, withIntermediateDirectories: true)

    if let image = createFrogImage(width: 32, height: 32, withDot: withDot) {
        let imagePath = "\(imagesetDir)/\(imagesetName.replacingOccurrences(of: ".imageset", with: ".png"))"
        if savePNG(image: image, to: imagePath) {
            print("✓ Created \(imagePath)")
        }
    }

    // Create Contents.json
    let contentsJSON = """
    {
      "images" : [
        {
          "filename" : "\(imagesetName.replacingOccurrences(of: ".imageset", with: ".png"))",
          "idiom" : "universal"
        }
      ],
      "info" : {
        "author" : "xcode",
        "version" : 1
      }
    }
    """
    try? contentsJSON.write(toFile: "\(imagesetDir)/Contents.json", atomically: true, encoding: .utf8)
}

print("\n✓ All proof assets generated successfully!")
