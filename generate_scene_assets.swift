#!/usr/bin/env swift

import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

// MARK: - Asset Generation Helpers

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

    // why: Core Graphics uses bottom-left origin; flip to top-left
    context.translateBy(x: 0, y: CGFloat(height))
    context.scaleBy(x: 1.0, y: -1.0)

    context.setFillColor(red: red, green: green, blue: blue, alpha: 1.0)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))

    return context.makeImage()
}

func createFrogImage(width: Int, height: Int, dotOffset: Int) -> CGImage? {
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

    context.translateBy(x: 0, y: CGFloat(height))
    context.scaleBy(x: 1.0, y: -1.0)
    context.clear(CGRect(x: 0, y: 0, width: width, height: height))

    // Green blob body
    context.setFillColor(red: 0.54, green: 0.69, blue: 0.38, alpha: 1.0)  // frogGreen
    context.fillEllipse(in: CGRect(x: 4, y: 8, width: 24, height: 20))

    // Eyes
    context.setFillColor(red: 0.34, green: 0.48, blue: 0.47, alpha: 1.0)  // frogDark
    context.fillEllipse(in: CGRect(x: 10, y: 10, width: 4, height: 4))
    context.fillEllipse(in: CGRect(x: 18, y: 10, width: 4, height: 4))

    // Animated white dot (varies per frame)
    context.setFillColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0)
    context.fillEllipse(in: CGRect(x: 15 + dotOffset, y: 20, width: 2, height: 2))

    return context.makeImage()
}

func createRainOverlay(width: Int, height: Int, offset: Int) -> CGImage? {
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

    context.translateBy(x: 0, y: CGFloat(height))
    context.scaleBy(x: 1.0, y: -1.0)
    context.clear(CGRect(x: 0, y: 0, width: width, height: height))

    // Simple rain streaks (blue vertical lines)
    context.setFillColor(red: 0.29, green: 0.50, blue: 0.79, alpha: 0.6)  // rainBlue with alpha
    for i in stride(from: offset, to: width, by: 16) {
        context.fill(CGRect(x: i, y: 0, width: 1, height: height))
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

func createAsset(name: String, width: Int, height: Int, generator: () -> CGImage?) {
    let assetsPath = "PixelCast/Assets.xcassets"
    let imagesetName = "\(name).imageset"
    let imagesetDir = "\(assetsPath)/\(imagesetName)"

    try? FileManager.default.createDirectory(atPath: imagesetDir, withIntermediateDirectories: true)

    if let image = generator() {
        let imagePath = "\(imagesetDir)/\(name).png"
        if savePNG(image: image, to: imagePath) {
            print("✓ Created \(imagePath)")
        }
    }

    let contentsJSON = """
    {
      "images" : [
        {
          "filename" : "\(name).png",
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

// MARK: - Scene Asset Generation

// CC-29 palette colors (RGB 0-1 range)
let skyColors: [String: (Double, Double, Double)] = [
    "clear_day": (0.41, 0.76, 0.83),      // skyDay (68c2d3)
    "clear_night": (0.13, 0.13, 0.14),    // skyNight (212123)
    "partlycloudy_day": (0.41, 0.76, 0.83),  // skyDay
    "partlycloudy_night": (0.13, 0.13, 0.14), // skyNight
    "rain_day": (0.52, 0.52, 0.57),       // Grey-blue
    "rain_night": (0.27, 0.27, 0.31),     // Dark grey
    "snow_day": (0.72, 0.71, 0.73),       // Light grey
    "snow_night": (0.27, 0.27, 0.31),     // Dark grey
    "storm_day": (0.27, 0.27, 0.31),      // skyStorm (45444f)
    "storm_night": (0.13, 0.13, 0.14),    // Near black
    "fog_day": (0.52, 0.52, 0.57),        // skyFog (868188)
    "fog_night": (0.27, 0.27, 0.31)       // Dark grey
]

let pondColor = (0.31, 0.35, 0.29)  // pondTeal (4e584a)

// Generate all scene assets
let scenes = [
    ("clear", "day"), ("clear", "night"),
    ("partlycloudy", "day"), ("partlycloudy", "night"),
    ("rain", "day"), ("rain", "night"),
    ("snow", "day"), ("snow", "night"),
    ("storm", "day"), ("storm", "night"),
    ("fog", "day"), ("fog", "night")
]

print("Generating scene assets with real naming convention...")

for (weather, time) in scenes {
    let prefix = "scene_\(weather)_\(time)"
    let skyKey = "\(weather)_\(time)"

    // Sky (static, 160×346)
    if let skyColor = skyColors[skyKey] {
        createAsset(name: "\(prefix)_sky_00", width: 160, height: 346) {
            createSolidColorImage(width: 160, height: 346, red: skyColor.0, green: skyColor.1, blue: skyColor.2)
        }
    }

    // Celestial (static placeholder - transparent/clear)
    createAsset(name: "\(prefix)_celestial_00", width: 160, height: 346) {
        createSolidColorImage(width: 160, height: 346, red: 0, green: 0, blue: 0)
    }

    // Far clouds (static or 2-frame)
    let cloudFrames = weather == "partlycloudy" ? 2 : 1
    for frame in 0..<cloudFrames {
        createAsset(name: String(format: "%@_farclouds_%02d", prefix, frame), width: 160, height: 346) {
            createSolidColorImage(width: 160, height: 346, red: 0, green: 0, blue: 0)
        }
    }

    // Midground (static placeholder - clear)
    createAsset(name: "\(prefix)_midground_00", width: 160, height: 346) {
        createSolidColorImage(width: 160, height: 346, red: 0, green: 0, blue: 0)
    }

    // Pond surface (2 frames, 160×80)
    for frame in 0..<2 {
        let brightness = frame == 0 ? 1.0 : 0.95
        createAsset(name: String(format: "%@_pondsurface_%02d", prefix, frame), width: 160, height: 80) {
            createSolidColorImage(width: 160, height: 80,
                                red: pondColor.0 * brightness,
                                green: pondColor.1 * brightness,
                                blue: pondColor.2 * brightness)
        }
    }

    // Lilypad + Frog (4 frames, 32×32)
    for frame in 0..<4 {
        createAsset(name: String(format: "%@_lilypadfrog_%02d", prefix, frame), width: 32, height: 32) {
            createFrogImage(width: 32, height: 32, dotOffset: frame)
        }
    }

    // Weather overlay (2 frames or static)
    let overlayFrames = (weather == "rain" || weather == "snow" || weather == "storm" || weather == "fog") ? 2 : 1
    for frame in 0..<overlayFrames {
        createAsset(name: String(format: "%@_weatheroverlay_%02d", prefix, frame), width: 160, height: 346) {
            if weather == "rain" || weather == "storm" {
                return createRainOverlay(width: 160, height: 346, offset: frame * 8)
            } else {
                // Clear for now (snow/fog placeholders)
                return createSolidColorImage(width: 160, height: 346, red: 0, green: 0, blue: 0)
            }
        }
    }
}

print("\n✓ All scene assets generated successfully!")
print("Total scenes: \(scenes.count)")
print("Naming convention: scene_{weather}_{time}_{layer}_{frame}")
