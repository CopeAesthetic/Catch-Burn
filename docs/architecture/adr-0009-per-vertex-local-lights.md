# ADR-0009: Per-Vertex Local Lights

## Status
Accepted

**Verification owed (was the acceptance condition).** The owner accepted this ADR on 2026-12-16 before these were recorded, so they are its first story's verification items; a result that contradicts a decision here reopens the ADR. Recorded in `production/qa/evidence/`, they were to be taken both of these are recorded in `production/qa/evidence/`:

1. **Several omni lights per vertex under Forward+.** The engine prototype proved one Ember omni is honoured per vertex under Forward+ (ADR-0001 §4). A greybox shack interior lit by four `OmniLight3D`s, all on `retro_land.gdshader`, shows per-vertex light from all four (no hotspot on a subdivided quad; each light's contribution present when the others are hidden). Screenshots and the read-back values are kept.
2. **The cost on the Mac (interim).** In the ADR-0001 AC-31 setup (1920×1080, vsync off, YAK LOCKED, CRT on, Vertex wobble on), at 23:00, frame time p99 is at or under 16.67 ms with 4 local lights in view, both in the shack interior and on the dock. The record also gives the median and p99 difference between 0 and 4 lights in view. The min-spec Windows half is owed with ADR-0001's condition 1b, before outside testers (platform decision 2026-12-14, P3).

ADR-0010 (it calls `LocalLights`) was accepted after this ADR, the same day.

## Date
2026-12-16

## Last Verified
2026-12-16. Checked against Godot 4.7.2 (installed and pinned), ADR-0001 (Accepted), ADR-0004, ADR-0007 (Accepted) and `design/gdd/retro-rendering.md` (Approved 2026-11-22).

## Decision Makers
The owner (technical director role, solo studio), with Claude through `/architecture-decision`, run non-interactively at the owner's request on 2026-12-16. The decisions marked **Owner-confirmed default (2026-12-16):** were taken on the recommended option and wait for the owner. Engine-specialist validation and TD-ADR were not run in this pass (lean review mode); the specialist's check is owed before acceptance.

Accepted 2026-12-16 by the owner, as written: every default this ADR proposed for the owner to confirm is confirmed, and each is now marked *Owner-confirmed default (2026-12-16)*. Engine-specialist validation was not run (lean review mode).

## Summary
Retro Rendering rule 3 caps local light at `max_local_lights` (4) point lights in view from the active light profile, and rule 17 drops that cap to 2 as the second step of the performance fallback, but no ADR said what a local light is, how the cap is enforced or how a platform takes the fallback. This ADR makes every local light a shadowless, specular-free `OmniLight3D` listed in exactly one `LightSet`, and gives `RetroFrame` one `LocalLights` component that, each frame, shows only the active set's lights that pass a pure, unit-tested selection (in view, nearest first, at most the cap); the cap comes from a per-export-preset fallback level in the render data, never from a player setting.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (stable, official), Forward+ |
| **Domain** | Rendering |
| **Layer** | Foundation (Retro Rendering, `architecture.md` layer map) |
| **Knowledge Risk** | HIGH. 4.5–4.7 are after the LLM cutoff (VERSION.md); the engine reference says nothing about local light limits under Forward+ |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `modules/rendering.md` (per-vertex lighting: `render_mode vertex_lighting`, "`light()` does not run"; 4.7 `AreaLight3D`), `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md` (4.7 `AreaLight3D`); ADR-0001 §3–4 and Risks; ADR-0007 point 2; `prototypes/retro-shade-concept/REPORT.md` findings as quoted in ADR-0001 (one omni honoured per vertex) |
| **Post-Cutoff APIs Used** | None. `OmniLight3D`, `Light3D.shadow_enabled`, `light_specular`, `Node3D.visible`, `Camera3D.get_frustum()`, `OS.has_feature()` and export-preset custom features all predate 4.3. 4.7's `AreaLight3D` is relevant only because this ADR forbids it |
| **Verification Required** | Verification items for the first local-light story, each **NOT SOURCEABLE** in the local reference: (1) More than one omni light is applied per vertex by `vertex_lighting` under Forward+ (acceptance condition 1). (2) A hidden (`visible = false`) light costs nothing in the world pass, so toggling is the cap and no per-object light limit setting is needed. (3) Forward+ has no per-object or per-cluster limit below 4 omni lights that would drop a light silently (the clustered-element and per-object limit project settings are not in the reference). (4) `Camera3D.get_frustum()` returns the six planes in world space for the world viewport's camera at W_int × 270. (5) Export-preset custom features are seen by `OS.has_feature()` in an exported build on macOS and Windows. (6) Toggling a light's visibility does not trigger a shader recompile or pipeline hitch (the frame log of the AC-32 walk in ADR-0010 doubles as this check) |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001 (Accepted): the land shader with `vertex_lighting`, the no-shadows rule, `RenderConfig`, the AC-3 scan. ADR-0004 (Accepted): the data pass that loads the render tuning. ADR-0007 (Accepted): the `AreaRoot` contract and its area check, which this ADR extends with the outdoor `LightSet` |
| **Enables** | ADR-0010 (the Interior light-profile switch hands `LocalLights` the active `LightSet`) |
| **Blocks** | Any Retro Rendering story with a lamp, a glow or a lit night scene; the greybox shack's woodstove, beer sign and window glow |
| **Ordering Note** | Written with ADR-0010 in one pass. This ADR may be Accepted first; ADR-0010 was accepted after it |

## Context

### Problem Statement
Retro Rendering rule 3 lights world geometry per vertex from one directional light, one ambient colour and "at most `max_local_lights` (4) local point lights in view from the active light profile", kept for the Ember glows (woodstove, beer sign, shack window, lighter). Rule 17's fallback drops the cap from 4 to 2 after the blur taps. The Edge Cases say that when more than the cap are in view, the nearest to the camera are used, and swapping one in or out may pop. ADR-0001 settled the land shader and left "how local lights are counted, culled and assigned to profiles" to follow-up ADRs (its §3). Nothing in the engine reference says how Godot 4.7 Forward+ counts omni lights per vertex, so the cap cannot be left to the engine.

### Constraints
- Every world mesh is lit by `retro_land.gdshader` with `vertex_lighting` (ADR-0001). No light casts shadows; specular is off.
- No quality settings (rule 17). The fallback is a fixed per-platform choice made from AC-31 runs, never a player option and never an automatic run-time downgrade.
- Data-driven: the cap and the fallback live in data (ADR-0004), not code.
- Built, not found: lights are listed by typed exports and checked by the area check (ADR-0007), never found by group or name at run time.
- The frame is local to each machine (rule 16): the cap applies to the local camera only.
- Solo developer: the smallest mechanism that holds the rule.

### Requirements
- At most `max_local_lights` local lights lit at once, all from the active profile (rules 3 and 13).
- More than the cap in view: the nearest to the camera win (Edge Cases); deterministic, so a still camera never flickers.
- The 4 → 2 fallback (rule 17) without touching content.
- AC-3: every local light assigned to exactly one profile, no profile with more than 4, no shadows.
- Cost inside AC-31's frame budget with 4 lights in view.

## Decision

**1. A local light is an `OmniLight3D` and nothing else.** `shadow_enabled = false`, `light_specular = 0`, `distance_fade_enabled = false` (this ADR does the culling). Colour, energy, `omni_range` and `omni_attenuation` are art values. `SpotLight3D`, `AreaLight3D` (new in 4.7) and any other local light type are not used in world scenes: rule 3 names point lights, and whether either type is honoured by `vertex_lighting` is unknown.

**2. Every local light is listed in exactly one `LightSet`.** A `LightSet` is a `Node3D` with `@export var lights: Array[OmniLight3D]` (at most 4). An area has one outdoor `LightSet` (`AreaRoot.outdoor_lights`, added here to ADR-0007's contract) and each Interior zone has its own (ADR-0010). A light carried by a player is not a local light: **the lighter's flame is an unlit emissive surface, not an `OmniLight3D`** (rule 3 allows "local lights or unlit emissive surfaces"). *Owner-confirmed default (2026-12-16):* it keeps every light in one fixed set, so a profile's count never changes with what the player holds.

**3. The area check counts them.** `AreaRoot.check()` (ADR-0007) also walks the area once and refuses it unless: every `Light3D` other than the sun is an `OmniLight3D`; each `OmniLight3D` appears in exactly one `LightSet`; no `LightSet` holds more than 4; every listed light has shadows off and specular 0. This is a check-time walk, not a run-time lookup. The AC-3 scan runs the same check over every area scene in CI.

**4. `LocalLights`, one component of `RetroFrame`, decides which lights are lit.** It holds the active `LightSet` (set by ADR-0010's switch, or the area's outdoor set when there is no switch) and the cap. Every rendered frame, after the camera is placed, it computes the selection and sets `visible` on each light of the active set; every light of every other set stays hidden. It is the **only** code that writes a local light's `visible`.

**5. The selection is a pure function.** `LocalLightSelect.select(positions, ranges, frustum, camera_pos, cap) -> PackedInt32Array`:
- A light is a candidate if its range sphere intersects the view frustum (six-plane sphere test).
- Candidates are sorted by squared distance from the camera; ties by list index, so the result is deterministic.
- The first `cap` are lit; the rest are hidden.
A light outside the frustum is hidden too, which costs nothing visible because its range does not reach the view. Because each set is authored with at most 4, the selection only drops an in-view light under the fallback cap of 2, and that drop may pop (accepted by the GDD).

**6. The cap is a per-platform fallback level in data.** The render tuning (`RenderConfig`, ADR-0001; a tuning file under ADR-0004) holds `max_local_lights` (4) and a `fallback_levels` table:

| Level | `yak_blur_taps` | `max_local_lights` |
|---|---|---|
| 0 (default) | 8 | 4 |
| 1 | 4 | 4 |
| 2 | 4 | 2 |

`RetroFrame.setup` picks the level from an export-preset custom feature (`retro_fallback_1`, `retro_fallback_2`; none means 0) through `OS.has_feature()`. A platform's level is set by its AC-31 run and recorded in the export preset. *Owner-confirmed default (2026-12-16):* feature tags keep the choice out of the player's settings file and out of code, and make it visible in the export preset. The level is never chosen at run time from measured frame time.

### Architecture Diagram

```
 Area scene (ADR-0007)                         RetroFrame (ADR-0001), Foundation
  AreaRoot.outdoor_lights : LightSet ──┐        ├─ LocalLights
  InteriorZone.lights     : LightSet ──┤        │    active_set ◄── ADR-0010 switch (or the outdoor set)
   (ADR-0010)                          │        │    cap ◄── RenderConfig.fallback_levels[level]
                                       └──────► │    each frame: LocalLightSelect.select(...) → visible on/off
                                                │
 AreaRoot.check(): only OmniLight3D, each in one LightSet, ≤ 4 per set, shadows off, specular 0
 export preset feature tag retro_fallback_N ──► level (read once in setup)
```

### Key Interfaces

```gdscript
## A profile's local lights. Authored in the area scene; at most 4.
class_name LightSet extends Node3D
@export var lights: Array[OmniLight3D]

## Added to ADR-0007's AreaRoot
@export var outdoor_lights: LightSet

## Pure: which lights are lit this frame. Unit-tested.
class_name LocalLightSelect extends RefCounted
static func select(positions: PackedVector3Array, ranges: PackedFloat32Array,
		frustum: Array[Plane], camera_pos: Vector3, cap: int) -> PackedInt32Array   # indices into the set, nearest first

## Part of RetroFrame. The only writer of a local light's `visible`.
class_name LocalLights extends RefCounted
func set_active_set(lights: LightSet) -> void       # null = no local lights; hides every other set's lights
func set_cap(cap: int) -> void                      # from the fallback level, once in setup
func update(camera: Camera3D) -> void               # RetroFrame calls it each rendered frame, after the camera is placed
func lit() -> Array[OmniLight3D]                    # for the frame log and tests

## Static check, called by AreaRoot.check()
static func check_area(root: Node, report: DataReport) -> bool
```

### Implementation Guidelines
- A local light **must** be an `OmniLight3D` with `shadow_enabled = false` and `light_specular = 0`. `SpotLight3D` and `AreaLight3D` **must never** appear in a world scene.
- Every `OmniLight3D` **must** be listed in exactly one `LightSet`, and a `LightSet` **must** hold no more than 4. The area check enforces both.
- No code except `LocalLights` **may** set a local light's `visible`, `light_energy` or range at run time.
- Lights **must** be found through `LightSet` exports, never by group, name or tree search, except in `check_area`.
- The cap **must** come from `RenderConfig.fallback_levels` through the export preset's feature tag. It **must never** be a player setting or be changed at run time.
- `LocalLightSelect.select` **must** be pure and deterministic (ties by index) and have unit tests: the cap, nearest-first, frustum rejection, ties, an empty set.
- A carried flame (the lighter) **must** be an unlit emissive surface, not a light.
- `LocalLights.update` **must not** allocate per frame (reuse its arrays).

## Alternatives Considered

### Alternative 1: Let the engine cull
- **Description**: Place lights freely and trust Forward+'s clustered lighting and the authoring limit of 4 per profile.
- **Pros**: No code.
- **Cons**: Rule 17's 4 → 2 fallback then needs a content change per platform. Whether Forward+ applies more than one omni per vertex, and whether it has a silent per-object limit, is **NOT SOURCEABLE**. Inactive profiles' lights would still be lit, which breaks rule 13 (ADR-0010).
- **Rejection Reason**: It cannot implement the fallback or profile isolation.

### Alternative 2: Godot's per-light distance fade
- **Description**: Use `distance_fade_enabled` with a begin and length on each light instead of the selection.
- **Pros**: Built in; fades instead of popping.
- **Cons**: Fades by distance, not by count, so it cannot hold "at most N". Blends light over time, which the GDD does not ask for.
- **Rejection Reason**: It does not express a cap.

### Alternative 3: Light the Ember glows in the land shader
- **Description**: Pass up to 4 light positions and colours as shader uniforms and add their falloff in the land shader's `vertex()`, with no engine lights at all.
- **Pros**: Exact control of the count and the falloff; no engine uncertainty.
- **Cons**: Duplicates the engine's lighting in the shader that ADR-0001 keeps small; every land material needs the uniforms (or global uniforms, themselves NOT SOURCEABLE, QQ-09).
- **Rejection Reason**: More code for a gain only if verification item 1 fails. Kept as the fallback in Risks.

### Alternative 4: Fallback level as a hidden setting in `settings.json`
- **Description**: Store the level in the machine's settings file, written once by a first-run benchmark.
- **Pros**: One build for all platforms.
- **Cons**: It is a quality setting in all but name (rule 17), and a benchmark adds a first-run step.
- **Rejection Reason**: Rule 17 forbids quality settings; the level belongs to the platform, decided by AC-31.

## Consequences

### Positive
- The cap, the fallback and profile isolation are enforced in one place, with a pure function that is unit-tested.
- The fallback changes one data row per platform and no content.
- AC-3's light rules become a CI check, so a fifth light or a shadowed lamp never ships.

### Negative
- `AreaRoot` gains another export (`outdoor_lights`), and level designers must list every lamp.
- The lighter has no light, so it will not light the player's hands at night. An emissive flame carries the look.
- A pop when a light is dropped at cap 2 (accepted in the GDD's Edge Cases).

## Risks
- **Forward+ applies only one omni per vertex, or fewer than 4** (verification items 1, 3). *Mitigation:* Alternative 3 (the shader-side lights), contained to the land shader by an amendment to ADR-0001.
- **Toggling `visible` hitches** (item 6). *Mitigation:* switch to `light_energy = 0` for unselected lights, measured with the same frame log; if that also hitches, warm both states up behind the boot cover (ADR-0007 point 4).
- **The cost of 4 lights per vertex on min-spec Windows** is unmeasured. *Mitigation:* the Windows half of acceptance condition 2; then rule 17's order (taps first, then fallback level 2).
- **Feature tags are missing in an exported build** (item 5). *Mitigation:* a `fallback_level` field per platform in the render tuning file, keyed by `OS.get_name()`.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| retro-rendering.md | Rule 3: at most `max_local_lights` (4) local point lights in view from the active profile; no shadows (TR-retro-rendering-010) | Points 1, 4, 5: `OmniLight3D` only, shadows off; `LocalLights` lights at most the cap from the active set |
| retro-rendering.md | Rule 17: fallback order, `max_local_lights` 4 → 2 after the blur taps; no quality settings (TR-retro-rendering-010) | Point 6: per-platform fallback level in data, chosen by export preset, never a setting |
| retro-rendering.md | Edge Cases: more than the cap in view, nearest to the camera used; may pop | Point 5: `LocalLightSelect.select`, nearest first, ties by index |
| retro-rendering.md | Rule 13 (with ADR-0010): every local light belongs to exactly one profile; `max_local_lights` counts only the active profile's lights | Points 2–4: `LightSet`, the area check, only the active set lit |
| retro-rendering.md | AC-3: every local light in exactly one profile, no profile over 4, no shadows | Point 3: `check_area` in the area check and the CI scan |
| retro-rendering.md | Visual/Audio: Ember points are local lights or unlit emissive surfaces; at most 4 per profile | Point 2: the lighter is emissive; sets capped at 4 |

TR-retro-rendering-010 is a provisional ID (not yet in `tr-registry.yaml`); `/architecture-review` registers it.

## Performance Implications
- **CPU**: one selection per frame over at most 4 lights (a few plane tests and a sort of 4); no allocation.
- **GPU**: per-vertex light cost scales with lit lights × vertices in the world pass at W_int × 270. Measured by acceptance condition 2; capped by the fallback level.
- **Memory**: negligible.
- **Load Time**: the area check's light walk runs once per load.
- **Network**: none. The frame is local (rule 16).

## Migration Plan
No production code exists. First stories: `LocalLightSelect` with unit tests; `LocalLights` in `RetroFrame` and `check_area` in the area check; the greybox shack's four lights (acceptance conditions 1 and 2). At acceptance, ADR-0007's `AreaRoot` listing gains `outdoor_lights` and ADR-0001's Risks line "then `max_local_lights` 4 → 2" points here (wording, made by the owner's accept run, not by this file).

## Validation Criteria
- Unit tests in `tests/unit/retro_rendering/` for `LocalLightSelect` (cap 4 and 2, nearest first, frustum rejection, ties, empty).
- The area check refuses a `SpotLight3D`, an unlisted `OmniLight3D`, a light in two sets, a set of 5, a shadowed light.
- Acceptance conditions 1 and 2 recorded; the Windows half with ADR-0001 condition 1b.
- AC-32 (ADR-0010) shows no light of the other profile lit on the shack's outside wall.

## Related
- ADR-0001 Rendering Pipeline (parent: §3 lights, §4 land shader, Risks: the fallback order)
- ADR-0007 Scene Structure and Transitions (`AreaRoot`, the area check)
- ADR-0010 Interior Light-Profile Switch (sets the active `LightSet`)
- `design/gdd/retro-rendering.md`: rules 3, 13, 17; Edge Cases; AC-3, AC-31, AC-32
