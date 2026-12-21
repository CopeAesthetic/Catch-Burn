# ADR-0006: Kayak Body and Player Physics

## Status
Accepted

## Date
2026-12-15

## Last Verified
2026-12-16

## Decision Makers
The owner (three choices on 2026-12-15: kinematic `CharacterBody3D` for the body and the kayak; the camera smoothed by our own interpolation, engine physics interpolation off; steps climbed as ramps in collision). Drafted with `/architecture-decision`.

Amended 2026-12-16 after `architecture-review-2026-12-16.md` (owner approved; C1 point 10, N1 points 5 and 8, N2 point 7 and `setup`, E2 Verification item 1): additions and wording, no decision reversed.

Amended 2026-12-16 on the acceptance of ADR-0009 to ADR-0015 (owner, as written); additions only, no decision reversed. The accepting ADR is the source for each:
- ADR-0015: `apply_push`'s "host only" reads "called only by `NetSession` on the host's instruction, on the machine that owns the body".

Amended 2026-12-21 (owner, "Add the walls", for Player Controller AC-31): point 5 gains layer 6 `foot_wall` for the invisible walls at the walkable area's edges, which only the foot body masks. On `solid` they would stop Interaction's cast, so a wall along the dock's berth side would block boarding the kayak from the dock. Row 1 no longer lists invisible walls; rails that should also stop the cast and the kayak stay on `solid`. No other decision changed.

## Summary
Player Controller's Open Question 5 left open what the player's body and kayak are built from and how the camera stays smooth above 60 Hz (AC-36), and no ADR said how physics-step modules are ticked or how Interaction's sphere cast is made. This ADR builds both the on-foot body and the kayak as kinematic `CharacterBody3D`s running the GDD's formulas in a physics tick that `Main` drives on game time, keeps physics at 60 Hz and places the camera and the local hull each rendered frame by our own interpolation, has step collision authored as ramps, and fixes the collision layers, `aim_ray` and Interaction's per-step sphere cast.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (stable, official), GDScript, Jolt 3D physics |
| **Domain** | Physics |
| **Layer** | Core |
| **Knowledge Risk** | HIGH: Jolt is the 3D default since 4.6 (collision margins may differ from GodotPhysics3D); 3D physics interpolation was moved to `SceneTree` in 4.5 (API unchanged, behaviour NOT SOURCEABLE locally) |
| **References Consulted** | Scratch-project probes on the installed 4.7.2 with Jolt (2026-12-15; see Verification Required); `docs/engine-reference/godot/modules/physics.md` (4.6 Jolt default and margins, 4.5 interpolation move, `CharacterBody3D.move_and_slide`, `intersect_ray`), `VERSION.md`, `breaking-changes.md` (4.7 Jolt `WorldBoundaryShape3D` sign, `Area3D` sees `SoftBody3D`), `deprecated-apis.md` (GodotPhysics3D not for new projects), `current-best-practices.md` |
| **Post-Cutoff APIs Used** | Jolt as the 3D physics engine (4.6 default; this project already uses it). No other post-cutoff API: `CharacterBody3D`, `CylinderShape3D`, `CapsuleShape3D`, `PhysicsDirectSpaceState3D` and `Engine.get_physics_interpolation_fraction()` predate the cutoff |
| **Verification Required** | Verified on 4.7.2 with Jolt in headless scratch projects (2026-12-15, the godot-specialist and this ADR's own probe; not in the local reference): a floating `move_and_slide()` moves the body along the contact but leaves `velocity` unchanged (the slid value is only in `get_real_velocity()`); the default `wall_min_slide_angle` (15°) stops a 10° glancing hit dead; with `wall_min_slide_angle = 0` and Formula 5 applied by our code to the stored velocity using the contact normals flattened to the water plane, a 4.5 m/s kayak keeps 3.18 m/s along a 45° bank, 0.78 m/s at 10°, stops head-on, and a 45° sloped bank acts as a vertical wall; `Engine.get_physics_interpolation_fraction()` works with `physics_interpolation` off and alternates evenly at the default `physics_jitter_fix` 0.5 (it wanders at 0); physics steps run before `_process` in a frame; `cast_motion()` returns `[safe, unsafe]` (`[1, 1]` = no hit) and misses a target the sphere already overlaps at its start; `get_rest_info()` returns `collider_id` and `rid`, not the object; a body added in a step is not seen by casts until the next step; the world viewport's `own_world_3d` space is separate from the root's. Still to prove: (1) a grounded capsule on a 40° ramp, corners and the AC-31 walker, and the kayak's `CylinderShape3D` under Jolt (the bank-slide figures above were not recorded against a named shape; the local reference says nothing about Jolt cylinders); (2) AC-36 on the 120 Hz Mac with vsync; (3) `top_level` nodes under the world SubViewport; (4) the per-step budgets on min-spec hardware (AC-34, Interaction AC-24). Items 1–3 in the first Player Controller story, item 4 there and in the first Interaction story |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001 (Accepted): the Camera3D and gameplay 3D live under `RetroFrame.get_world_viewport()`, and physics queries use that world. ADR-0002 (Accepted): composition, `int` slots, `Session.game_dt`, `Main` drives ticks. ADR-0003 (Accepted): calls only to earlier modules, registrations, `player_state_changed` and `capsized`. ADR-0004 (Accepted): knobs in `data/tuning/player_controller.json`. ADR-0005 (Accepted): physics code reads only `held` and `axis` |
| **Enables** | ADR-0007 (scene structure: the markers and the persistent players node this ADR asks for), ADR-0010 (Interior zone test from the camera origin), ADR-0015 (net transport: the plain player state and host-applied pushes) |
| **Blocks** | The first Player Controller and Interaction stories; Casting's `aim_ray` read |
| **Ordering Note** | Player Controller is built at step 10 (Core), before Interaction. This ADR adds `Main._physics_process` beside ADR-0002's `Main._process` tick; it changes no build order |

## Context

### Problem Statement
Player Controller (Approved) defines walking and paddling as eased 2D velocities, a bank that removes the part of the velocity pointing into it, pushes as velocity changes and a capsize that is only a timed state. It leaves open (its Open Question 5) whether the kayak is a kinematic body or a Jolt physics body, and whether the engine's physics interpolation or our own per-frame blend keeps the camera smooth above 60 Hz (AC-36). Interaction routes its target search through `aim_ray` with a sphere cast once per physics step, but no ADR says how either is built. And ADR-0002 ticks game-time modules from `Main._process` only: nothing says who runs the physics step, or how the solo pause stops it.

### Constraints
- The formulas are already tuned to the browser sketch the owner played (Formula 4: "these are the sketch's dynamics exactly"); a body that changes them changes the game.
- The solo pause stops this system's physics step altogether, and the kayak resumes at the same speed (rule 2). Game time stops only through `Session.game_dt` (ADR-0002); the engine is never paused.
- Physics runs at 60 Hz; displays run at 60–144 Hz (the M3 Pro test Mac at 120 Hz).
- Position is never saved (rule 17); every load is a placement.
- Four players per host in co-op; solo has one.

### Requirements
- Walking with strafe, paddling with turn and free look, bank slide, no fall, no stuck state (rules 7–14).
- `aim_ray` without sway for Casting, Interaction and Retro Rendering (rule 6).
- `place(point)` from any state; pushes and the soft capsize (rules 17–20).
- ≤ 0.2 ms per physics step for four controllers on the host (AC-34); Interaction ≤ 0.1 ms per step (AC-24).
- A distinct camera yaw on every rendered frame while turning (AC-36).

## Decision

**1. Kinematic bodies, two per player slot.** Each slot has a **foot body** and a **kayak body**, both `CharacterBody3D`, created by Player Controller and never freed while the slot exists. Exactly one is active; the other has its collision layer and mask cleared, except the kayak body at its berth (point 5).
- The foot body is `MOTION_MODE_GROUNDED` with a `CapsuleShape3D` (radius 0.3 m, height 1.7 m; Reference values), `floor_max_angle = floor_max_angle_deg`, `floor_snap_length` from data, `up_direction = Vector3.UP`. Gravity only holds it to the floor (rule 8): no jump, no fall state.
- The kayak body is `MOTION_MODE_FLOATING` with a vertical `CylinderShape3D` of radius `kayak_radius_m` (the GDD's circle on the water plane; turning in place never changes what it touches). Its `y` is fixed to the area's water height every step and its velocity has no `y`.
- Each step Player Controller computes the wanted velocity with the GDD's formulas (Formula 1 on foot, Formulas 3–4 in the kayak) on its **own stored velocity**, sets the body's `velocity` from it and calls `move_and_slide()`, which moves the body along any contact.
- **The kayak's bank slide is our code, not the engine's.** A floating `move_and_slide` never changes `velocity` (verified), so after it Player Controller applies Formula 5 to the stored 2D velocity once for each slide collision of the step, using that collision's normal with its `y` removed and renormalised: `v ← v − min(0, v · n) × n`. The kayak has `wall_min_slide_angle = 0` (the default 15° stops a glancing hit dead), its position's `y` is set back to the water height and the body's `velocity` is never read back. A sloped bank therefore acts as a vertical wall, as Formula 5 assumes. The foot body uses `move_and_slide`'s grounded behaviour as it is (Formula 1 defines no wall rule).
- `move_and_slide` integrates over the engine's physics step, not over `game_dt`. That is exact because `game_dt` is only ever 0 or `delta` (ADR-0002); if a time scale is ever added, the velocity handed to the body must be scaled by `game_dt / delta`.
- `floor_max_angle` is in radians: `deg_to_rad(floor_max_angle_deg)`.
- No `RigidBody3D` is used for players or kayaks, so Jolt never integrates them: pushes stay velocity changes (Formula 6) and a frozen step is simply a step not taken.

**2. The physics tick runs on game time, driven by `Main`.** `Main._physics_process(delta)` calls `physics_tick(delta)` on each physics module in build order: Player Controller, then Interaction. Neither implements `_physics_process` itself. Player Controller asks `Session.game_dt(delta, player)` for each slot; when it returns 0 (the solo `&"settings"` stop, a solo transition, the overnight), that slot's step is skipped entirely (no `move_and_slide`, no timers) and its previous pose is set equal to its current one, so the camera holds still (point 3). This extends ADR-0002 Decision 7 to the physics step and amends its sentence that physics bodies use the engine's own `_physics_process` (reworded in ADR-0007's changeset); the engine is still never paused.

**3. The camera is smoothed by our own interpolation.** `physics/common/physics_interpolation` stays **off**, and `physics/common/physics_jitter_fix` keeps its default 0.5. Physics runs at 60 Hz; each body keeps its previous and current pose (position, and the kayak's heading), and the previous pose is saved at the **start of every physics step**, so a frame that runs two steps still blends between the last two. Each rendered frame, Player Controller's `tick(delta)` (called by `Main._process`, ADR-0002 Decision 7) reads `Engine.get_physics_interpolation_fraction()` and places:
- the local player's `Camera3D` (one per machine, `top_level`, under the world viewport; ADR-0001) at the blended position plus eye height; its rotation uses the **current** look angles, never blended (on foot the body yaw and pitch from `look`; in the kayak the blended heading (`lerp_angle`) plus the current `head_yaw` and pitch), plus sway (Formula 7);
- the local player's hull and bow visual (a `top_level` node beside the kayak body) at the blended kayak pose, so the hull never judders against the camera.
`look` is applied in `tick` every rendered frame (mouse and stick, ADR-0005 `axis`), never waiting for a physics step, so the view answers the mouse at the display's rate. The rod and paddle are children of the camera. Other players' bodies are drawn at their physics pose at MVP (solo has none); ADR-0015 decides how remote players are smoothed. `place` (point 6) and a frozen step set previous = current, so the camera never blends across a teleport.

**4. Step collision is authored as ramps.** `CharacterBody3D` has no step climbing, so the collision of every step on a walkable route is a ramp no steeper than `floor_max_angle_deg` (40°); the visible steps are unchanged. `step_height_m` (0.3 m) stays as the tallest visible step a ramp may cover, an authoring rule checked by the scene check in AC-31. There is no step-up code.

**5. Collision layers.** Named in `project.godot` (`layer_names/3d_physics`), never as literals in code:

| # | Layer | On it | Foot body mask | Kayak mask | Interaction cast mask |
|---|---|---|---|---|---|
| 1 | `solid` | walls, furniture, rails, dock, posts, rocks, the bank | ✓ | ✓ | ✓ |
| 2 | `cast_blocking` | hiding surfaces that stop the cast, not bodies (Retro Rendering rule 13) | | | ✓ |
| 3 | `interactable` | each interactable's use collider | | | ✓ |
| 4 | `foot_body` | every foot body | (none: bodies on foot pass through each other) | | ✓ |
| 5 | `kayak` | every kayak body, berthed or paddled | | ✓ | ✓ |
| 6 | `foot_wall` | the invisible walls at the walkable area's edges (rule 9; added 2026-12-21) | ✓ | | |

Lily pads and reeds have no collision (rule 14). A berthed kayak keeps layer `kayak` (another player's kayak bumps it; a push on a kayak not in the Kayak state is ignored, Edge Cases) and is an interactable for "Get in". It is not an `Interactable` (ADR-0007 point 5: those are `StaticBody3D`s in the area, and nothing in an area may reference `Players`); Interaction recognises it by `kayak_slot(collider_id)` (point 8).

**6. Queries and commands.** All per player slot (ADR-0002). `aim_ray` is two queries, `aim_origin(player)` and `aim_direction(player)`, with no sway, bob or roll (rule 6). For the local player they give the pose last presented (what the player saw); for any other slot, the current physics pose. `place(player, point: Transform3D)` sets the active body to On foot at `point`, zeroes velocity, `head_yaw`, pitch, capsize and every paddle hold, parks the kayak at the slot's berth, resets the interpolation (previous = current) and announces `player_state_changed` (ADR-0003). Paddle holds are a set of holder names per slot (`hold_paddle`, `release_paddle`; rule 13), cleared on `place`, when a capsize ends and when the state leaves Kayak. Pushes (`apply_push`, host only; Multiplayer calls it at Alpha, ADR-0015) are summed per player within a step and applied at the start of that player's next step, with the tip test run once on the sum (Formula 6, Edge Cases). The capsize is a state and a timer on game time plus a camera dip; it moves no body.

**7. Who calls whom (ADR-0003 Decision 2).** Player Controller is built at step 10, after Day, Night & Sleep (6), Retro Frame (7) and Scene Flow (8), and before Interaction, Inventory and the Feature modules.
- Earlier modules reach it only by registration: the wake placer (`register_wake_placer`, ADR-0003); **new here**, `register_bed_handlers(lie_down, get_up)` on Day, Night & Sleep for rule 22 (added to ADR-0003's registration list in this changeset); Scene Flow's transition-owner callbacks for the push-off, the climb-out and a load's placement (ADR-0007).
- Scene Flow (step 8) is earlier, so Player Controller calls it directly: `scene.transition()` for the push-off and the climb-out, and `scene.current_area()` for the area's facts (water height, berths, launch and disembark points, lie and bedside points), read on `area_ready` and whenever it places (ADR-0007 points 4 and 9).
- Later modules call it directly: Interaction (`aim_origin`, `aim_direction`, `state`, `at_berth`, `paddle_held`, the kayak's use), Casting and Chill (`hold_paddle`, `release_paddle`, `aim_*`), Inventory (`set_kayak`, below), Multiplayer (`apply_push`).
- The equipped kayak's stats: Inventory owns the loadout and is built later, so it calls `set_kayak(player, kayak_id)` when the kayak changes and once at `new_game()`/restore; Player Controller resolves `paddle_speed` and `tip_resistance` through `GearDB.resolve` (earlier) and uses the new values from its next step (Edge Cases). This answers who supplies the kayak part of the loadout (TR-inventory-storage-004, partial).

**8. Interaction's sphere cast.** Interaction's `physics_tick` runs once per **local** player per physics step, after Player Controller's, in Gameplay only, on the world viewport's space (`get_world_3d().direct_space_state` of a node under it; ADR-0001), with the cast mask of point 5 and the player's own bodies excluded by RID (`body_rids(player)`):
- First `get_rest_info()` with the sphere at `aim_origin`, because a sweep misses anything the sphere already overlaps where it starts (verified under Jolt); a hit there is the first contact (`t_hit` = 0).
- Otherwise `cast_motion()` sweeps the `SphereShape3D` of `target_radius_m` along `aim_direction` for `L` (Interaction Formula 1); `[1, 1]` is no hit. At the unsafe fraction, `get_rest_info()` gives the contact, and the collider is `instance_from_id(info.collider_id)`.
- Interactables' use colliders and `cast_blocking` surfaces are `StaticBody3D`s (an interactable's use collider may be its solid collider), never `Area3D`s, so `collide_with_areas` stays false.
- The one target that is not an `Interactable` is a berthed kayak: when `player_controller.kayak_slot(info.collider_id)` is 0 or more, the target is that slot's kayak, and its query and use are Player Controller's handlers, which Interaction registers in its own `setup` (ADR-0007 point 5).
- The direct space state is used only inside `physics_tick`. A body added in a step is seen by casts from the next step, so tests step once after building a scene. One cast per local player per step; no `RayCast3D` or `ShapeCast3D` nodes.

**9. Data.** Every value in Player Controller's Formulas and Reference values lives in `res://data/tuning/player_controller.json`, checked at build step 3 by `PlayerController.knob_schema()` (ADR-0004, policy `refuse`), and Interaction's in `res://data/tuning/interaction.json`. The markers (`launch_point`, `disembark_point`, four berths, the bed and four lie/bedside pairs, the join point) and the area's water height come from the scene (ADR-0007), never from data or code.

**10. Player Controller's own fade.** The stuck placement (Edge Cases), `lie_down` and `get_up` (rule 22) are not transitions (Scene Flow rule 4): they keep this system's `placeholder_fade_s` fade and are the only placements outside a transition's Hold, apart from `Main`'s boot placement (ADR-0007 point 4). Player Controller owns one `CanvasLayer` in the root viewport at `UILayers.PLAYER_FADE` (below Scene Flow's cover at 100 and above the HUD and the phone; ADR-0011 sets the number), holding a full-screen black `ColorRect` with `MOUSE_FILTER_IGNORE`, hidden at alpha 0 and drawn for the local player only. The fade runs on that slot's `game_dt`: half of `placeholder_fade_s` to black, the placement or state change on the black frame, half back. So the solo pause freezes it and no real-time timer is added, and `move` is ignored while it runs. A `place` called by a transition owner (the overnight, a load) cancels a running fade and sets its alpha to 0, because Scene Flow's cover is then above it.

### Architecture Diagram

```
Main._physics_process(delta)  (60 Hz, build order)
  ├─ PlayerController.physics_tick(delta)
  │     for each slot: dt = Session.game_dt(delta, slot); dt == 0 → skip, prev = curr
  │       pushes summed → tip test (Formula 6) → wanted velocity (Formulas 1, 3, 4; holds)
  │       prev = curr; body.velocity = v; body.move_and_slide()
  │       kayak: v ← Formula 5 per slide collision (normal flattened); y = water height → curr pose
  └─ Interaction.physics_tick(delta)   local players, Gameplay only
        sphere cast_motion + get_rest_info along aim_ray (mask: solid, cast_blocking, interactable, bodies)

Main._process(delta)  (display rate, build order)
  └─ PlayerController.tick(delta)
        look → yaw/pitch/head_yaw (every frame)
        f = Engine.get_physics_interpolation_fraction()
        Camera3D (top_level) = lerp(prev, curr, f) + eye height, yaw, pitch, sway
        hull visual (top_level) = lerp(prev, curr, f)

Earlier modules ──registration──► PlayerController.place / lie_down / get_up   (DNS, Scene Flow)
Later modules ──direct call──► aim_origin/aim_direction, state, at_berth, hold/release_paddle, set_kayak, apply_push
PlayerController ──event──► player_state_changed, capsized (ADR-0003)
```

### Key Interfaces

```gdscript
## Player Controller (Core). Built at step 10. Owns every slot's bodies and the local camera.
class_name PlayerController extends Node
static func knob_schema() -> KnobSchema
func setup(session: Session, events: EventHub, input: SettingsInput, gear: GearDB,
		frame: RetroFrame, day: DayNightSleep, scene: SceneFlow, knobs: Dictionary) -> void   # registers wake placer and bed handlers; Players node and own fade layer
func physics_tick(delta: float) -> void        # Main._physics_process only
func tick(delta: float) -> void                # Main._process only: look, camera, hull, sway
# Queries (side-effect free)
func state(player: int) -> StringName          # &"on_foot", &"kayak", &"boarding", &"disembarking", &"capsized", &"in_bed"
func aim_origin(player: int) -> Vector3        # no sway; local player: last presented pose
func aim_direction(player: int) -> Vector3     # unit length
func at_berth(player: int) -> bool             # Formula 8
func paddle_held(player: int) -> bool
func body_rids(player: int) -> Array[RID]      # foot and kayak bodies, for casts to exclude
func kayak_slot(collider_id: int) -> int       # the slot whose berthed kayak this is, or -1; Interaction's kayak target
# Commands (per-player state; ADR-0003 Decision 2)
func place(player: int, point: Transform3D) -> void
func hold_paddle(player: int, holder: StringName) -> void
func release_paddle(player: int, holder: StringName) -> void
func set_kayak(player: int, kayak_id: StringName) -> void
func apply_push(player: int, impulse_mps: Vector2, source: int) -> void   # host only; summed per step

## Registration added to Day, Night & Sleep (ADR-0003's registration list)
func register_bed_handlers(lie_down: Callable, get_up: Callable) -> void   # (player: int, bed: StringName) / (player: int)

## Interaction (Core). Built after Player Controller.
class_name Interaction extends Node
func physics_tick(delta: float) -> void        # Main._physics_process only; one sphere cast per local player
```

### Implementation Guidelines
- Players and kayaks must be `CharacterBody3D`; no `RigidBody3D` may carry a player or a kayak.
- No module may implement `_physics_process`; `Main._physics_process` must call each physics module's `physics_tick` in build order.
- A player slot's physics step must be skipped when `Session.game_dt(delta, player)` is 0, and its previous pose set to its current pose.
- `physics/common/physics_interpolation` must stay off; the camera and the local hull must be placed in `tick` from `Engine.get_physics_interpolation_fraction()`.
- `look` must be applied every rendered frame in `tick`; movement (`move`) must be read only in `physics_tick`, through `held`/`axis` (ADR-0005).
- `place` and any other teleport must reset the interpolation (previous = current).
- `aim_origin`/`aim_direction` must never include sway, bob or roll.
- Collision layers must be referenced through one hand-written constants script whose names match `project.godot`'s `layer_names/3d_physics/layer_N` (a test compares them through `ProjectSettings`; the engine has no name-to-bit lookup), never as bare numbers.
- The kayak must apply Formula 5 to its own stored velocity from the step's slide collisions (normals flattened to the water plane), with `wall_min_slide_angle = 0`; a body's `velocity` must never be read back as the next step's velocity.
- The previous pose must be saved at the start of every physics step; the camera's rotation must use the current look angles, never blended ones.
- Physics queries must use the world viewport's space and run only inside a `physics_tick`.
- Every step on a walkable route must have ramp collision no steeper than `floor_max_angle_deg`.
- Earlier modules must reach Player Controller only through registrations; Player Controller must never call a module built after it.
- Player Controller's own `placeholder_fade_s` fade must cover only `lie_down`, `get_up` and the stuck placement, on `UILayers.PLAYER_FADE`, timed on the slot's `game_dt`; every other placement happens in a transition's Hold (or is `Main`'s boot placement).

## Alternatives Considered

### Alternative 1: A Jolt `RigidBody3D` kayak
- **Description**: Paddling as forces, drag as damping, the bank and kayak bumps as real contacts; on foot stays a `CharacterBody3D`.
- **Pros**: Physical bumps between kayaks for free.
- **Cons**: The tuned formulas become force tuning and Formula 5 is no longer exact; the solo pause needs the body frozen and its velocity restored; pushes, the tip test and the bump cap must be rebuilt on contacts; co-op must replicate a simulated body.
- **Rejection Reason**: Owner choice; the GDD already defines the motion kinematically and the sketch's feel depends on it.

### Alternative 2: Our own shape casts, no body nodes
- **Description**: Integrate positions ourselves and sweep shapes through `PhysicsDirectSpaceState3D`.
- **Pros**: Full control of every contact.
- **Cons**: Re-implements sliding, floor snapping and depenetration that `CharacterBody3D` already does.
- **Rejection Reason**: Cost without a gain the GDD needs.

### Alternative 3 (smoothing): Engine 3D physics interpolation
- **Description**: Turn on `physics_interpolation`; bodies and the hull are smoothed by the engine; the camera is excluded and placed each frame from the body's interpolated transform.
- **Pros**: Less code; remote bodies are smoothed too.
- **Cons**: Its behaviour after the 4.5 move to `SceneTree` is NOT SOURCEABLE locally; the mouse look still needs a per-frame camera.
- **Rejection Reason**: Owner choice; two poses per body are cheap and fully testable (AC-36).

### Alternative 4 (steps): Step-up code
- **Description**: When blocked low, test a move raised by `step_height_m` and snap down.
- **Pros**: Rule 9 as written; no ramp authoring.
- **Cons**: More code and more Jolt edge cases (margins at step edges).
- **Rejection Reason**: Owner choice; ramps cost nothing at run time and the scene check already exists.

## Consequences

### Positive
- The GDD's formulas run unchanged, at any frame rate.
- The solo pause, transitions and the overnight stop movement through the one `game_dt` rule.
- A smooth camera at 120–144 Hz with no dependence on unverified engine interpolation.
- Co-op state stays the GDD's small plain state (rule 21).

### Negative
- Kayak bumps in co-op are not physical; Multiplayer must compute pushes (as the GDD already says).
- Every walkable step needs ramp collision, and the scene check must enforce it.
- Our own interpolation must be reset on every teleport, and every new visual that follows a body (a remote player at Alpha) must be smoothed by whoever adds it.
- Day, Night & Sleep's registration list grows by one (`register_bed_handlers`).

## Risks
- **The engine's slide is taken for Formula 5.** `move_and_slide` leaves `velocity` unchanged in floating mode and its default 15° minimum slide angle stops glancing hits (both verified). *Mitigation:* point 1's own Formula 5 on the stored velocity; tests at 45°, 10°, head-on, a sloped bank and a corner, from Formula 5's examples. `move_and_collide` with the same Formula 5 gave identical results in the probe and is the fallback.
- **Jolt margins change corners or the ramps** (item 1). *Mitigation:* the scripted walker of AC-31 and a corner test; `safe_margin` is a knob if needed.
- **The camera blends across a teleport.** *Mitigation:* `place` and frozen steps reset the interpolation; a test places a moving kayak and checks the next rendered frame shows no intermediate pose.
- **Uneven camera steps on a real display** (item 2). *Mitigation:* AC-36 measured on the 120 Hz Mac with vsync in the first story; `physics_jitter_fix` stays at 0.5, where the probe's fraction alternated evenly (at 0 it wandered).
- **The cast misses a target at the eye or a thin interactable.** *Mitigation:* point 8's start-overlap check; Interaction's Formula 1 examples (the Tackle Box at 1.9 m, the lunchbox edge 0.10 m off the line) become tests; `intersect_shape` at the hit point is the fallback.
- **A cast right after `place` sees the old scene state** (a body added in a step is seen from the next). *Mitigation:* Interaction finds no target for that one step, which the player cannot see; tests step once after building a scene.
- **AC-36 asks for 144 Hz, the test Mac runs at 120 Hz.** *Mitigation:* the AC is checked at the display's rate (at least the refresh rate minus 4 distinct yaw values a second); a 144 Hz check waits for the Windows PC.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| player-controller.md | Rules 7–14, Formulas 1, 3–5: walking and paddling from `move`/`look`, bank slide, no fall; OQ5 (TR-player-controller-001, baseline) | Points 1, 2, 4 |
| player-controller.md | AC-36: smooth camera above 60 Hz (TR-player-controller-001) | Point 3 |
| player-controller.md | Rule 6: `aim_ray` without sway for every other system (TR-player-controller-002) | Point 6; `aim_origin`, `aim_direction` |
| player-controller.md | States and Transitions: the published state (TR-player-controller-003, baseline) | `state()`, `player_state_changed` (ADR-0003) |
| player-controller.md | Rules 18–20, Formula 6: `apply_push`, soft capsize (TR-player-controller-005, baseline) | Point 6 (summed pushes, host only, capsize as state) |
| player-controller.md | AC-34: ≤ 0.2 ms per physics step for four controllers (TR-player-controller-007, baseline) | Performance Implications |
| player-controller.md | Rules 2, 13, 17, 22: solo pause stops physics; paddle holds; `place`; In Bed | Points 2, 6, 7 |
| interaction.md | Rule 3, Formula 1: one focused object along `aim_ray` by a sphere cast once per physics step (TR-interaction-001) | Point 8 (the cast); prompt, glyph and tint stay Interaction's, ADR-0001 and ADR-0011 |
| interaction.md | AC-24: ≤ 0.1 ms per physics step (TR-interaction-003) | Point 8; Performance Implications |
| inventory-storage.md | Who supplies the equipped kayak to Player Controller (TR-inventory-storage-004, partial) | Point 7: `set_kayak` |

## Performance Implications
- **CPU**: Per slot per step, one `move_and_slide` with one shape and a few contacts, plus the formulas. Budget ≤ 0.2 ms per physics step for four controllers on the host on min-spec hardware (AC-34); one sphere cast per local player per step, ≤ 0.1 ms (Interaction AC-24). Both are measured in their first stories. Per rendered frame: two pose blends and a camera transform, negligible.
- **Memory**: Two bodies and two poses per slot. Negligible.
- **Load Time**: None beyond creating the bodies once.
- **Network**: None at MVP. At Alpha, the plain state of rule 21 (ADR-0015).

## Migration Plan
No game code exists. In the same changeset: Player Controller's Open Question 5 is closed, its Formulas intro names `data/tuning/player_controller.json` instead of a config resource, rule 9 and its step edge case say steps are ramps in collision, and AC-34 reads min-spec hardware instead of the Steam Deck (platform decision 2026-12-14); `architecture.md` closes QQ-02 and names Interaction's sphere cast; ADR-0003's registration list gains `register_bed_handlers`. All wording; the GDDs stay Approved.

## Validation Criteria
- Unit tests (`tests/unit/player_controller/`): Formula 1, 4 and 6 examples step for step; a kayak at 4.5 m/s into a 45° bank keeps 3.18 m/s along it, at 10° keeps 0.78 m/s, head-on stops with no bounce, a 45° sloped bank stops it like a wall, a corner ends at a stop; `game_dt` 0 skips the step and the kayak resumes at the same speed; `place` from a moving kayak resets velocity, holds and interpolation; two pushes in one step are tip-tested on their sum (AC-28); `set_kayak` changes `v_max` on the next step.
- Integration: the AC-31 scripted walker on the greybox home scene (ramps, rails); Interaction's Formula 1 examples as sphere-cast tests on a test scene.
- Manual and profiled: AC-36 on the 120 Hz Mac (distinct yaw every frame); AC-34 and Interaction AC-24 on min-spec hardware.
- Scans: no `_physics_process` in a module script; no `RigidBody3D` under a player; no bare collision-layer numbers; `physics_interpolation` off in `project.godot`.

## Related
- ADR-0001 (Camera3D under the world viewport; physics queries in its world), ADR-0002 (ticks, `game_dt`, slots), ADR-0003 (call direction, registrations, `player_state_changed`), ADR-0004 (tuning files), ADR-0005 (`held`/`axis` in physics)
- To write: ADR-0007 (markers, water height, the persistent players node, transition-owner callbacks), ADR-0010 (Interior zone from the camera origin), ADR-0015 (remote smoothing, pushes)
- GDDs: player-controller.md, interaction.md, inventory-storage.md, day-night-sleep.md
- architecture.md: QQ-02, Required ADRs row 5, Module Ownership (Player Controller, Interaction)
