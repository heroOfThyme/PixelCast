//
//  SceneDescriptor.swift
//  PixelCast
//
//  Created by Petar Vidakovic on 2026-07-05.
//

import Foundation

// why: Single source of truth for scene configuration — computed from (WeatherType, TimePeriod)
// why: Value type (struct) is testable, exhaustive, and prevents scattering scene logic across views
struct SceneDescriptor {
    let sky: LayerConfig
    let celestial: LayerConfig
    let farClouds: LayerConfig
    let midground: LayerConfig
    let pondSurface: LayerConfig
    let lilypadFrog: LayerConfig
    let weatherOverlay: LayerConfig

    // why: Configuration for one animated or static layer
    struct LayerConfig {
        let assetPrefix: String
        let frameCount: Int
        let fps: Double

        // why: Static layers are 1-frame "animations"
        static func staticLayer(_ name: String) -> LayerConfig {
            LayerConfig(assetPrefix: name, frameCount: 1, fps: 1)
        }
    }

    // why: One initializer, one switch — all scene logic in one place
    init(weatherType: WeatherType, timePeriod: TimePeriod) {
        // why: Future cases (dawn, dusk, heavyRain, sleet) map to nearest existing scene
        let normalizedWeather: WeatherType = {
            switch weatherType {
            case .clear: return .clear
            case .partlyCloudy: return .partlyCloudy
            case .rain: return .rain
            case .snow: return .snow
            case .storm: return .storm
            case .fog: return .fog
            case .heavyRain: return .rain
            case .sleet: return .snow
            }
        }()

        let normalizedPeriod: TimePeriod = {
            switch timePeriod {
            case .day: return .day
            case .night: return .night
            case .dawn, .dusk: return .day
            }
        }()

        // why: Exhaustive switch covering all 10 v1 scenes (6 weather × 2 time, minus overlaps)
        switch (normalizedWeather, normalizedPeriod) {
        // Clear scenes
        case (.clear, .day):
            sky = .staticLayer("scene_clear_day_sky")
            celestial = .staticLayer("scene_clear_day_celestial")
            farClouds = .staticLayer("scene_clear_day_farclouds")
            midground = .staticLayer("scene_clear_day_midground")
            pondSurface = LayerConfig(assetPrefix: "scene_clear_day_pondsurface", frameCount: 2, fps: 2)
            lilypadFrog = LayerConfig(assetPrefix: "scene_clear_day_lilypadfrog", frameCount: 4, fps: 4)
            weatherOverlay = .staticLayer("scene_clear_day_weatheroverlay")

        case (.clear, .night):
            sky = .staticLayer("scene_clear_night_sky")
            celestial = .staticLayer("scene_clear_night_celestial")
            farClouds = .staticLayer("scene_clear_night_farclouds")
            midground = .staticLayer("scene_clear_night_midground")
            pondSurface = LayerConfig(assetPrefix: "scene_clear_night_pondsurface", frameCount: 2, fps: 2)
            lilypadFrog = LayerConfig(assetPrefix: "scene_clear_night_lilypadfrog", frameCount: 4, fps: 4)
            weatherOverlay = .staticLayer("scene_clear_night_weatheroverlay")

        // Partly cloudy scenes
        case (.partlyCloudy, .day):
            sky = .staticLayer("scene_partlycloudy_day_sky")
            celestial = .staticLayer("scene_partlycloudy_day_celestial")
            farClouds = LayerConfig(assetPrefix: "scene_partlycloudy_day_farclouds", frameCount: 2, fps: 1)
            midground = .staticLayer("scene_partlycloudy_day_midground")
            pondSurface = LayerConfig(assetPrefix: "scene_partlycloudy_day_pondsurface", frameCount: 2, fps: 2)
            lilypadFrog = LayerConfig(assetPrefix: "scene_partlycloudy_day_lilypadfrog", frameCount: 4, fps: 4)
            weatherOverlay = .staticLayer("scene_partlycloudy_day_weatheroverlay")

        case (.partlyCloudy, .night):
            sky = .staticLayer("scene_partlycloudy_night_sky")
            celestial = .staticLayer("scene_partlycloudy_night_celestial")
            farClouds = LayerConfig(assetPrefix: "scene_partlycloudy_night_farclouds", frameCount: 2, fps: 1)
            midground = .staticLayer("scene_partlycloudy_night_midground")
            pondSurface = LayerConfig(assetPrefix: "scene_partlycloudy_night_pondsurface", frameCount: 2, fps: 2)
            lilypadFrog = LayerConfig(assetPrefix: "scene_partlycloudy_night_lilypadfrog", frameCount: 4, fps: 4)
            weatherOverlay = .staticLayer("scene_partlycloudy_night_weatheroverlay")

        // Rain scenes (frog loves rain!)
        case (.rain, .day):
            sky = .staticLayer("scene_rain_day_sky")
            celestial = .staticLayer("scene_rain_day_celestial")
            farClouds = .staticLayer("scene_rain_day_farclouds")
            midground = .staticLayer("scene_rain_day_midground")
            pondSurface = LayerConfig(assetPrefix: "scene_rain_day_pondsurface", frameCount: 2, fps: 3)
            lilypadFrog = LayerConfig(assetPrefix: "scene_rain_day_lilypadfrog", frameCount: 4, fps: 6)
            weatherOverlay = LayerConfig(assetPrefix: "scene_rain_day_weatheroverlay", frameCount: 2, fps: 8)

        case (.rain, .night):
            sky = .staticLayer("scene_rain_night_sky")
            celestial = .staticLayer("scene_rain_night_celestial")
            farClouds = .staticLayer("scene_rain_night_farclouds")
            midground = .staticLayer("scene_rain_night_midground")
            pondSurface = LayerConfig(assetPrefix: "scene_rain_night_pondsurface", frameCount: 2, fps: 3)
            lilypadFrog = LayerConfig(assetPrefix: "scene_rain_night_lilypadfrog", frameCount: 4, fps: 6)
            weatherOverlay = LayerConfig(assetPrefix: "scene_rain_night_weatheroverlay", frameCount: 2, fps: 8)

        // Snow scenes
        case (.snow, .day):
            sky = .staticLayer("scene_snow_day_sky")
            celestial = .staticLayer("scene_snow_day_celestial")
            farClouds = .staticLayer("scene_snow_day_farclouds")
            midground = .staticLayer("scene_snow_day_midground")
            pondSurface = LayerConfig(assetPrefix: "scene_snow_day_pondsurface", frameCount: 2, fps: 2)
            lilypadFrog = LayerConfig(assetPrefix: "scene_snow_day_lilypadfrog", frameCount: 4, fps: 4)
            weatherOverlay = LayerConfig(assetPrefix: "scene_snow_day_weatheroverlay", frameCount: 2, fps: 4)

        case (.snow, .night):
            sky = .staticLayer("scene_snow_night_sky")
            celestial = .staticLayer("scene_snow_night_celestial")
            farClouds = .staticLayer("scene_snow_night_farclouds")
            midground = .staticLayer("scene_snow_night_midground")
            pondSurface = LayerConfig(assetPrefix: "scene_snow_night_pondsurface", frameCount: 2, fps: 2)
            lilypadFrog = LayerConfig(assetPrefix: "scene_snow_night_lilypadfrog", frameCount: 4, fps: 4)
            weatherOverlay = LayerConfig(assetPrefix: "scene_snow_night_weatheroverlay", frameCount: 2, fps: 4)

        // Storm scenes
        case (.storm, .day):
            sky = .staticLayer("scene_storm_day_sky")
            celestial = .staticLayer("scene_storm_day_celestial")
            farClouds = .staticLayer("scene_storm_day_farclouds")
            midground = .staticLayer("scene_storm_day_midground")
            pondSurface = LayerConfig(assetPrefix: "scene_storm_day_pondsurface", frameCount: 2, fps: 4)
            lilypadFrog = LayerConfig(assetPrefix: "scene_storm_day_lilypadfrog", frameCount: 4, fps: 5)
            weatherOverlay = LayerConfig(assetPrefix: "scene_storm_day_weatheroverlay", frameCount: 2, fps: 10)

        case (.storm, .night):
            sky = .staticLayer("scene_storm_night_sky")
            celestial = .staticLayer("scene_storm_night_celestial")
            farClouds = .staticLayer("scene_storm_night_farclouds")
            midground = .staticLayer("scene_storm_night_midground")
            pondSurface = LayerConfig(assetPrefix: "scene_storm_night_pondsurface", frameCount: 2, fps: 4)
            lilypadFrog = LayerConfig(assetPrefix: "scene_storm_night_lilypadfrog", frameCount: 4, fps: 5)
            weatherOverlay = LayerConfig(assetPrefix: "scene_storm_night_weatheroverlay", frameCount: 2, fps: 10)

        // Fog scenes
        case (.fog, .day):
            sky = .staticLayer("scene_fog_day_sky")
            celestial = .staticLayer("scene_fog_day_celestial")
            farClouds = .staticLayer("scene_fog_day_farclouds")
            midground = .staticLayer("scene_fog_day_midground")
            pondSurface = LayerConfig(assetPrefix: "scene_fog_day_pondsurface", frameCount: 2, fps: 2)
            lilypadFrog = LayerConfig(assetPrefix: "scene_fog_day_lilypadfrog", frameCount: 4, fps: 4)
            weatherOverlay = LayerConfig(assetPrefix: "scene_fog_day_weatheroverlay", frameCount: 2, fps: 2)

        case (.fog, .night):
            sky = .staticLayer("scene_fog_night_sky")
            celestial = .staticLayer("scene_fog_night_celestial")
            farClouds = .staticLayer("scene_fog_night_farclouds")
            midground = .staticLayer("scene_fog_night_midground")
            pondSurface = LayerConfig(assetPrefix: "scene_fog_night_pondsurface", frameCount: 2, fps: 2)
            lilypadFrog = LayerConfig(assetPrefix: "scene_fog_night_lilypadfrog", frameCount: 4, fps: 4)
            weatherOverlay = LayerConfig(assetPrefix: "scene_fog_night_weatheroverlay", frameCount: 2, fps: 2)

        // why: Future cases should never reach here due to normalization, but compiler needs exhaustiveness
        case (.heavyRain, _), (.sleet, _), (_, .dawn), (_, .dusk):
            fatalError("Normalized weather/time should never contain future cases")
        }
    }
}
