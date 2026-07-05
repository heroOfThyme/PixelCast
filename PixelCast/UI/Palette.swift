//
//  Palette.swift
//  PixelCast
//
//  Created by Petar Vidakovic on 2026-07-05.
//

import SwiftUI

// why: CC-29 palette — single source of truth for all colors in the app
// why: Prevents color clashes and ensures cohesive pixel art aesthetic
// Source: https://lospec.com/palette-list/cc-29
enum Palette {
    // MARK: - Semantically Named Colors

    // Sky colors
    static let skyDay = Color(hex: "68c2d3")           // Bright cyan
    static let skyNight = Color(hex: "212123")         // Near black
    static let skyStorm = Color(hex: "45444f")         // Dark grey
    static let skyFog = Color(hex: "868188")           // Medium grey

    // Water/pond colors
    static let pondTeal = Color(hex: "4e584a")         // Dark teal-grey
    static let pondLight = Color(hex: "a2dcc7")        // Light mint

    // Frog colors
    static let frogGreen = Color(hex: "8ab060")        // Vibrant green
    static let frogDark = Color(hex: "567b79")         // Dark green-grey

    // Nature/foliage
    static let grassGreen = Color(hex: "c2d368")       // Yellow-green
    static let foliageDark = Color(hex: "7b7243")      // Olive

    // Celestial
    static let sunYellow = Color(hex: "ede19e")        // Pale yellow
    static let moonWhite = Color(hex: "f2f0e5")        // Off-white

    // Weather overlay colors
    static let rainBlue = Color(hex: "4b80ca")         // Blue
    static let snowWhite = Color(hex: "e5ceb4")        // Cream
    static let fogGrey = Color(hex: "b8b5b9")          // Light grey

    // Accent colors
    static let warmBrown = Color(hex: "a77b5b")        // Tan
    static let darkBrown = Color(hex: "80493a")        // Brown
    static let redAccent = Color(hex: "b45252")        // Dusty red
    static let pinkAccent = Color(hex: "cf8acb")       // Pink

    // MARK: - Indexed Colors (CC-29 palette order)

    // why: Colors without obvious semantic names indexed for completeness
    static let cc29_00 = Color(hex: "f2f0e5")  // Off-white (moonWhite)
    static let cc29_01 = Color(hex: "b8b5b9")  // Light grey (fogGrey)
    static let cc29_02 = Color(hex: "868188")  // Medium grey (skyFog)
    static let cc29_03 = Color(hex: "646365")  // Dark grey
    static let cc29_04 = Color(hex: "45444f")  // Darker grey (skyStorm)
    static let cc29_05 = Color(hex: "3a3858")  // Purple-grey
    static let cc29_06 = Color(hex: "212123")  // Near black (skyNight)
    static let cc29_07 = Color(hex: "352b42")  // Dark purple
    static let cc29_08 = Color(hex: "43436a")  // Blue-purple
    static let cc29_09 = Color(hex: "4b80ca")  // Blue (rainBlue)
    static let cc29_10 = Color(hex: "68c2d3")  // Cyan (skyDay)
    static let cc29_11 = Color(hex: "a2dcc7")  // Mint (pondLight)
    static let cc29_12 = Color(hex: "ede19e")  // Pale yellow (sunYellow)
    static let cc29_13 = Color(hex: "d3a068")  // Orange-tan
    static let cc29_14 = Color(hex: "b45252")  // Dusty red (redAccent)
    static let cc29_15 = Color(hex: "6a536e")  // Purple-grey
    static let cc29_16 = Color(hex: "4b4158")  // Dark purple
    static let cc29_17 = Color(hex: "80493a")  // Brown (darkBrown)
    static let cc29_18 = Color(hex: "a77b5b")  // Tan (warmBrown)
    static let cc29_19 = Color(hex: "e5ceb4")  // Cream (snowWhite)
    static let cc29_20 = Color(hex: "c2d368")  // Yellow-green (grassGreen)
    static let cc29_21 = Color(hex: "8ab060")  // Green (frogGreen)
    static let cc29_22 = Color(hex: "567b79")  // Dark green (frogDark)
    static let cc29_23 = Color(hex: "4e584a")  // Dark teal (pondTeal)
    static let cc29_24 = Color(hex: "7b7243")  // Olive (foliageDark)
    static let cc29_25 = Color(hex: "b2b47e")  // Sage
    static let cc29_26 = Color(hex: "edc8c4")  // Light pink
    static let cc29_27 = Color(hex: "cf8acb")  // Pink (pinkAccent)
    static let cc29_28 = Color(hex: "5f556a")  // Purple-grey
}

// why: Helper extension to create Color from hex string
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: Double
        r = Double((int >> 16) & 0xFF) / 255.0
        g = Double((int >> 8) & 0xFF) / 255.0
        b = Double(int & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
