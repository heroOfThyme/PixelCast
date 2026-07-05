//
//  ContentView.swift
//  PixelCast
//
//  Created by Petar Vidakovic on 2026-07-05.
//

import SwiftUI

// why: Phase 0 proof view - demonstrates crisp pixel art scaling and low-fps animation
struct ContentView: View {
    private let weatherClient = WeatherClient()

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                // Sky background - fills the entire screen
                Image("proof_sky")
                    .resizable()
                    .interpolation(.none) // why: nearest-neighbor prevents blur
                    .aspectRatio(contentMode: .fill)
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()

                // Pond at bottom - explicit frame preserves 2:1 ratio (160×80 source)
                Image("proof_pond")
                    .resizable()
                    .interpolation(.none) // why: keeps pixels crisp
                    .aspectRatio(contentMode: .fill)
                    .frame(
                        width: geometry.size.width,
                        height: geometry.size.width * (80 / 160) // why: preserve 2:1 aspect ratio
                    )
                    .clipped()

                // Animated frog positioned above the pond
                AnimatedFrog()
                    .frame(width: 64, height: 64) // why: 32px source scaled 2x for visibility
                    .offset(y: -40) // why: position frog on the pond surface
            }
        }
        .ignoresSafeArea() // why: ensures scene fills entire screen, including notch/home indicator areas
        .statusBarHidden() // why: full-screen pixel art experience
        .task {
            // why: .task ties async work to view lifetime - cancels if view disappears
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

// why: Separate view for frog animation - alternates between two frames at 4fps
struct AnimatedFrog: View {
    var body: some View {
        // why: TimelineView with .animation schedule redraws at fixed intervals
        // minimumInterval: 0.25 = 1/4 second = 4 fps
        TimelineView(.animation(minimumInterval: 0.25)) { timeline in
            let frame = Int(timeline.date.timeIntervalSinceReferenceDate * 4) % 2
            Image(frame == 0 ? "proof_frog_00" : "proof_frog_01")
                .resizable()
                .interpolation(.none) // why: crisp pixels, never blur
                .aspectRatio(contentMode: .fit)
        }
    }
}

#Preview {
    ContentView()
}
