---
name: direct-stroke-painting
description: >-
  Create gallery-grade fine-art painted landscapes, architecture, nature scenes,
  and seamless 16-frame stroke-animated canvases using 100% direct stroke-by-stroke
  HTML5 Canvas 2D painting (zero 3D engines, zero pixel buffers, zero external
  images). Use whenever a user asks to hand-draw or paint high-realism art in code,
  watch artwork get painted live stroke-by-stroke with adaptive artist tools, or
  animate individual painted strokes smoothly across frames.
---

# Direct Stroke-by-Stroke Fine-Art Painting Mastery

This skill distills 24 rounds of zoomed-in visual refinement into a repeatable,
first-pass workflow so an AI can paint museum-grade, living 2D landscapes and
scenes directly in code—with live stroke-by-stroke playback, adaptive artist
tools, and seamless 16-frame stroke animation—in **1–2 passes** instead of dozens.

## Non-Negotiable Core Principle

Every visible mark MUST come from **explicitly authored strokes placed in painter's
order** (`strokes[]`) on a warm primed fine-linen 2D canvas:

- **DO:** Build procedural fine-art brush-tip alpha masks (`artistBrushes[]`),
  author an ordered list of strokes back-to-front, paint them progressively live,
  and animate by algebraically shifting stroke points/properties across a seamless
  16-frame loop (`theta = 2 * Math.PI * frameIdx / 16`).
- **NEVER:** Use offscreen 3D raymarching, heightfield pixel buffers, `ImageData`
  pixel painting, Sobel edge-tracing, external images/generators, or
  `ctx.drawImage(upperCanvas)` reflection-copying shortcuts.

## Where This Excels (and Honest Scope Limits)

- **Excels at:** Landscapes, alpine/coastal/forest vistas, architectural landmarks,
  bridges, cottages/shrines, reflective lakes/rivers, waterfalls, boats/piers,
  botanical meadows, atmospheric skies, and cozy ambient cinemagraph loops.
- **High caution:** Recognizable close-up human or anime faces have a 2–3 px error
  margin where blind Bézier coordinate authoring easily hits the uncanny valley.
  For stylized portraits, warn the user upfront or budget dedicated landmark-grid
  and multi-pass close-up calibration.

## Master 6-Stage Painting Pipeline

Always lock **one unified light source** (`SUN_X`, `SUN_Y`), **one horizon line**
(`HORIZON_Y`), **one deterministic PRNG** (`mulberry32`), and **strict warm-lit
vs. cool-shadow color temperature** across every stage:

1. **Stage 1 — Sky, Light & Volumetric Clouds**
   Broad gradient wash → soft glaze dabs → sweeping perspective cirrus (`Brush 10`) →
   radial Mie sun bloom → depth-sorted sculpted cumulus towers (`Brush 9` + `Brush 0`
   internal folds + cool condensation floor + backlit rims). **Keep distant clouds
   and valley mist still during short animation loops** (oscillating clouds look fake).
2. **Stage 2 — 3D Faceted Alpine Massifs & Terrain**
   Distant atmospheric range → separating valley mist → midground massifs. Use
   fractal-subdivided ridgelines (`organicRidge`) with concave valley skirts, shared
   craggy arête spines driving **clipped interlocking sunlit and shadowed 3D facet
   planes**, chiseled granite ribs (`Brush 5`), coherent snow couloirs (`Brush 1`),
   and stepped rock strata benches.
3. **Stage 3 — Organic Mixed-Species Woodlands**
   Far misty blue-sage slopes → closer emerald & autumn-russet groves. **Never stamp
   green triangles.** Build individual conifers from staggered asymmetrical drooping
   bough tiers (`Brush 3` + `Brush 6`) mixed with multi-lobed broadleaves (`Brush 7`).
4. **Stage 4 — Wet-on-Wet Mirror Water & Reflections**
   Snapshot `upperStrokes = strokes.slice()` before painting water. Paint inverted
   sky wash, then directly author vertically mirrored strokes for clouds, every
   mountain massif/facet/snowfield (subdivided every ~4px vertically with **fine
   high-frequency liquid ripple shear**, never wide funhouse-mirror waves), and
   organic jagged woodland crowns (skipping smooth base polygons). Finish with a
   vertical Fresnel depth glaze, horizontal silhouette edge-slicing, breeze-modulated
   paired 3D wavelets (dark trough + luminous crest via `Brush 8`), and sun glitter.
5. **Stage 5 — Grounded Midground Architecture & Water Features**
   Split terrain genuinely around canyons/streams, ground every pier/bridge/building
   into stonework or rocky outcrops, avoid sharp vertical center lighting splits on
   roofs or walls, paint cascading braided waterfalls below clear canyon headspace,
   and add vertically aligned cove reflections.
6. **Stage 6 — Foreground Framing, Botanical Flora & Living Wildlife**
   Shore-anchored perspective structures (piers, curved clinker boats with waterline
   contact shadows), multi-faceted mossy boulders, hero trees with foliage drapes
   woven **in front of** branch forks for 3D depth, 20+ clumped 3-layer meadow grass
   tussocks swaying on a coherent traveling breeze wave, combed silky reed plumes,
   sheathed cattails, multi-pinnae ferns, and slender 3/4-perspective soaring birds
   with phase-lagged wingbeats and sunset rim-lighting.

## Mandatory References (Read Before Authoring)

Load these detailed manuals as needed before writing code:

1. **Engine, 11-Brush Library, Performance & Adaptive Live Tools:**
   [references/engine-and-brushes.md](./references/engine-and-brushes.md)
2. **Subject-by-Subject Painting Recipes (Clouds, Mountains, Trees, Water, Bridges, Boats, Birds, Flora):**
   [references/subject-recipes.md](./references/subject-recipes.md)
3. **2× Zoom Defect Checklist ("24 Iterations in 1 Pass"):**
   [references/visual-critique-checklist.md](./references/visual-critique-checklist.md)

## Execution & 2× Verification Workflow

1. **Author the complete self-contained HTML canvas app** (`1280×720` internal
   coordinate space, responsive 16:9 viewport, single compact control row with
   Play/Pause, Repaint, Progress/Animate, Frame Step `<` `>`, Onion-skin, and Speed).
2. **Include deterministic inspection hooks** right from Pass 1:
   - `?pct=0..1` pauses live painting at that fraction with the active adaptive tool visible.
   - `?anim=1&f=0..15&onion=0|1` displays exact animation frame `f`.
3. **Capture 2× Retina screenshots & hero close-up crops** before showing the user:
   - On Windows, run [scripts/capture-2x-inspect.ps1](./scripts/capture-2x-inspect.ps1)
     (passes a fresh `--user-data-dir` per headless browser call to avoid pipe locks).
   - Always inspect at **2× scale** (`1800×1120`+) plus tight crops of:
     (a) clouds & horizon birds, (b) mountain peaks & shadow flanks, (c) lake
     reflections, (d) focal architecture & waterfall, (e) foreground flora & boat/pier,
     and (f) 2–3 mid-painting tool frames + 2 opposite animation frames (`f=0` vs `f=8`).
4. **Run [references/visual-critique-checklist.md](./references/visual-critique-checklist.md)**
   against every crop. Fix every caught defect in **one surgical polish pass**, then
   re-capture to verify zero regressions before delivering.
