//
//  WeatherClient.swift
//  PixelCast
//
//  Created by Petar Vidakovic on 2026-07-05.
//

import Foundation
import CoreLocation
import WeatherKit

// why: Fetches weather from WeatherKit and translates to domain types
// why: Named "Client" not "Service" to avoid collision with WeatherKit's WeatherService class
// why: WeatherKit types never leave this file — consumers only see domain types
struct WeatherClient {
    private let weatherService = WeatherService.shared

    // Burlington, Ontario coordinates
    // why: Hardcoded for Phase 1; user location comes in a later phase
    private let burlingtonLocation = CLLocation(
        latitude: 43.3255,
        longitude: -79.7990
    )

    // why: Async function returns domain WeatherSnapshot, throws on error
    // why: Fetches current conditions, hourly forecast (12h), and daily (for sun events)
    func fetchWeather() async throws -> WeatherSnapshot {
        // why: Request current, hourly, and daily weather in one call
        let weather = try await weatherService.weather(
            for: burlingtonLocation,
            including: .current, .hourly, .daily
        )

        let currentWeather = weather.0  // CurrentWeather
        let hourlyForecast = weather.1  // Forecast<HourWeather>
        let dailyForecast = weather.2   // Forecast<DayWeather>

        // why: Get today's sun events from daily forecast
        let today = dailyForecast.first

        // why: Map WeatherKit types to our domain types
        let weatherType = WeatherType(from: currentWeather.condition)
        let timePeriod: TimePeriod
        if let sun = today?.sun {
            timePeriod = TimePeriod(from: sun)
        } else {
            // why: If sun events unavailable, default to day
            timePeriod = .day
        }

        // why: Extract next 12 hourly entries
        let hourlyEntries = hourlyForecast.forecast.prefix(12).map { hour in
            WeatherSnapshot.HourlyEntry(
                hour: hour.date,
                temperature: hour.temperature.value,
                weatherType: WeatherType(from: hour.condition)
            )
        }

        // why: Construct domain snapshot with all required data
        return WeatherSnapshot(
            temperature: currentWeather.temperature.value,
            apparentTemperature: currentWeather.apparentTemperature.value,
            weatherType: weatherType,
            timePeriod: timePeriod,
            hourlyForecast: Array(hourlyEntries)
        )
    }
}
