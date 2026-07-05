//
//  WeatherType.swift
//  PixelCast
//
//  Created by Petar Vidakovic on 2026-07-05.
//

// why: Our simplified weather taxonomy — 6 core types that map cleanly to scenes
// why: Future cases (heavyRain, sleet) currently resolve to closest existing type
enum WeatherType: Hashable, CaseIterable {
    case clear
    case partlyCloudy
    case rain
    case snow
    case storm
    case fog

    // Future cases (not yet implemented in scenes)
    case heavyRain  // why: maps to rain behavior for now
    case sleet      // why: maps to snow behavior for now
}
