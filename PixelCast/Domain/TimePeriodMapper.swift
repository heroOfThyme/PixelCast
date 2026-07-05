//
//  TimePeriodMapper.swift
//  PixelCast
//
//  Created by Petar Vidakovic on 2026-07-05.
//

import Foundation
import WeatherKit

// why: Derives time period from sun events (sunrise/sunset), not clock time
// why: Ensures scene matches actual daylight, accounting for seasonal variation
extension TimePeriod {
    init(from sunEvents: SunEvents, currentDate: Date = Date()) {
        let now = currentDate

        // why: If sun events unavailable, fall back to day (safest assumption)
        guard let sunrise = sunEvents.sunrise,
              let sunset = sunEvents.sunset else {
            self = .day
            return
        }

        // why: Current time between sunrise and sunset = day
        if now >= sunrise && now < sunset {
            self = .day
        } else {
            self = .night
        }

        // Future: dawn (sunrise ± 30min) and dusk (sunset ± 30min) cases
        // will be implemented when those scenes are ready
    }
}
