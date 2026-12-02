<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: Can Godot 4.7 Forward+ build the Retro Rendering frame and hold the 3:1 shade gap? -->
<!-- Date: 2026-11-30 -->

# Retro look + shade gap — engine prototype

**Status:** concluded 2026-11-30: PROCEED (see REPORT.md). Steam Deck frame time still NOT ASSESSED.

## Hypothesis

Godot 4.7.2 Forward+ can produce the Retro Rendering frame (`design/gdd/retro-rendering.md` rule 1). The frame is a 270-line world with per-vertex light, vertex snap with affine UVs, and depth fog. The post chain is Brightness, then vibrance, then 5-bit Bayer dither, then a nearest upscale, then a linear-light CRT. The hypothesis holds if three things are true:

- Lit and Shade Water keep **C ≥ 3.0** (Formula 5) in every AC-12 capture.
- Moving shade wedges keep a hard, readable edge through the dither (Shade Sweet Spots Open Question 5).
- The frame fits the 16.67 ms budget.

## How to run

```bash
/Applications/Godot.app/Contents/MacOS/Godot --path prototypes/retro-shade-concept --windowed --resolution 1280x800
```

- **Look and move:** arrows look; WASD moves.
- **Time:** `[` and `]` step the time 15 minutes back or forward. `T` toggles a time-lapse. `1`–`4` jump to Sunrise, Day, the last minute of Sunset, and Night.
- **Settings:** `B` cycles Brightness (0.8 / 1.0 / 1.2), `C` toggles the CRT, `V` steps through the vibrance levels, `Y` toggles the YAK LOCKED blur, `F` toggles vertex wobble and `H` toggles dither.
- **Tests:** `G` tints the test cube. `P` spawns 500 tinted cubes as a stress test.

Scripted measurements, which write the PNGs and `results.tsv`:

```bash
/Applications/Godot.app/Contents/MacOS/Godot --path prototypes/retro-shade-concept --windowed -- --capture --out=<absolute path to production/qa/evidence>
```

Steam Deck frame-time run (AC-31, tint cost and the GPU-timer check), added 2026-11-30. It needs Vulkan GPU timers, so on this Mac it only proves the run works. The full steps are in [STEAM-DECK-TEST.md](STEAM-DECK-TEST.md).

```bash
./retro-shade.x86_64 --fullscreen -- --perf [--taps=4] [--lights=2] [--secs=60] [--wedges=128] [--out=<dir>]
```

The perf run also covers what ADR-0001's Deck acceptance asks for (`docs/architecture/adr-0001-rendering-pipeline.md`, Status):
- shade is drawn inside the water shader (`shaders/water_shade.gdshader`) with 128 wedges;
- every land mesh carries live tint uniforms;
- the debug HUD is hidden during the 60 s sample;
- `Sky.radiance_size` is 32, plus a moving-clock segment.

`--capture --water-shade` re-runs the captures with the water-shader shade into a `water-shade/` subfolder.

It writes `perf_<date>-<time>_taps<N>_lights<N>.tsv` (with `_frames.tsv` and `_frame.png`) to `--out`. Without `--out`, the files go next to the exported binary, or to `user://` when run from the editor. The export preset is `export_presets.cfg` (Linux x86_64, output to the gitignored `build/linux/`).

## How it is built

The frame is built from four SubViewports, rendered in this order:

| Viewport | Size | What it does |
|---|---|---|
| world | W_int × 270 (Formula 1) | Renders the 3D world |
| blur | internal size | YAK blur, horizontal pass |
| post | internal size | YAK blur vertical pass, then Brightness, vibrance and dither |
| out | window size | Nearest upscale, then the UI, then the CRT pass on a `hint_screen_texture` |

Water and shade use an unshaded shader lit only by the key's water light. Land uses `render_mode vertex_lighting`, snaps vertices in `vertex()` (Formula 7), applies affine UVs through the UV × w trick, and takes the per-object tint (rule 18) as `ALBEDO × (1 − w)` plus `EMISSION = tint × w`.

## Findings so far (2026-11-30, Apple M3 Pro, Metal)

Evidence is in `production/qa/evidence/retro-shade-2026-11-30/`: the PNGs and `results.tsv`.

| Question | Result |
|---|---|
| **AC-12 shade gap** | **PASS** on the 8×8 patch with a 3-pixel inset, in all 30 captures: 24 at 1280×800 and 6 at 1920×1080 with CRT on and Brightness 0.8. The worst is **C 3.065** (Sunset, 1920×1080, Brightness 0.8, CRT on), and the worst at 1280×800 is 3.080. This matches the GDD's simulated 3.04–3.10. |
| **AC-12 geometry** | **The AC as written cannot be measured at 25 m.** At the 1.15 m kayak eye height and 72° FOV, a wedge spanning 20–30 m is only **3 internal rows** tall, and an 8×8 patch with a 3-pixel inset needs 14. So the strict patch was measured on a 6–14 m wedge (19 rows). The 25 m wedge only allows a 1-row patch, and there C reads 2.988–3.006 in 3 cases. That is the uncancelled bias of one Bayer row, not a real gap loss. The AC needs a rewrite: measure at whatever distance gives 14 or more rows, since C does not depend on distance inside the fog-free range. |
| **Shade readability (design)** | From kayak eye height, wedges beyond about 15 m flatten into thin horizontal bands of 1–4 rows (see `oq5_wedges_*.png` and `key_*.png`). They stay hard-edged and do not crawl, but whether they read as "a spot to cast at" is the owner's call. |
| **AC-2 palette read-back** | **PASS**: all 7 colours read back exactly, with 0/255 deviation. The linear tonemapper with exposure 1.0 passes sRGB through untouched. |
| **AC-25 CRT over the HUD** | **PASS**: Label Cream on a scanline row reaches **10.5:1** against Plate. The AC needs ≥ 4.5:1 and the GDD expected 8.7:1. |
| **OQ2 (a): per-vertex light in Forward+** | **Yes.** An Ember omni light 1 m above an 8 m quad gives no hotspot with `vertex_lighting` (centre Y 0.0008, the same as 2 m out). The per-pixel control gives centre 0.80 against 0.22. |
| **OQ2 (b): `scaling_3d_mode` NEAREST at 270 / height** | **Accepts non-whole scales.** At 1080p, every row run is exactly 4 pixels. At 1280×800 the runs are 3 and 2 (a 2.96 ratio), and at 1440p they are 5 and 6. Whether a `CompositorEffect` runs at the scaled size was **not tested**: the prototype uses a SubViewport chain instead, which gives an exact W_int × 270 grid and runs the post pass at internal resolution. |
| **OQ2 (c): depth fog, radial or view depth?** | **Not view depth.** Fog grows toward the screen edges. On a wall 100 m away, f is 0.443 at the centre and **0.901 at 48.5° off-axis**. Radial distance would predict 0.80 at the edge, so Godot's depth fog is at least as strong as radial. Formula 4 holds either way, with very little spare margin off-axis, so the ADR should use radial distance and check the edge case. |
| **OQ2 (d): affine mapping** | **Works** through the UV × w trick (the dock texture warps). Judge it visually with `F`. |
| **OQ2 (e): HDR output** | **Off by default** (`display/window/hdr/request_hdr_output` = false). |
| **Frame time / AC-31** | **NOT ASSESSED.** `RenderingServer` GPU timers return 0 on Metal. Wall-clock frame time is about 8.5 ms median in every configuration, which matches a 120 Hz display cadence, so it cannot isolate the post cost. The first build's full-resolution 64-tap blur cost about 10 ms; the internal-resolution separable blur is no longer visible above the noise. This needs a Steam Deck (Vulkan GPU timers) or a Linux or Windows machine. |
| **Per-object tint cost** | No measurable difference with 500 tinted cubes on the M3 Pro (8.39 ms against 8.39 ms median). The Deck cost is NOT ASSESSED. |

### Prototype shortcuts to keep in mind

- The HUD text in the captures lags the settings by up to 0.25 s, so some captures show stale values. The measurements read the pixels, not the HUD.
- The blur passes store sRGB-encoded 8-bit values between passes. Production may want a linear or 16-bit target.
- No Interior zones, kayak, fishing or real art.
