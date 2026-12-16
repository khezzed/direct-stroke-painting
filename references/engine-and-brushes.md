# Engine Architecture, 11-Brush Library & Adaptive Live Artist Tools

This reference specifies the exact pure-2D stroke engine, procedural brush-tip alpha
masks, 60fps live painting buffer, zero-lag 16-frame animation pipeline, and the
6-tool adaptive live artist cursor.

---

## 1. Canvas Constants, Deterministic PRNG & Geometry Utilities

```js
const VW = 1280, VH = 720;
const TOTAL_FRAMES = 16;
const BASE_ANIM_FPS = 12;
const BASE_DRAW_SECONDS = 22.0;
```

Essential math helpers:
- **`mulberry32(seed)`** — Deterministic PRNG so live painting, animation, and
  repeated inspection runs produce identical strokes.
- **`organicRidge(pts, depth, roughness, rnd)`** — Recursive midpoint displacement
  perpendicular/vertical to each segment (`roughness * 0.58` per octave) for
  craggy alpine ridgelines, boulders, cliff walls, and arête spines.
- **`catmullRom(pts, steps)`** — Smooth spline interpolation for curved boat hulls,
  tree trunks, arching reeds, and waterfall paths.
- **`polyScanSpan(poly, y)`** — Scanline `[minX, maxX]` intersection for painting
  clipped stone courses, cliff facets, grass banks, and `polyBrush` fill strokes.
- **`ridgeYAt(ridge, x)`** & **`samplePolyline(pts, t)`** — Fast height lookup
  and normalized point + unit tangent sampling along polylines.
- **`slicePts(pts, prog)`** — Arc-length truncation `[0..1]` for smooth progressive
  live drawing of every polyline stroke.
- **`mixHex(h1, h2, t)`** & **`hexToRgba(hex, a)`** — Clean color temperature
  blending for atmospheric haze, wet reflections, and gradient tools.

---

## 2. Warm Primed Fine-Linen Canvas (Zero Grid Moiré!)

Never paint a uniform 2px/3px weave grid across the canvas—at scaled viewport sizes
it creates ugly screen-door moiré interference. Instead:
1. **`createLinenBase()`** — Radial warm gesso gradient (`#efe6d6` → `#e2d6c2` →
   `#cebfa6`) dusted with ~6,500 random low-alpha warm/dark micro-fibers (`1.5–4px × 1.2px`,
   alpha `0.032–0.038`).
2. **`createFineToothTile()`** — `128×128` tile of ~950 random organic linen fibers
   overlaid at `globalAlpha = 0.18` in `drawGalleryFinish()`, paired with a subtle
   gallery corner vignette (`rgba(12,8,16,0.22)`).

---

## 3. The 11 Procedural Fine-Art Brush Alpha Masks (`artistBrushes[0..10]`)

Every brush is generated once on startup as a small white-on-transparent offscreen
canvas using pure 2D Canvas paths/gradients. Color tinting uses `source-in` cached in
`brushTintCache` (`key = "${brushIdx}_${color}"`, cleared cleanly above `1800` entries):

| Idx | Name | Canvas Size | Construction Recipe | Primary Use |
|---:|---|---:|---|---|
| **0** | Volumetric Cloud & Mist Blender | `96×68` | 34 scattered soft radial puffs (`alpha 0.18–0.60`), masked via `destination-in` vertical fade to `0` at bottom | Cloud shadow folds, misty canyon haze, valley mist, root contact shadows |
| **1** | Steel Palette Knife | `96×40` | Crisp curved upper paint lip tapering at both X tips via `destination-in`, with 44 `destination-out` elliptical dry-drag voids carved underneath | Alpine snowfields, sunlit rock ledges, aerated waterfall foam tendrils |
| **2** | Oil Filbert / Sky & Water Glaze | `96×22` | Stretched radial oval with 5 `destination-out` horizontal hog-bristle hair striations | Sky glazes, wet-on-wet mountain reflections, plunge-pool foam, wall light falloff |
| **3** | Drooping Conifer Bough Spray | `92×38` | 7 arched clusters along a bough curve, each radiating 7–13 drooping needle strokes + tiny core pocket | Non-triangular old-growth cedars, hemlocks, pines, overhanging bough drapes |
| **4** | Organic Foliage / Moss Cushion | `70×54` | 38 rotated random micro-ellipses distributed with `dist = rnd()^0.60` | Velvet moss tufts, shrub masses, cliff greenery, water-lily pads |
| **5** | Angular Hog-Bristle Rock Chisel | `84×36` | 18 rotated hard-edged rectangles masked softly by a radial gradient | Alpine granite crags, strata cliffs, boulders, dressed stone blocks, plated bark |
| **6** | Japanese Pine Needle Pad | `78×44` | 9 arched clusters each fanning 11 crisp upward/outward pine needles | Sculptural hero pine needle clouds, conifer crown-tip tufts, meadow ground cover |
| **7** | Airy Broken Broadleaf Spray | `78×60` | 4 sub-lobes of 16 tiny rotated crisp leaf ellipses leaving natural sky-holes | Deciduous mountain oaks, birches, autumn maples, woodland canopy texture |
| **8** | Sleek Liquid Ripple Filament | `128×16` | 16-segment subtle sine-wave path stroked twice (wide `6.4px` translucent outer sheen + crisp `2.4px` specular spine) modulated by `sin(u*PI)^0.72` | Lake wavelets (trough/crest pairs), horizontal reflection slicing, cove ripples, waterline rings |
| **9** | Cauliflower Cumulus Gouache | `108×76` | 7 irregular upper dome lobes (6 soft radial sub-puffs each) + velvety core + vertical bottom vapor fade | Sunlit cauliflower cumulus crowns & volumetric cloud billows |
| **10** | Wind-Shredded Cirrus / Water Veil | `136×28` | 16 curved horizontal strokes with linear gradient alpha `0 → mid → 0` | High-altitude perspective cirrus, backlit cloud under-rims, rotated waterfall veils |

---

## 4. Unified Stroke Schema & Bespoke Stroke Kinds

Every stroke pushed into `strokes[]` carries:
- **Order & timing:** `id`, `stage`, `weight`, `startW`, `endW` (cumulative timeline weight).
- **Rendering:** `kind`, `brush`, `color`, `color2`, `color3`, `gradStops`, `alpha`,
  `width`, `widthEnd`, `pts`, `poly`, `clipPoly`, `cx`, `cy`, `rx`, `ry`, `r`, `ang`, `seed`.
- **Animation:** `anim` (`{ type: 'none' | 'sway' | 'ripple' | 'bob' | 'waterfall' | 'spray' | 'smoke' | 'bird' | 'leafDrift' | 'firefly' | 'flicker' | 'sunPulse' | 'rayPulse', ... }`) and `onion` (boolean marking key hero strokes for onion-skin debugging).

Supported `kind` primitives:
1. **`polyBrush`** — Clips to optional `st.clipPoly`, then clips to `ev.poly`, paints
   progressive zig-zag brush sweeps in `gradStops` or `color → color2`, and seals cleanly
   at `prog >= 0.995`. Supports clipped 3D mountain facets without leaking outside ridges!
2. **`brushDab`** — Optional `st.clipPoly` clip, draws cached tinted `artistBrushes[st.brush]`
   centered at `(ev.cx, ev.cy)` rotated by `ev.ang` and scaled by `(ev.rx, ev.ry)`.
3. **`taperedBrush`** — Segment-by-segment round strokes smoothly tapering from `width`
   to `widthEnd` (`Math.pow(i / totalN, 0.88)`) for trunks, limbs, pilings, oars, stalks.
4. **`impasto` / `dryBrush` / `line`** — Highlight ridges, mortar seams, plank edges,
   boat strakes, mooring ropes, waterfall foam streaks.
5. **`glow` / `ray`** — Radial atmospheric blooms (`sunPulse`, `flicker`, `firefly`) and
   4-pass nested translucent crepuscular sunbeam cones (prevents sharp diagonal edges).
6. **Bespoke organic strokes:**
   - **`grassBlade`**: Filled tapered polygon ribbon (`halfW = wBase * 0.5 * (1 - t)^1.15`)
     with root-to-tip linear gradient (`color → color2 → color3`).
   - **`reedPlume`**: Tapered stalk + ultra-soft radial gradient backlit air-glow +
     26 fine quadratic seed filaments combed downwind along a sine envelope.
   - **`fern`**: Central curved rachis + 14 pairs of filled quadratic pinnae scaled by
     `sin(u^0.72 * PI)` transitioning from dark base to sunlit tips.
   - **`cattail`**: Tapered arching stalk + sunlit stem highlight + 3D 3-pass velvet
     cylinder (dark umber base, warm mid bulk shifted sunward, golden rim glint) + dry tip spike.
   - **`wildflower`**: Alternates 5-petal radial bloom with center dot and 7-floret airy umbel.
   - **`bird`**: Local-space 3/4-perspective crane/goose (foreshortened far wing, slender
     outstretched neck/body/tail, sweeping near wing, golden sunset chest/wing rim-light).

---

## 5. High-Performance 60fps Live Painting & Instant 16-Frame Animation

With 10,000–16,000 authored strokes, naive per-frame redraws would stutter. Solve both
modes cleanly:

1. **Incremental Live Painting Buffer (`drawBuf`):**
   Keep an offscreen `1280×720` `drawBuf` + `bakedCount`. Each animation frame, find
   `activeIdx` from cumulative stroke weights (`curW = frac * totalWeight`), call
   `bakeUpTo(activeIdx)` to paint newly completed strokes onto `drawBuf` once, blit
   `drawBuf` onto the main canvas, paint only the single active stroke at partial
   progress `lp ∈ [0, 1]`, apply `drawGalleryFinish()`, and draw the live artist tool.
2. **Z-Ordered Static-Layer Animation Pipeline (`buildAnimPipeline()`):**
   Walk `strokes[]` in exact painter's order. Group every contiguous run of `>= 20`
   static strokes (`anim.type === 'none'`) into one baked transparent offscreen canvas;
   keep animated strokes (and tiny static runs) in `'dyn'` chunks. Compositing any of
   the 16 frames blits only a handful of baked layers interleaved with live animated
   strokes—in **exact Z-order**—and caches each finished frame in `frameCache`.
   *(Bonus: stopping cloud motion lets almost the entire sky + mountain + foothill
   stack bake into ultra-fast static layers!)*

---

## 6. Adaptive 6-Tool Live Artist Cursor (`classifyArtistTool` + `drawLiveArtistBrush`)

Never reuse one static brush icon for the entire painting. Derive `{ tool, size, color, angle, label }`
dynamically from the active stroke `(st, ev, lp)`:

- **Live Gradient Color Sampling (`activeStrokeColor`):** For `gradStops` strokes,
  interpolate the exact color at progress `lp` so wide wash brushes visibly change
  pigment from indigo zenith → rose dusk → golden horizon as they sweep downward.
- **Tool Mapping:**
  1. **`flatWash`** (Wide Flat Wash / Water-Ripple Brush, width `10–46px`) — `polyBrush`,
     `ray`, `Brush 8` water ripples, large `Brush 2`/`10` glazes.
  2. **`mopGlaze`** (Fluffy Dome Mop Brush, radius `6.5–16.5px`) — `Brush 0`/`9` clouds,
     mist, ambient shadows, large `glow` blooms (`r >= 20`).
  3. **`paletteKnife`** (Tempered Steel Offset Palette Knife with impasto paint bead on
     blade tip) — `Brush 1` snow/foam and `Brush 5` rock strata/masonry.
  4. **`fanBristle`** (Flared Splayed-Bristle Foliage Fan Brush) — `Brush 3`/`4`/`6`/`7`,
     `rosette`, and `fern`.
  5. **`roundBrush`** (Tapered Sable Round Brush, dynamically scaled from fine liner to
     heavy trunk brush) — `taperedBrush` (`width >= 2.6`), `cattail`, `bird`, wide `impasto`.
  6. **`pencil`** (Sharpened Hexagonal Artist Colored Pencil whose lead AND lacquered
     barrel match the exact active pigment!) — fine `line`, `impasto` (`<= 3px`),
     `grassBlade` tips, `reedPlume`, `wildflower`, tiny `glow` lanterns/fireflies.
- Display `${stageLabel} · ${tip.label}` in the top HUD badge during live painting,
  and draw the tool whenever `frac < 1` (including when paused or inspected via `?pct=`).
