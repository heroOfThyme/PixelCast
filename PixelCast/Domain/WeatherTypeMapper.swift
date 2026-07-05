//
//  WeatherTypeMapper.swift
//  PixelCast
//
//  Created by Petar Vidakovic on 2026-07-05.
//

import WeatherKit

// why: Anti-corruption layer — maps WeatherKit's 30+ conditions to our 6 types
// why: Exhaustive mapping ensures no condition falls through the cracks
extension WeatherType {
    init(from condition: WeatherCondition) {
        switch condition {
        // Clear conditions
        case .clear:
            self = .clear

        // Partly cloudy / mostly clear
        case .mostlyClear, .partlyCloudy, .mostlyCloudy:
            self = .partlyCloudy

        // Cloudy (treat as partly cloudy for scenes)
        case .cloudy:
            self = .partlyCloudy

        // Rain conditions
        // why: drizzle, light rain, and rain all map to rain scene
        case .drizzle, .rain, .heavyRain:
            self = .rain

        // Freezing rain / sleet
        // why: freezing rain treated as rain; sleet uses future case
        case .freezingRain, .freezingDrizzle:
            self = .rain
        case .sleet:
            self = .sleet  // why: future case, currently maps to snow in scenes

        // Snow conditions
        // why: flurries, light snow, snow, and heavy snow all map to snow scene
        case .flurries, .snow, .heavySnow:
            self = .snow
        case .blowingSnow:
            self = .snow

        // Winter mix
        // why: wintry mix combines rain/snow, default to snow for visual impact
        case .wintryMix:
            self = .snow

        // Thunderstorms
        // why: all thunderstorm variants map to storm scene
        case .isolatedThunderstorms, .scatteredThunderstorms, .thunderstorms, .strongStorms:
            self = .storm

        // Fog / haze / smoke
        // why: reduced visibility conditions all map to fog scene
        case .foggy, .haze, .smoky:
            self = .fog

        // Dust / sand
        // why: particulate conditions treated as fog-like
        case .blowingDust, .breezy, .windy:
            self = .fog

        // Tropical / severe
        // why: tropical storm and hurricane map to storm (most dramatic scene)
        case .tropicalStorm, .hurricane:
            self = .storm

        // Tornado
        // why: tornado maps to storm scene
        case .tornado:
            self = .storm

        // Hot / frigid (no precipitation)
        // why: extreme temps without precipitation map to clear or partly cloudy
        case .hot:
            self = .clear
        case .frigid:
            self = .clear

        // Unknown future cases
        // why: default to partly cloudy as safest fallback
        @unknown default:
            self = .partlyCloudy
        }
    }
}
