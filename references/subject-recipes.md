# Subject-by-Subject Direct-Stroke Painting Recipes

Every recipe below captures the exact stroke layering, geometry, color temperature,
and kinematics proven across 24 zoomed-in refinement passes.

---

## 1. Golden-Hour Sky & Sculpted Volumetric Cumulus Clouds

**Avoid:** Smooth airbrushed mushroom-domes, hard stepped circle stacks, or clouds
swaying back and forth in animation.

1. **Base Sky Wash:** Single `polyBrush` with 6 harmonious stops from deep twilight
   indigo zenith through plum-mauve, rose-coral, apricot, to pale sunlit cream at
   `HORIZON_Y`, softened by ~40 wide translucent `Brush 2` glaze strokes.
2. **Perspective Cirrus & Horizon Wisps:** Sweep ~28 `Brush 10` wind-shredded streaks
   radiating gently outward from `(SUN_X, SUN_Y)` (smaller/warmer near sun, longer/cooler
   near zenith), plus 5 low warm stratocumulus wisps hovering behind the peaks.
3. **Sculpted 3D Cumulus Banks (`authorSculptedCumulus`):**
   - Define each cloud bank as 4–7 irregular `turrets` (`x, y, rx, ry, sunBias`) with
     generous sky headroom above the highest turret.
   - **Pass 1:** Soft atmospheric haze halo (`Brush 0`, `rx * 2.1`, `alpha 0.34`).
   - **Pass 2:** Subdivide turrets into multi-scale puffs **sorted top-to-bottom**
     (`a.depth - b.depth`) so lower foreground billows overlap upper towers. For each
     puff, compute unit vector `(sx, sy)` toward `(SUN_X, SUN_Y)`:
     - Sunlit cauliflower crown (`Brush 9`) shifted toward `(sx, -0.14)`.
     - Warm mid-billow body (`Brush 9`) shifted slightly away from sun.
     - Velvety shadow crease (`Brush 0`) tucked into leeward underside (`-sx, +0.18`).
     - Small bright silver-gold ridge highlights (`Brush 9`) on sun-facing upper crowns.
   - **Pass 2.5:** Soft unifying wet-on-wet core glaze (`Brush 0`) over each turret center
     so adjacent billows fuse into continuous vapor.
   - **Pass 3:** Flat condensation floor (`Brush 0` cool violet-indigo belly + `Brush 10`
     warm golden-peach under-lit streaks nearest the sun).
   - **Pass 4:** Wind-shredded ragged trailing vapor wisps (`Brush 10`) dissolving both
     left and right ends smoothly into the sky.
   - **Motion:** `anim: { type: 'none' }` — keep clouds and valley mist serenely still.

---

## 2. 3D Faceted Alpine Mountains (Bierstadt × Moran Method)

**Avoid:** Straight symmetric pyramids, rigid X-shaped slopes meeting the horizon,
flat untextured navy shadow wedges, or narrow bright wire-like lines along ridges.

1. **Geological Silhouettes:** Build 2–3 overlapping depth ranges (1 misty distant
   pass horn + 2 nearer flanking massifs). Give every `ridgePts` profile asymmetric
   summit horns, craggy shoulders, saddles, and **concave sweeping valley aprons**
   that flatten gracefully as they approach `HORIZON_Y`. Subdivide with `organicRidge()`.
2. **Interlocking 3D Geological Facets:**
   - First paint the massif's shadowed atmospheric foundation `bodyPoly`.
   - For each major arête (`lit: true` sunward face or `lit: false` shadowed cirque),
     generate one craggy `spinePts = catmullRom(organicRidge(spine, 2, 0.042), 3)`.
   - Construct a `facetPoly` bounded on one side by the **exact `spinePts`** and fanning
     outward along concave slope drop on the other; paint it with `paintPoly(..., clipPoly = bodyPoly)`.
     Sharing exact craggy spines creates razor-real 3D alpine rock planes!
3. **Full-Massif Glacial & Granite Relief:** Scatter 110–250 `Brush 1` (cool cerulean
   glacier snow) and `Brush 5` (deep rock crevices) dabs clipped to `bodyPoly` across
   *every* shadowed flank so zero untextured flat blue regions ever appear.
4. **Coherent Snow Couloirs & Stepped Rock Strata Benches:**
   - Along each arête spine, sample rows/columns and modulate snow probability with a
     coherent wave (`snowBand = 0.5 + 0.5 * sin(u * PI * 3.4 + t * 5.2 + seed)`) so snow
     pools naturally in chutes and ledges instead of random confetti dots.
   - Every 2nd row, paint paired **stepped strata benches**: a dark horizontal-tilted
     `Brush 5` cliff shadow directly below a bright `Brush 1` snow/granite lip.
   - Near sunlit summits (`crestGlow`), pair a leeward dark `Brush 5` shadow edge with a
     **broad** sunward `Brush 1` snow face (never a thin `8px` bright ribbon along the spine!).
5. **Atmospheric Separation:** Add warm golden sunset rim-haze (`Brush 0`) softly kissing
   sun-facing ridges, plus drifting valley mist bands between distant and midground ranges.

---

## 3. Organic Mixed-Species Woodlands & Hero Trees

**Avoid:** Repeated green triangle cones, uniform lollipop ovals, or trunks sitting flat
on top of foliage without 3D overlap.

1. **Organic Old-Growth Conifer (`authorOrganicConifer`):**
   - Slightly leaning tapered trunk (`taperedBrush`).
   - 5–10 staggered asymmetrical bough tiers from crown to base: central core mass
     (`Brush 6` dark + `Brush 3` mid crossing *in front of* the trunk) + irregular left
     and right drooping outer boughs (`Brush 3` dark → mid → sun-facing `lit`) whose
     reach varies randomly (`0.55–1.33×`).
   - Feathery windblown apex tuft (`Brush 6`), never a ruler-pointed tip.
2. **Organic Broadleaf / Autumn Tree (`authorOrganicBroadleaf`):**
   - 5–9 asymmetrical crown lobes sorted bottom-to-top using airy `Brush 7` (leaves
     crisp irregular edges and tiny sky-holes). Shade each lobe by dot-product with
     `sunDir` and vertical height.
3. **Mixed Hillside Woodlands:** Blend conifers, deciduous greens, and clustered autumn
   russet/amber grove pockets (`sin(t * 5.6 * PI) > 0.45`) over a shaded base, adding
   lakeside overhanging shrubs and valley mist along the shore.
4. **Hero Foreground Pines:** Sculpt gnarled flared roots, curved trunk with plated
   flaking bark (`Brush 5` warm lit plates + dark fissures), crooked forking sub-twigs,
   3–4-hump asymmetrical needle pads (`authorRealisticPinePad` using `Brush 6`/`3` with
   sky-holes and golden backlit tips), AND weave a final pass of dark/sunlit `Brush 3`
   needle drapes **in front of** key branch forks for unmistakable 3D depth.

---

## 4. Photorealistic Direct-Stroke Lake & Reflections

**Avoid:** Copying pixels from the upper canvas, mirroring smooth diagonal foothill
base triangles, leaving razor-straight reflected mountain edges, or applying giant
low-frequency wavy distortion ("funhouse mirror").

1. **Snapshot Upper Strokes:** Before Stage 4, call `const upperStrokes = strokes.slice()`.
2. **Fine High-Frequency Liquid Distortion:**
   ```js
   const mirrorWaveX = (y, x) => {
     const dt = clamp((y - HORIZON_Y) / 290, 0, 1);
     return Math.sin(y * 0.46 + x * 0.018) * lerp(0.7, 4.4, dt)
          + Math.cos(y * 0.92 - x * 0.013) * lerp(0.4, 2.2, dt)
          + Math.sin(y * 0.19 + x * 0.008) * lerp(0.4, 2.0, dt);
   };
   ```
   When mirroring any polygon (`invertPolyForLake`), **subdivide every edge to ~4px
   vertical steps** before applying `mirrorWaveX(my, x)` and `MIRROR_SCALE_Y = 0.86`.
3. **Mirror in Exact Painter's Order:**
   - Inverted sky gradient wash (slightly deeper wet tone) + mirrored sun bloom +
     static mirrored cloud wisps (`Brush 2`, stretched `1.24×` wide, `0.56×` tall).
   - Mirrored mountain silhouettes AND their clipped 3D sunlit/shadowed facets (`alpha * 0.68`,
     gradually Fresnel-deepened toward `#0c1a30` down the lake), plus mirrored snow/rock
     dabs stretched horizontally (`Brush 8` + `Brush 2`, `1.36–1.88×` wide, `0.36–0.56×` tall).
   - Mirrored woodland crowns ONLY (`st.kind === 'brushDab'`, **skip smooth base polygons**
     so the reflected shoreline retains the jagged organic tree silhouettes!).
4. **Optical Water Surface Layering:**
   - Vertical **Fresnel depth glaze** (`rgba(24,42,66,0.00)` at horizon → `rgba(7,16,30,0.31)`
     at bottom).
   - **Horizontal liquid edge-slicing:** Along all mirrored mountain ridge flanks, interleave
     horizontal `Brush 8` strokes pulling sky-water across the ridge edge and mountain tone
     outward into the open pass.
   - **Wind Cat's-Paw Calm vs. Breeze Zones:** Modulate 360 perspective-scaled **paired 3D
     wavelets** (`Brush 8` dark shaded wave trough at `y + h*0.52` + luminous sky/sun-catching
     crest at `y`) by a diagonal `breezeStrength(x, y)` field, leaving glassy mirror pockets
     where reflected mountains shine cleanly through.
   - Molten golden sun-glitter funnel (`Brush 2` + 46 crisp `impasto` diamond sparkles) +
     crisp dark/lit horizon shoreline contact line.

---

## 5. Grounded Architecture, Stone Bridges, Waterfalls, Piers & Clinker Boats

1. **Mountain Sanctuary / Cottage:**
   - Ground into a battered mossy stone foundation (`ishigaki`) with 3D stepped stairs + coping.
   - **Never split lighting down the vertical center!** Apply smooth left-to-right warm
     sunset falloff (`Brush 2` clipped dabs) across masonry and roofs.
   - Recessed eaves shadow + visible rafters (`taruki`), warm glowing shoji windows with
     wooden kick panels and crisp `kumiko` grid, raised timber veranda catching warm interior
     light spill, concave tiled roofs with curved perspective tile ribs and ridge caps.
2. **Arched Stone Bridge & Braided Gorge Waterfall:**
   - Carve a genuine split rocky gorge behind the bridge with a subtle wooded ravine and
     narrow winding mountain brook tucked organically behind the parapet (never a flat
     geometric ramp).
   - Leave **shadowed misty canyon headspace** beneath the arch ceiling above a curling
     aqua-gold waterfall lip (`y = 396`) so the falls clearly emerge *behind* the bridge.
   - Paint **5 tapering-to-flaring braided streams** (`Brush 10` aqueous veil + `Brush 1`
     aerated foam + 44 animated falling `impasto` streaks) over **asymmetrical** wet mossy
     side ledges (avoid centered rocks that punch a black H-hole down the middle).
   - End in silky horizontal `Brush 2` + `Brush 8` plunge-pool foam ribbons (never white
     polka-dot splatter stamps!) + translucent rising mist + concentric `Brush 8` cove ripples.
   - Build the bridge with a crowned parapet, 21 radiating wedge-shaped arch voussoirs +
     prominent keystone, recessed 3D stone barrel-vault ceiling with cool mist bounce light,
     weathered broken ashlar mortar courses (never continuous uniform lines), hollow 3D
     relief arches with distant mist glimpse, creeping moss cushions, and abutting granite
     outcrops blending corners seamlessly into the cliffs.
3. **Perspective Timber Pier & Clinker Rowboat:**
   - Anchor the pier into the foreground bank with a stone shore-landing step; converge
     `pierBack` and `pierFront` slightly in perspective; paint 18 individually varied
     cedar planks with dark gaps + warm sunlit edges, recessed back pilings, front round
     pilings with wet mossy water-stains, diagonal under-deck cross-bracing, mooring bollard,
     caged wrought-iron lantern, and dark vertical piling reflection ripples.
   - Build the rowboat with smooth `catmullRom` sheer & curved bilge, dark cockpit interior
     with wooden ribs, 3 sunlit seating thwarts, tapered resting oars + flat paddle blade,
     4 curved lapstrake plank seams, golden gunwale highlight, gravity-sagging hemp mooring
     rope, dark waterline contact rim, warm wood reflection ripples, and concentric meniscus rings.

---

## 6. Soaring Horizon Birds & Layered Swaying Foreground Meadow Flora

1. **Soaring 3/4-Perspective Bird Flock (`kind: 'bird'`):**
   - **Avoid:** Angular `V`/`M` lines or wide chunky wingtip forks.
   - Compose an 8–12 bird diagonal echelon spanning near-foreground (`span ~18–20px`, crisp
     dark silhouette + warm golden sunset chest/wing rim-light) to distant pass birds
     (`span ~6–8px`, atmospheric mauve-haze tint & reduced alpha).
   - Animate aerodynamic wing kinematics: wrist leads (`wBeat = sin(2*theta + phase)`),
     primary tip lags (`tipBeat = sin(2*theta + phase - 0.72)`), and the near wing sweeps
     cleanly **both above (upstroke) and below (downstroke)** horizontal.
2. **Clumped 3-Layer Meadow Grasses, Reeds, Ferns & Wildflowers:**
   - **Avoid:** Sparse straight sticks, lollipop dot-flowers on bare poles, grass sprouting
     out of boulder faces, or hard-edged oval halos on reed plumes.
   - Place **18–24 clumped tussock anchors** along shoreline contours and bottom canvas
     edges, each grounded by a soft `Brush 0` root contact shadow and containing 12–18
     `grassBlade` ribbons across **3 depth layers**: dark shadow under-tufts (36%), mid
     emerald blades (40%), and tall sunlit golden-olive backlit tips (24%).
   - Drive all foreground flora with a **coherent traveling evening-breeze wave**
     (`phase = bx * 0.0085 + tiny jitter`) and arc-preserving tip droop
     (`y += Math.abs(bend) * 0.22 * lift`) so blades flex fluidly without stretching.
   - Surround cattails with 10-blade fans of broad arching sword-leaves; paint backlit
     *susuki* reed plumes with an ultra-soft radial gradient glow + 26 fine windblown
     filaments; tuck 14-pair curved woodland ferns around tree roots/boulders; nestle
     delicate 5-petal wildflowers and 7-floret umbels strictly inside mid-layer turf.
