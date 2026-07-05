//
//  PondSceneView.swift
//  PixelCast
//
//  Created by Petar Vidakovic on 2026-07-05.
//

import SwiftUI

// why: Renders the full layered scene from a SceneDescriptor
// why: ≤ 10 views per scene (performance budget from CLAUDE.md)
struct PondSceneView: View {
    let descriptor: SceneDescriptor

    var body: some View {
        GeometryReader { geometry in
            // why: ZStack layers back-to-front, .bottom alignment for ground layers
            ZStack(alignment: .bottom) {
                // Layer 1: Sky (fills entire screen)
                FrameAnimator(
                    assetPrefix: descriptor.sky.assetPrefix,
                    frameCount: descriptor.sky.frameCount,
                    fps: descriptor.sky.fps
                )
                .frame(width: geometry.size.width, height: geometry.size.height)
                .clipped()

                // Layer 2: Celestial (sun/moon)
                FrameAnimator(
                    assetPrefix: descriptor.celestial.assetPrefix,
                    frameCount: descriptor.celestial.frameCount,
                    fps: descriptor.celestial.fps
                )
                .frame(width: geometry.size.width, height: geometry.size.height)
                .clipped()

                // Layer 3: Far clouds
                FrameAnimator(
                    assetPrefix: descriptor.farClouds.assetPrefix,
                    frameCount: descriptor.farClouds.frameCount,
                    fps: descriptor.farClouds.fps
                )
                .frame(width: geometry.size.width, height: geometry.size.height)
                .clipped()

                // Layer 4: Midground (shore/reeds)
                FrameAnimator(
                    assetPrefix: descriptor.midground.assetPrefix,
                    frameCount: descriptor.midground.frameCount,
                    fps: descriptor.midground.fps
                )
                .frame(width: geometry.size.width, height: geometry.size.height)
                .clipped()

                // Layer 5: Pond surface (bottom-aligned, preserves aspect ratio)
                // why: Phase 0 fix — explicit height = width × asset ratio
                FrameAnimator(
                    assetPrefix: descriptor.pondSurface.assetPrefix,
                    frameCount: descriptor.pondSurface.frameCount,
                    fps: descriptor.pondSurface.fps
                )
                .frame(
                    width: geometry.size.width,
                    height: geometry.size.width * (80 / 160)  // why: 160×80 source aspect ratio
                )
                .clipped()

                // Layer 6: Lilypad + Frog (bottom-aligned with offset)
                FrameAnimator(
                    assetPrefix: descriptor.lilypadFrog.assetPrefix,
                    frameCount: descriptor.lilypadFrog.frameCount,
                    fps: descriptor.lilypadFrog.fps
                )
                .frame(width: 64, height: 64)  // why: 32px source scaled 2x
                .offset(y: -40)  // why: position on pond surface

                // Layer 7: Weather overlay (rain/snow/fog)
                FrameAnimator(
                    assetPrefix: descriptor.weatherOverlay.assetPrefix,
                    frameCount: descriptor.weatherOverlay.frameCount,
                    fps: descriptor.weatherOverlay.fps
                )
                .frame(width: geometry.size.width, height: geometry.size.height)
                .clipped()
            }
        }
        .ignoresSafeArea()  // why: full-screen scene including notch/home indicator
    }
}
