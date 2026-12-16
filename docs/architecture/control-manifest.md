# Control Manifest

> **Engine**: Godot 4.7 (4.7.2 stable, GDScript, Forward+, Jolt)
> **Last Updated**: 2026-12-16
> **Manifest Version**: 2026-12-16
> **ADRs Covered**: ADR-0001, ADR-0002, ADR-0003, ADR-0004, ADR-0005, ADR-0006, ADR-0007, ADR-0008
> **Status**: Active — regenerate with `/create-control-manifest update` when ADRs change

`Manifest Version` is the date this manifest was generated. Stories embed it when
they are written, and `/story-readiness` compares a story's version with this one
to find stories written against old rules. It always equals `Last Updated`: the
same date, for different readers.

This manifest is a programmer's quick reference taken from the Accepted ADRs, the
technical preferences and the engine reference docs. For the reason behind a rule,
read its ADR. Every rule names its source.

**Not covered yet** (no ADR exists; do not invent a rule): UI layer stack, theme and UI scale (ADR-0011); light profiles and the interior switch (ADR-0010); co-op networking and replication (ADR-0015); save files, slots and the envelope (ADR-0012); Vertical Slice area swap and loading (ADR-0013); the HUD prompt (ADR-0011).

---

## Foundation Layer Rules

*Applies to: scene management, event architecture, save/load, engine start-up, content data, input, the render frame*

### Required Patterns

**Composition and start-up (ADR-0002, ADR-0007)**
- **`res://src/main/main.tscn` is the main scene and `Main` is the only code that constructs a module or calls its `setup`.** It calls `setup(...)` with exactly the references the module needs, then `add_child` for a `Node` module. Pure `RefCounted` modules (content databases, `SaveRegistry`) are held by `Main` and injected, never added to the tree. — source: ADR-0002 D1, ADR-0004 D3
- **Build order = setup order = Event Hub subscriber order = tick order:** 1 Session, 2 EventHub, 3 FishDB/GearDB/strains/tuning/action table, 4 SettingsInput, 5 SaveRegistry, 6 DayNightSleep, 7 RetroFrame, 8 SceneFlow, 10 Core modules, 11 Feature modules (Hunger before Chill), 12 Presentation. The initial area is loaded after step 12. Change the order only by editing ADR-0002's diagram and `architecture.md` §6 together. — source: ADR-0002 D1, ADR-0003 D2, ADR-0007 D4
- **A scene root Scene Flow instantiates has `bind(services: Services)`; it runs before the scene enters the tree.** `bind` reads only references and ids; positions and area queries run after `add_child`. — source: ADR-0002 D2, ADR-0007 D4
- **Every module that has quit-time work implements `teardown()`;** `Main.shutdown()` (on `NOTIFICATION_WM_CLOSE_REQUEST`, with `auto_accept_quit = false`) calls it in reverse build order, frees the modules, then quits. — source: ADR-0002 D1
- **Players are `int` slots** (0 = host). Every per-player method, event and save record carries the slot. — source: ADR-0002 D3
- **A change to shared state is a `GameCommand` through `Session.request(command)`.** The owning module registers a handler at build time. The sender reacts to the resulting event or state, never to a return value. — source: ADR-0002 D4, ADR-0003 D2
- **Game-time timers use `Session.game_dt(delta, player)`.** Time stops are named (`&"settings"`, `&"transition"`, `&"overnight"`). — source: ADR-0002 D6
- **`Main._process(delta)` calls each game-time module's `tick(delta)` in build order; `Main._physics_process(delta)` calls each physics module's `physics_tick(delta)` in build order.** — source: ADR-0002 D7, ADR-0006 D2
- **Dice come from `Session.rng(stream)`** (`&"catch"`, `&"wait"`, `&"audio"`; others registered at build time) or are passed as a parameter to pure content functions. Seeds derive from FNV-1a over the stream name in our own code. — source: ADR-0002 D5
- **Tests build `Session` with fixed per-stream seeds.** — source: ADR-0002 D5
- **Test fakes overriding a typed method include an explicit `return` of the declared type** (4.7); seam methods a fake must override may be `@abstract`. — source: ADR-0002 Implementation Guidelines, `current-best-practices.md`
- **Areas live under `AreaSlot`, players under `Players`, both under `RetroFrame.get_world_viewport()`.** Scene Flow creates `AreaSlot`; Player Controller creates `Players`. An area swap never touches `Players`. — source: ADR-0007 D1
- **Every area scene's root is an `AreaRoot` with typed exports** (`area_id`, `water_height_m`, `pond_north_deg`, `launch_point`, `disembark_point`, `berths`, `join_point`, `bed_point`, `lie_points`, `bedside_points`, `casters`). Read area facts only through them and `wake_point()`/`berth()`. — source: ADR-0007 D2
- **Every area scene passes `AreaRoot.check()` at load and in CI.** A failed check refuses the area; at MVP boot it is a fatal boot error. — source: ADR-0007 D2
- **`res://data/areas.json` maps area ids to `uid://` scene paths;** transitions name areas by id, never by path. — source: ADR-0007 D3
- **A transition is `SceneFlow.transition(TransitionRequest)`.** The owner places the player as its last act before `release(player)`, and only inside Hold. Scene Flow never places a player, writes a save or decides an owner's work is done. — source: ADR-0007 D6, D7
- **Scene Flow's cover timers run on real `delta` in `SceneFlow.tick`;** the hold watchdog uses `Time.get_ticks_msec()`. — source: ADR-0007 D7
- **Earlier modules reach Scene Flow only through `register_transitions(request, current_area)`;** later modules call it directly. — source: ADR-0007 D9
- **`area_ready(area_id)` carries only the id;** listeners query `current_area()`. — source: ADR-0007 D4
- **Physics queries on the world use `get_world_viewport().find_world_3d()`, or `get_world_3d()` of a node under it.** — source: ADR-0007 Implementation Guidelines, ADR-0006 D8
- **`UILayers` is one constants script;** the cover is layer 100 (`UILayers.COVER`), the CRT is layer 110 (`UILayers.CRT`). The cover's `ColorRect` uses `MOUSE_FILTER_IGNORE`. — source: ADR-0007 D8, ADR-0001 §1

**Event Hub (ADR-0003)**
- **One `EventHub` `Node` of typed signals, built second.** Emitters call `announce_<signal>(...)`, which only emits. — source: ADR-0003 D1
- **Direct calls (queries and per-player commands) go only to modules built earlier** (passed in `setup`). Anything told to a later module or to several listeners is an Event Hub signal. An earlier module that must ask a later one uses a registration (a `Callable` handed over at build time). — source: ADR-0003 D2
- **Signal payloads are plain values:** `int`, `float`, `bool`, `StringName`, `String`, `Vector3` or `CatchResult`. `CatchResult` crosses the network via `to_dict()`/`from_dict()`. Reasons and outcomes are `StringName` from the closed list beside the signal. — source: ADR-0003 D3
- **Every per-player signal takes `player: int` first.** Only Settings & Input's three signals are machine-local and carry none. — source: ADR-0003 D6, ADR-0005 D10
- **Every signal name is past tense.** Adding a signal, parameter or reason is an edit to ADR-0003's table first. — source: ADR-0003 D5, `naming.signals`
- **Listeners connect in `setup()` only,** with default flags, as bound methods of the module. A module pulls its initial state by query in `setup()`, never from a build-time event. — source: ADR-0003 D4
- **Emitters honour the ordering obligations in the ADR's table:** Reel-in Needle emits `fish_landed` before calling `catch_resolved`; Chill emits `sobered` before `bonus_lapsed(&"sober")`; Day, Night & Sleep emits `overnight_started` before the transition's Cover. — source: ADR-0003 D4
- **HUD and Audio buffer a frame's events and act in their own `_process`.** — source: ADR-0003 D4, Implementation Guidelines
- **Tests free any `EventHub` they construct** (a `Node`; gdUnit4 exits 101 on orphans). Order and depth tests record into a shared `Array`. — source: ADR-0003 Implementation Guidelines

**Content data (ADR-0004)**
- **All content, tuning and the action table is JSON under `res://data/`** (`content/`, `tuning/<system>.json`, `input/actions.json`), read only through `DataReader`, only at build step 3. — source: ADR-0004 D1, D3
- **Every file has `"format": <int>`;** a loader refuses a version it does not know (the settings file loads defaults instead). — source: ADR-0004 D2
- **Ordered lists are JSON arrays,** never objects keyed by id. Ids are snake_case strings converted to `StringName`, never renamed or reused; a removed item stays with `"retired": true`. — source: ADR-0004 D2
- **A field declared `int` is checked integral before conversion** (every JSON number arrives as `float`). Parsed keys are `String`; use `String(name)` to look up and build `Dictionary[StringName, …]` tables. — source: ADR-0004 D2
- **Each database owns a pure `check(parsed, report)`,** unit-tested on fixtures under `tests/fixtures/data/`, with one failing fixture per data rule. Errors are collected in a `DataReport` naming file, path and rule. — source: ADR-0004 D3
- **After a clean check, data becomes typed read-only records** (getter plus an erroring setter) and `make_read_only()` Arrays/Dictionaries before Ready. Saves, events and `CatchResult` carry ids, never records. — source: ADR-0004 D3, D6
- **Each system declares `static func knob_schema() -> KnobSchema`** (ranges in code, values in `data/tuning/<system>.json`); `Main` validates it at step 3 and passes the system its knobs in `setup()`. — source: ADR-0004 D5
- **Bad content stops the game before step 4:** `Main.build()` returns the `DataReport`; the real start prints it and shows an error screen (headless: `quit(1)`). Tests call `Main.build()` and inspect the report. — source: ADR-0004 D4
- **Every export preset includes `data/*.json` and `data/**/*.json` and excludes `tests/*`.** — source: ADR-0004 D7
- **Display names are data (`"name"`);** ids are what saves and events carry. — source: ADR-0004 D2

**Input (ADR-0005)**
- **Settings & Input is the only code that reads devices or `InputEvent`s for game purposes.** — source: ADR-0005 D1
- **The action table is `data/input/actions.json`,** checked at step 3 by `SettingsInput.check_actions()`; `InputMap` is filled from it at setup. `project.godot`'s input map holds nothing the game relies on. — source: ADR-0005 D2
- **Exactly one of seven contexts is active** (`main_menu`, `gameplay`, `phone`, `dock_menu`, `settings`, `rebind_capture`, `cutscene_loading`); every change goes through `set_context`, which cancels holds. Smoke & Tackle and Stash use `dock_menu`. — source: ADR-0005 D4
- **Button edges (`pressed`, `released`, `cancelled`) are read only in `_process` time;** physics code reads only `held` and `axis`. — source: ADR-0005 D3
- **Tell devices apart by event class** (`InputEventKey`, `InputEventMouse*`, `InputEventJoypad*`). — source: ADR-0005 D6
- **Bind keys by physical key code.** Bindings are stored as plain descriptions, never serialised `InputEvent`s. — source: ADR-0005 D7, D9
- **Menus call `grab_focus()` on their first item when they open;** test both keyboard/gamepad focus and mouse hover. — source: ADR-0005 D5
- **Settings & Input marks handled only its navigation bindings' events, only in a menu context.** Every `ui_*` press reaching the GUI is its own new `InputEventAction` pulse; `_input` returns at once for `InputEventAction`; engine key echo is ignored. — source: ADR-0005 D5
- **The settings file `user://settings.json` is read through `DataReader` with the `CLAMP` policy and repaired on load;** never refuse to start. Write `settings.json.tmp`, then rename; never write an unconfirmed display change. — source: ADR-0005 D9
- **A module applying a setting reads `value(setting)` in `setup()` and again on `setting_changed`;** it never polls. — source: ADR-0005 D9
- **Settings & Input places the `&"settings"` stop only in solo** and never in co-op. — source: ADR-0005 D8
- **Tests drive input by calling `handle_event(event)` directly,** never `Input.parse_input_event` or real devices; a test that builds Settings & Input frees it. — source: ADR-0005 Implementation Guidelines

**Save registry (ADR-0008)**
- **`SaveRegistry` is a `RefCounted` built at step 5.** A module registers at most one section per scope it owns, in its own `setup`, never another module's. `Main` registers Session's `rng` section right after building the registry. — source: ADR-0008 D1, D2, ADR-0002 D5
- **Section Callables are bound methods of the module, never lambdas;** `register_section` checks each one's `get_argument_count()` and `budget_bytes > 0`. — source: ADR-0008 D2
- **`to_plain` returns only plain values:** `null`, `bool`, `int` (≤ 2^53), finite `float`, `String`, `Array`, `Dictionary` with `String` keys. `StringName` is written as `String`; a 64-bit value is a decimal `String`. — source: ADR-0008 D3, ADR-0002 D5
- **`from_plain` returns `OK` or an error, accepts an integral `float` for every `int` and an `int` for every `float`,** validates and clamps as its GDD says, keeps unknown ids, runs the integral check before `assign()` into a typed array, and raises no event. — source: ADR-0008 D2, D3
- **A section's `version` goes up whenever its plain shape changes,** with a pure `upgrades[n]` step in the same change. — source: ADR-0008 D2
- **Every section declares `budget_bytes` and supplies a worst-case fixture to the CI fill test** (`tests/integration/save_registry/`). Player budgets: Fishing Log & Unc 10 KB, Inventory & Storage 8 KB, every other player section together 2 KB (record 20 KB); Deliveries & Drop Box 100 KB. — source: ADR-0008 D6
- **Every round-trip test passes the snapshot through `JSON.stringify` (full precision) and a `JSON.new().parse()` before `restore`,** and compares canonical forms. — source: ADR-0008 D3, Implementation Guidelines
- **Scene Flow registers the world section `area`.** Main closes registration (`close_registration()`) after the area is bound, then `new_game()`. — source: ADR-0007 D4, ADR-0008 D8

**Render frame (ADR-0001)**
- **The world renders in a SubViewport sized exactly `RetroGrid.w_int × 270`;** the chain is world → blur (H) → post → root upscale (nearest) → UI layers → CRT, owned by one `RetroFrame` scene, built by `Main` at step 7 (ADR-0002/`architecture.md` §6 supersede ADR-0001's "created by Scene Flow" wording). — source: ADR-0001 D1, D2, `architecture.md` §6
- **Blur, Brightness, vibrance and dither run at internal resolution, in the order blur → Brightness → vibrance → sRGB encode → dither.** Colour math is in linear light; only the dither works on encoded values. — source: ADR-0001 D6, Implementation Guidelines
- **Set the chain's own viewport properties in code:** `WorldViewport` has `own_world_3d = true` and `msaa_3d`, `screen_space_aa`, `use_taa`, `use_debanding` off; `BlurViewport`, `PostViewport` and the root viewport have `disable_3d = true`. — source: ADR-0001 D1
- **Project settings:** `rendering_method = forward_plus`; `default_texture_filter` nearest; `display/window/stretch/mode = disabled` set explicitly; `display/window/hdr/request_hdr_output = false`. — source: ADR-0001 D3
- **WorldEnvironment:** `tonemap_mode = TONE_MAPPER_LINEAR` at exposure 1.0; glow, SSAO, SSR, SSIL and SDFGI explicitly false; ambient from a colour; `BG_SKY`; no `camera_attributes` anywhere (no auto-exposure). — source: ADR-0001 D3
- **Fog is `FOG_MODE_DEPTH`, density 1.0, curve 1.0;** `fog_depth_begin` 32 and `fog_depth_end` 180 come from the render config and never change with time of day (only the colour does). `Camera3D.far` = `fog_end_m`. — source: ADR-0001 D7, Implementation Guidelines
- **Light-key colours are authored as hex (sRGB) and assigned as sRGB-encoded `Color`s.** — source: ADR-0001 D3
- **`BlurViewport` is switched back to updating one frame before σ rises above 0.** — source: ADR-0001 Implementation Guidelines
- **Pure functions with unit tests:** `RetroGrid.compute`, the vibrance ease, the blur σ machine, the CRT `line_dark` and `m`, the dither quantiser and `RetroTint.mix_linear`. — source: ADR-0001 Implementation Guidelines
- **`RetroFrame` holds no gameplay state and never saves, loads or replicates anything.** — source: ADR-0001 D8

### Forbidden Approaches

- **Never add an `[autoload]` entry to `project.godot`.** Never reach another module via `get_node`, `/root`, `get_tree().get_first_node_in_group`, a static variable or a global — autoloads hide dependencies and boot order — source: ADR-0002 Alt 1, 2
- **Never place a module statically in `main.tscn`, or construct a module anywhere but `Main`.** — source: ADR-0002 D1
- **Never use `SceneTree.paused` or `Engine.time_scale` to stop game time** — they cannot express per-player or named stops and stop the phone, HUD and fades — source: ADR-0002 Alt 3
- **Never use raw `delta` to advance game-time state, and never implement `_process` in a game-time module** (`Main` ticks it) **or `_physics_process` in a physics module.** — source: ADR-0002 D6, D7, ADR-0006 D2
- **Never create your own `RandomNumberGenerator` or call global `randf`/`randi` for game dice.** — source: ADR-0002 D5
- **Never read the effect of a `GameCommand` in the same call that sent it.** — source: ADR-0002 D4, ADR-0003 D2
- **Never put quit-time work in `_exit_tree` or a module's own close-request notification;** it lives in `teardown()`. — source: ADR-0002 D1
- **Never store a 64-bit value (seed, RNG state) as a JSON number;** StringName keys read back from a save arrive as `String` and must be converted. — source: ADR-0002 D5
- **Never use `SceneTree.change_scene_to_file` / `change_scene_to_packed`;** the main scene is `main.tscn` for the whole run — source: ADR-0007 Alt 1
- **Never find area facts by `find_child`, node name or group;** use `AreaRoot`'s typed exports — source: ADR-0007 Alt 3
- **Never let anything under `AreaSlot` reference anything under `Players`, or the reverse.** — source: ADR-0007 D1
- **Never place a player outside a transition's Hold,** except Player Controller's own faded placements (`lie_down`, `get_up`, stuck) and `Main`'s boot placement. — source: ADR-0007 Implementation Guidelines
- **Never read a global transform or the world inside `bind` or `add_interactable`.** — source: ADR-0007 D4
- **Never use a `CanvasLayer` with `layer` ≥ 100 except the cover (100) and the CRT (110),** and never read the SubViewport's `world_3d` property (null with `own_world_3d`). — source: ADR-0007 Implementation Guidelines
- **Never call a module built later, and never let two modules hold references to each other.** — source: ADR-0003 D2
- **Never call `emit` on the hub's signal directly;** use `announce_*`. Never connect with `CONNECT_DEFERRED` or `CONNECT_ONE_SHOT`, never connect or disconnect during dispatch, never connect lambdas, never use `is_connected` checks. — source: ADR-0003 D1, D4, Implementation Guidelines
- **Never rely on another listener of the same signal having run.** — source: ADR-0003 D4
- **Never pass a `Node`, a non-content `Resource`, a `Callable` or a live module object in a signal,** and never modify a `CatchResult` in a listener. — source: ADR-0003 D3
- **Never send `CatchResult` over the network as an Object.** — source: ADR-0003 D3
- **Never use a string-keyed message bus** — no parse-time check of names or payloads — source: ADR-0003 Alt 2
- **Never write a gameplay value (fish, item, strain, price, rate, knob) in code;** safe ranges and closed rule tables from a GDD may be. — source: ADR-0004 Implementation Guidelines, `coding-standards.md`
- **Never open a file under `res://data/` outside `DataReader` and build step 3,** and never read one after boot. — source: ADR-0004 D3
- **Never rely on JSON object key order,** and never use `JSON.parse_string` for data (it loses the error line). — source: ADR-0004 D2, D3
- **Never clamp, default or repair a failed content check;** only a `FALLBACK` schema where a GDD says so, and the settings file's `CLAMP` schema. Never use `CLAMP` under `res://data/`. — source: ADR-0004 D4, D5
- **Never use `.tres` Resources for catalogues or knobs** (one format, JSON) — source: ADR-0004 Alt 1, 2
- **Never call `Input.is_action_*`, `Input.get_vector`, `Input.get_action_strength` or name a key or button outside Settings & Input.** — source: ADR-0005 D1
- **Never detect a device with `device == 0`.** — source: ADR-0005 D6, `deprecated-apis.md`
- **Never erase an `InputMap` action, nor the events of a built-in `ui_*` action other than the navigation ones Settings & Input replaces.** — source: ADR-0005 D2
- **Never read button edges in physics code.** — source: ADR-0005 D3
- **Never test input with `Input.parse_input_event`** (arrives a frame later, travels the tree, leaves global `Input` state). — source: ADR-0005 Implementation Guidelines
- **Never save position, held actions, open menus or catches in progress.** — source: ADR-0008 Implementation Guidelines
- **Never let `to_plain` return a node, resource, `StringName`, vector, NaN, INF or a 64-bit JSON number.** — source: ADR-0008 D3
- **Never compare saves with raw `==`** (`{"n": 1} != {"n": 1.0}); compare canonical forms. — source: ADR-0008 Implementation Guidelines
- **Never write the record fields `host`, `steam_id`, `left_day`, `last_seen_s` outside `SaveRegistry`.** — source: ADR-0008 Implementation Guidelines
- **Never use a `Saveable` group scan or `Resource`/`ResourceSaver` sections** — group lookup is banned and loading a resource can run scripts — source: ADR-0008 Alt 1, 2
- **Never use `scaling_3d_mode` / `scaling_3d_scale` for the world, and never run a world post effect at window resolution.** — source: ADR-0001 Alt 1, 2
- **Never turn the SubViewport chain into a `Compositor`/`CompositorEffect` without superseding ADR-0001.** This is a deliberate departure from the engine reference. — source: ADR-0001 Engine Compatibility
- **Never draw UI inside any SubViewport of the chain,** and never add glow, SSAO, SSR, SSIL, SDFGI, auto-exposure, MSAA, FXAA, SMAA, TAA or HDR output. — source: ADR-0001 Implementation Guidelines
- **Never copy the retro-shade prototype's code into production;** its shaders are evidence only. — source: ADR-0001 Implementation Guidelines

### Performance Guardrails

- **Settings & Input**: ≤ 0.1 ms per frame — source: ADR-0005
- **Post-processing at internal resolution**: ADR-0001 rejects a design that cost ~10 ms against a 1.0 ms budget; stay inside 1.0 ms. Measured against min-spec Mac (M1) and PC (GTX 1060-class) in the first rendering story (Steam Deck is out of scope for now) — source: ADR-0001 Alt 2
- **Game-time ticks**: one `game_dt` call per ticking module per frame, negligible against 16.67 ms — source: ADR-0002
- **Content load**: parse and check all content once at boot; measured in the first content story — source: ADR-0004
- **Save record**: 20 KB per player record; per-section `budget_bytes` asserted by the CI fill test — source: ADR-0008 D6
- **Event dispatch**: synchronous, a few dozen events per second; no per-frame allocation in RetroFrame — source: ADR-0003, ADR-0001
- **Scene Flow**: tick is a few comparisons and one alpha per frame; area check once per load — source: ADR-0007

---

## Core Layer Rules

*Applies to: core gameplay loop, main player systems, physics, collision (Player Controller, Interaction, Shade, Inventory, Fishing Log)*

### Required Patterns

- **Each player slot has a foot body and a kayak body, both `CharacterBody3D`,** created by Player Controller and never freed while the slot exists. Exactly one is active. — source: ADR-0006 D1
- **Foot body:** `MOTION_MODE_GROUNDED`, `CapsuleShape3D` (r 0.3 m, h 1.7 m), `floor_max_angle = deg_to_rad(floor_max_angle_deg)`, `up_direction = Vector3.UP`. **Kayak body:** `MOTION_MODE_FLOATING`, vertical `CylinderShape3D` of `kayak_radius_m`, `y` fixed to the area's water height each step, `wall_min_slide_angle = 0`. — source: ADR-0006 D1
- **Compute wanted velocity from Player Controller's own stored velocity,** set the body's `velocity`, call `move_and_slide()`. Apply the bank slide (Formula 5) in our code per slide collision with the normal flattened to the water plane; never read the body's `velocity` back. — source: ADR-0006 D1
- **Skip a slot's physics step when `Session.game_dt(delta, player)` is 0** and set its previous pose equal to its current pose. — source: ADR-0006 D2
- **Smooth the camera by our own interpolation:** save the previous pose at the start of every physics step; in `tick(delta)` blend with `Engine.get_physics_interpolation_fraction()`. Use current (unblended) look angles for rotation. Apply `look` every rendered frame. — source: ADR-0006 D3
- **`place` and any teleport reset the interpolation** (previous = current). — source: ADR-0006 D3, D6
- **`aim_origin`/`aim_direction` never include sway, bob or roll.** — source: ADR-0006 D6
- **Every step on a walkable route has ramp collision no steeper than `floor_max_angle_deg`** (visible steps unchanged, checked by the AC-31 scene check). — source: ADR-0006 D4
- **Collision layers are named in `project.godot` (`layer_names/3d_physics`)** and referenced through one hand-written constants script; a test compares it with `ProjectSettings`. Layers: 1 `solid`, 2 `cast_blocking`, 3 `interactable`, 4 `foot_body`, 5 `kayak`. — source: ADR-0006 D5
- **Earlier modules reach Player Controller only through registrations** (`register_wake_placer`, `register_bed_handlers`, Scene Flow's transition callbacks). Player Controller never calls a module built after it. — source: ADR-0006 D7, ADR-0003 D2
- **Inventory calls `set_kayak(player, kayak_id)`** when the kayak changes and once at `new_game()`/restore; Player Controller resolves stats through `GearDB.resolve`. — source: ADR-0006 D7
- **Player Controller's values live in `data/tuning/player_controller.json`** (policy `refuse`), Interaction's in `data/tuning/interaction.json`. Area markers and the water height come from the scene, never from data or code. — source: ADR-0006 D9
- **Player Controller's own fade covers only `lie_down`, `get_up` and the stuck placement,** on `UILayers.PLAYER_FADE`, timed on the slot's `game_dt`. — source: ADR-0006 D10
- **Interaction's `physics_tick` runs one sphere cast per local player per step, in Gameplay only,** after Player Controller's: `get_rest_info()` at the origin first, then `cast_motion()`; the player's own bodies are excluded by RID. Use the direct space state only inside `physics_tick`; tests step once after building a scene. — source: ADR-0006 D8
- **Interactables and `cast_blocking` surfaces are `StaticBody3D`s,** never `Area3D`s. An `Interactable` is a `StaticBody3D` registered by the area root's `bind` via `services.interaction.add_interactable(self)`; `unbind()` removes them. Owners answer `query`/`use` via `register_owner`. A berthed kayak is recognised by `kayak_slot(collider_id)`. — source: ADR-0006 D8, ADR-0007 D5
- **Fishing Log & Unc and Inventory register their save sections** in `setup` (budgets 10 KB and 8 KB; Inventory has a step 1 catch-up). — source: ADR-0008 D8

### Forbidden Approaches

- **Never use a `RigidBody3D` for a player or a kayak** — the formulas are kinematic and Formula 5 would no longer be exact — source: ADR-0006 Alt 1
- **Never hand-roll shape casts to replace `CharacterBody3D`** — it re-implements sliding and depenetration for nothing — source: ADR-0006 Alt 2
- **Never turn on `physics/common/physics_interpolation`;** keep `physics_jitter_fix` at its default 0.5. — source: ADR-0006 D3, Alt 3
- **Never write step-up code;** author ramps. — source: ADR-0006 D4, Alt 4
- **Never read `move` in a physics step through an edge;** read it through `held`/`axis` only. — source: ADR-0005 D3, ADR-0006 Implementation Guidelines
- **Never rely on the engine's floating `move_and_slide` to slide the kayak velocity** — it leaves `velocity` unchanged and the default `wall_min_slide_angle` (15°) stops glancing hits dead — source: ADR-0006 D1
- **Never use `RayCast3D` or `ShapeCast3D` nodes for Interaction;** never set `collide_with_areas`. — source: ADR-0006 D8
- **Never use bare numbers for collision layers or masks.** — source: ADR-0006 D5
- **Never reference the `Players` subtree from an area node, or make an area node an `Interactable` for a kayak.** — source: ADR-0007 D5

### Performance Guardrails

- **Player Controller physics**: ≤ 0.2 ms per physics step for four controllers on the host, on min-spec hardware (AC-34) — source: ADR-0006
- **Interaction sphere cast**: ≤ 0.1 ms per local player per step (Interaction AC-24) — source: ADR-0006
- **Physics rate**: 60 Hz; per-frame cost is two pose blends and a camera transform — source: ADR-0006

---

## Feature Layer Rules

*Applies to: secondary mechanics (Strains, Economy, Deliveries, Hunger, Chill, Casting, Bite Timing, Reel-in Needle)*

No ADR is assigned to the Feature layer; these rules come from ADRs 0002, 0003, 0004 and 0008 where they name Feature modules.

### Required Patterns

- **The catch chain follows ADR-0003 D2:** Casting → Bite Timing by events `line_landed`, `line_lost`, `line_reeled_in`; Bite Timing → Casting by calls `bite_started(player)`, `catch_ended(player)`; Bite Timing → Reel-in Needle by events `fish_hooked`, `catch_cancelled`; Reel-in Needle → Bite Timing by call `catch_resolved(player, outcome)`; Bite Timing → Chill by call `yak_bonus_spent(player)`. — source: ADR-0003 D2
- **Hunger is built before Chill;** Chill asks Hunger `can_smoke`, and Hunger hears `smoked` as an event. — source: ADR-0003 D2
- **Casting & Tangle cancels every non-Idle line on `overnight_started`** exactly as for leaving the kayak (`charge_cancelled`, or `line_lost(player, &"left_kayak")`); Bite Timing ends a wait silently and ends a Biting/Hooked catch as `catch_finished(player, &"line_lost")`. — source: ADR-0003 D8
- **Bite Timing and Casting register `catch_in_progress` reporters with Day, Night & Sleep;** the HUD reads `catch_in_progress(player)` from both as a query. — source: ADR-0003 D2, D9
- **The HUD closes the needle gauge on `catch_finished(player, outcome)` for every outcome,** not on `catch_cancelled`. — source: ADR-0003 D9
- **The overnight payout goes through Deliveries:** its overnight step 2 handler calls Economy's `price_box` (a query); the collect is a `GameCommand` handled by Deliveries, and only that host-side handler calls Economy's `add_cash`. — source: ADR-0003 D10, D2
- **Changes to shared state (catch and wait rolls, Economy transactions, the Drop Box, shared interactables, shade) are `GameCommand`s;** per-player private state (meters, line, needle) changes inside its own module. — source: ADR-0002 D4
- **Economy, Deliveries and Hunger register save sections** in `setup` (Economy and Hunger from the 2 KB share; Deliveries 100 KB world; Hunger has a step 4 catch-up). Chill Meter & Smoking and Player Controller register nothing. — source: ADR-0008 D8
- **The strain catalogue loads after Fish DB and is checked against its ponds;** tuning values come from `data/tuning/<system>.json` via `knobs` in `setup()`. — source: ADR-0004 D3, D5
- **Fish DB `roll(request, Session.rng(&"catch"))`** is the only fish roll; `catch` and `wait` streams are saved. — source: ADR-0002 D5, ADR-0004

### Forbidden Approaches

- **Never call a shared-state command (for example Economy's `add_cash`) outside a host-side command or overnight-step handler.** — source: ADR-0003 D2, Implementation Guidelines
- **Never let Economy and Day, Night & Sleep exchange anything directly about the payout.** — source: ADR-0003 D10
- **Never leave a line, wait or catch alive into overnight steps 1–4, the wake-up save or a co-op Hold.** — source: ADR-0003 Alt 4
- **Never emit `catch_finished` for a wait that ends silently.** — source: ADR-0003 D8
- **Never use the GDD names `fish_on`, `catch_over`, `line_in_shade`, `needle_stop`, `personal_best`, `blackout`, `bonus_not_ready`;** use `fish_bit`, `catch_finished`, `line_shade_checked`, `needle_stopped`, `personal_best_set`, `blacked_out`, `bonus_withheld` — source: ADR-0003 D5

### Performance Guardrails

- **Fish roll**: Fish DB AC-49 (a roll's cost) — unchanged by the ADRs, measured in the first Fish DB story — source: ADR-0004
- **Save sections**: stay within `budget_bytes`; a section over budget is a bug its owner fixes — source: ADR-0008 D6

---

## Presentation Layer Rules

*Applies to: rendering, audio, UI, VFX, shaders, animations*

### Required Patterns

- **Every world mesh except the water plane uses one `ShaderMaterial` on `retro_land.gdshader`** (`render_mode vertex_lighting, specular_disabled`; vertex snap, affine UVs, `filter_nearest_mipmap`, instance uniforms `tint_colour` and `tint_w`). The asset import pipeline replaces imported materials. — source: ADR-0001 D4, Implementation Guidelines
- **The water plane uses `retro_water.gdshader` (`render_mode unshaded`),** is in group `retro_no_tint`, and is never snapped, textured or tinted. — source: ADR-0001 D5
- **Shade is drawn only by the water shader's in-shade test** against the wedge list. — source: ADR-0001 D5
- **Tint interactables through `RetroTint.set_tint`.** Interactable objects are not drawn through a `MultiMeshInstance3D`; background scenery may be. — source: ADR-0001 D4, Implementation Guidelines
- **UI lives only in root-viewport `CanvasLayer`s above the upscale,** laid out inside the used rectangle; UI anchored to 3D maps through `RetroFrame.world_to_window`. — source: ADR-0001 D1, Key Interfaces
- **The CRT is the topmost `CanvasLayer` (`UILayers.CRT`, 110),** darkens in linear light (decode, scale, encode) and computes its line rows from `RetroGrid.used_rect` and `scale`, not the window height. — source: ADR-0001 Implementation Guidelines
- **No light casts shadows;** one `DirectionalLight3D` with `shadow_enabled = false` and `light_specular = 0`. — source: ADR-0001 D3
- **Do not rename the shader uniforms** `tint_colour`, `tint_w`, `lit_water`, `shade_water`, `water_light`, `wedges`/`wedge_count`. — source: ADR-0001 Key Interfaces
- **Menus grab focus on their first item; UI scale is Settings & Input Formula 5's job** (decided in ADR-0011). — source: ADR-0005 D5, ADR-0001 D3
- **The HUD and Audio read `value(setting)` once in `setup()` and again on `setting_changed`.** — source: ADR-0005 D9

### Forbidden Approaches

- **Never put `StandardMaterial3D`, `ORMMaterial3D` or a per-pixel spatial shader on world geometry** — they cannot implement snap, affine UVs or tint and invite PBR the look forbids — source: ADR-0001 Alt 3
- **Never add a separate shade mesh, decal or stencil pass for shade** without superseding ADR-0001 — source: ADR-0001 Alt 4
- **Never replace engine depth fog with per-shader fog** unless ADR-0001's acceptance condition 4 fails — source: ADR-0001 Alt 5
- **Never put a world post effect at window resolution.** — source: ADR-0001 Alt 2
- **Never draw an interactable through a `MultiMeshInstance3D`** (instance uniforms do not tint a single MultiMesh instance) — source: ADR-0001 Implementation Guidelines

### Performance Guardrails

- **Frame**: 60 fps on min-spec Mac (M1) and PC (GTX 1060-class) at 1080p; the world pass is W_int × 270 — source: `performance.*`, ADR-0001
- **Wedges**: at most 128 (`max_casters` quads) uploaded per frame; nothing allocated per frame — source: ADR-0001 Performance Implications
- **Native-resolution cost** is one textured rect (the upscale) plus, with the CRT on, one screen-texture copy and one full-rect pass — source: ADR-0001
- **Tint and wedge loop** are part of the first rendering story's acceptance run — source: ADR-0001 Verification Required

---

## Global Rules (All Layers)

### Naming Conventions
| Element | Convention | Example | Source |
|---------|-----------|---------|--------|
| Classes | PascalCase | `PlayerController` | `naming.classes` in project.yaml |
| Variables and functions | snake_case | `move_speed` | `naming.variables` in project.yaml |
| Signals/Events | snake_case, past tense | `health_changed` | `naming.signals` in project.yaml |
| Files | snake_case matching the class | `player_controller.gd` | `naming.files` in project.yaml |
| Scenes | snake_case matching the file | `player_controller.tscn` | `naming.scenes` in project.yaml |
| Constants | SCREAMING_SNAKE | `MAX_HEALTH` | `naming.constants` in project.yaml |

### Performance Budgets
| Target | Value | Source |
|--------|-------|--------|
| Framerate | 60 fps (min-spec Mac M1 / PC GTX 1060-class, 1080p) | `performance.target_framerate` in project.yaml |
| Frame budget | 16.67 ms | `performance.frame_budget_ms` in project.yaml |
| Draw calls | Not configured | `performance.draw_call_limit` absent; technical-preferences.md `[TO BE CONFIGURED]` |
| Memory ceiling | Not configured | `performance.memory_ceiling_mb` absent; technical-preferences.md `[TO BE CONFIGURED]` |

### Approved Libraries / Addons
- **gdUnit4** — approved as the test framework — source: technical-preferences.md (Testing) and `commands.test` in project.yaml
- No other addon is approved. Install addons from the editor's Asset Store workspace (4.7+), not AssetLib. — source: technical-preferences.md, `deprecated-apis.md`

### Forbidden APIs (Godot 4.7)
These APIs are deprecated, renamed or removed for Godot 4.7, and apply to a 3D GDScript project:
- `yield()` → use `await signal` — deprecated since 4.0
- `connect("signal", obj, "method")` and any string-based connect → use `signal.connect(callable)` — deprecated since 4.0
- `instance()` / `PackedScene.instance()` → use `instantiate()` — deprecated since 4.0
- `get_world()` → use `get_world_3d()` — deprecated since 4.0
- `OS.get_ticks_msec()` → use `Time.get_ticks_msec()` — deprecated since 4.0
- `VisibilityNotifier3D` → use `VisibleOnScreenNotifier3D` — renamed in 4.0
- `GodotPhysics3D` → use Jolt Physics 3D (the project's engine); never switch back — default since 4.6
- Untyped `Array`/`Dictionary` → use `Array[Type]`, `Dictionary[K, V]` and typed variables
- `$NodePath` lookups in `_process()` → use a cached `@onready var`
- `event.device == 0` to detect mouse or keyboard → test the event class (`InputEventMouse`, `InputEventKey`) or `InputEvent.DEVICE_ID_MOUSE`/`DEVICE_ID_KEYBOARD` — since 4.7
- Manual post-process viewport chains → `Compositor` — **does not apply to the retro frame chain** (ADR-0001's deliberate departure); it applies to any other post effect
- When deep-copying nested resources: `duplicate()` → `duplicate_deep()` — since 4.5
- When using Jolt `WorldBoundaryShape3D` authored on 4.6: negate `plane.d` — since 4.7
- When using `AudioStreamPlayer2D/3D` with `audio_bus_override` areas: set `area_mask` to layer 1 — since 4.7
- When using `RichTextLabel` images: `width_unit`/`height_unit` replace `width_in_percent`/`height_in_percent` — since 4.7
- When using `Control.accessibility_live`: `AccessibilityServer.AccessibilityLiveMode` replaces `DisplayServer.AccessibilityLiveMode` — since 4.7
- When using the animation API: `AnimationPlayer.method_call_mode` → `AnimationMixer.callback_mode_method`; `playback_active` → `AnimationMixer.active`; `Skeleton3D.bone_pose_updated` → `skeleton_updated` — since 4.3
- Source: `docs/engine-reference/godot/deprecated-apis.md`

### Required Patterns (engine)
- **GDScript is statically typed:** typed variables, typed arrays and dictionaries, explicit return types. — source: `deprecated-apis.md`, `coding-standards.md`
- **A packed-array property setter does not run on `arr[i] = v`** (4.7); assign the whole array where the setter must run. — source: `current-best-practices.md`
- **Lambdas capture locals by value;** share state through a reference type (a `Dictionary` or `Array`). — source: `current-best-practices.md`
- **Under 4.6 dual focus, call `grab_focus()` for keyboard/gamepad focus;** mouse hover does not move it. — source: `current-best-practices.md`, ADR-0005 D5
- **Filter GDScript in ripgrep with `--glob "*.gd"`;** `rg --type gdscript` is a hard error. — source: `current-best-practices.md`
- **Run tests with the gdUnit4 command in `project.yaml`** (`commands.test`). A fresh clone needs `godot --headless --path . --import` first. Exit 101 means orphan nodes or warnings; 105 a test parse error. The parse check is `godot-parse-check.gd`, not `--check-only`. — source: `current-best-practices.md`, `commands.test`
- **Doc comments on public APIs; gameplay values data-driven; dependency injection over singletons;** commits use Conventional Commits and reference a design doc or story ID. — source: `coding-standards.md`

### Cross-Cutting Constraints
- **Platform:** macOS and Windows first, Linux and Steam Deck later; keyboard/mouse primary, full gamepad support. All input goes through named actions. — source: `platform.*` in project.yaml
- **Config precedence:** `.claude/docs/technical-preferences.md` still says "Windows + Linux first" and "Gamepad Support: Partial". It is a stale legacy fallback; `platform.*` in `project.yaml` (macOS + Windows first, full gamepad) wins, per the 2026-12-14 platform decision. — source: `project.yaml`, `production/decisions/2026-12-14-platform-priority-mac-windows.md`
- **Tests:** each system's logic has a unit test under `tests/unit/[system]/`; integration tests under `tests/integration/[system]/`; test fixtures use constant files or factories; a test frees any `Node` it builds. — source: `coding-standards.md`, ADR-0003, ADR-0005
- **Verification items an ADR lists for its first story are rules for that story,** not optional checks. — source: ADR-0001–0008 Engine Compatibility
