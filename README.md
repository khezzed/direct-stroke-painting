# Direct Stroke-by-Stroke Fine-Art Painting Skill (`direct-stroke-painting`)

A portable AI agent skill that teaches any intelligent AI how to paint **gallery-grade, living 2D landscapes, architecture, nature scenes, and 16-frame stroke-animated canvases using 100% direct stroke-by-stroke HTML5 Canvas 2D painting** — with **zero 3D engines, zero pixel buffers, and zero external images**.

Reverse-engineered and distilled from **24 zoomed-in visual refinement iterations** into a repeatable playbook so an AI can nail masterpiece quality in **1–2 passes** instead of dozens.

---

## What's Inside

```text
direct-stroke-painting/
├── SKILL.md                                  # Master skill playbook (frontmatter + 6-stage pipeline + verification loop)
├── references/
│   ├── engine-and-brushes.md                 # 11 procedural fine-art brush masks, stroke schema, Z-ordered layer-baked animation & 6-tool adaptive live artist cursor
│   ├── subject-recipes.md                    # Proven stroke recipes for clouds, 3D faceted mountains, non-triangular woodlands, wet-on-wet liquid reflections, bridges, waterfalls, piers, clinker boats, soaring 3/4 birds & swaying meadow flora
│   └── visual-critique-checklist.md          # The "24 Iterations in 1 Pass" 2x Retina defect-spotting manual
├── scripts/
│   └── capture-2x-inspect.ps1                # Windows headless Edge/Chrome 2x Retina screenshot + 6-region focal cropper
└── examples/
    ├── golden-dusk-masterpiece.html          # Complete live reference painting (~14,900 strokes, 6 adaptive painting tools, 16-frame animation & onion skin)
    └── interactive-diorama.html              # Interactive living stroke-painted diorama (Dawn/Day/Dusk/Night, Rain/Snow, clickable ripples, boat steering, lanterns, wind gusts, cranes & Web Audio)
```

---

## Core Philosophy

1. **100% Direct Stroke-by-Stroke Authoring:** Every cloud billow, mountain crag, snow ridge, drooping conifer bough, mirrored reflection stroke, bridge stone, boat strake, bird wing, and grass blade is explicitly authored in an ordered `strokes[]` array painted back-to-front on fine primed linen.
2. **Procedural Fine-Art Brushes, Not Pixel Buffers:** 11 miniature white-on-transparent brush alpha masks (steel palette knife, rock chisel, cloud cauliflower gouache, wind-shredded cirrus, drooping conifer spray, airy broadleaf spray, undulating liquid ripple filament, etc.) tinted on demand.
3. **Adaptive Live Painting Tools:** While watching a painting get created live, the artist tool dynamically switches and scales across a **Wide Flat Wash Brush**, **Soft Mop Brush**, **Tempered Steel Palette Knife**, **Foliage Fan Brush**, **Scaled Round Oil Brush**, and **Sharpened Artist Colored Pencil** — matching each stroke's exact thickness, angle, and live pigment color.
4. **2× Retina Self-Critique Loop:** Deterministic `?pct=0..1` and `?anim=1&f=0..15` query hooks paired with automated 2× focal close-up cropping eliminate blind-coordinate artifacts in a single polish pass.

---

## How to Use With Any AI

### Antigravity / Claude Code / Codex / Cursor / Gemini CLI
Copy this repository folder into your global or workspace skills directory:
- **Antigravity (Global):** `~/.gemini/config/skills/direct-stroke-painting/`
- **Workspace / Project:** `.agents/skills/direct-stroke-painting/`

### Any Chat AI (Claude, ChatGPT, Gemini, etc.)
Paste or attach `SKILL.md` together with the three files in `references/` into your prompt, then describe the scene you want painted stroke-by-stroke.

---

## Try the Reference Paintings Locally

- Open [`examples/golden-dusk-masterpiece.html`](./examples/golden-dusk-masterpiece.html) directly in any modern browser to watch all ~14,900 strokes get painted live with adaptive artist tools and transition seamlessly into the 16-frame animated loop.
- Open [`examples/interactive-diorama.html`](./examples/interactive-diorama.html) to explore the interactive living diorama with real-time Dawn / Day / Dusk / Night stroke palettes, painted Rain & Snow, clickable ripples, steerable clinker rowboat, toggleable lanterns, interactive wind gusts, cranes, and synthesized ambience.
