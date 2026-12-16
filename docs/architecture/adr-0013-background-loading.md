# ADR-0013: Background Loading

## Status
Accepted

## Date
2026-12-16

## Last Verified
2026-12-16

## Decision Makers
Drafted by technical-director with `/architecture-decision` in a non-interactive run the owner pre-approved (2026-12-16). No owner choice has been taken on this ADR yet; every decision marked **Owner-confirmed default (2026-12-16):** was taken as the recommended option.

Accepted 2026-12-16 by the owner, as written: every default this ADR proposed for the owner to confirm is confirmed, and each is now marked *Owner-confirmed default (2026-12-16)*. Engine-specialist validation was not run (lean review mode).

> ### ⚠ NOT SOURCEABLE: written without a core/loading engine reference
> architecture.md (NOT SOURCEABLE row 1, QQ-04) asked for a `core`/loading module reference **before** this ADR. None exists: `docs/engine-reference/godot/modules/` holds animation, audio, input, navigation, networking, physics, rendering and ui only, and `breaking-changes.md` / `deprecated-apis.md` list no `ResourceLoader` change for 4.4–4.7. This ADR was written anyway, on the owner's instruction. **Every engine behaviour it relies on is listed under Engine Compatibility → Verification Required as a NOT SOURCEABLE item, and the first Scene Flow load story (`production/epics/scene-flow-loading/story-014`) must verify all of them on 4.7.2 before any other load story starts.** If any item fails, this ADR is reopened, not worked around. Adding `docs/engine-reference/godot/modules/core.md` (threaded `ResourceLoader`, `PackedScene` instantiation cost, `CollisionObject3D.disable_mode`) is recommended before acceptance.

## Summary
Scene Flow's load kinds (Start, Repack, back to the menu, Travel) need a background level load behind the cover, a loading card for at least `load_min_s`, a `hold_cap_s` failure that keeps the old scene alive, and two scenes alive at once, but ADR-0007 built only the fade-only MVP stub and the loading mechanism was NOT SOURCEABLE (Scene Flow Open Question 2). This ADR loads every area and the menu diorama with `ResourceLoader.load_threaded_request` polled from `SceneFlow.tick`, instantiates and binds the new scene on the main thread under `AreaSlot` beside the old one, disables the old one so it leaves the physics space, frees it only after the owner places and releases, and adds an `on_area_ready` callback, a `set_target` call for Repack and an owner-reported failure to ADR-0007's transition contract.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (stable, official), GDScript |
| **Domain** | Core (scene loading, threading), UI (the loading card) |
| **Layer** | Foundation (Scene Flow) |
| **Knowledge Risk** | HIGH for this decision: the loading APIs predate the cutoff, but no local reference confirms their 4.7.2 behaviour, and two live scenes on min-spec hardware is unmeasured (QQ-04) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md` and `deprecated-apis.md` (no `ResourceLoader`, `PackedScene` or `Thread` change listed 4.4–4.7; `instantiate()` since 4.0), `current-best-practices.md`, `modules/physics.md` (Jolt default since 4.6), `modules/ui.md`; **no `modules/core.md` exists**. ADR-0007 (AreaSlot, bind before `add_child`, verified freed-body behaviour), ADR-0012 (Repack's read) |
| **Post-Cutoff APIs Used** | None knowingly. `ResourceLoader.load_threaded_request` / `load_threaded_get_status` / `load_threaded_get`, `PackedScene.instantiate`, `Node.process_mode`, `CollisionObject3D.disable_mode` all exist in 4.0–4.3 per training; their 4.7.2 behaviour is unconfirmed locally |
| **Verification Required** | **All NOT SOURCEABLE; verified on 4.7.2 (macOS M1 min-spec, then Windows) in Scene Flow story 014 before stories 015–017.** (1) `ResourceLoader.load_threaded_request(path, "PackedScene", false, ResourceLoader.CACHE_MODE_REUSE)` with a `uid://` path starts a load and returns `OK`; `load_threaded_get_status(path)` moves `THREAD_LOAD_IN_PROGRESS` → `THREAD_LOAD_LOADED`, or `THREAD_LOAD_FAILED` / `THREAD_LOAD_INVALID_RESOURCE` for a missing or broken scene, and never blocks. (2) `load_threaded_get(path)` after `LOADED` returns the `PackedScene` without blocking; called before `LOADED` it blocks until done (used only at quit). (3) The main thread renders and ticks at 60 fps during a load of the greybox home area (the cover and the card's paddle animation keep moving); measured frame times retained. (4) A threaded load cannot be cancelled; a result nobody takes is released once `load_threaded_get` is called and the reference dropped (no leak over 50 load–discard cycles). (5) `PackedScene.instantiate()` of the home area costs N ms on the main thread (measured; it runs behind black; Scene Flow OQ 11). (6) Setting the old area's `process_mode = PROCESS_MODE_DISABLED` with each body's `disable_mode = DISABLE_MODE_REMOVE` (the default) removes its colliders from the physics space by the next physics step under Jolt, so a player placed in the new area never touches the old one's colliders, and setting it back restores them. (7) Two areas alive at once on the M1 8 GB: peak memory measured (home area + menu diorama; home + a second greybox area); retained. (8) Quitting with a load in flight: either the process exits cleanly, or `SceneFlow.teardown()` must call `load_threaded_get` first (which blocks); story 014 finds out which and the guideline keeps the safe one. (9) Two `load_threaded_request` calls for the same path return the same in-flight load (Start racing a back to the menu cannot occur by rule 15, but a repeated Repack of one slot can). (10) Sub-resources of an area named only by `uid://` in JSON are included by the export filter (ADR-0007 item 3, ADR-0004 item 3) |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001 (Accepted): world viewport, UI layers. ADR-0002 (Accepted): composition, `bind(services)`, real-`delta` tick. ADR-0003 (Accepted): `load_started`, `load_finished`, `transition_finished`, `area_ready`. ADR-0004 (Accepted): `data/areas.json`, `data/tuning/scene_flow.json`. ADR-0007 (Accepted): AreaSlot, the transition contract, the area check, the cover layer, point 10's swap order. ADR-0012 (Accepted): Repack's read gives the area id; Start's first save; the quit table |
| **Enables** | ADR-0012's Repack and Start (stories 008–011 need a real load to finish their integration cases); ADR-0014 (the loading screen's ambience, the area's music at Reveal); ADR-0015 (a guest's join loads the host's area) |
| **Blocks** | `production/epics/scene-flow-loading/story-014` to `story-017`; `production/epics/save-load/story-010` (quit queue); every Main Menu & Intro story that starts or loads a game; Pond & Area Travel |
| **Ordering Note** | No build step moves. At the Vertical Slice boot changes: after step 12 `Main` closes save registration and Scene Flow loads the **menu diorama** (not an area) behind the boot cover; `new_game()` / `restore()` move into Start's and Repack's Holds (ADR-0012). The MVP boot path of ADR-0007 point 4 stays for MVP builds |

## Context

### Problem Statement
At the MVP there is one area, loaded synchronously at boot behind an opaque cover, and no load kind runs (ADR-0007). The Vertical Slice adds Start (the home level loads behind the intro), Repack (the saved area loads behind a loading card while Save/Load reads the slot), back to the menu (the menu scene loads, then the area is freed), and later Travel. Scene Flow rule 14 needs the old scene kept until the new one is loaded and the player placed, so a failure can go back; that means two scenes at once. How Godot loads in the background, whether two scenes fit, and whether a load fraction exists were NOT SOURCEABLE (Scene Flow Open Question 2), and four Scene Flow stories, the quit queue and every Main Menu start are Blocked on it.

### Constraints
- ADR-0007: areas live under `AreaSlot` in the world viewport; `change_scene_*` is never used; `main.tscn` stays the main scene; `bind` before `add_child`; positions only after `add_child`; `unbind` before free; the cover at `CanvasLayer` 100; real-time ticks for Scene Flow only (with ADR-0012's play time).
- A load must never end a save (rule 14); nothing is written during a load except Start's first save (Save/Load rule 6).
- No percentage or bar on the card (rule 10; no sourceable fraction).
- The Hold minimum (`load_min_s` 1.5 s for Repack and Travel; none for Start and the menu kind) and the cap (`hold_cap_s` 60 s, counted from Hold) are the GDD's.
- Min-spec: M1 8 GB and a GTX 1060-class PC (platform decision P2); the Deck later.

### Requirements
- Background level load; loading screen ≥ `load_min_s`; `hold_cap_s` failure; two scenes may coexist (rules 10, 14; TR-scene-flow-loading-006).
- `load_started(kind)` on acceptance for Start and Travel, on Hold's first frame for Repack; `load_finished(kind, ok)` when the scene loads or fails; neither for back to the menu (rule 13; AC-39).
- A failure before Hold is held to Hold's first frame (rule 14; AC-31, AC-38).
- Main Menu & Intro asks Scene Flow for Start and Repack; the intro is Start's skippable Cover (TR-main-menu-intro-002).

## Decision

**1. One loader, polled from Scene Flow's tick.** Scene Flow owns a `SceneLoader` (`RefCounted`). `start(path)` calls `ResourceLoader.load_threaded_request(path, "PackedScene", false, CACHE_MODE_REUSE)` (no sub-threads: one background load at a time is enough and simpler to reason about). `SceneFlow.tick(delta)` (real `delta`, ADR-0007 point 7) calls `poll()`, which reads `load_threaded_get_status(path)`; on `LOADED` it calls `load_threaded_get(path)` and keeps the `PackedScene`; on `FAILED` or `INVALID_RESOURCE` it reports failure. Nothing else in the game calls `ResourceLoader` for scenes. The progress array is never read: the card has no fraction (rule 10). A load cannot be cancelled (item 4): a transition that fails while its load runs keeps polling in the background and drops the result when it arrives.

**2. Instantiate, bind and add on the main thread, beside the old scene.** When the packed scene is ready **and** the transition is in Hold, Scene Flow instantiates it, calls `bind(services)`, adds it under `AreaSlot`, runs the area check, then disables the old scene (`process_mode = PROCESS_MODE_DISABLED`, `visible = false`) so its bodies leave the physics space and it stops drawing (item 6). Only then is `area_ready(area_id)` announced. The instantiation is one main-thread call behind a fully black cover; its cost is measured (item 5) and is the "post-load frame cost" of Scene Flow Open Question 11. A scene that loaded during Cover waits, as a `PackedScene`, until Hold. If the area check fails, the new scene is unbound and freed and the load counts as failed.

**3. Two scenes, and when the old one goes.** The old scene (an area, or the menu diorama) stays in the tree, disabled and hidden, until the owner has placed and released (ADR-0007 point 10). On Reveal's first frame Scene Flow `unbind()`s and `queue_free()`s it. On failure the new scene, if any, is unbound and freed, the old one is re-enabled and shown, and Failed fades it up. **At most two scenes exist under `AreaSlot`, ever**, and only during a load kind's Hold. Their peak memory is measured on the M1 (item 7); the Deck's figure is the Deck milestone's. **Owner-confirmed default (2026-12-16):** the old scene is disabled, not freed, during the load, which keeps rule 14's "something to go back to" exactly; if item 7 shows the pair does not fit min-spec memory, the fallback is to free the old scene first and, on failure, reload it (the GDD is then reopened, Scene Flow Open Question 2).

**4. The menu is a scene under `AreaSlot`, not the main scene.** **Owner-confirmed default (2026-12-16):** Main Menu & Intro rule 1's "the menu scene is the project's main scene" becomes "the menu diorama is a scene Scene Flow loads under `AreaSlot`, and the title UI is Main Menu & Intro's `CanvasLayer` below the cover". `main.tscn` stays the only main scene (ADR-0002, ADR-0007). The diorama's root is a `MenuStage` (`Node3D`) with `bind`/`unbind` and no area facts; it fails soft: a diorama that fails to load or check shows the title on Plate (its edge case), never a black screen. Its path is `menu_stage` in `data/areas.json`.

**5. The contract additions (ADR-0007 point 6).** `TransitionRequest` gains one optional Callable, `on_area_ready: Callable` (`(player: int) -> void`), called once on the first frame of Hold on which the target scene is bound, in the tree and checked. Scene Flow gains:
- `set_target(player, area_id, entry := &"")`: the owner names the target from inside Hold (Repack only: the area is in the save), which starts the load;
- `release(player, ok := true, owner_notice := false)`: `ok` false is the owner reporting a failure (a missing entry point, Save/Load's failed read); `owner_notice` true means the owner posts its own notice, so Scene Flow posts no "Couldn't load" (Save/Load's Damaged and newer-version notices, Scene Flow edge cases);
- `failure_notice(player) -> String`: the message for a failed transition, empty when the owner posts its own; read by Main Menu & Intro and the HUD on `transition_finished(player, kind, false)`, which ADR-0007 already raises when the fade up completes, so the message posts on the first frame of the new context (rule 14).
Non-load kinds are unchanged: `on_area_ready` is unused and `on_hold` behaves as ADR-0007 says.

**6. Each load kind.**

| Kind | Load starts (`load_started`) | Hold | Owner's work | Minimum |
|---|---|---|---|---|
| **Start** | On acceptance: the home area from `areas.json`; `load_started(&"start")` | Card only if the load is not done when Hold begins | In `on_area_ready`: `save_load.new_game(slot)`, `place(0, wake_point(0))`, `save_load.save_first(slot, …)`, then `release` (Main Menu & Intro rule 9). A failed first save still releases | None |
| **Repack** | `load_started(&"repack")` on Hold's first frame; the load itself starts when Save/Load calls `set_target` | Card for the saved area once known | `on_hold`: `save_load.read_slot(slot, …)` (worker, ADR-0012); on success `set_target(player, area_id)`; in `on_area_ready`: `save_load.apply_read()` (restore), `place` each player at `wake_point`, `release`. A Damaged or Newer slot: `release(player, false, true)` | `load_min_s`, counted from Hold's start |
| **Back to the menu** | On Hold's first frame; no load events (rule 13) | Black | Scene Flow is the owner: when the menu stage is ready it frees the area (disabled since `area_ready`), `save_load.discard()`, shows the title, releases | None |
| **Travel** *(provisional)* | On acceptance, behind its cutscene | Card | Pond & Area Travel places at `entry` in `on_area_ready`, then releases | `load_min_s` |

`load_finished(kind, ok)` is raised when the loader reports (before instantiation); a failed area check after that is reported as an owner-style failure in the same Hold. A failure that arrives during Cover (the loader fails behind the intro or a cutscene) is **held**: Cover runs to its end and Hold goes to Failed on its first frame (rule 14; AC-31, AC-38). `hold_cap_s` is measured from Hold's first frame on the wall clock (`Time.get_ticks_msec()`, ADR-0007), so Start's intro never counts against it (AC-29).

**7. Boot at the Vertical Slice.** After step 12, `Main` calls `save.close_registration()` (every section is registered; no `new_game()` yet: Save/Load is `NO_SAVE`), then `scene_flow.load_menu_stage()`: the cover is opaque from the first frame, the menu stage loads through the same loader, and `reveal_boot()` fades up into the Main Menu context (Main Menu & Intro rule 1). A diorama that fails to load reveals the title on Plate. Because the composition persists across menu round trips (modules are built once, ADR-0002), **every module's `new_game` and `from_plain` must leave it exactly as freshly started**, including runtime state no section holds (timers, held catches, caches), and Scene Flow's transition back to the menu cancels anything in flight through the context change (ADR-0005). **Owner-confirmed default (2026-12-16):** keep the modules and reset through the registry, rather than rebuilding the composition on every return to the menu.

**8. The loading card.** Scene Flow's cover layer (`CanvasLayer` 100, ADR-0007 point 8) gains the card: Plate background, the area's display name and its picture from `areas.json` (`card` path; a missing picture shows the name on black and is never a failed load), and a looping paddle animation on real time. It shows only for Repack, Travel and a late Start, during Hold (rule 10). It has no fraction and cannot be skipped.

**9. Quit during a load.** Save/Load's table (ADR-0012 point 8) decides what a quit does. If item 8 shows that exiting with a load in flight is unsafe, `SceneFlow.teardown()` calls `load_threaded_get` on the in-flight path first, which blocks until the load ends; that wait counts against `quit_wait_cap_s` only for the queued kinds (Travel), never for Repack, Start and back to the menu, which exit at once by rule.

### Architecture Diagram

```
SceneFlow.tick(real delta) ── SceneLoader.poll() ── ResourceLoader.load_threaded_get_status(path)
                                     │ LOADED → load_threaded_get → PackedScene (held until Hold)
                                     │ FAILED → load_finished(kind,false) → Failed in Hold's first frame

Hold (alpha 1):  instantiate → bind(services) → AreaSlot.add_child(new) → area check
                 → old.process_mode = DISABLED, old.visible = false     ── two scenes alive ──
                 → area_ready(id) → req.on_area_ready(player): owner restores/new_game, place, [first save], release
Reveal frame 1:  old.unbind() → old.queue_free()                         ── one scene alive ──
Failed:          new.unbind() + free → old re-enabled → fade up → transition_finished(…, false) → failure_notice()

AreaSlot (world viewport)
 ├─ MenuStage | AreaRoot "home"   (old: disabled, hidden during Hold)
 └─ AreaRoot "home" | MenuStage   (new: bound, checked, placed into)
Cover CanvasLayer 100: black + loading card (name, picture, paddle loop; no bar)
```

### Key Interfaces

```gdscript
## Scene Flow additions (ADR-0007's SceneFlow)
func load_menu_stage() -> void                            # VS boot and back to the menu
func set_target(player: int, area_id: StringName, entry: StringName = &"") -> void   # Repack, from Hold
func release(player: int, ok: bool = true, owner_notice: bool = false) -> void
func failure_notice(player: int) -> String               # "" when the owner posts its own
func target_area(player: int) -> StringName              # for Audio's loading ambience (ADR-0014)
func teardown() -> void                                  # item 8: settle an in-flight load if required

## TransitionRequest addition
var on_area_ready: Callable = Callable()                 # (player: int) -> void; load kinds only

class_name SceneLoader extends RefCounted
enum Status { IDLE, LOADING, LOADED, FAILED }
func start(path: String) -> Error                       # load_threaded_request(path, "PackedScene", false, CACHE_MODE_REUSE)
func poll() -> Status                                   # load_threaded_get_status; never blocks
func take() -> PackedScene                              # after LOADED; clears the loader
func drop() -> void                                     # the transition failed: discard the result when it arrives

class_name MenuStage extends Node3D
func bind(services: Services) -> void
func unbind() -> void
```

### Implementation Guidelines
- Scenes must be loaded only through Scene Flow's `SceneLoader`; no other module calls `ResourceLoader.load_threaded_*` or `load()` for a scene.
- `poll()` must never block; `load_threaded_get` may be called only after `LOADED`, or in `teardown()` if verification item 8 requires it.
- Instantiation, `bind`, `add_child`, the area check and `free` must run on the main thread, only while the cover is fully black.
- At most two scenes may exist under `AreaSlot`, and two only during a load kind's Hold.
- The old scene must be disabled (`PROCESS_MODE_DISABLED`) and hidden before `area_ready`, and freed only on Reveal's first frame after the owner's `release`; on failure it must be re-enabled and the new scene freed.
- An owner of a load kind must place and do its work in `on_area_ready`, never in `on_hold` (the area may not exist yet).
- A failure reported before Hold must be held until Hold's first frame; no failure message may show during a cutscene or the intro.
- `hold_cap_s` must be timed on the wall clock from Hold's first frame.
- The loading card must show no percentage or bar, and a missing picture must never fail a load.
- From the Vertical Slice, a module's `new_game` and `from_plain` must reset all of its runtime state, not only its saved values.
- Every scene path must be a `uid://` from `data/areas.json`; the menu stage included.

## Alternatives Considered

### Alternative 1: Synchronous `ResourceLoader.load` behind the cover
- **Description**: Keep ADR-0007's MVP load for every kind.
- **Pros**: No thread; already verified.
- **Cons**: The window freezes for the whole load: no card animation, no ambience (rule 10, Game Feel "the wait is never silent or still"), and Start's load cannot run behind the intro.
- **Rejection Reason**: Breaks Start's overlap and the loading card's promise.

### Alternative 2: `SceneTree.change_scene_to_packed`
- **Description**: The engine swaps the main scene.
- **Pros**: Built in.
- **Cons**: Frees the composition root (ADR-0002) and lives outside ADR-0001's world viewport; one scene only, so no failure return.
- **Rejection Reason**: Incompatible with Accepted ADRs 0001, 0002, 0007.

### Alternative 3: Free the old scene before loading the new one
- **Description**: One scene at a time; reload the old one on failure.
- **Pros**: Half the peak memory.
- **Cons**: A failed load must itself load to return; a second failure has nowhere to go; rule 14 changes.
- **Rejection Reason**: Kept only as the fallback if item 7 fails.

### Alternative 4: Rebuild the whole composition on each return to the menu
- **Description**: `Main` frees and rebuilds every module at back to the menu.
- **Pros**: No stale runtime state is possible.
- **Cons**: Re-runs the data pass and every `setup`; Settings & Input and RetroFrame would be torn down mid-run; slower returns.
- **Rejection Reason**: Reset through `new_game`/`restore` is the contract ADR-0008 already defines; a stale-state test per module covers the risk.

## Consequences

### Positive
- Every load kind uses one loader and one swap order; the MVP transition contract gains three small additions, no rewrites.
- The intro and cutscenes hide most of Start's and Travel's load.
- Failure always has a live scene to return to.
- Main Menu & Intro gets a single way to start and load a game.

### Negative
- Two scenes alive during a load: peak memory roughly doubles for that Hold.
- Instantiation is a main-thread hitch behind black (measured, not removed).
- Every module must reset fully in `new_game`/`from_plain` from the Vertical Slice.
- Main Menu & Intro rule 1's wording changes (the menu is not the main scene).
- The ADR rests on ten unverified engine behaviours until story 014 runs.

## Risks
- **Threaded loading misbehaves on 4.7.2** (items 1–4). *Mitigation:* story 014 verifies first; no other load story starts until it passes; Alternative 1 is the emergency fallback (synchronous behind a static card).
- **Old colliders stay in the physics space under Jolt** (item 6). *Mitigation:* tested by placing a body where the old area has a collider; fallback: move the old scene 10 km below the water before placing.
- **Two scenes do not fit memory** (item 7). *Mitigation:* Alternative 3.
- **A module keeps stale state across a menu round trip.** *Mitigation:* an integration test plays a day, goes back to the menu, starts a New Sesh and compares every section's snapshot with a fresh boot's.
- **Instantiation hitch shows** (item 5). *Mitigation:* it happens at alpha 1; Reveal waits one rendered black frame after `release` (ADR-0007).

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| scene-flow-loading.md | Background level load; loading screen ≥ `load_min_s`; `hold_cap_s` failure; two scenes may coexist (rules 10, 14; TR-scene-flow-loading-006, provisional ID) | Points 1–3, 6, 8 |
| scene-flow-loading.md | `load_started` / `load_finished`; none for back to the menu (rule 13; TR-scene-flow-loading-008's load half; AC-39) | Point 6 |
| scene-flow-loading.md | Failure held to Hold; old scene freed only after the new one is placed (rule 14; AC-19, AC-20, AC-30, AC-31, AC-38) | Points 3, 5, 6 |
| scene-flow-loading.md | Open Question 2 (mechanism, two scenes, load fraction); Open Question 11 (post-load cost) | Points 1–3 (fraction: none); items 5, 7 |
| main-menu-intro.md | Asks Scene Flow for Start and Repack; the intro is Start's skippable Cover (rules 8, 9, 14; TR-main-menu-intro-002, provisional ID) | Points 5–7 |
| main-menu-intro.md | Boot fades up from black to the title; a failed diorama shows the title on Plate (rule 1, edge cases) | Points 4, 7 |
| save-load.md | Repack reads the slot, then loads the saved area; writes nothing (rules 3, 6, 11) | Point 6 with ADR-0012 point 5 |

## Performance Implications
- **CPU**: `poll()` is one status read per frame during a load. Instantiation of an area is a single main-thread cost behind black (measured, item 5).
- **Memory**: Two scenes during a load kind's Hold; peak measured on the M1 (item 7). One scene otherwise.
- **Load Time**: Hidden by the intro (Start) or the card (Repack ≥ 1.5 s). Measured per area in story 014 and recorded in `production/qa/evidence/`.
- **Network**: None. A guest's join load is ADR-0015's.

## Migration Plan
No load code exists. When this ADR is Accepted, in the same changeset:
- ADR-0007: point 6 gains `on_area_ready` and `release`'s `owner_notice`; point 4 notes the Vertical Slice boot (menu stage, no `new_game` at boot); Key Interfaces gain `set_target`, `failure_notice`, `target_area`, `load_menu_stage`, `teardown`.
- ADR-0008: at the Vertical Slice `new_game`/`restore` run in Start's/Repack's Holds; `new_game`/`from_plain` must reset runtime state.
- main-menu-intro.md rule 1 and its Boot edge case: the menu diorama is a scene under `AreaSlot`, `main.tscn` is the main scene (wording; the player sees no difference).
- scene-flow-loading.md: Open Question 2 answered by this ADR (pending verification), Open Question 11 measured in story 014.
- architecture.md: Required ADRs row 12 written (Accepted); QQ-04 points here; NOT SOURCEABLE row 1 notes "ADR written without the reference; verification in story 014".
- `data/areas.json`: `menu_stage` entry and a `card` picture per area.

## Validation Criteria
- Story 014 (first): every Verification item, each with a retained result; a fake loader drives the logic tests.
- Unit (`tests/unit/scene_flow/`, fake `SceneLoader`): `load_started` on acceptance (Start, Travel) and on Hold's first frame (Repack), never for the menu kind (AC-39); card ≥ `load_min_s` for Repack (AC-8, AC-16, AC-18); Start's card only when late, no minimum (AC-29); failure during Cover held to Hold's first frame (AC-31, AC-38); `hold_cap_s` from Hold (AC-20, AC-29); owner failure with and without `owner_notice` (AC-19, AC-35, AC-36); the menu kind's failure reveals the area (AC-30).
- Integration: Start → home area → place → first save → reveal; Repack → read → load → restore → place → reveal → promotion after `transition_finished`; back to the menu frees the area after the menu stage loads (AC-10); old scene disabled and freed on Reveal; New Sesh after a played day equals a fresh boot's snapshot.
- UI: the loading card screenshot with and without a picture (AC-25).

## Related
- ADR-0001, ADR-0002, ADR-0003, ADR-0004, ADR-0005, ADR-0007 (extended here), ADR-0008
- ADR-0012 (Repack's read, Start's first save, the quit table), ADR-0014 (loading ambience, area music), ADR-0015 (join loads)
- GDDs: scene-flow-loading.md, main-menu-intro.md, save-load.md, audio.md
- architecture.md: Required ADRs row 12, QQ-04, NOT SOURCEABLE row 1
