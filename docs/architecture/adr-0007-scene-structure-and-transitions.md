# ADR-0007: Scene Structure and Transitions

## Status
Accepted

## Date
2026-12-15

## Last Verified
2026-12-16

## Decision Makers
The owner (three choices on 2026-12-15: Day, Night & Sleep and Save/Load reach Scene Flow through a registration, not a build-order change; the area scene is instantiated and bound at the end of the build; the ADR-0002/ADR-0006 physics-tick wording is fixed in this changeset). Drafted with `/architecture-decision`.

Amended 2026-12-16 after `architecture-review-2026-12-16.md` (owner approved; C1 Consequences and guidelines, N1 point 5, N3 and N4 and N6 point 4, N5 point 7 and guidelines): additions and wording, no decision reversed.

Amended 2026-12-16 on the acceptance of ADR-0009 to ADR-0015 (owner, as written); additions only, no decision reversed. The accepting ADR is the source for each. The interface items are folded into Key Interfaces 2026-12-16 (architecture review of ADR-0009–0015, finding C2), each marked with its source:
- ADR-0009: the `AreaRoot` listing gains `outdoor_lights` (a `LightSet`).
- ADR-0010: the `AreaRoot` listing gains `region_id`, `interior_zones` and `area_profile_id`.
- ADR-0012: the wake-up save is `save_load.save_wake_up(on_done)`; the overnight waits for `on_done` before the wake.
- ADR-0013: point 6 gains `on_area_ready` and `release`'s `owner_notice`; point 4 notes the Vertical Slice boot (menu stage, no `new_game` at boot); Key Interfaces gain `set_target`, `failure_notice`, `target_area`, `load_menu_stage`, `teardown`.
- ADR-0015: the transition kinds gain a provisional `&"join"` for the Multiplayer GDD.

## Summary
No ADR said where gameplay scenes sit in the tree, how a scene tells the modules where its launch point, berths, beds and shade casters are, or how a move between places is covered, so Day, Night & Sleep and Player Controller each carry a stand-in fade. This ADR puts one persistent world under `RetroFrame.get_world_viewport()` with the current area and a persistent players node side by side, gives every area a typed `AreaRoot` contract that the build checks, binds the area at the end of the build, and builds Scene Flow's transition contract at MVP as a fade-only stub (Cover, Hold, Reveal, `release()`), reached by earlier modules through a registration.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (stable, official), GDScript |
| **Domain** | Core (scene management), UI (the cover layer) |
| **Layer** | Foundation (Scene Flow), with the area contract used by Core |
| **Knowledge Risk** | MEDIUM: the engine reference has no core or loading module; every API used at MVP predates the cutoff and no 4.5–4.7 change to it is listed |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md`, `deprecated-apis.md` (`instantiate()` since 4.0), `current-best-practices.md`, `modules/ui.md`; ADR-0001 (world viewport, UI layers above the upscale) |
| **Post-Cutoff APIs Used** | None. `ResourceLoader.load()`, `PackedScene.instantiate()`, `Node.add_child()`, `queue_free()`, `CanvasLayer`, `ColorRect`, `Marker3D`, typed `@export` of Node types, `Engine.get_process_frames()` |
| **Verification Required** | Verified on 4.7.2 (2026-12-15, godot-specialist scratch probes, headless and one Metal window on the M3 Pro; not in the local reference): typed `@export` Node and `Array[Marker3D]` / `Array[ShadeCaster]` references are set right after `instantiate()`, before `add_child`, but global transforms read as identity (with an error) until the node is in the tree; a `CanvasLayer` at `layer` 100 draws above the upscale `TextureRect` and above lower UI layers; a `queue_free`d area's bodies miss rays and `get_rest_info` from the next physics step and `instance_from_id` returns null (in the same frame they still answer); an instance id taken before `add_child` equals the `collider_id` a cast reports; a SubViewport with `own_world_3d` has a null `world_3d` property (use `find_world_3d()`); `_process` delta is capped after a stall (0.136 s after an 800 ms stall). Still to check: (1) the cover under ADR-0001's CRT layer with the CRT on, screenshot in the first Scene Flow story; (2) the boot load time of the greybox area on the Mac, behind the opaque cover; (3) `ResourceLoader.load("uid://…")` for area paths and that the export filter includes scenes named only in JSON (ADR-0004 Verification item 3). Background loading and two live areas are NOT SOURCEABLE and out of scope (ADR-0013) |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001 (Accepted): the world viewport and root-viewport UI layers. ADR-0002 (Accepted): composition, `bind(services)`, `Session.stop_time`, `Main` ticks. ADR-0003 (Accepted): call direction, registrations, `load_started` / `load_finished` / `transition_finished`. ADR-0004 (Accepted): `data/areas.json` and `data/tuning/scene_flow.json`. ADR-0005 (Accepted): `set_context(&"cutscene_loading")`, which cancels holds and clears the frame's edges. ADR-0006 (Accepted 2026-12-16): the persistent players node, `place`, the markers it reads, Interaction's casts |
| **Enables** | ADR-0008 (Save/Load's registration with Scene Flow and the saved area id), ADR-0010 (the area's light profile and Interior region), ADR-0011 (UI layers below the cover), ADR-0013 (background loading behind the same contract), ADR-0015 (per-player transitions over the network) |
| **Blocks** | The first Scene Flow, Day, Night & Sleep overnight and Player Controller boarding stories; the greybox home-and-pond scene |
| **Ordering Note** | No build step moves. The area is no longer built at ADR-0002's step 9: it is loaded and bound by Scene Flow after step 12, before save registration is closed and `new_game()` / `restore()` runs (ADR-0002's diagram is reworded in this changeset) |

## Context

### Problem Statement
Scene Flow & Loading (Approved) defines one per-player transition contract with Cover, Hold and Reveal phases, an owner who does the work behind the cover and calls `release()`, and a watchdog, but no ADR says how it is built or where scenes live. Three gaps follow. Day, Night & Sleep (build step 6) and Save/Load (step 5) must ask Scene Flow (step 8) for a transition, which ADR-0003 forbids as a direct call. ADR-0002 binds the pond scene at step 9, but the area's objects need Interaction and other modules built at steps 10–12. And Player Controller (ADR-0006), Shade, Day, Night & Sleep and Interaction all need the area's markers, casters and objects, with no contract for finding them.

### Constraints
- Gameplay 3D and the camera live under `RetroFrame.get_world_viewport()` (ADR-0001); UI lives only in root-viewport `CanvasLayer`s above the upscale.
- No autoloads, no `get_node` to siblings or `/root`, no groups as lookup (ADR-0002); a scene object gets references only through `bind`.
- Earlier modules reach later ones only by registration; event payloads are never nodes (ADR-0003).
- At MVP and the Vertical Slice, Home and Lil' Puffin' Pond are one continuous scene: push-off, climb-out and the overnight load nothing (Scene Flow rule 4).
- Background loading is not sourceable from the engine reference (Scene Flow Open Question 2); it is ADR-0013's.
- A transition stops game time in solo and changes the context on the frame it is accepted (Scene Flow rules 6–7; Day, Night & Sleep rule 8).

### Requirements
- One per-player `transition` contract; Cover, Hold, Reveal; owner's `release()`; the Hold minimum and `hold_cap_s` watchdog; first request wins, the overnight forces over a push-off or climb-out Cover (rules 1–3, 14–15).
- Placement only in Hold, as the owner's last act (rule 5).
- Context `cutscene_loading` on acceptance, game time stopped in solo, Gameplay restored when Reveal completes (rules 6–7).
- Every cover drawn above the HUD and the phone (rule 11).
- `load_started`, `load_finished`, `transition_finished` (rule 13; ADR-0003).
- One wake point per player slot; a launch point, four berths, a disembark point, the bed and four lie/bedside pairs, a join point, the water height, shade casters and north per area (Player Controller rules 15–17, 22; Shade rule 1).

## Decision

**1. One world, the area and the players side by side.** Under `RetroFrame.get_world_viewport()` there are two persistent nodes, each created by its owner in `setup()`:
- `AreaSlot` (a `Node3D`, Scene Flow's): holds the current area's root, and during a Vertical Slice area swap the incoming one too (ADR-0013).
- `Players` (a `Node3D`, Player Controller's; ADR-0006): every slot's foot and kayak bodies, the hull visuals and the local `Camera3D`.
An area swap never touches `Players`, so bodies and the camera survive every load. Nothing under `AreaSlot` may hold a reference to anything under `Players`, or the reverse. `SceneTree.change_scene_*` is never used: the main scene stays `main.tscn` for the whole run (ADR-0002).

**2. The area contract.** Every area scene's root is an `AreaRoot` (`Node3D`), whose typed exports are the area's facts. They are set in the editor, never found by name or group at run time:
- `area_id: StringName`, `water_height_m: float`, `pond_north_deg: float`;
- `launch_point: Marker3D`, `disembark_point: Marker3D`, `berths: Array[Marker3D]` (four, slot-indexed), `join_point: Marker3D`;
- `bed_point: Marker3D` (slot 0's wake), `lie_points: Array[Marker3D]` and `bedside_points: Array[Marker3D]` (four each, slot-indexed);
- `casters: Array[ShadeCaster]` (a `Marker3D` with `height_m`, `crown_width_m`, `is_structure`; Shade rule 1).
Queries: `wake_point(player) -> Transform3D` (slot 0 the bed, others their `bedside_point`; Player Controller rule 17, TR-player-controller-006), `berth(player) -> Transform3D`. **The area check** (`AreaRoot.check(report)`) runs when an area is loaded and in CI over every area scene: every export set, four of each slot-indexed marker, each `launch_point` more than `berth_radius_m × berth_exit_factor` from its berth (Player Controller AC-31), every `Interactable` id known to the data. A failed check refuses the area as a failed load (Scene Flow rule 14); at MVP boot it is a fatal boot error with the check's report, like ADR-0004's refused data. The light profile and Interior region an area brings are added to `AreaRoot` by ADR-0010.

**3. Areas are data.** `res://data/areas.json` maps each area id to its scene as a `uid://` path (it survives a rename; the editor never updates JSON) and display name (and at the Vertical Slice its loading-card picture), read in the data pass (ADR-0004, policy `refuse`). Transitions name areas by id, never by path. Scene Flow's six knobs live in `res://data/tuning/scene_flow.json` with `SceneFlow.knob_schema()`.

**4. The area is loaded and bound at the end of the build.** After step 12 (Presentation), `Main` calls `scene_flow.load_initial_area(area_id)`: Scene Flow loads the packed scene, instantiates it, calls `bind(services)` **before** `add_child` under `AreaSlot` (ADR-0002 Decision 2), then, in the tree, runs the area check and announces `area_ready(area_id)`. `bind` reads only references and ids: outside the tree global transforms are identity (verified), so `wake_point()`, `berth()` and the check run only after `add_child`. Then `Main` closes save registration (`save.close_registration()`; every section was registered in its owner's `setup`, ADR-0008) and calls `new_game()` (MVP) or `restore()` (Vertical Slice). At MVP boot `Main` then places slot 0 itself, `player_controller.place(0, scene_flow.current_area().wake_point(0))`, a direct call that raises no `woke_in_bed` (Player Controller registers no save section, so `new_game()` never reaches it); from the Vertical Slice, Start's and Repack's owners place in their Hold. Scene Flow registers one world section, `area` (ADR-0008 point 8): `{"area_id": String}`; `new_game` sets the boot area and `to_plain` returns the current area's id. At MVP there is one area, so a `from_plain` naming another area logs it and keeps the loaded one; from the Vertical Slice, Repack must read the saved area before it loads it (an ADR-0012 and ADR-0013 input). This replaces ADR-0002's step 9. `Services` at MVP holds `session`, `events`, `day` (the clock, for scene props such as lamps) and `interaction`. A module that needs area facts reads them by query from Scene Flow (`current_area()`, earlier in the build) when `area_ready` fires or when it needs them, never from the event's payload. The window opens behind an opaque cover; `Main` calls `scene_flow.reveal_boot()` after the first placement, which fades up and sets the Gameplay context. Main Menu & Intro's Start and Repack replace this boot path at the Vertical Slice.

**5. Interactables register through the area's bind.** An interactable is an `Interactable` (`extends StaticBody3D`, so its collider is the body Interaction's cast returns; ADR-0006) with `id`, `owner_kind: StringName`, and verb and name keys into data. The area root's `bind` hands each one `services.interaction.add_interactable(self)`; Interaction keys them by instance id (stable from before `add_child` and equal to the cast's `collider_id`, verified). `unbind()`, called by Scene Flow before the area is freed, removes them; Interaction also treats an id whose `instance_from_id` is null as no target. A berthed kayak is the one target that is not an `Interactable`: it is a `CharacterBody3D` under `Players`, which no area node may reference, so Interaction recognises it by `PlayerController.kayak_slot(collider_id)` and answers it with Player Controller's handlers (ADR-0006 point 8). The answers (`query(player)`, `use(player)`) come from the owner, never the object (Interaction rule 6): modules built after Interaction register `register_owner(owner_kind, query: Callable, use: Callable)` in their `setup`; for owners built before it (Day, Night & Sleep for the bed, Player Controller for the kayak), Interaction registers their handlers itself in its own `setup` from the references it is given.

**6. The transition contract.** `SceneFlow.transition(req: TransitionRequest) -> bool`; `false` means refused (one per player; the first wins). `TransitionRequest` is a `RefCounted` of plain values plus two Callables:
- `kind: StringName` (`&"start"`, `&"repack"`, `&"push_off"`, `&"climb_out"`, `&"to_menu"`, `&"overnight"`, `&"travel"`), `player: int` (`Session.WORLD` for the overnight, which covers everyone), `target_area: StringName` and `entry: StringName` (empty for a kind that stays in its area);
- `on_hold: Callable` (`(player: int) -> void`), called once on the first frame of Hold, behind a fully black screen;
- `on_ended: Callable` (`(player: int, outcome: StringName) -> void`), outcome `&"ok"`, `&"failed"`, `&"aborted"` or `&"cancelled"`.
The owner calls `scene_flow.release(player, ok := true)` when its work is done (in `on_hold` or any later frame). Scene Flow holds the Callables only for the transition's life and never a reference to the owner object, so ADR-0003's "no two-way references" holds. Placement (`place`, `wake_in_bed`) must be the owner's last act before `release` (rule 5); Scene Flow never places.

**7. Phases, time and context.** On acceptance, in the requester's own tick: Scene Flow calls `SettingsInput.set_context(&"cutscene_loading")` for a local player (which cancels holds and clears this frame's edges, so every module ticked later in the frame sees no press; ADR-0005), places `Session.stop_time(&"transition")` in solo, and starts Cover. Scene Flow runs its phases in `tick(delta)`, called by `Main._process` with the **real** `delta`: covers run on real time (Formula 3), the one game-time module allowed real time, because game time is stopped during a transition by design (UI timers, such as Settings & Input's display-confirmation countdown, already run on real time: ADR-0002 Decision 6 lets menus, the HUD and fades run while game time is stopped). Hold begins on the frame the cover reaches alpha 1; Reveal begins no earlier than the next rendered frame after both `release` and the Hold minimum (`Engine.get_process_frames()` guards the black frame; Formula 1's boundary). When Reveal completes: the context returns to Gameplay (Main Menu for the menu kind), the time stop is lifted, `on_ended(player, &"ok")` runs, then `transition_finished(player, kind, true)` is announced. The watchdog measures Hold in wall-clock time (`Time.get_ticks_msec()`), because the engine caps `delta` after a stall and a summed `delta` would undercount a hitch or a synchronous load. Hold past `hold_cap_s`: a load kind goes to Failed, any other kind is **Aborted** (revealed in place, logged, `on_ended(&"aborted")`, `transition_finished(…, false)`, no message). A forced kind (`&"overnight"`) arriving during a push-off or climb-out **Cover** cancels it (`on_ended(&"cancelled")`, no `transition_finished` for it) and starts its own fade from the live alpha; in that Hold or Reveal it is refused and the owner asks again on `transition_finished`.

**8. The cover.** Scene Flow owns one `CanvasLayer` in the root viewport at `layer` **100** (`UILayers.COVER`), holding a full-screen black `ColorRect` whose alpha follows Formula 3 (and, at the Vertical Slice, the loading card and the skip ring). Its `mouse_filter` is `IGNORE` and the layer is hidden while every player is Idle, so it never eats a click at alpha 0. ADR-0001's CRT stays the **topmost** layer, at `layer` **110** (`UILayers.CRT`, RetroFrame's), so a black cover stays black under the scanlines; ADR-0011 assigns every other UI layer, all below 100. `UILayers` is one constants script. A transition covers only the local player's screen; a remote player's transition is ADR-0015's. MVP builds fade-only covers: the push-off and climb-out cutscenes, the skip hold (`interact` for `skip_hold_s`, Formula 2) and the loading card are specified here and built at the Vertical Slice.

**9. Earlier modules reach Scene Flow by registration.** Scene Flow is built at step 8, after Save/Load (5) and Day, Night & Sleep (6). In its `setup` it hands each of them `register_transitions(request: Callable, current_area: Callable)`, where `request` is `transition` and `current_area` returns the current `AreaRoot`. Day, Night & Sleep uses them for the overnight and the blackout wake (it emits `overnight_started` first, ADR-0003; its `on_hold` runs steps 1–4, the wake-up save, then `wake_in_bed`'s place, then releases; TR-day-night-sleep-005) and to find wake points. Save/Load uses them for back-to-menu and Repack (ADR-0008). Later modules (Player Controller, Main Menu & Intro) call Scene Flow directly.

**10. Swapping areas (Vertical Slice, through ADR-0013).** A load kind loads the target behind the cover, binds it and adds it under `AreaSlot` beside the old one, announces `area_ready`, lets the owner place, and only then `unbind()`s and frees the old area (Scene Flow rule 14). At MVP there is one area, so no swap runs.

### Architecture Diagram

```
root viewport
 ├─ RetroFrame upscale (ADR-0001)
 │    └─ world SubViewport (own_world_3d)
 │          ├─ AreaSlot (SceneFlow)      └─ AreaRoot "home" (bound; Interactables registered with Interaction)
 │          └─ Players (PlayerController) └─ foot/kayak bodies per slot, hull visuals, local Camera3D
 ├─ UI CanvasLayers < 100 (ADR-0011: HUD, phone, menus)
 ├─ Cover CanvasLayer 100 (SceneFlow: black ColorRect; VS: loading card, skip ring)
 └─ CRT CanvasLayer 110 (RetroFrame; ADR-0001: topmost)

build: 1..12 as ADR-0002 → SceneFlow.load_initial_area → bind → add_child → area check → area_ready
       → save.close_registration() → new_game()/restore() → Main: place slot 0 at wake_point(0) → SceneFlow.reveal_boot()

transition (per player):
 requester ──transition(req)──► SceneFlow: set_context(cutscene_loading), stop_time(transition) [solo]
   Cover (fade, real time) → Hold: req.on_hold(player) … owner works … place … release(player)
   → Reveal (≥1 black frame) → context Gameplay, resume_time, req.on_ended(ok), transition_finished
 DaySleep/SaveLoad (earlier) ──registered request Callable──► SceneFlow
 PlayerController/MainMenu (later) ──direct call──► SceneFlow
```

### Key Interfaces

```gdscript
## Scene Flow (Foundation). Built at step 8.
class_name SceneFlow extends Node
static func knob_schema() -> KnobSchema
func setup(session: Session, events: EventHub, input: SettingsInput, frame: RetroFrame,
		save: SaveRegistry, day: DayNightSleep, areas: AreaCatalogue, knobs: Dictionary) -> void
		# creates AreaSlot under frame.get_world_viewport() and the cover layer; registers with save and day
func tick(delta: float) -> void                         # Main._process; real time
func load_initial_area(area_id: StringName, services: Services) -> void   # MVP boot only, after step 12
func load_menu_stage() -> void                          # VS boot and back to the menu (added by ADR-0013)
func reveal_boot() -> void
func transition(req: TransitionRequest) -> bool         # false = refused
func release(player: int, ok: bool = true, owner_notice: bool = false) -> void   # the owner's only call back; owner_notice added by ADR-0013
func set_target(player: int, area_id: StringName, entry: StringName = &"") -> void   # Repack, from Hold (added by ADR-0013)
func failure_notice(player: int) -> String              # "" when the owner posts its own (added by ADR-0013)
func target_area(player: int) -> StringName             # for Audio's loading ambience (added by ADR-0013)
func teardown() -> void                                 # settle an in-flight load if required (added by ADR-0013, its item 8)
func state(player: int) -> StringName                   # &"idle", &"cover", &"hold", &"reveal", &"failed"
func current_area() -> AreaRoot                         # never null after boot

class_name TransitionRequest extends RefCounted
var kind: StringName                                    # point 3's kinds; &"join" provisional for the Multiplayer GDD (ADR-0015)
var player: int
var target_area: StringName                             # empty: stays in the current area
var entry: StringName
var on_hold: Callable                                   # (player: int) -> void
var on_ended: Callable                                  # (player: int, outcome: StringName) -> void
var on_area_ready: Callable = Callable()                 # (player: int) -> void; load kinds only (added by ADR-0013)

## Registration on Day, Night & Sleep and on Save/Load (built before Scene Flow)
func register_transitions(request: Callable, current_area: Callable) -> void

## Area contract
class_name AreaRoot extends Node3D
@export var area_id: StringName
@export var water_height_m: float
@export var pond_north_deg: float
@export var launch_point: Marker3D
@export var disembark_point: Marker3D
@export var berths: Array[Marker3D]
@export var join_point: Marker3D
@export var bed_point: Marker3D
@export var lie_points: Array[Marker3D]
@export var bedside_points: Array[Marker3D]
@export var casters: Array[ShadeCaster]
@export var outdoor_lights: LightSet                    # added by ADR-0009
@export var region_id: StringName                       # added by ADR-0010
@export var interior_zones: Array[InteriorZone]         # added by ADR-0010
@export var area_profile_id: StringName                 # empty = outdoor scene (added by ADR-0010)
func bind(services: Services) -> void                   # before add_child; registers Interactables
func unbind() -> void                                   # before free; removes them
func check(report: DataReport) -> bool                  # the area check
func wake_point(player: int) -> Transform3D
func berth(player: int) -> Transform3D

class_name Interactable extends StaticBody3D
@export var id: StringName
@export var owner_kind: StringName

## Interaction additions
func add_interactable(obj: Interactable) -> void
func remove_interactable(obj: Interactable) -> void
func register_owner(owner_kind: StringName, query: Callable, use: Callable) -> void

## Event Hub addition (ADR-0003's list)
signal area_ready(area_id: StringName)                  # after bind, add_child and the area check; before placement
```

### Implementation Guidelines
- `SceneTree.change_scene_to_file` / `change_scene_to_packed` must never be used; areas live under `AreaSlot` in the world viewport.
- Nothing under `AreaSlot` may reference anything under `Players`, or the reverse.
- An area's facts must be read only through `AreaRoot`'s typed exports and queries; never `find_child`, `get_node` by name, or groups.
- Every area scene must pass `AreaRoot.check()` in CI.
- `bind` must run before `add_child`; `unbind` must run before an area is freed.
- An earlier module must reach Scene Flow only through `register_transitions`; a later module calls it directly.
- A transition owner must place as its last act before `release`, and must never place outside Hold. The only placements outside a transition are Player Controller's own faded ones (`lie_down`, `get_up`, the stuck placement; Scene Flow rule 4, ADR-0006 point 10) and `Main`'s boot placement (point 4).
- Scene Flow must never place a player, write a save or decide that an owner's work is done.
- A transition's timers must run on real `delta` in `SceneFlow.tick`; no other game-time module may run on real time (UI timers already do, ADR-0002 Decision 6).
- `area_ready` must carry only the id; listeners query `current_area()`.
- No `CanvasLayer` may use `layer` 100 or above except the cover (100) and ADR-0001's CRT (110), through `UILayers`.
- `bind` and `add_interactable` must read only references and ids, never a global transform or the world; area queries that need positions run after `add_child`.
- Physics queries on the world must take the space from `get_world_viewport().find_world_3d()` or `get_world_3d()` of a node under it, never the SubViewport's `world_3d` property (null with `own_world_3d`).
- The cover's `ColorRect` must use `MOUSE_FILTER_IGNORE`.
- The `hold_cap_s` watchdog must use `Time.get_ticks_msec()`, not summed `delta`.
- Area scene paths in data must be `uid://` strings, resolved by the CI area check.

## Alternatives Considered

### Alternative 1: `SceneTree.change_scene_to_packed` per area
- **Description**: Each area is the main scene; the engine swaps it.
- **Pros**: Built in; one scene alive at a time.
- **Cons**: Gameplay lives in ADR-0001's world SubViewport, not the tree's root; a swap would free the composition root and every module (ADR-0002).
- **Rejection Reason**: Incompatible with Accepted ADRs 0001 and 0002.

### Alternative 2: Players inside each area scene
- **Description**: Each area instantiates the player bodies and camera.
- **Pros**: An area is self-contained.
- **Cons**: Every swap recreates bodies, the camera and their interpolation state; Player Controller would reach into the area to find its own bodies.
- **Rejection Reason**: The persistent `Players` node keeps ownership with Player Controller (ADR-0006).

### Alternative 3: Markers found by name or group
- **Description**: Modules search the area for `LaunchPoint`, the `berth` group, and so on.
- **Pros**: No root script.
- **Cons**: A renamed node fails silently at run time; groups as lookup are banned (ADR-0002).
- **Rejection Reason**: Typed exports fail in the editor and in the area check.

### Alternative 4 (call direction): Reorder the build
- **Description**: Move RetroFrame and Scene Flow ahead of Save/Load and Day, Night & Sleep.
- **Pros**: Direct calls; Scene Flow truly sits below the clock.
- **Cons**: Reorders Accepted ADR-0002 and architecture.md §6.
- **Rejection Reason**: Owner choice; the registration is the pattern ADR-0003 already uses for the wake placer.

### Alternative 5 (timing): Bind the area at step 9 and wire later modules on an event
- **Description**: Keep ADR-0002's step 9 with a partial `Services`.
- **Pros**: No diagram change.
- **Cons**: Interactables could not register at bind; every later module needs its own late wiring.
- **Rejection Reason**: Owner choice; binding after the whole build gives a complete `Services`.

## Consequences

### Positive
- Day, Night & Sleep's stand-in fade and Player Controller's Boarding and Disembarking fades retire at MVP; every transition uses one contract. Player Controller keeps its own fade for `lie_down`, `get_up` and the stuck placement, which are not transitions (Scene Flow rule 4; ADR-0006 point 10).
- Players, bodies and the camera survive every area change.
- Missing markers fail in the editor or the area check, not in play.
- The Vertical Slice's loading and cutscenes slot into the same contract without changing a caller.

### Negative
- Day, Night & Sleep and Save/Load hold Callables into a later module; the pattern must be explained to new code (as for the wake placer).
- Scene Flow's real-time tick is an exception to the game-time rule and must stay the only one.
- `AreaRoot` grows with each system that needs area facts (ADR-0010 adds light profiles).
- The Event Hub gains `area_ready`, and ADR-0002's and ADR-0003's wording changes in this changeset.

## Risks
- **The cover and the CRT interact** (item 1). *Mitigation:* the cover sits under the CRT by design; a screenshot with the CRT on during a fade in the first story.
- **A slow boot load shows a frozen window** (item 2). *Mitigation:* the cover is opaque from the first frame; the load time is measured on the Mac; ADR-0013 makes loads threaded.
- **A cast hits a freed area's body.** In the frame of the free it still answers (verified). *Mitigation:* `unbind` removes interactables before the free; Interaction keys by instance id and treats a null `instance_from_id` as no target.
- **A renamed area scene breaks `areas.json` silently.** *Mitigation:* `uid://` paths, resolved by the CI area check (item 3).
- **An owner never releases.** *Mitigation:* the `hold_cap_s` watchdog aborts, logs and reveals (Scene Flow rule 14); a test with a silent fake owner.
- **The overnight races a push-off accepted the same frame.** *Mitigation:* rule 15's forced cancel; a test drives both in one frame.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| scene-flow-loading.md | One per-player `transition(kind, owner, target)`; Cover, Hold, Reveal; `release()` (rules 1–3; TR-scene-flow-loading-001) | Points 6–7 |
| scene-flow-loading.md | The kinds (rule 4; TR-scene-flow-loading-002) | Point 6's `kind` list; MVP builds push-off, climb-out and overnight as fades, plus the boot reveal |
| scene-flow-loading.md | Placement only in Hold, as the owner's last act (rule 5; TR-scene-flow-loading-003) | Point 6; Implementation Guidelines |
| scene-flow-loading.md | Context before input is read; game time stopped in solo (rules 6–7; TR-scene-flow-loading-004) | Point 7 |
| scene-flow-loading.md | Skip by holding `interact` (rule 8; TR-scene-flow-loading-005) | Point 8: specified, built with the cutscenes at the Vertical Slice |
| scene-flow-loading.md | Every cover above the HUD and the phone (rule 11; TR-scene-flow-loading-007) | Point 8: `CanvasLayer` 100 |
| scene-flow-loading.md | `load_started`, `load_finished`, `transition_finished` (rule 13; TR-scene-flow-loading-008) | Point 7 (`transition_finished`); load events raised by load kinds (Vertical Slice, ADR-0013) |
| scene-flow-loading.md | Failure, watchdog, first request wins, forced overnight (rules 14–15) | Point 7 |
| day-night-sleep.md | Overnight handover: context first, steps 1–4, wake-up save, step 5 (rule 8; TR-day-night-sleep-005) | Points 7, 9 |
| player-controller.md | `place` is the only placement (rule 17; TR-player-controller-004) | Point 6 (owners place); ADR-0006 `place` |
| player-controller.md | One wake point per player slot (rule 17; TR-player-controller-006); launch point, berths, disembark point, lie/bedside pairs (rules 15, 16, 22) | Point 2: `AreaRoot` markers, `wake_point`, `berth`, the area check |
| shade-sweet-spots.md | Casters are each pond's data, read at load (rule 1) | Point 2: `casters`, `pond_north_deg`; Shade reads them on `area_ready` |
| interaction.md | Every interactable a scene object with an id and an owner who answers (rules 6–7) | Point 5 |

## Performance Implications
- **CPU**: Scene Flow's tick is a few comparisons and one alpha per frame. The area check runs once per load.
- **Memory**: One area at MVP. Two at once only during a Vertical Slice swap (ADR-0013 measures it).
- **Load Time**: The greybox area loads synchronously at boot behind an opaque cover (Verification item 2).
- **Network**: None at MVP. Per-player transitions over the network are ADR-0015's.

## Migration Plan
No game code exists. In the same changeset:
- ADR-0002: the diagram's step 9 becomes "the area: loaded and bound by Scene Flow after step 12 (ADR-0007)"; Decision 7 says `Main._physics_process` drives each physics module's `physics_tick` (ADR-0006) instead of "physics bodies use the engine's own `_physics_process`"; `Services` names its MVP fields by reference to ADR-0007.
- ADR-0001: the CRT's "topmost CanvasLayer" names its value, `UILayers.CRT` (110), above Scene Flow's cover (100).
- ADR-0003: the registration list gains `register_transitions` (Day, Night & Sleep, Save/Load) and Interaction's `register_owner`; the Scene Flow signal block gains `area_ready(area_id)`.
- ADR-0006: notes that it amends ADR-0002 Decision 7's physics sentence.
- architecture.md: the build order's step 9, Required ADRs row 6 (written, Proposed), Scene Flow's interface sketch.
- player-controller.md and day-night-sleep.md: their stand-in fades are retired at MVP (Scene Flow's fade-only stub replaces them); wording only, the GDDs stay Approved.

## Validation Criteria
- Unit tests (`tests/unit/scene_flow/`) with fake owners and a fake `SettingsInput`: phases in order; `release` during Cover waits for Hold; Reveal starts no earlier than one rendered black frame; the Hold minimum; a second request refused and accepted again after `transition_finished`; the overnight cancels a push-off Cover (cancelled owner told, no `transition_finished` for it) and is refused in its Hold; the watchdog aborts a silent owner; the context and time stop set on acceptance and lifted when Reveal ends; Formula 3's alphas at 0.1 s and 0.4 s.
- Area check tests: the greybox home area passes; an area missing a berth, with a `launch_point` 3.0 m from its berth, or with an unknown interactable id fails with a named report.
- Integration: boot loads and binds the area, registers interactables, places slot 0 at the bed, reveals; a push-off and climb-out through Scene Flow; the overnight's steps run in Hold in order and the fade up begins on a placed player (Day, Night & Sleep AC-4).
- Manual: screenshot of the cover above the HUD (Verification item 1); boot load time on the Mac (item 2).
- Scans: no `change_scene_` call; no `find_child`/`get_node` by name on an area; no `layer` ≥ 100 except `UILayers.COVER` and `UILayers.CRT`; every `areas.json` path a `uid://` that resolves.

## Related
- ADR-0001 (world viewport, UI layers), ADR-0002 (composition, `bind`, ticks, time stops), ADR-0003 (registrations, Scene Flow's events), ADR-0004 (data and tuning files), ADR-0005 (contexts), ADR-0006 (players node, `place`, casts)
- To write: ADR-0008 (Save/Load's use of the registration; the saved area id), ADR-0010 (light profile and Interior region on `AreaRoot`), ADR-0011 (UI layers below 100), ADR-0013 (background loading and two areas), ADR-0015 (network transitions)
- GDDs: scene-flow-loading.md, day-night-sleep.md, player-controller.md, shade-sweet-spots.md, interaction.md
- architecture.md: Required ADRs row 6, the build order, the Scene Flow interface sketch
