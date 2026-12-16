# ADR-0010: Interior Light-Profile Switch

## Status
Accepted

**Verification owed (was the acceptance condition).** The owner accepted this ADR on 2026-12-16 before these were recorded, so they are its first story's verification items; a result that contradicts a decision here reopens the ADR. Recorded in `production/qa/evidence/`, they were to be taken these are recorded in `production/qa/evidence/`:

1. **AC-32** on the greybox home scene at 23:00: the walk from the bed through the shack door to the dock and back, with screenshots from both sides of the door and the per-frame profile log, which shows the profile changing on the same frame as the zone and never otherwise; 5 s standing in the doorway with no change; the shack's outside wall unlit by the interior lights.
2. **AC-27**: the interior at 13:00 and 23:00 from one spot, identical except the window colour, with no fog.
3. **No hitch on the switch**: the same walk's frame log shows no frame over 16.67 ms on the crossing frames, on the Mac (interim; Windows with ADR-0001 condition 1b).
4. **The door frames**: a frame capture while the camera is inside the door slab shows only the slab's dark inner faces, never the far side under the wrong profile.


## Date
2026-12-16

## Last Verified
2026-12-16. Checked against Godot 4.7.2 (installed and pinned), ADR-0001, ADR-0002, ADR-0006, ADR-0007 (all Accepted), ADR-0009 (Accepted) and `design/gdd/retro-rendering.md` (Approved 2026-11-22).

## Decision Makers
The owner (technical director role, solo studio), with Claude through `/architecture-decision`, run non-interactively at the owner's request on 2026-12-16. The decisions marked **Owner-confirmed default (2026-12-16):** were taken on the recommended option and wait for the owner. Engine-specialist validation and TD-ADR were not run in this pass (lean review mode).

Accepted 2026-12-16 by the owner, as written: every default this ADR proposed for the owner to confirm is confirmed, and each is now marked *Owner-confirmed default (2026-12-16)*. Engine-specialist validation was not run (lean review mode).

## Summary
Retro Rendering rule 13 gives each local frame the light profile of the Interior zone that holds the player's `aim_ray` origin, switched on the crossing frame with no fade or blend, and leaves the build (one environment swapped at the boundary, or light layers and cull masks) and the camera's frame inside a door to an ADR. This ADR swaps whole profiles: `RetroFrame` holds one `Environment` per profile and, on the frame a pure point-in-box test moves the origin into or out of an `InteriorZone`, swaps the `WorldEnvironment`'s environment, shows or hides the sun and hands ADR-0009's `LocalLights` the zone's `LightSet`; window panes take the outdoor horizon colour through the existing tint, and a pass-through door is a closed dark slab so the camera sees black, not the wrong side, while inside it.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (stable, official), Forward+ |
| **Domain** | Rendering |
| **Layer** | Foundation (Retro Rendering), with the zone data on the area contract used by Core |
| **Knowledge Risk** | HIGH. Rendering is HIGH-risk 4.5–4.7 (VERSION.md); the reference is silent on environment swaps and light cull masks under `vertex_lighting` |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `modules/rendering.md` (fog, tonemap, per-vertex lighting), `breaking-changes.md`, `deprecated-apis.md`; ADR-0001 §3–4, §7 and `RetroTint`; ADR-0006 point 5 (`cast_blocking` layer) and point 6 (`aim_origin`); ADR-0007 points 2 and 4 |
| **Post-Cutoff APIs Used** | None. `WorldEnvironment.environment`, `Environment` (`background_mode`, `fog_enabled`, ambient), `DirectionalLight3D.visible`, `AABB`, `Transform3D` predate 4.3 |
| **Verification Required** | Verification items for the first interior story, each **NOT SOURCEABLE** locally: (1) Assigning another `Environment` to `WorldEnvironment.environment` takes effect on the same rendered frame. (2) The first swap to an environment with fog off and a colour background does not compile shaders mid-play; if it does, warming both environments up behind ADR-0007's opaque boot cover removes the hitch. (3) A hidden `DirectionalLight3D` adds no light to `vertex_lighting` materials. (4) A land-shader mesh at `tint_w` 1.0 shows exactly `tint_colour` (ALBEDO × 0 + EMISSION; ADR-0001 §4) under interior ambient and local lights, within AC-2's 1/255. (5) With `Camera3D.near` at its value, the slab's inner faces are never clipped while the camera is inside a 0.2 m slab |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001 (Accepted): `RetroFrame`, the `WorldEnvironment` settings, `RetroTint`, the light keys (Formula 3). ADR-0002 (Accepted): `Main._process` order. ADR-0006 (Accepted): `aim_origin(player)` with no sway or bob; the `cast_blocking` layer. ADR-0007 (Accepted): `AreaRoot`, the area check, Scene Flow binding the area in Hold. ADR-0009 (Accepted): `LightSet`, `LocalLights.set_active_set` |
| **Enables** | The shack interior; Main Menu & Intro's pinned Dusk (rule 14) through `pin_hour`; later interior scenes |
| **Blocks** | The first shack interior story; Retro Rendering AC-27 and AC-32 |
| **Ordering Note** | Accepted after ADR-0009, the same day |

## Context

### Problem Statement
The home scene is one outdoor scene whose shack interior is an Interior zone (rule 13, owner decision 2026-11-17). Inside, the frame must use a fixed warm, dim ambient, the interior's own glows, no sun and no fog; outside, the region's light keys. Because nothing casts shadows, the woodstove would light the dock through the wall and the sun would light the interior unless each profile's light is kept to its own side. The profile must change on the exact frame the `aim_ray` origin crosses the zone boundary, which sits at the hiding surface (a closed door the player walks through, a turned entry, or a dark threshold), and must never flicker in the doorway. The GDD hands two things to this ADR: how the switch is built, and what the camera shows in the frame or two it is inside a door the body passes through.

### Constraints
- Frame order, tonemap, fog mode and the no-shadow rule are ADR-0001's and do not change.
- Rule 13 forbids a blend or fade between profiles; rule 16 keeps the frame local.
- Areas expose facts only through typed `AreaRoot` exports (ADR-0007); no groups or names.
- `RetroFrame` is Foundation (build step 7) and must not call Player Controller (Core): the origin is pushed down to it.
- ADR-0001 allows only `retro_land` and `retro_water` on world geometry.

### Requirements
- Outdoor, Interior and Pinned profiles (States and Transitions table); switched on load behind the cover, or on the crossing frame (rule 13; AC-32).
- Interior: fixed ambient, local glows, no sun, no fog; window panes show the outdoor horizon colour for `time_of_day` (rule 13; AC-27).
- Each local light lights only its profile (rule 13); `max_local_lights` counts only the active profile (ADR-0009).
- Hiding surfaces block Interaction's cast (rule 13; ADR-0006 layer `cast_blocking`).
- A region with no profile falls back to North East (Edge Cases; AC-29).

## Decision

**1. Swap whole profiles, not layers.** `RetroFrame` owns one `Environment` resource per profile kind: the outdoor one (ADR-0001 §3, driven by the light keys) and one per interior profile id, built at setup from the interior profile data. A switch, all on one frame:
- `WorldEnvironment.environment` = the profile's `Environment`;
- the sun/moon `DirectionalLight3D`: `visible` true outdoors, false in an interior;
- `LocalLights.set_active_set()` (ADR-0009) with the outdoor `LightSet` or the zone's;
- the window panes' tint is set (point 5).
Only the active profile's lights are lit at all, so a light can never reach the other side's geometry, and no mesh needs a render layer. *This answers rule 13's "one environment swapped at the boundary, or light layers and cull masks": the swap.*

**2. The interior environment.** The same ADR-0001 settings (linear tonemap at 1.0, glow, SSAO, SSR, SSIL, SDFGI and auto-exposure off) with `fog_enabled = false`, `background_mode = BG_COLOR` (the profile's `background_colour`, seen only through a gap in the walls), and `ambient_light_source = AMBIENT_SOURCE_COLOR` at the profile's `ambient_colour`. Interior profile data (`ambient_colour`, `background_colour`) lives beside the region's light keys in the render tuning data (ADR-0004 data pass, policy `refuse`), keyed by `profile_id`. Interior values never follow the clock (AC-27).

**3. Interior zones on the area contract.** An `InteriorZone` (`Node3D`) in the area scene has `profile_id: StringName`, `boxes: Array[AABB]` (in the zone's local space, so the zone's transform orients them), `lights: LightSet` (ADR-0009) and `windows: Array[GeometryInstance3D]`. `AreaRoot` gains `region_id: StringName` (whose light keys the outdoor profile uses), `interior_zones: Array[InteriorZone]` and `area_profile_id: StringName` (empty for an outdoor scene; set for an interior that is its own scene, which then has no zones and no outdoor set). The area check adds: zones do not overlap; every `profile_id` and `region_id` is known to the data; every window pane is a `retro_land` mesh not in `retro_no_tint`.

**4. The test and the switch timing.** `ZoneTest.zone_at(point, zones) -> int` is pure: the index of the first zone whose oriented box contains the point (boundary inclusive on the inside), or −1. Each rendered frame, `Main._process` calls `frame.set_view_origin(player_controller.aim_origin(session.local_player()))` **after** Player Controller's `tick` has placed the camera and **before** presentation (ADR-0002 Decision 7 order). `RetroFrame` runs the test and, if the zone changed, switches (point 1) before the frame renders. `aim_origin` carries no sway or bob (ADR-0006 point 6), so standing still in the doorway cannot flicker. *Owner-confirmed default (2026-12-16):* the call sits in `Main`, not in Player Controller, so ADR-0006's `setup` is unchanged.

**5. Window panes through the existing tint.** Each window pane is an ordinary `retro_land` mesh listed in its zone's `windows`. While its zone's profile is active, `RetroFrame` sets `RetroTint.set_tint(pane, horizon_colour(time_of_day), 1.0)` every frame. At `tint_w` 1.0 the land shader's output is exactly the tint colour (ALBEDO × 0, EMISSION = tint; ADR-0001 §4), so the pane shows the outdoor horizon colour with no new shader. *Owner-confirmed default (2026-12-16):* the pane shows the key's horizon (`sky_fog_color`), not the zenith. Window panes are never `Interactable`s, so Interaction never overwrites their tint.

**6. Load and pinned profiles.** Scene Flow, in a load's Hold after the area check (ADR-0007 point 4), calls `frame.set_area_lighting(area)`: the outdoor set and keys from `region_id` (North East's on an unknown region, with the error naming it), the zones, or the area's whole-scene interior profile. Boot follows the same path, and the first revealed frame is right because Reveal waits at least one black frame after placement (ADR-0007 point 7). `frame.pin_hour(hour)` / `unpin_hour()` give the Pinned profile (rule 14): the outdoor profile at a fixed hour, set by Main Menu & Intro; a gameplay scene never pins.

**7. Door frames: the pass-through door is a closed dark slab.** A door the body walks through is a closed box mesh at least `door_slab_min_m` (0.2 m) thick, with outward faces (door art) and inward faces in a flat Night-dark colour, both on `retro_land`. Its `StaticBody3D` is on layer `cast_blocking` only (ADR-0006 point 5): it stops Interaction's cast and not the body. The zone boundary is the slab's mid-plane. While the camera is inside the slab (one to four frames at walking pace) it sees the inner faces, a dark frame, never the far side under the wrong profile. Turned entries and dark thresholds need no slab. *Owner-confirmed default (2026-12-16):* the brief dark frame is the "dark threshold" rule 13 already allows, and needs no code.

**8. Debug frame log.** In debug builds `RetroFrame` can record, per frame, the frame number, the active profile and the zone index of the origin (AC-32's evidence). It is off by default and never in release builds.

### Architecture Diagram

```
 Main._process:  ... player_controller.tick(dt)  ──►  frame.set_view_origin(aim_origin(local))  ──► presentation
                                                         │
 RetroFrame (Foundation)                                 ▼
   ZoneTest.zone_at(origin, zones) ──changed?──► switch on this frame:
     WorldEnvironment.environment ◄── outdoor Environment | interior Environment[profile_id]
     Sun DirectionalLight3D.visible ◄── outdoor only
     LocalLights.set_active_set ◄── AreaRoot.outdoor_lights | zone.lights      (ADR-0009)
     zone.windows ──RetroTint.set_tint(pane, horizon(t), 1.0) each frame while active
 Scene Flow (Hold, after the area check) ──► frame.set_area_lighting(area)
 Main Menu & Intro ──► frame.pin_hour(night_start_hour)

 shack door: [outer face | dark inner faces | outer face], cast_blocking only; zone boundary = mid-plane
```

### Key Interfaces

```gdscript
## In the area scene. Added to ADR-0007's area contract.
class_name InteriorZone extends Node3D
@export var profile_id: StringName
@export var boxes: Array[AABB]                    # zone-local space
@export var lights: LightSet                      # ADR-0009
@export var windows: Array[GeometryInstance3D]    # retro_land panes, tinted to the horizon colour

## Additions to AreaRoot (ADR-0007)
@export var region_id: StringName
@export var interior_zones: Array[InteriorZone]
@export var area_profile_id: StringName           # empty = outdoor scene

## Pure. Unit-tested.
class_name ZoneTest extends RefCounted
static func zone_at(point: Vector3, zone_xforms: Array[Transform3D], zone_boxes: Array) -> int   # -1 = outdoors

## Additions to RetroFrame (ADR-0001)
signal profile_changed(profile_id: StringName)    # local, presentation only; not on the Event Hub
func set_area_lighting(area: AreaRoot) -> void    # Scene Flow, in Hold
func set_view_origin(origin: Vector3) -> void     # Main, every rendered frame
func pin_hour(hour: float) -> void                # Main Menu & Intro (rule 14)
func unpin_hour() -> void
func active_profile() -> StringName               # &"outdoor", an interior id, or &"pinned"
```

### Implementation Guidelines
- The profile **must** switch only on a load (in Hold) or on the frame `ZoneTest.zone_at` changes. There **must never** be a fade or a blend between profiles.
- The zone test **must** use `aim_origin` of the local player, pushed by `Main` after Player Controller's tick, never the swayed camera transform and never an `Area3D` signal.
- `ZoneTest.zone_at` **must** be pure and unit-tested; Interior zones **must not** overlap (area check).
- An interior profile **must** have fog off, no sun and its own fixed ambient; its values **must never** follow the clock.
- Only `RetroFrame` **may** assign `WorldEnvironment.environment` or the sun's `visible`.
- Window panes **must** be `retro_land` meshes listed in `InteriorZone.windows` and tinted at `tint_w` 1.0; a separate sky-pane shader **must not** be added without amending ADR-0001.
- A pass-through door **must** be a closed slab at least `door_slab_min_m` thick with dark inner faces, its collider on `cast_blocking` only, its zone boundary at the mid-plane.
- Every hiding surface **must** carry a `cast_blocking` collider (rule 13; ADR-0006).
- Render layers and `light_cull_mask` **must not** be used to separate profiles.
- `profile_changed` **must not** be put on the Event Hub; it is local to the frame (rule 16).

## Alternatives Considered

### Alternative 1: Light layers and cull masks
- **Description**: Put interior meshes on one render layer and outdoor meshes on another; set each light's `light_cull_mask` (and the sun's) to its own side, with every light always on.
- **Pros**: No switch for lights; both sides can be lit at once.
- **Cons**: Ambient, fog and background are per `Environment`, not per layer, so an environment swap is still needed. Every mesh must sit on the right layer, a new authoring error to check. Both profiles' lights cost every frame, and the cap would need its own per-layer count. Whether `light_cull_mask` is honoured by `vertex_lighting` under Forward+ is **NOT SOURCEABLE**.
- **Rejection Reason**: It adds authoring and cost and still needs the swap; the hiding-surface rule means both sides never need light at once.

### Alternative 2: Edit one Environment's properties at the boundary
- **Description**: Keep one `Environment` and set fog, ambient and background on the crossing frame.
- **Pros**: One resource.
- **Cons**: Several property writes per switch instead of one assignment; easy to leave one behind.
- **Rejection Reason**: A whole-resource swap is atomic and easier to test. Kept as the fallback if verification item 1 fails.

### Alternative 3: `Area3D` triggers for the zone
- **Description**: An `Area3D` around the shack signals `body_entered` and `body_exited`.
- **Pros**: Built in; no box maths.
- **Cons**: Physics-step timing: at more than 60 Hz the render frame and the physics step disagree, so the switch can land a frame early or late (AC-32 fails). The body, not the `aim_ray` origin, would decide.
- **Rejection Reason**: The rule is per rendered frame on the origin.

### Alternative 4: Hysteresis or a short fade at the door
- **Description**: Switch a little past the boundary, or fade over 0.1 s.
- **Pros**: Hides any one-frame artefact.
- **Cons**: Rule 13 and AC-32 require a switch on the crossing frame with no fade or blend; the sway-free origin already removes flicker.
- **Rejection Reason**: Contradicts the GDD.

## Consequences

### Positive
- Isolation holds by construction: only one profile's lights are ever on.
- No new shader: window panes reuse the tint, and the slab is plain geometry.
- The zone test is pure and the switch is one frame, so AC-32 is testable from the frame log.

### Negative
- `AreaRoot` gains `region_id`, `interior_zones` and `area_profile_id`; level designers author boxes and list panes.
- `Main._process` gains one push call.
- A pass-through door shows one to four dark frames; art must accept the slab look.
- An Environment swap may hitch the first time (verification item 2).

## Risks
- **The swap hitches on first use** (item 2). *Mitigation:* render one frame of each environment behind the opaque boot cover (ADR-0007 point 4); measured in acceptance condition 3.
- **The swap lands a frame late** (item 1). *Mitigation:* Alternative 2 (property writes), checked with the same frame log.
- **The hidden sun still lights interior geometry** (item 3). *Mitigation:* `light_energy = 0` as well as hidden.
- **Window panes are not exact at `tint_w` 1.0** (item 4). *Mitigation:* add an `unlit` instance flag to the land shader (output = albedo, no light), by an amendment to ADR-0001.
- **The near plane clips the slab's inner faces** (item 5). *Mitigation:* raise `door_slab_min_m` (data).
- **A co-op guest's frame**: each machine draws only its own player (rule 16), so two players on either side of the door each see their own profile. No risk while there is no split-screen.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| retro-rendering.md | Rule 13: interior profile (warm dim ambient, local glows, no sun, no fog), switched on the frame the `aim_ray` origin crosses the zone, no load, fade or blend (TR-retro-rendering-009) | Points 1–4 |
| retro-rendering.md | Rule 13: "how the switch is built (one environment swapped at the boundary, or light layers and cull masks)" | Point 1: environment swap with sun and light-set switch; Alternative 1 rejected |
| retro-rendering.md | Rule 13: "what the camera shows in the frame or two when it is inside a door" | Point 7: the closed dark slab |
| retro-rendering.md | Rule 13: every local light in exactly one profile, lighting only its geometry; the sun never reaches interior geometry | Point 1 with ADR-0009's `LightSet` and `LocalLights` |
| retro-rendering.md | Rule 13: hiding surfaces block Interaction's cast, not the body | Point 7; ADR-0006 layer `cast_blocking` |
| retro-rendering.md | Rule 13: windows show the outdoor sky colour for `time_of_day` | Point 5 |
| retro-rendering.md | Rule 14: pinned time for non-gameplay scenes | Point 6: `pin_hour` |
| retro-rendering.md | States and Transitions: Outdoor, Interior, Pinned; change on load behind the fade or on crossing | Points 4, 6 |
| retro-rendering.md | Edge Cases: co-op players either side of the door; a region with no profile uses North East | Risks (local frame); point 6 |
| retro-rendering.md | AC-27, AC-32 | Acceptance conditions 1–2; point 8's frame log |
| scene-flow-loading.md | A loaded scene's profile and region applied in Hold, behind full cover | Point 6 |

TR-retro-rendering-009 is a provisional ID (not yet in `tr-registry.yaml`); `/architecture-review` registers it.

## Performance Implications
- **CPU**: one point-in-box test per zone per frame (one zone at MVP); on a switch, one resource assignment and at most 4 light toggles; one tint write per pane per frame while inside.
- **GPU**: inside, no fog and no sun; at most 4 local lights (ADR-0009). Possible one-time compile on the first swap (Risks).
- **Memory**: one extra `Environment` per interior profile (negligible).
- **Load Time**: interior environments are built in `RetroFrame.setup`; the area check gains the zone checks.
- **Network**: none (rule 16).

## Migration Plan
No production code exists. First stories: `ZoneTest` with unit tests; `set_area_lighting`, `set_view_origin` and the switch in `RetroFrame`; the greybox shack with its zone, slab door, window panes and four lights; AC-27 and AC-32 evidence. At acceptance, ADR-0007's `AreaRoot` listing gains `region_id`, `interior_zones` and `area_profile_id`, and ADR-0002's `Main._process` order gains the `set_view_origin` push (wording, made by the owner's accept run, not by this file).

## Validation Criteria
- Unit tests in `tests/unit/retro_rendering/` for `ZoneTest.zone_at` (inside, outside, on the boundary, a rotated zone, two zones, none).
- Area check tests: overlapping zones, an unknown `profile_id` or `region_id`, a window pane in `retro_no_tint`, all refused.
- Acceptance conditions 1–4 recorded with screenshots and the frame log.
- AC-29's no-profile fallback logged with the region named.

## Related
- ADR-0001 Rendering Pipeline (parent), ADR-0002 (frame order), ADR-0006 (`aim_origin`, `cast_blocking`), ADR-0007 (`AreaRoot`, Hold), ADR-0009 (`LightSet`, `LocalLights`)
- `design/gdd/retro-rendering.md`: rules 13, 14, 16; States and Transitions; Edge Cases; AC-27, AC-29, AC-32
- `design/gdd/scene-flow-loading.md` rule 4; `design/gdd/interaction.md` rule 3
