//
//  TimePeriod.swift
//  PixelCast
//
//  Created by Petar Vidakovic on 2026-07-05.
//

// why: Time-of-day categories for scene selection, derived from sun events (not clock time)
enum TimePeriod: Hashable, CaseIterable {
    case day
    case night

    // Future cases (not yet implemented in scenes)
    case dawn   // why: maps to day behavior for now
    case dusk   // why: maps to day behavior for now
}
