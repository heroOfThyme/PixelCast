//
//  WeatherSnapshot.swift
//  PixelCast
//
//  Created by Petar Vidakovic on 2026-07-05.
//

import Foundation

// why: Minimal weather data needed for scene rendering + basic UI
// why: Value type (struct) for safe, predictable copies across threads
struct WeatherSnapshot {
    let temperature: Double          // Celsius
    let apparentTemperature: Double  // Celsius (feels-like)
    let weatherType: WeatherType
    let timePeriod: TimePeriod
    let hourlyForecast: [HourlyEntry]

    // why: Next 12 hours of forecast for UI display
    struct HourlyEntry {
        let hour: Date
        let temperature: Double      // Celsius
        let weatherType: WeatherType
    }
}
