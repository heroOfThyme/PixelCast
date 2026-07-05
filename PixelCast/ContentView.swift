//
//  ContentView.swift
//  PixelCast
//
//  Created by Petar Vidakovic on 2026-07-05.
//

import SwiftUI

// why: Phase 2 — Scene engine with debug picker
struct ContentView: View {
    private let weatherClient = WeatherClient()

    // why: State for debug scene picker
    @State private var selectedWeather: WeatherType = .clear
    @State private var selectedTime: TimePeriod = .day

    var body: some View {
        ZStack {
            // Scene view driven by descriptor
            PondSceneView(descriptor: SceneDescriptor(
                weatherType: selectedWeather,
                timePeriod: selectedTime
            ))
            .statusBarHidden()

            // Debug scene picker overlay (bottom of screen)
            VStack {
                Spacer()
                DebugScenePicker(
                    selectedWeather: $selectedWeather,
                    selectedTime: $selectedTime
                )
                .padding()
                .background(Palette.cc29_06.opacity(0.8))  // Semi-transparent dark background
            }
        }
        .task {
            // why: Phase 1 weather fetch still works (console print only)
            await fetchAndPrintWeather()
        }
    }

    // why: Fetch weather on app launch and print to console for verification
    private func fetchAndPrintWeather() async {
        do {
            let snapshot = try await weatherClient.fetchWeather()
            print("=== Weather Snapshot for Burlington, ON ===")
            print("Temperature: \(String(format: "%.1f", snapshot.temperature))°C")
            print("Feels like: \(String(format: "%.1f", snapshot.apparentTemperature))°C")
            print("Weather: \(snapshot.weatherType)")
            print("Time period: \(snapshot.timePeriod)")
            print("Hourly forecast (\(snapshot.hourlyForecast.count) hours):")
            for entry in snapshot.hourlyForecast {
                // why: WeatherKit dates are UTC instants; format in local timezone for display
                // why: This matters for UI later — users expect to see their local time
                let hourStr = entry.hour.formatted(date: .omitted, time: .shortened)
                print("  \(hourStr): \(String(format: "%.1f", entry.temperature))°C, \(entry.weatherType)")
            }
            print("==========================================")
        } catch {
            print("❌ Weather fetch failed: \(error)")
        }
    }
}

// why: Temporary debug UI — becomes the art-review tool for Phases 3–4
struct DebugScenePicker: View {
    @Binding var selectedWeather: WeatherType
    @Binding var selectedTime: TimePeriod

    var body: some View {
        VStack(spacing: 12) {
            Text("Debug Scene Picker")
                .font(.caption)
                .foregroundColor(Palette.moonWhite)

            // Weather type picker
            Picker("Weather", selection: $selectedWeather) {
                Text("Clear").tag(WeatherType.clear)
                Text("Partly Cloudy").tag(WeatherType.partlyCloudy)
                Text("Rain").tag(WeatherType.rain)
                Text("Snow").tag(WeatherType.snow)
                Text("Storm").tag(WeatherType.storm)
                Text("Fog").tag(WeatherType.fog)
            }
            .pickerStyle(.segmented)

            // Time period picker
            Picker("Time", selection: $selectedTime) {
                Text("Day").tag(TimePeriod.day)
                Text("Night").tag(TimePeriod.night)
            }
            .pickerStyle(.segmented)
        }
    }
}

#Preview {
    ContentView()
}
