//
//  FrameAnimator.swift
//  PixelCast
//
//  Created by Petar Vidakovic on 2026-07-05.
//

import SwiftUI

// why: One reusable animation implementation for every layer, forever
// why: Replaces hardcoded Phase 0 frog animation with configurable component
struct FrameAnimator: View {
    let assetPrefix: String
    let frameCount: Int
    let fps: Double

    var body: some View {
        // why: TimelineView schedules redraws at fixed intervals for frame animation
        TimelineView(.animation(minimumInterval: 1.0 / fps)) { timeline in
            let frame = Int(timeline.date.timeIntervalSinceReferenceDate * fps) % frameCount
            let frameName = frameCount == 1
                ? "\(assetPrefix)_00"  // why: static layers still use _00 suffix
                : String(format: "%@_%02d", assetPrefix, frame)

            Image(frameName)
                .resizable()
                .interpolation(.none)  // why: nearest-neighbor keeps pixels crisp
                .aspectRatio(contentMode: .fill)
        }
    }
}
