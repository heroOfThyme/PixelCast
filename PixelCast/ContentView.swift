//
//  ContentView.swift
//  PixelCast
//
//  Created by Petar Vidakovic on 2026-07-05.
//

import SwiftUI

// why: Phase 0 proof view - demonstrates crisp pixel art scaling and low-fps animation
struct ContentView: View {
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Sky background - fills the entire screen
                Image("proof_sky")
                    .resizable()
                    .interpolation(.none) // why: nearest-neighbor prevents blur
                    .aspectRatio(contentMode: .fill)
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()

                // Pond at bottom
                VStack {
                    Spacer()
                    Image("proof_pond")
                        .resizable()
                        .interpolation(.none) // why: keeps pixels crisp
                        .aspectRatio(contentMode: .fill)
                        .frame(width: geometry.size.width)
                }

                // Animated frog on the pond
                VStack {
                    Spacer()
                    AnimatedFrog()
                        .frame(width: 64, height: 64) // why: 32px source scaled 2x for visibility
                }
                .padding(.bottom, 40) // why: position frog on the pond surface
            }
        }
        .ignoresSafeArea() // why: ensures scene fills entire screen, including notch/home indicator areas
        .statusBarHidden() // why: full-screen pixel art experience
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
