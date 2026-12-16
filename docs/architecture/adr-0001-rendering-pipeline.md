# ADR-0001: Rendering Pipeline: Retro Frame in Godot 4.7 Forward+

## Status
Accepted

**Acceptance condition.** This ADR moves to Accepted only when all four of these are recorded in `production/qa/evidence/`:

1. **AC-31, split in two** (Retro Rendering AC-31; platform decision 2026-12-14, P3). The scene is a home-pond stand-in at Dusk, with YAK LOCKED, CRT on and Vertex wobble on, profiled for 60 s. If a run fails, rule 17's steps are applied in order and the run is repeated.
   - **1a (interim).** At 1920×1080 on the owner's M3 Pro with vsync off, frames are at or under 16.67 ms at the 99th percentile.
   - **1b (owed).** On a GTX 1060-class Windows PC under Vulkan (Godot's Windows default through 4.7.2, `modules/rendering.md`), the blur, post, upscale and CRT passes together average at or under 1.0 ms of GPU time per frame, read from per-viewport GPU timers.
2. **The tint cost is measured on min-spec PC hardware (owed).** The AC-31 scene runs with every world mesh on the tint-capable land shader, as production will. The record also gives the median and p99 frame-time difference between 500 cubes with the tint instance uniforms (`tint_w` 0.25) and 500 cubes without them. On the M3 Pro that difference was 8.39 ms against 8.39 ms, and that result stands in the interim. On a min-spec PC it is NOT ASSESSED.
3. **The shade drawing chosen here is re-measured.** The prototype drew shade as a separate mesh, and this ADR draws it in the water shader instead (Decision §5). So AC-12's 30 captures are repeated with the water-shader shade, and C ≥ 3.0 must hold in every capture. The AC-31 run in condition 1 includes `max_casters` (128) wedges on screen. The Mac can run the AC-12 part.
4. **Off-axis fog at casting range is checked** (Decision §7). A Lit Water surface at `cast_max_m` (29.9 m) at the left and right frame edges and at the corners reads `f` = 0 at 1280×800 and at 1920×1080. If it does not, the Risks mitigation is applied before acceptance. The Mac can run this check.

This ADR is Accepted once 1a, 3 and 4 are recorded. 1b and 2 are owed evidence: they need a Windows PC, because Godot's `RenderingServer` GPU timers return 0 on Metal, and they must be recorded before any build goes to an outside tester (platform decision 2026-12-14, P3). The Steam Deck run moves to the Linux/Deck milestone. Run `/architecture-decision accept ADR-0001` when 1a, 3 and 4 are in.

## Date
2026-11-30

## Last Verified
2026-11-30. Checked against Godot 4.7.2 (installed and pinned), the engine prototype `prototypes/retro-shade-concept/` (concluded PROCEED 2026-11-30) and `design/gdd/retro-rendering.md` (Approved 2026-11-22).

## Decision Makers
Owner (technical director role, solo studio), with Claude through `/architecture-decision`. The owner confirmed the assumptions, the Foundation layer and the water-shader shade on 2026-11-30. The `godot-specialist` validated the draft. TD-ADR was skipped in lean review mode.

Amended 2026-12-16 on the acceptance of ADR-0009 to ADR-0015 (owner, as written); additions only, no decision reversed. The accepting ADR is the source for each:
- ADR-0009: the Risks line's fallback "then `max_local_lights` 4 → 2" is decided there (`LocalLights`, export feature tags `retro_fallback_1/2`).
- ADR-0011: Key Interfaces gain `RetroFrame.register_ui_frame` and `is_in_view`.
- ADR-0014: the world SubViewport sets `audio_listener_enable_3d = true` once ADR-0014's verification item 3 confirms it.

## Summary
Retro Rendering's fixed frame order (a 270-line world, an internal-resolution post pass, a nearest upscale, a native-resolution UI and a linear-light CRT) has to be built in Godot 4.7.2 Forward+. The build must keep the 3:1 shade gap and fit the post pass, upscale and CRT into 1.0 ms of GPU time on a Steam Deck. This ADR builds that frame from an explicit chain of SubViewports at W_int × 270, not from `scaling_3d_mode` or a `CompositorEffect`. All world geometry uses one custom vertex-lit spatial shader, which carries the snap, affine UVs and tint. Water and shade use one unshaded flat-colour shader that draws the shade wedges itself. The environment uses the linear tonemapper at exposure 1.0 and depth fog from 32 m to 180 m.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (stable, official), Forward+ renderer |
| **Domain** | Rendering |
| **Layer** | Foundation (owner decision 2026-11-30, matching the Retro Rendering GDD's quick reference; no `architecture.md` layer map exists yet) |
| **Knowledge Risk** | HIGH. 4.5, 4.6 and 4.7 are all after the LLM cutoff (VERSION.md) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `modules/rendering.md` (incl. "Low-Resolution Retro Rendering", verified 2026-11-17), `breaking-changes.md`, `deprecated-apis.md`; prototype `REPORT.md`, `README.md`, shaders and `main.gd` (as evidence only); `production/qa/evidence/retro-shade-2026-11-30/results.tsv` |
| **Post-Cutoff APIs Used** | None that are new after 4.3. The 4.6 glow move and the 4.7 stretch defaults are relevant because this ADR pins glow off and stretch `disabled` explicitly. `display/window/hdr/request_hdr_output` relates to 4.7's HDR output; it was measured `false` by default, and this ADR keeps it false |
| **Verification Required** | (1) Steam Deck AC-31 and the tint cost (acceptance conditions 1–2). (2) AC-12 with water-shader shade, and off-axis fog at casting range (conditions 3–4). (3) No frame of lag between the world SubViewport and the window. (4) The CRT on `hint_screen_texture` in the topmost CanvasLayer of the root viewport sees every lower layer. (5) The water shader's wedge data (a uniform array or a data texture) holds `max_casters` quads. (6) The root viewport, which has no Camera3D, renders no 3D. Items 3–6 are verified in the first rendering story; each one's fallback is in Risks |

> **Deliberate departure from the engine reference.** `modules/rendering.md` lists "manual viewport chains instead of Compositor for post-processing" as a common mistake, and `deprecated-apis.md` lists the same pattern. This ADR chooses a SubViewport chain on purpose. That advice concerns post effects at the 3D buffer's own size. Here the post pass must run on an exact W_int × 270 integer grid, and Godot only provides that grid as a SubViewport. A `CompositorEffect` at the `scaling_3d` size was never tested, and Alternative 1 explains why it cannot produce Formula 1's width. **Do not "fix" this chain into a Compositor without superseding this ADR.**

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | None. This is the first ADR; `docs/architecture/` holds no other ADR (scanned 2026-11-30) |
| **Enables** | ADR (to write): `max_local_lights`, i.e. per-vertex local lights under Forward+, the 4 → 2 Deck fallback and how lights are culled per profile (rule 3, rule 17). ADR (to write): Interior light-profile switch, i.e. one Environment swapped at the zone boundary versus light layers and cull masks, plus the in-door camera frame (rule 13). ADR (gate list #4): scene structure and loading, which must place gameplay 3D under this ADR's world SubViewport |
| **Blocks** | Every Retro Rendering story, plus the drawing stories of Shade Sweet Spots (the wedge handoff) and Interaction (E) (the tint). No epics or stories exist yet (`production/epics/` is absent) |
| **Ordering Note** | The two follow-up ADRs extend this frame and do not replace it. Either may be written while this ADR is still Proposed. Neither may be Accepted before this one |

## Context

### Problem Statement
Retro Rendering (`design/gdd/retro-rendering.md`, Approved) defines a fixed frame (rule 1). Its world is always 270 lines tall at a width that follows the window (Formula 1). The world is lit per vertex and snapped to a coarse grid, with affine textures and fixed fog. The post pass runs on the world only, in this order: blur, Brightness, vibrance, then 5-bit Bayer dither. Then come a nearest-neighbour upscale, a UI drawn at native resolution with no world effects, and an optional CRT in linear light over everything. The art bible's one gameplay-critical promise is a 3:1 contrast between Lit and Shade Water at casting range. It must hold through all of that at Brightness 0.8 with the CRT on, where the GDD's own margin is only about 0.03–0.06.

The GDD hands the engine choices to an ADR by name (rule 3, rule 13 and Open Question 2 (a)–(e)). The Technical Setup gate (2026-11-30, CONCERNS) put this ADR first, gated by the engine prototype. The prototype concluded PROCEED on 2026-11-30 and answered four of the five engine questions. It routed around the fifth (whether a Compositor runs at the scaled size) with a SubViewport chain. Production code cannot start until the pipeline is fixed.

### Constraints
- **Engine:** Godot 4.7.2, Forward+, GDScript (`project.yaml`). The engine reference is silent on several points this frame relies on. Each such point is marked **NOT SOURCEABLE** below and backed by prototype evidence or a verification item. None is filled in from memory.
- **Performance:** 60 fps on min-spec Mac (M1) and PC (GTX 1060-class) at 1080p (`project.yaml` `frame_budget_ms` 16.67; platform decision 2026-12-14). Within that, post, upscale and CRT get ≤ 1.0 ms of GPU time (AC-31). A full-resolution post pass cost about 10 ms on an M3 Pro (prototype iteration 1), so internal-resolution post is a hard requirement.
- **Measurement:** GPU timers return 0 on Metal, so the Mac cannot measure GPU cost. GPU-time acceptance runs on a Windows PC under Vulkan. The Mac gives frame time only (interim, platform decision 2026-12-14, P3).
- **No quality settings** (rule 17). The 270-line height, dither, fog and the shade gap are the same on every platform.
- **Data-driven:** every tunable in the GDD's Formulas lives in a render config resource and in per-region light profile resources, never in code (coding standards; GDD Formulas preamble).
- **Solo developer, tight schedule.** About 220 h remain to the MVP date (gate report). The pipeline must be small and must not need a rendering backend of its own.

### Requirements
- Exact W_int × 270 internal grid at every window size, with the integer computation of Formula 1. Bars outside 4:3–21:9.
- World post (blur H, blur V, Brightness, vibrance, dither) at internal resolution, in linear light, with the dither fixed to the internal grid.
- UI at native resolution, untouched by any world effect (AC-1). CRT over the finished frame, UI included, in linear light (rule 12, AC-25).
- The art bible's hex values come out exactly (AC-2). No shadows, glow, auto-exposure, screen-space effects, anti-aliasing or HDR output (AC-3).
- Per-vertex light, vertex snap and affine UVs on world geometry (rules 3 and 8). The water plane and shade are never snapped.
- Shade drawn exactly where Shade Sweet Spots' test says, on water only, flat, with hard edges (rule 5; Shade rule 3, AC-13).
- Per-object tint, before fog, never on water or shade (rule 18, AC-33).
- Post, upscale and CRT ≤ 1.0 ms GPU, and frame p99 ≤ 16.67 ms on the Deck (AC-31).

## Decision

**Build the frame as an explicit chain at internal resolution, owned by one `RetroFrame` scene.** The chain is a world SubViewport, two post SubViewports and the root viewport, the last of which draws the upscale, the UI layers and the CRT. All world surfaces use exactly two custom shaders: a vertex-lit land shader and an unshaded water shader.

### 1. Frame order (rule 1)

| Step | Where | Size | What |
|---|---|---|---|
| 1. World pass | `WorldViewport` (SubViewport) | W_int × 270 | Forward+ 3D: per-vertex light, tint, snap and affine (land shader); flat water and shade (water shader); depth fog; sky. MSAA, screen-space AA and debanding off |
| 2a. Blur H | `BlurViewport` (SubViewport, one full-rect ColorRect) | W_int × 270 | YAK LOCKED blur, horizontal pass, in linear light (Formula 6). **Not rendered while σ = 0**: the viewport's update mode is set to disabled, and the post shader reads the world texture directly |
| 2b. Post | `PostViewport` (SubViewport, one full-rect ColorRect) | W_int × 270 | Blur V (when σ > 0), then Brightness, vibrance, sRGB encode and 5-bit 4×4 Bayer dither on the integer internal pixel (Formulas 6, 8) |
| 3. Upscale | Root viewport, bottom CanvasLayer: TextureRect, nearest filter | Formula 1's used rectangle | The post texture stretched nearest-neighbour to the used rectangle. Black bars outside it |
| 4. UI | Root viewport, CanvasLayers above the upscale | Native | HUD, banner, phone, menus, prompts, fades. Laid out inside the used rectangle |
| 5. CRT | Root viewport, topmost CanvasLayer (`layer` 110, `UILayers.CRT`, above Scene Flow's cover at 100; ADR-0007): full-rect ColorRect | Native | When on: reads `hint_screen_texture`, decodes from sRGB, darkens the line rows in linear light, and re-encodes (Formula 8). When off: the node is hidden |

The SubViewports are created in the order world, then blur, then post, and the prototype ran them correctly in that order. Whether Godot guarantees same-frame ordering between chained SubViewports is **NOT SOURCEABLE** (see verification item 3).

**Viewport properties.** These are set in code on the chain's own viewports, because project anti-aliasing settings reach only the root viewport:
- `WorldViewport` uses `own_world_3d = true`, as in the prototype. Gameplay physics queries and camera lookups go through `RetroFrame.get_world_viewport()`, never through the root viewport's world. `msaa_3d`, `screen_space_aa`, `use_taa` and `use_debanding` are all off.
- `BlurViewport`, `PostViewport` and the root viewport set `disable_3d = true`, which settles verification item 6 if it works as expected.

The godot-specialist gave both of these from memory; they are **NOT SOURCEABLE** in the reference and are checked in the first rendering story. ViewportTextures are assigned in code, not saved in a `.tscn`, so they need no `resource_local_to_scene`.

### 2. Internal resolution (rule 2, Formula 1)
`RetroGrid.compute(window_size)` is a pure static GDScript function that uses integer arithmetic only. It returns `w_int`, `h_int` (270), the used rectangle, `scale` and `scale_x` (AC-4). `RetroFrame` recomputes the grid on the root viewport's `size_changed`. It then resizes all three SubViewports to `w_int × 270`, sizes the upscale TextureRect to the used rectangle, and pushes `internal_size` to the shaders.

`scaling_3d_mode` and `scaling_3d_scale` are **not used**. The prototype measured `SCALING_3D_MODE_NEAREST` and found it accepts non-whole scales (row runs 3/2 at 1280×800, 5/6 at 1440p). It is still rejected because a scale-derived width cannot reproduce Formula 1's integer `W_int` (Alternative 1).

### 3. Environment and project settings (rule 3, AC-2, AC-3)
- **Renderer:** `rendering/renderer/rendering_method` = `forward_plus`. The project's MSAA 3D, screen-space AA and debanding are all off, and so is every chain viewport's own copy of those settings (§1). `rendering/textures/canvas_textures/default_texture_filter` = nearest.
- **Window:** `display/window/stretch/mode` = `disabled`, set explicitly, because 4.7 changed the default for new projects to `canvas_items` / `expand` (`breaking-changes.md`). The root viewport is the window in screen pixels, so the UI is native. UI scale is Settings & Input Formula 5's job, decided in the UI ADR, not here. `display/window/hdr/request_hdr_output` stays `false`, the measured default. How `display/window/dpi/allow_hidpi` behaves on macOS Retina is **NOT SOURCEABLE**; the prototype set it `false`.
- **WorldEnvironment** (in the world SubViewport):
  - `tonemap_mode = TONE_MAPPER_LINEAR` with `tonemap_exposure = 1.0`. The reference says linear "does not modify color data", and AC-2 read back 7 of 7 colours with 0/255 deviation.
  - `glow_enabled`, `ssao_enabled`, `ssr_enabled`, `ssil_enabled` and `sdfgi_enabled` are all set false explicitly. They are already false by default.
  - `ambient_light_source = AMBIENT_SOURCE_COLOR`, with reflected light disabled.
  - `background_mode = BG_SKY` with a sky shader for horizon and zenith. There is no auto-exposure: `WorldEnvironment.camera_attributes` and `Camera3D.attributes` are both null, and AC-3's scan checks this. The godot-specialist says auto-exposure lives on `CameraAttributes.auto_exposure_enabled`; that is from memory and **NOT SOURCEABLE** in the reference.
- **Lights:** one DirectionalLight3D (sun or moon) with `shadow_enabled = false` and `light_specular = 0`. No light anywhere casts shadows. How local lights are counted, culled and assigned to profiles belongs to the follow-up ADRs.
- **Colour encoding:** light-key colours are authored as hex (sRGB). They are assigned to Environment, Light and shader `source_color` uniforms as sRGB-encoded `Color`s. The prototype stored keys in linear and called `linear_to_srgb()` before assigning, and AC-2 passed exactly. How Godot encodes these Colour properties is **NOT SOURCEABLE** in the reference; AC-2 is the guard.

### 4. Land shader: per-vertex light, snap, affine UVs, tint (rules 3, 8, 9, 18; Formula 7)
Every world mesh except the water plane uses one ShaderMaterial on `retro_land.gdshader`. That includes props, terrain, trees, the kayak, the dock and interiors.
- `render_mode vertex_lighting, specular_disabled`. The prototype showed this is honoured under Forward+: an Ember omni 1 m above an 8 m quad gave centre Y 0.0008, the same as 2 m out, with no hotspot, against 0.80 / 0.22 for the per-pixel control. The project-wide "Force Vertex Shading" setting is **not** used, because the custom shader declares the mode itself.
- **Snap (Formula 7):** in `vertex()`, compute clip = `PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0)`. When wobble is on and clip.w > 0, snap `clip.xy / clip.w` to `snap_step_px` on the W_int × 270 grid, then write `POSITION`. The prototype showed that lighting and fog still work after `POSITION` is written.
- **Affine UVs:** pass `vec3(UV * w, w)` as a smooth varying, with w = clip.w when wobble is on and 1.0 when it is off. In `fragment()`, divide. The shading language has only `flat` and `smooth`, so this is the reference's prescribed workaround.
- **Textures:** `filter_nearest_mipmap` (rule 9).
- **Tint (rule 18):** `instance uniform vec4 tint_colour : source_color` and `instance uniform float tint_w`. Then `ALBEDO = albedo × (1 − tint_w)` and `EMISSION = tint_colour.rgb × tint_w`. After vertex light this gives `lit × (1 − w) + tint × w` = `lit + (tint − lit) × w` in linear light, before the engine's fog. At `tint_w` 0 the output is the untinted colour, because the emission term is exactly 0. The prototype found no measurable cost with 500 tinted cubes on the M3 Pro; the Deck cost is acceptance condition 2.

### 5. Water and shade shader (rules 5–6; Shade Sweet Spots rule 3, Formula 2)
The pond's water plane, built by level design from the water outline, uses `retro_water.gdshader` with `render_mode unshaded`. It is never snapped and has no tint uniforms.
- Its colour is `ALBEDO = (in_shade ? shade_water : lit_water) × water_light`. Both colours come from the region profile, and `water_light` comes from the current key (Formula 3). The engine's fog still applies to unshaded materials: the prototype's fog wall used this same unshaded material.
- **In-shade test:** the shader receives Shade Sweet Spots' raw wedge list each frame, up to `max_casters` quads of 4 points in water-plane metres, plus a count. It tests the fragment's world XZ against each quad as a convex point-in-quad test with inclusive edges. That is the same region as Shade Formula 2. A fragment is in shade if any quad contains it, so the union needs no overdraw and overlap is never darker (AC-14). Only the water plane runs this shader, so shade can only appear on water (Shade AC-13).
- **Owner decision 2026-11-30:** this replaces the prototype's separate shade mesh 2 cm above the pond, which never tested a shoreline or depth fighting at range.
- How the wedges are delivered is decided in the first rendering story. The preferred route is a `uniform vec4` array, two points per vec4, with a count. The fallback is a 2 × `max_casters` RGBA float data texture updated each frame. Uniform-array size limits are **NOT SOURCEABLE**.
- At night Shade provides no wedges and the count is 0, so the water is a single value (AC-13).

### 6. Post shaders (rules 7, 10, 11; Formulas 6, 8)
- **Blur:** separable and Gaussian. It uses `yak_blur_taps` (8, or 4 under the Deck fallback) per pass at offsets `±(i + 0.5) × r / (taps / 2)` with normalised weights. Samples are decoded to linear before weighting.
- **Post:** these steps run in this order:
  1. Decode to linear.
  2. Apply Brightness: `min(1, b × c)`.
  3. Apply vibrance with the gamut-limited `s`, which keeps Y.
  4. sRGB encode.
  5. Quantise as `floor(e × 31 + 0.5 + ((B4 + 0.5)/16 − 0.5) × dither_amp) / 31`, with B4 indexed by the integer internal pixel.

  The pass runs on the internal grid, so the dither cannot crawl (AC-24).
- **Intermediate storage:** the intermediate SubViewport textures are 8-bit and sRGB-encoded, as in the prototype. The error per pass is at most 0.5/255, far below one 5-bit step (1/31), and AC-2 read back exactly. HDR 2D targets are not used. The storage format of SubViewport textures is **NOT SOURCEABLE**; the prototype's read-back is the evidence.
- **CPU side:** the vibrance easing (Formula 6) and the YAK blur σ state machine (States and Transitions) are pure GDScript, unit-tested (AC-15 to AC-17). Their values are pushed to the post uniforms once per frame.

### 7. Depth fog (rule 4, Formula 4)
`fog_mode = FOG_MODE_DEPTH`, `fog_depth_begin = fog_start_m` (32), `fog_depth_end = fog_end_m` (180), `fog_depth_curve = 1.0`, and `fog_density = 1.0`. `fog_light_color` is the key's horizon colour. `fog_sky_affect`, `fog_sun_scatter` and `fog_aerial_perspective` are 0. The Camera3D's `far` = `fog_end_m`.

**Measured behaviour:** Godot's depth fog is not view depth. On a wall 100 m ahead, `f` was 0.443 at the centre and **0.901 at 48.5° off-axis**, where radial distance predicts 0.80. So off-axis it is stronger than radial. Formula 4's note that "a depth-based fog is never denser" therefore does not describe Godot. The prototype measured the shade gap near the centre of the frame only. Whether a surface at 29.9 m at the frame edge gets `f` > 0 is unmeasured. Even 0.5% fog there would cost about 0.05 of C at the Sunset worst case. That check is acceptance condition 4.

### 8. Ownership
`RetroFrame` holds no gameplay state, saves nothing and replicates nothing (rule 16, AC-30). It reads its inputs through setters and draws them.

### Architecture Diagram

```
 Settings & Input ─┐   Chill Meter ─┐   Day/Night clock ─┐   Shade Sweet Spots ─┐   Interaction (E)
 (b, CRT, wobble)  │   (v, yak_blur)│   (time_of_day)    │   (wedge quads)      │   (tint per node)
                   ▼                ▼                    ▼                      ▼          │
 ┌──────────────────────────── RetroFrame (Node, owns the chain) ─────────────────────┐   │
 │  RetroGrid.compute(window) → w_int × 270, used_rect, scale                          │   │
 │                                                                                      │   │
 │  WorldViewport  W_int×270  ── Forward+ ──────────────────────────────────────────┐  │   │
 │   ├ WorldEnvironment (LINEAR tonemap, exp 1.0, FOG_MODE_DEPTH 32→180, no glow…) │  │   │
 │   ├ DirectionalLight3D (no shadows)        ├ Camera3D (far = 180)              │  │   │
 │   ├ land meshes  → retro_land.gdshader  (vertex_lighting, snap, affine, tint) ◄─┼──┼───┘
 │   └ water plane  → retro_water.gdshader (unshaded, flat, in-shade test)       ◄─┘  │
 │            │ texture (8-bit sRGB)                                                    │
 │            ├──────────────► BlurViewport W_int×270  (blur H; disabled at σ = 0)      │
 │            ▼                       │                                                 │
 │  PostViewport W_int×270  (blur V → Brightness → vibrance → encode → 5-bit Bayer)     │
 └────────────┼─────────────────────────────────────────────────────────────────────────┘
              ▼
 Root viewport (window, stretch disabled)
   CanvasLayer 0   : TextureRect nearest → used_rect   (black bars outside)
   CanvasLayer 1…n : UI (HUD, banner, phone, menus, fades) — native, no world effects
   CanvasLayer 100 : Scene Flow's cover (ADR-0007)
   CanvasLayer 110 : CRT ColorRect on hint_screen_texture (linear-light line darkening)
```

### Key Interfaces

```gdscript
## Pure function for Formula 1. Integers only, unit-tested by AC-4.
class_name RetroGrid extends RefCounted
var w_int: int            # 360–646, always even
var h_int: int = 270
var used_rect: Rect2i     # window rectangle the world fills; bars outside it
var scale: float          # used height / 270
var scale_x: float        # used width / w_int
static func compute(window_size: Vector2i) -> RetroGrid

## Owns the frame. One instance, created by Scene Flow at boot; never freed during play.
class_name RetroFrame extends Node
signal grid_changed(grid: RetroGrid)
func get_world_viewport() -> SubViewport      # gameplay 3D scenes and the Camera3D live under this
func get_grid() -> RetroGrid
# Settings & Input (rule 8); defaults 1.0 / On / Off
func set_brightness(b: float) -> void         # clamped 0.8–1.2
func set_vertex_wobble(on: bool) -> void
func set_crt_enabled(on: bool) -> void
# Chill Meter & Smoking (rule 7), local player only
func set_vibrance_target(v: float) -> void    # clamped 0–2.0; eased by Formula 6
func set_yak_blur(on: bool) -> void
# Shade Sweet Spots (Shade rule 3): 4 points per wedge, water-plane metres, ≤ max_casters wedges; empty = no shade
func set_shade_wedges(quads: PackedVector2Array) -> void
# For UI anchored to 3D (Interaction prompts, banners): Camera3D.unproject_position returns
# internal-grid coordinates, so UI must map through used_rect with this.
func world_to_window(world_pos: Vector3) -> Vector2

## The tint route for Interaction (E) (rule 18). Applies to `target` and every GeometryInstance3D below it, so an
## object made of several meshes tints as one. Ignores nodes in group "retro_no_tint" (water plane), so AC-33's
## "tint on water is ignored" holds by construction.
class_name RetroTint
static func set_tint(target: GeometryInstance3D, colour: Color, w: float) -> void   # w clamped 0–1
static func mix_linear(lit: Color, tint: Color, w: float) -> Color                    # CPU mirror for AC-33

## Data (no code values): RenderConfig resource (render_config.tres), per-region LightProfile resources.
# RenderConfig: fog_start_m, fog_end_m, fog_margin_m, snap_step_px, dither_amp, crt_mean_dark,
#               crt_line_max, yak_blur_px, yak_blur_taps, yak_blur_in_s, yak_blur_out_s, vibrance_ramp
```

Shader uniform names that other systems must not rename: `tint_colour`, `tint_w` (instance, land), `lit_water`, `shade_water`, `water_light`, `wedges`/`wedge_count` (water). The shared values `internal_size`, `snap_step_px` and `wobble` reach the land materials as global shader uniforms if the first rendering story verifies them; global shader uniforms are **NOT SOURCEABLE** in the reference. Otherwise they are set per material, as in the prototype.

### Implementation Guidelines
- The world **must** render in a SubViewport sized exactly `RetroGrid.w_int × 270`. `scaling_3d_mode` / `scaling_3d_scale` **must never** be used for the world.
- Blur, Brightness, vibrance and dither **must** run at internal resolution. No world post effect may run at window resolution.
- The post order **must** be blur → Brightness → vibrance → encode → dither, and colour math **must** be done in linear light. Only the dither works on encoded values.
- `BlurViewport` **must** be switched back to updating one frame before σ rises above 0, so the post pass never reads a stale blur texture.
- An interactable object **must not** be drawn through a MultiMeshInstance3D, because instance uniforms do not tint a single MultiMesh instance (godot-specialist, from memory). Background scenery may be multimeshed.
- The CRT **must** darken in linear light (decode, scale, encode). It **must** compute its line rows from `RetroGrid.used_rect` and `scale`, not from the window height. It **must** be the topmost CanvasLayer (`UILayers.CRT`, 110; ADR-0007).
- UI **must never** be drawn inside any SubViewport of the chain. It lives only in root-viewport CanvasLayers above the upscale.
- Every world mesh except the water plane **must** use `retro_land.gdshader`. `StandardMaterial3D`, `ORMMaterial3D` and per-pixel spatial shaders **must never** appear on world geometry. The asset import pipeline **must** replace imported materials.
- The water plane **must** use `retro_water.gdshader`, **must** be in group `retro_no_tint`, and **must never** be snapped, textured or tinted.
- Shade **must** be drawn only by the water shader's in-shade test. A separate shade mesh, decal or stencil pass **must never** be added without superseding this ADR.
- No light **may** cast shadows. Glow, SSAO, SSR, SSIL, SDFGI, auto-exposure, MSAA, FXAA, SMAA, TAA and HDR output **must** stay off. AC-3's scan enforces this.
- The tonemapper **must** be `TONE_MAPPER_LINEAR` at exposure 1.0.
- Fog **must** be `FOG_MODE_DEPTH` with density 1.0 and curve 1.0. Fog values come from `RenderConfig` and **must never** change with time of day (only colour may).
- `RetroGrid.compute`, the vibrance ease, the blur σ machine, the CRT `line_dark` and `m`, the dither quantiser and `RetroTint.mix_linear` **must** be pure functions with unit tests (AC-4, AC-15–17, AC-23, AC-33).
- `RetroFrame` **must never** save, load or replicate anything (AC-30).
- The prototype's code **must never** be copied into production. Its shaders are evidence only.

## Alternatives Considered

### Alternative 1: `scaling_3d_mode` NEAREST + `CompositorEffect` post pass
- **Description:** Keep one window-size root viewport and render 3D at `scaling_3d_scale = 270 / window_h` with nearest filtering. Run blur, Brightness, vibrance and dither as `CompositorEffect`s on the scaled 3D buffer. The UI stays native for free.
- **Pros:** This is the engine reference's recommended post route, with fewer nodes. The prototype showed NEAREST accepts non-whole scales.
- **Cons:**
  - The width comes from `window_w × scale`, not Formula 1's integer rule. At 3440×1440 that gives 645 columns, where Formula 1 requires an even 646.
  - Bars outside 4:3–21:9 need a separate rectangle anyway.
  - Whether a `CompositorEffect` runs at the scaled size was **not tested**, and the reference does not say (Open Question 2(b)).
  - CompositorEffects are RenderingDevice compute code, a far larger surface for a solo developer than three canvas shaders.
  - According to the godot-specialist, CompositorEffect callbacks run before Godot's tonemap and sRGB output step. If so, the 5-bit dither on encoded values could not be the final operation (Formula 8). This is from memory, and whether 4.4–4.7 added a post-output hook is **NOT SOURCEABLE**.
- **Rejection Reason:** It cannot meet Formula 1 exactly and rests on an untested engine behaviour. Its benefit is idiom, not capability. It could be revisited by a superseding ADR if a later Godot exposes an exact internal size.

### Alternative 2: `scaling_3d` NEAREST + world post at window resolution (canvas)
- **Description:** Render 3D low with `scaling_3d`, then run the post shaders as full-screen canvas passes at native resolution, sampling the low-res picture.
- **Pros:** Simplest node layout.
- **Cons:** Measured cost. The prototype's first iteration ran the blur at full window resolution as a 64-tap 2D pass and cost about **10 ms** a frame on an M3 Pro, ten times the 1.0 ms budget, before the Deck. Dither fixed to internal pixels would need extra math. AC-31 would be impossible.
- **Rejection Reason:** It breaks the performance budget by an order of magnitude.

### Alternative 3: Built-in materials with project-wide "Force Vertex Shading"
- **Description:** Use `StandardMaterial3D` with `SHADING_MODE_PER_VERTEX`, or the project setting, instead of a custom land shader.
- **Pros:** Artists keep standard materials, and the imported assets work as they are.
- **Cons:** There is no way to add the vertex snap, affine UVs or the per-object tint, and standard materials invite PBR features the look forbids.
- **Rejection Reason:** It cannot implement rules 8 or 18.

### Alternative 4: Shade as a separate overlay mesh (the prototype) or a stencil mask
- **Description:** Draw the wedge quads as an unshaded mesh just above the water plane, or mask them to the water with the stencil buffer (new in 4.5).
- **Pros:** The overlay mesh is proven for AC-12 on a flat pond. Stencil is exact at the shoreline.
- **Cons:**
  - The overlay never tested shoreline clipping (Shade AC-13) or depth fighting at range.
  - The engine reference has no stencil API detail (**NOT SOURCEABLE**).
  - Both need extra draws and depth state that the water shader does not.
- **Rejection Reason:** Owner decision 2026-11-30. The water-shader test matches Shade Formula 2's region by construction, so shade is water-only and its union is free, with no depth precision risk.

### Alternative 5: Custom fog in the shaders instead of engine depth fog
- **Description:** Compute Formula 4 with exact radial distance in the land and water shaders, and turn engine fog off.
- **Pros:** Exact radial fog, with full control off-axis.
- **Cons:** Every shader would duplicate the fog code, and the sky needs a matching treatment. The prototype showed engine fog meets Formula 4 in the centre.
- **Rejection Reason:** Not needed unless acceptance condition 4 fails. It is kept as the second-line mitigation in Risks.

## Consequences

### Positive
- Formula 1's grid is exact at every window size, so AC-4 and AC-5 are straightforward. The dither and CRT line rows sit on a known integer grid.
- The post pass touches about 117 k pixels at 432×270, against 1.02 M at 1280×800 native. That is the difference between ~10 ms and "below the noise" on the M3 Pro.
- The prototype measured, rather than estimated, every gameplay-critical colour property: AC-2 exact, AC-12 30/30 (worst C 3.065), and AC-25 at 10.5:1.
- The UI is architecturally unable to receive world effects, because it is never in the chain. That makes AC-1 hold by construction.
- Shade on water only, union by OR and drawn-equals-tested all hold by construction.
- Two custom shaders cover every world surface, so the look is enforced in one place.

### Negative
- The chain departs from the engine reference's Compositor advice. Maintainers must read this ADR before "modernising" it.
- The gameplay 3D scene must live under `WorldViewport`, which constrains the scene-structure ADR. Any future mouse picking would have to map window coordinates through `used_rect`. Interaction uses `aim_ray`, so none is needed now.
- Every imported asset needs its materials replaced on import, which adds pipeline work (art bible Section 8 is still unwritten).
- The water shader's per-fragment loop over up to 128 wedges was not prototyped. Its cost lands in the world pass.
- One extra full-screen canvas draw (the upscale) and one screen-texture copy (the CRT) run at native resolution.

## Risks
- **Min-spec hardware misses AC-31.** *Mitigation:* rule 17's fallback in order: first blur taps 8 → 4, then `max_local_lights` 4 → 2. Blur H is already skipped at σ = 0. If that is still not enough, the CRT's screen-texture copy is the next cost to profile. The CRT is off by default. Acceptance waits on this run.
- **The tint's instance uniforms cost too much on the Deck.** *Mitigation:* two land shader variants, one with tint and one without, as in the prototype's `land_notint`. Only interactable objects would use the tint variant. That is a contained change to this ADR's land-shader rule, made by amendment.
- **Off-axis depth fog reaches casting range** (`f` > 0 at 29.9 m at the frame edge). *Mitigation, first line:* raise `fog_margin_m` within its GDD range of 0–10 m until condition 4 passes. That moves `fog_start_m`, a data change, and the shade gap gains margin. *Second line:* Alternative 5.
- **A frame of lag between `WorldViewport` and the window,** if Godot does not order chained SubViewport renders within a frame. This is **NOT SOURCEABLE**. It would break the GDD's "no added latency" (Game Feel). *Mitigation:* verify it with a frame-counter colour test in the first story. If lag exists, nest the chain (World inside Blur inside Post). The godot-specialist says child viewports render before their parent, which is from memory. Failing that, merge blur H into the post pass.
- **The CRT on `hint_screen_texture` misses lower CanvasLayers in the root viewport.** The prototype verified it only as the last child of one window-size SubViewport. *Mitigation:* fall back to the prototype's shape, a window-size output SubViewport holding the upscale and UI with the CRT as its last child. That costs one more native-size copy.
- **The water shader cannot hold 128 quads as a uniform array.** The godot-specialist estimates 256 vec4, about 4 KB, which is well under uniform-buffer limits, pushed as `PackedVector4Array` (from memory). *Mitigation:* use the RGBA float data texture.
- **The root viewport still renders 3D** without a camera. This is **NOT SOURCEABLE**. *Mitigation:* `disable_3d` on the root, blur and post viewports (§1), confirmed with the root's GPU time.
- **Sky radiance recomputes every frame.** Updating sky-shader uniforms for the clock can trigger a radiance-map update, which would be expensive on the Deck (godot-specialist, from memory). *Mitigation:* set `Sky.radiance_size` to its minimum, and profile it in the AC-31 run. Ambient light comes from a colour, so radiance is not used for lighting.
- **3D audio inside a SubViewport.** Positional audio may need `audio_listener_enable_3d` on `WorldViewport` (from memory). *Mitigation:* verify it in the first story, and hand the result to the audio ADR.
- **Instance-uniform limits.** The godot-specialist recalls a cap of about 16 instance uniforms per shader. This ADR uses 2. MultiMesh does not take per-instance tint, so the MultiMesh guideline applies.
- **macOS Retina.** With `allow_hidpi = false` the OS may rescale and filter the window, which would break the integer grid. With `true`, the grid must use the physical window size (godot-specialist, from memory). *Mitigation:* decide this in the first story by checking for row runs on a Retina display. The Deck is unaffected.
- **Shader compile hitches on first launch.** *Mitigation:* enable the Shader Baker (4.5+, recommended in `rendering.md`) in the Steam Deck export preset.
- **The 4.7 stretch defaults** (`canvas_items` / `expand` for new projects) would silently scale the UI and the upscale. *Mitigation:* `project.godot` sets `disabled` explicitly, and AC-3's scan checks it.
- **Performance work cannot be done on the owner's Mac,** because Metal returns zero GPU timers. *Mitigation:* GPU-time acceptance runs on a Windows PC. Until one is available, Mac frame time is interim evidence, and running the Mac under Vulkan via MoltenVK is tried first to see whether its GPU timers report (NOT SOURCEABLE). The GDD's per-pass budget is read from per-viewport GPU timers under Vulkan. The root viewport's time includes the HUD, so the AC-31 run takes the HUD-hidden root time for "upscale + CRT".
- **Imported glTF materials bypass the look.** *Mitigation:* an import script or post-import step assigns `retro_land` materials, and AC-3's scan flags any world `BaseMaterial3D`.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| retro-rendering.md | Rule 1: fixed frame order, world → post → upscale → UI → CRT | Decision §1: the chain and CanvasLayer order |
| retro-rendering.md | Rule 2, Formula 1, AC-4, AC-5: 270 lines, integer `W_int`, bars outside 4:3–21:9 | `RetroGrid.compute`; SubViewports sized to it; upscale to `used_rect` |
| retro-rendering.md | Rule 3, AC-2, AC-3: hex values exact, no shadows/glow/AE/SS effects/AA/HDR output; "engine settings go to an ADR" | Decision §3: linear tonemap at 1.0, explicit off-list, stretch and HDR settings |
| retro-rendering.md | Rule 3: per-vertex light | `render_mode vertex_lighting` in the land shader (honoured in Forward+, prototype OQ2(a)) |
| retro-rendering.md | Rule 4, Formula 4, AC-8, AC-10: fixed fog 32–180 m, colour follows the clock | Decision §7: `FOG_MODE_DEPTH` from RenderConfig; off-axis behaviour in acceptance condition 4 |
| retro-rendering.md | Rules 5–6, Formula 5, AC-12–14: flat hard-edged shade, union, water-only, 3:1 at casting range | Decision §5: water shader in-shade test; acceptance condition 3 re-runs AC-12 |
| retro-rendering.md | Rule 7, Formula 6, AC-15–19: vibrance keeps Y, separable blur at internal res, per-player | Decision §6; frame is local (no replication) |
| retro-rendering.md | Rule 8, Formula 7, AC-20–21: vertex snap, affine, water and UI never snap | Decision §4: snap in `vertex()`, UV × w; water shader has no snap |
| retro-rendering.md | Rule 9, AC-22: nearest textures, nearest mips | Land shader samplers `filter_nearest_mipmap`; canvas default nearest |
| retro-rendering.md | Rules 10–11, Formula 8, AC-23–24: Brightness before vibrance, dither always on, on the internal grid | Decision §6: post order; dither indexed by the integer internal pixel |
| retro-rendering.md | Rule 12, Formula 8, AC-25: CRT whole frame, linear light, capped | Decision §1 step 5; line rows from `used_rect` and `scale` |
| retro-rendering.md | Rule 16, AC-30: no state, no save, no replication | Decision §8 |
| retro-rendering.md | Rule 17, AC-31: no quality settings; Deck fallback order; ≤ 1.0 ms post+upscale+CRT, p99 ≤ 16.67 ms | Internal-res post; blur H skipped at σ = 0; acceptance condition 1 |
| retro-rendering.md | Rule 18, AC-33: per-object tint before fog, never on water or shade | Instance uniforms `tint_colour` / `tint_w`; `RetroTint` ignores `retro_no_tint`; acceptance condition 2 |
| retro-rendering.md | Rule 13 (Interior profile switch) and `max_local_lights` | **Not decided here**: named follow-up ADRs |
| shade-sweet-spots.md | Rule 3: raw wedge quads handed over each frame, drawn flat, union, water only; AC-13 shoreline | `RetroFrame.set_shade_wedges`; water shader OR-test over quads on the outline-built water plane |
| shade-sweet-spots.md | Open Question 5: moving wedges read through dither | Answered by the prototype (hard-edged, no crawl, owner-judged readable); this ADR keeps the same post chain |
| art-bible.md | Colour System: Vibrance rule 1–2 (world only, before HUD; saturation only); UI palette never gets fog, tint, dither or vibrance | UI outside the chain; vibrance keeps Y |

## Performance Implications
- **CPU:** small. Each frame sets a handful of uniforms, uploads at most 128 wedges (512 Vector2), and runs the vibrance and σ updates. Shade's own 0.2 ms budget (its AC-14) is unchanged. Nothing is allocated per frame.
- **GPU:** the world pass is 432×270 on the Deck, about 11% of native pixels. There are up to two post passes at internal size. The native-resolution costs are one textured rect (the upscale) and, with the CRT on, one screen-texture copy plus one full-rect pass. The new costs are the water shader's wedge loop and the tint's instance uniforms. Both are part of the Deck acceptance run (conditions 1–3).
- **Memory:** three RGBA8 W_int × 270 targets, about 0.47 MB each at 432×270, plus the world depth buffer. The screen-texture copy at native size is about 4 MB at 1280×800 with the CRT on. All of this is negligible on the Deck.
- **Load Time:** two spatial and three canvas shaders, plus one sky shader. The variant count is small. The 4.5 Shader Baker is still enabled in the Deck export preset, to avoid first-launch compile hitches. If the no-tint variant from Risks is added, that makes three spatial shaders.
- **Network:** none. The frame is local (rule 16).

## Migration Plan
No production code exists. The prototype is throwaway and **must not** be refactored into production. The first rendering stories build these, in order:
1. `RetroGrid` with AC-4 tests.
2. `RetroFrame` with the chain and verification items 3, 4 and 6.
3. The land shader (AC-20, AC-33).
4. The water shader with wedges (AC-12–14, verification item 5).
5. The post shaders and CRT (AC-15–17, AC-23–25).
6. The AC-3 settings scan.

## Validation Criteria
- **Acceptance (Status):** the four conditions under Status.
- **Correctness:**
  - AC-1 to AC-5, AC-8, AC-10, AC-12 to AC-14, AC-18, AC-20 to AC-25 and AC-33 pass in the production build, with evidence retained in `production/qa/evidence/`. AC-2 must stay at 0–1/255.
  - The frame-counter test shows zero frames of lag between the world and the window (verification item 3).
- **Performance:** AC-31 on min-spec hardware, re-run at each milestone because the art and light counts will grow, and on the Deck once it is a target.
- **Revisit trigger:** a Godot upgrade (the pin is 4.7.2) re-runs AC-2, AC-12 and AC-31 before the upgrade is accepted, because the tonemap, fog and viewport behaviours this ADR relies on are not sourced in the reference.

## Related
- `design/gdd/retro-rendering.md` (Approved 2026-11-22): rules 1–18, Formulas 1–8, AC-1–33, Open Question 2. This ADR answers OQ2 (a)–(e).
- `design/gdd/shade-sweet-spots.md`: rule 3 (wedge handoff), Formula 2, AC-13, Open Question 5.
- `design/gdd/interaction.md`: rule 8, Formula 3 (the tint source).
- `design/art/art-bible.md`: Section 4, Colour System.
- `prototypes/retro-shade-concept/REPORT.md` and `README.md` (PROCEED 2026-11-30); evidence in `production/qa/evidence/retro-shade-2026-11-30/`.
- `production/gate-checks/gate-technical-setup-2026-11-30.md`: the ADR order, with this one first.
- Follow-up ADRs, not yet numbered: `max_local_lights` (per-vertex local lights, Deck 4 → 2); the Interior light-profile switch (rule 13).
- ADR to come (gate list #4): scene structure and loading. It must place gameplay 3D under `RetroFrame.get_world_viewport()`.
