# CLAUDE.md — PixelCast

## What this project is

A cozy pixel-art weather app for iPhone. A frog who **loves rain** lives on a lily pad in a pond scene that reflects real weather (via WeatherKit) and time of day. Soft pastel palette, chunky low-res pixel art. This is a full rebuild — v1 failed from over-complexity (SpriteKit, thousands of nodes, ad-hoc colors). Do not repeat those mistakes.

## Hard constraints (never violate)

1. **SwiftUI only. Never use SpriteKit, SceneKit, or Metal.** The scene is layered `Image` views + `TimelineView` animation. If a task seems to need SpriteKit, stop and flag it instead.
2. **All pixel art renders with `.interpolation(.none)`** (nearest-neighbor). No blur, ever.
3. **All colors come from the CC-29 palette** (https://lospec.com/palette-list/cc-29), defined once in `UI/Palette.swift`. Never hardcode a hex value anywhere else. UI chrome and scene art share this palette.
4. **Low frame-rate animation:** frame loops run at 4–8 fps via `TimelineView(.animation(minimumInterval:))`. Pixel art looks wrong at 60fps.
5. **Performance budget:** a scene is ≤ 10 layered views. No per-particle views — rain/snow are pre-rendered animated overlay frames.
6. **Work only on the phase you were briefed on.** Do not scaffold future phases, add settings screens, widgets, or features "while you're at it." Scope creep killed v1.
7. **Free assets only** (CC0 preferred). Never suggest paid tools or packs.

## Architecture

```
PixelCast/
├── Data/        WeatherService (WeatherKit), LocationService, DTOs
├── Domain/      WeatherType, TimePeriod, SceneDescriptor
├── Scene/       PondSceneView, FrameAnimator, layer views
├── UI/          Palette.swift, PixelFont.swift, forecast cards
└── Resources/   Assets.xcassets, fonts
```

- **`SceneDescriptor`** is the single source of truth: a value type computed from `(WeatherType, TimePeriod)` that names every layer's asset prefix and frog animation. One switch statement, one file. Adding scenes later = adding cases.
- **Asset naming:** `scene_{weather}_{time}_{layer}_{frame}`, e.g. `scene_rain_day_frog_02`. Frames are zero-padded two digits starting at `00`.
- Weather data flows one way: WeatherService → domain model → SceneDescriptor → views. Views never touch WeatherKit types.

## Scene spec

- Base canvas **160 × 346 px**, scaled to fill screen, nearest-neighbor.
- Layer stack (back→front): sky, celestial (sun/moon), far clouds, midground (shore/reeds), pond surface, lily pad + frog, weather overlay, then SwiftUI UI on top.
- v1 ships 10 scenes: clear/partly-cloudy/rain/snow × day/night + storm + fog. `WeatherType` and `TimePeriod` enums include future cases (dawn, dusk, heavyRain) that map to nearest existing descriptor.
- The frog: ~32×32 px, 4-frame idle loop per scene. Rain scenes = happiest frog.

## Code style

- Swift 6 concurrency (`async/await`, `@MainActor` where needed). No Combine.
- Small files, one type per file. Prefer value types.
- Every non-obvious decision gets a brief `// why:` comment — the developer is learning and reads the code.
- After completing a task, summarize what was built and list any deviations from the brief.

## Current status

- Repo was wiped for the rebuild (git history preserved).
- Phase 0 (rendering proof) is the current phase. See phase briefs provided by the developer.
