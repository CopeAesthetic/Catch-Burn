<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: Can Godot 4.7 Forward+ build the Retro Rendering frame and hold the 3:1 shade gap? -->
<!-- Date: 2026-11-30 -->

# Concept Prototype Report: Retro look + 3:1 shade gap (engine)

> **Date**: 2026-11-30
> **Prototype Path**: Engine (Godot 4.7.2, Forward+, Metal on an Apple M3 Pro)
> **Concept File**: design/gdd/game-concept.md
> **Design sources**: design/gdd/retro-rendering.md, design/gdd/shade-sweet-spots.md, design/art/art-bible.md
> **Requested by**: production/gate-checks/gate-technical-setup-2026-11-30.md (Concerns 6; "Required before or alongside the Godot engine prototype")

---

## Hypothesis

Godot 4.7 Forward+ can produce the Retro Rendering frame (rule 1), with these parts:
- a 270-line world with per-vertex light, vertex snap and affine UVs, and depth fog;
- a post pass of Brightness, then vibrance, then 5-bit Bayer dither, followed by a nearest upscale and a linear-light CRT.

The hypothesis holds if three signals all come true:
- Lit and Shade Water measure **C ≥ 3.0** (Formula 5) in every AC-12 capture.
- Moving shade wedges stay hard-edged and readable through the dither (Shade Sweet Spots Open Question 5).
- The frame fits 16.67 ms, with the post pass, upscale and CRT costing no more than 1.0 ms (AC-31).

---

## Riskiest Assumption Tested

The riskiest assumption was that a post pass and CRT done in linear light, at the internal resolution, would keep the gap at 3:1 or better in the worst case: Brightness 0.8, CRT on, at the Sunset key. The design doc's own margin there is only about 0.03 to 0.06.

**It held.** The worst measured C was **3.065** (Sunset, 1920×1080, Brightness 0.8, CRT on). The worst at 1280×800 was 3.080. Both sit inside the design doc's simulated 3.04 to 3.10.

---

## Approach

A standalone Godot project in `prototypes/retro-shade-concept/`, built in one session with two iterations.

The frame is a chain of SubViewports:

| Viewport | Size | What it does |
|---|---|---|
| world | W_int × 270 (Formula 1) | Renders the 3D world |
| blur | internal size | YAK blur, horizontal pass |
| post | internal size | YAK blur vertical pass, then Brightness, vibrance and dither |
| out | window size | Nearest upscale, then the UI, then the CRT on `hint_screen_texture` |

The scene has:
- a flat pond in the North East Lit and Shade Water colours;
- six placeholder trees whose wedges come from the Formula 2 sun and Shade Formula 1;
- the four North East light keys (Formula 3) and depth fog from 32 to 180 m;
- a per-object tint cube (rule 18).

A scripted capture mode (`-- --capture`) writes every screenshot and measurement to `production/qa/evidence/retro-shade-2026-11-30/`, with the measurements in `results.tsv`.

The first iteration ran the YAK blur as a 64-tap 2D pass at full window resolution. It cost about 10 ms a frame. The second iteration moved the post pass to internal resolution with a separable 8-tap blur, as the design doc specifies.

**Path chosen:** Engine.
**Reason for path:** The question is whether *Godot 4.7* renders this look and keeps the gap. Only the shipping engine can answer that, and it was already installed and pinned.

**Shortcuts taken (intentional):**
- Hardcoded values; placeholder cones and cylinders instead of art.
- No kayak, fishing, HUD (beyond one Label Cream strip on a Plate for AC-25), audio, save, menus or Interior zones.
- The blur passes store 8-bit sRGB values between passes.
- The HUD text in the captures lags by up to 0.25 s, so some captures show stale values. The measurements read pixels, not the HUD.

---

## Result

**Measured** (`results.tsv`):

| Check | Result |
|---|---|
| AC-12, shade gap | **PASS in 30 of 30** captures on an 8×8 patch with a 3-pixel inset (the 6–14 m wedge): 24 at 1280×800 (3 keys × Brightness 0.8/1.2 × CRT off/on × vibrance 0/1.0), and 6 at 1920×1080 with CRT on and Brightness 0.8. Worst C 3.065. |
| AC-12, as written | **Cannot be measured at 25 m.** At the 1.15 m kayak eye height and 72° FOV, a wedge spanning 20–30 m is **3 internal rows** tall, and the 8×8 patch with a 3-pixel inset needs 14. A 1-row patch there reads 2.988–3.006, but that is one Bayer row's uncancelled bias, not a lost gap. C does not depend on distance inside the fog-free range. |
| AC-2, palette read-back | **PASS**: 7 of 7 colours exact (0/255). The linear tonemapper with exposure 1.0 passes sRGB through untouched. |
| AC-25, CRT over the HUD | **PASS**: Label Cream on a scanline row reaches 10.5:1 against Plate (needs ≥ 4.5; the design doc expected 8.7). |
| OQ2 (a), per-vertex light in Forward+ | **Honoured.** Under an Ember omni light 1 m above an 8 m quad, `vertex_lighting` gives centre Y 0.0008, the same as 2 m out, with no hotspot. The per-pixel control gives 0.80 against 0.22. |
| OQ2 (b), `scaling_3d_mode` NEAREST at 270/height | **Accepts non-whole scales.** Row runs are exactly 4 at 1080p, 3 and 2 at 1280×800 (2.96), and 5 and 6 at 1440p. `CompositorEffect` at the scaled size was **not tested**: the SubViewport chain was used instead. |
| OQ2 (c), depth fog | **Distance-based, not view depth.** On a wall 100 m away, f is 0.443 at the centre and **0.901 at 48.5° off-axis**, where radial distance predicts 0.80. Formula 4 holds, with very little spare margin off-axis. |
| OQ2 (d), affine UVs | **Work** through the UV × w trick. |
| OQ2 (e), HDR output | **Off by default** (`display/window/hdr/request_hdr_output` = false). |
| AC-31, frame budget | **NOT ASSESSED.** `RenderingServer` GPU timers return 0 on Metal, and wall-clock frame time sits at about 8.5 ms median in every configuration (the 120 Hz display cadence), so the post cost cannot be isolated. Needs a Steam Deck. |
| Per-object tint cost | No measurable difference on the M3 Pro (500 tinted cubes: 8.39 ms against 8.39 ms median). Deck cost **NOT ASSESSED**. |

**Owner playtest (one internal tester, the owner):**
- Hypothesis: **CONFIRMED**.
- Far wedges (beyond about 15 m) read as cast spots, even though they are thin bands from kayak height.
- Dusk reads as dusk. This closes Retro Rendering Open Question 6: the water stays bright and the amber sky and fog carry the mood.
- Best and worst moment: the owner said it is too early in the build to judge either. No broken moment was reported.
- Surprise: none.

---

## Metrics

| Metric | Value |
|--------|-------|
| Path used | Engine |
| Iterations to playable | 2 (the first had a full-resolution blur; the second runs the post pass at internal resolution) |
| Prototype duration | One session, about half a day |
| Playtesters | 1 internal (the owner) / 0 external |
| Feel assessment | Far wedges read as cast spots from 1.15 m eye height; Dusk reads as dusk with noon-bright water; no crawl or edge break reported |
| Hypothesis verdict | CONFIRMED on look and shade gap; frame budget NOT ASSESSED (no Deck) |

---

## Recommendation: PROCEED

The look and the shade gap work in Godot 4.7.2 as the design doc specifies them:
- Every capture of the 3:1 guarantee passes, with the margins the design doc predicted.
- The palette comes out exact, and the CRT keeps the HUD readable.
- Four of Open Question 2's five engine unknowns are answered, and the fifth was routed around with a SubViewport chain that works.

The owner judged the far wedges readable and Dusk right. The owner's words: "I'd like to see more of where this is going before a verdict to pivot or kill."

The one open number is Steam Deck frame time (AC-31). It is a hardware access gap, not evidence against the approach. It must be run before the rendering ADR is accepted.

---

## Director Review

CD-PLAYTEST skipped (lean mode, `modes.rigor: standard` resolves `review_mode: lean`). The recommendation stands unreviewed by the creative director.

---

## If Proceeding

- **Core tuning values confirmed:**
  - The North East light keys pass in the worst case: Sunrise 3.08, Day 3.11 and Sunset 3.065 measured at 1080p.
  - `fog_start_m` 32, `snap_step_px` 1.5, `crt_mean_dark` 0.08 and `crt_line_max` 0.4 can all stay as they are.
- **Assumptions confirmed:**
  - Per-vertex light exists in Forward+.
  - The linear tonemapper passes the art bible's hex values through untouched.
  - A linear-light CRT keeps the gap.
  - Vibrance does not move C.
  - The HUD survives the CRT.
- **Assumptions disproved:**
  - AC-12's 25 m patch geometry is impossible at kayak eye height.
  - The design doc treats "radial or view depth" as interchangeable. In fact Godot's depth fog is distance-based and slightly stronger than radial off-axis.
- **Emergent findings:** running post at full resolution is about 10 ms on an M3 Pro, so the internal-resolution post pass is a hard requirement for the ADR, not just tidiness.

**Design-doc follow-ups (not made here):**
- Rewrite Retro Rendering AC-12 to measure at a distance that gives 14 or more rows (about 6–14 m).
- Note the off-axis fog finding in Formula 4.
- Mark Open Question 6 closed and Open Question 2 (a), (b), (c), (e) answered.
- Answer Shade Sweet Spots Open Question 5 (moving wedges read through the dither).

**Next steps:**
1. Run the Steam Deck frame-time check: AC-31, the tint cost and the GPU-timer numbers.
2. `/architecture-decision` for the rendering pipeline: SubViewport chain, internal-resolution post, depth fog, vertex lighting.
3. The design-doc follow-ups above, with the gate's stale-header fixes, then `/review-all-gdds`.
4. Owner decisions from the gate: Save/Load at MVP, MVP date against scope, the stage. Then `/create-architecture`.

---

## Lessons Learned

- **What assumptions were broken by actually building this?**
  AC-12 was written without checking how tall a 25 m wedge is at 270 lines from 1.15 m. A one-line angle calculation would have caught it.

- **What surprised us that didn't show up in the brainstorm?**
  - Godot's GPU timers return 0 on Metal, so performance cannot be measured on the owner's Mac at all.
  - Depth fog is distance-based, not view depth.

- **What would we test differently next time?**
  - Build the capture harness with the measurement geometry checked first, before writing any capture.
  - Plan performance work on Vulkan hardware (the Deck or a Linux or Windows machine) from the start.

---

> *Prototype code location: `prototypes/retro-shade-concept/`*
> *This code is throwaway. Never refactor into production.*
