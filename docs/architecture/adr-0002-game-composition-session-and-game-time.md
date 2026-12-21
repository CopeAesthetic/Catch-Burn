# ADR-0002: Game Composition, Session and Game Time

## Status
Accepted

## Date
2026-12-14

## Last Verified
2026-12-14

## Decision Makers
The owner (four choices on 2026-12-14: game time through `Session.game_dt`, zero autoloads, `int` player slots, dice state saved), on top of the owner decisions of 2026-12-02 (composition root with dependency injection, at most one autoload, host-authority seam in Foundation now). Drafted with `/architecture-decision`.

Amended 2026-12-16 on the acceptance of ADR-0009 to ADR-0015 (owner, as written); additions only, no decision reversed. The accepting ADR is the source for each. Folded into Key Interfaces 2026-12-16 (architecture review of ADR-0009–0015, finding C2), each line marked with its source:
- ADR-0010: `Main._process` pushes `frame.set_view_origin(player_controller.aim_origin(local_player))` after Player Controller's `tick` and before presentation.
- ADR-0012: `Session.has_stop(reason)`; `Main`'s close-request handler calls Settings & Input's forced exit, then `SaveLoad.on_quit_requested()`, which calls `Main.exit_game` → `shutdown()`; the real-`delta` module list names `SaveLoad.tick` (play time) beside Scene Flow.

## Summary
Catch n' Burn needs one agreed way to assemble its ~25 modules at boot, identify players, route shared-state changes through the host, hand out random numbers and stop game time. This ADR makes a `Main` scene the composition root with no autoloads, injects every dependency through `setup()`, keys per-player state by an `int` slot (0 = host), puts a `request(command)` host-authority seam in front of shared state, gives each dice stream its own seeded `RandomNumberGenerator` whose state is saved, and stops game time through `Session.game_dt()` instead of the engine pause.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (stable, official), GDScript |
| **Domain** | Core / Scripting |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH for the engine version (post-cutoff, `VERSION.md`); the APIs this ADR uses (`Node`, `RefCounted`, `Callable`, `RandomNumberGenerator`, `Dictionary`) exist unchanged since 4.0 (LOW) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md` (GDScript 4.7, the autoload parse-check note). There is no `modules/core.md` or `modules/scripting.md` |
| **Post-Cutoff APIs Used** | None. One post-cutoff rule applies: since 4.7 an override of a typed method inherits its return type, so test fakes of `Session` and every injected interface need an explicit `return` (`breaking-changes.md`, 4.6 → 4.7) |
| **Verification Required** | (1) `RandomNumberGenerator.state` read and written back resumes the exact same sequence on 4.7.2 (NOT SOURCEABLE locally). (2) A parent's `_exit_tree` runs after its children's, so teardown cannot live there: `get_tree().auto_accept_quit = false`, and on `NOTIFICATION_WM_CLOSE_REQUEST` `Main.shutdown()` tears modules down in reverse build order, then calls `get_tree().quit()` (exit order NOT SOURCEABLE locally; the shutdown path is checked in the first story). (3) The project has no `[autoload]` section, and the framework's parse check loads every script (`current-best-practices.md`: `--check-only` mis-reports scripts that name an autoload; with none, the quirk cannot apply). (4) GDScript `int` multiplication wraps at 64 bits, so FNV-1a gives the published test vectors (NOT SOURCEABLE). (5) Typed `Dictionary[K, V]` (4.4) works for the seed and handler maps (NOT SOURCEABLE locally). Items 1–5 are verified in the first Session story |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | None. This decision builds on no other ADR; the rendering module `RetroFrame` is simply one module the root builds (step 7) |
| **Enables** | ADR-0003 (Event Hub: its subscriber order is this ADR's build order), ADR-0004 (content databases held by `Main` at step 3, `rng` injected), ADR-0005 (the `&"settings"` stop, build order), ADR-0007 (scene structure: how scene objects receive their dependencies), ADR-0008 (save sections: the `rng` section and per-player keys), ADR-0015 (net transport plugs into the `request` seam) |
| **Blocks** | Every Foundation and Core story. No epics or stories exist yet (`production/epics/` is absent) |
| **Ordering Note** | ADR-0003 may be written while this one is Proposed, but not Accepted before it |

## Context

### Problem Statement
The architecture (`docs/architecture/architecture.md`) places Session & Composition first in Foundation: it owns the player list, the authority seam, the random streams and game time, and it fixes the boot order that every other module and the Event Hub's subscriber order follow. Without a decision, each system would pick its own way to find its neighbours (autoloads, `get_node` paths, groups), its own pause, and its own dice. That breaks three things the GDDs need: repeatable fixed-seed tests (Fish DB AC-28, Bite Timing AC-13 and AC-27), one rule that stops every game-time timer (Settings & Input rule 17, Scene Flow rule 7, Day, Night & Sleep rule 2), and a co-op path where the host runs shared state without rewriting every system at Alpha.

### Constraints
- Godot 4.7.2, GDScript, typed (`project.yaml`). Coding standard: dependency injection over singletons; every public method unit-testable.
- Owner decision 2026-12-02: composition root + DI, at most one autoload, host-authority seam in Foundation now, net transport at Alpha.
- MVP is solo; co-op is Alpha (owner decision D2). The seam must cost nothing in solo.
- The Flip Phone, HUD, menus and Scene Flow's fades keep animating while game time is stopped.
- One developer, ~20 h/week: the pattern must be simple enough to follow without review tooling.

### Requirements
- Build every module in the architecture's initialisation order, once, with its dependencies passed in.
- Every per-player call, event and saved record carries a player identity.
- Shared state (catch rolls, the economy, the Drop Box, shared objects, shade) changes only through the host.
- Separate, injectable, seedable dice streams: wait dice and catch dice never share a sequence.
- One rule stops every game-time timer: solo Settings pause, solo transitions, the overnight.
- Negligible per-frame cost.

## Decision

**1. Composition root, zero autoloads.** `res://src/main/main.tscn` is the project's main scene. Its script, `Main`, builds every module in the architecture's initialisation order (§6, reproduced in the diagram below). For each module it calls `setup(...)` with exactly the references the module needs, **then**, for a `Node` module, adds it as a child (pure `RefCounted` modules such as the content databases are held by `Main` and injected, never added to the tree; ADR-0004), because `Main` is already in the tree and `add_child` runs the child's `_ready` at once. No module is placed statically in `main.tscn`. `project.godot` has no `[autoload]` section. A module never finds another module itself: no `get_node` to a sibling or to `/root`, no groups used as service lookup, no static or global state. **Teardown:** a module with something to write or release on quit implements `teardown()`. On the close request `Main.shutdown()` calls `teardown()` on every module that has one, in reverse build order, then frees the modules and quits (verification item 2). Settings & Input's `teardown()` is its rule 20 quit request: with Settings open it saves the settings file (ADR-0005 point 9).

**2. Scene objects get dependencies from their scene root.** A scene Scene Flow instantiates (a pond, the shack) has a root script with `bind(services: Services)`. `Services` is a `RefCounted` bundle of typed references the root holds; the scene root hands each child only the references that child uses. Scene Flow calls `bind` before the scene enters the tree. ADR-0007 owns the scene layout; this ADR owns only that `bind` is the one entry point.

**3. Players are `int` slots.** `0` is the host and, at MVP, the only player. Guests take the next free slot when they join. A slot is runtime only: Save/Load maps slots to persistent identities (later Steam IDs) and the Multiplayer GDD decides when slots are reused. Per-player state is a `Dictionary` keyed by slot, or a per-slot object, inside the owning module. The name `PlayerId` in the architecture's API sketch means this `int`.

**4. The authority seam.** A change to shared state is a `GameCommand`: a plain-value object (`kind`, `player`, `args`) passed to `Session.request(command)`. The owning module registers a handler for each kind at build time. In solo, `request` runs the handler synchronously on the host. Callers never read a command's result from the call; they react to the event or state change the handler produces, so the same code works when Alpha's transport makes `request` asynchronous. A debug setting (`session_defer_commands`, off by default) queues commands in solo and `Main._process` drains the queue at the start of the next frame (not `call_deferred`, which runs at the end of the current frame), so tests and playtests catch code that assumed a synchronous result. Which state is shared: the TRs routed here (catch and wait rolls, Economy transactions, the Drop Box, shared interactables, shade). Per-player private state (meters, the line, the needle) changes inside its own module; how it replicates is ADR-0015's.

**5. Dice streams.** `Session.rng(stream)` returns a dedicated `RandomNumberGenerator` per named stream: `&"catch"`, `&"wait"` and `&"audio"` at MVP; a module may register another at build time. At New Sesh one master seed is drawn from the clock, the only nondeterministic input: `Time.get_unix_time_from_system()` mixed with `Time.get_ticks_usec()`, because ticks alone vary little between launches. Each stream's seed is derived from it in our own code, not from `hash()`, so seeds do not change with the engine: 64-bit FNV-1a over `String(stream).to_utf8_buffer()`, XOR the master seed. The offset basis `0xcbf29ce484222325` exceeds `INT64_MAX`, so it is written as `-3750763034362895579`; the hash is unit-tested against a published FNV-1a vector. `catch` and `wait` are host streams and their states are saved (owner choice: a reload repeats the same rolls, so save-scumming a catch does not work); the save section is `rng`, held by ADR-0008's registry (written to disk from the Vertical Slice). Session is built before SaveRegistry and calls only modules built earlier (ADR-0003 Decision 2), so it never registers the section itself: `Main` registers it right after building SaveRegistry (step 5), handing over Session's `rng_section()` and `restore_rng(section)`. It holds each saved stream's `seed` and `state`. Both are full 64-bit values, often negative or above 2^53, so they **must round-trip exactly**: stored as strings, or through `store_var` / `var_to_str`, never as JSON numbers, which come back as floats. ADR-0008 must honour this. On restore, `seed` is set first and `state` second, because setting `seed` resets the state, and only a value read from `state` is ever written back to it. `audio` is local to each machine and never saved. Tests construct `Session` with fixed seeds per stream.

**6. Game time.** Every timer that runs on game time reads `Session.game_dt(delta, player)`, never raw `delta`. It returns `0.0` while any time stop applies, else `delta`. Owners place and lift named stops: Settings & Input places `&"settings"` while `game_time_paused` is true (solo only), Scene Flow places `&"transition"` for a solo transition, Day, Night & Sleep places `&"overnight"`. A stop applies to all players unless it names one; in co-op which stops are per-player is Day, Night & Sleep's and Multiplayer's call, and the `player` parameter is already in the signature for it. The engine is never paused for game time: `SceneTree.paused` and `Engine.time_scale` are not used for it, so the phone, HUD, menus and fades run as normal.

**7. Explicit tick order.** `Main._process(delta)` calls each game-time module's `tick(delta)` in build order, and each module asks `Session.game_dt` for its own scaled delta. Game logic does not rely on the engine's sibling process order, and a game-time module never implements `_process`, so nothing is ticked twice. Presentation nodes (HUD, Audio, RetroFrame) use the engine's own `_process`. Physics modules never implement `_physics_process`: `Main._physics_process(delta)` calls each one's `physics_tick(delta)` in build order (ADR-0006, which amends this sentence).

### Architecture Diagram

```
main.tscn  (Main: composition root, the only place that constructs modules)
 │ build order = setup order = Event Hub subscriber order = tick order
 ├─ 1  Session ............ players (int slots), request(command), rng(stream), game_dt, time stops
 ├─ 2  EventHub ........... (ADR-0003)
 ├─ 3  FishDB, GearDB ..... pure, held by Main; strains, every tuning file and the input action table also load here (ADR-0004, ADR-0005); roll(request, Session.rng(&"catch"))
 ├─ 4  SettingsInput ...... places/lifts &"settings" stop (after the data pass: it needs its knobs; ADR-0005)
 ├─ 5  SaveRegistry ....... (ADR-0008) holds the `rng` section; Main registers it for Session here
 ├─ 6  DayNightSleep ...... places/lifts &"overnight" stop
 ├─ 7  RetroFrame ......... (ADR-0001)
 ├─ 8  SceneFlow .......... places/lifts &"transition" stop; bind(services) on each scene root
 ├─ 9  (the area: loaded and bound by SceneFlow after step 12, before saves and new_game; ADR-0007)
 ├─ 10 Core modules ....... Player Controller, Interaction, Shade, Inventory, Fishing Log
 ├─ 11 Feature modules .... Strains, Economy, Deliveries, Hunger, Chill, Casting, Bite Timing, Needle
 └─ 12 Presentation ....... HUD (VS: Audio, Main Menu)

 shared-state change:  module ──GameCommand──► Session.request ──(solo: now; Alpha: to host)──► owner's handler
 game-time timer:      module.tick(delta) ──► Session.game_dt(delta, player) ──► 0 if a stop applies
```

### Key Interfaces

```gdscript
## The composition root. Not an autoload. Builds every module once, in order.
class_name Main extends Node
func _ready() -> void          # build(); then SaveRegistry.new_game() (MVP). VS: no new_game at boot; Start's / Repack's Hold calls SaveLoad.new_game() / apply_read() (ADR-0012, ADR-0013)
func _process(delta: float) -> void   # drains deferred commands, then ticks game-time modules in build order;
		# after Player Controller's tick and before presentation: frame.set_view_origin(player_controller.aim_origin(local_player)) (ADR-0010)
		# real-delta modules: Scene Flow and, from VS, SaveLoad.tick (play time; ADR-0012)
func shutdown() -> void        # teardown() on each module that has one, reverse build order; free; quit
		# MVP: called on NOTIFICATION_WM_CLOSE_REQUEST. VS: the close request calls Settings & Input's forced exit,
		# then SaveLoad.on_quit_requested(), which calls exit_game when the quit may proceed (ADR-0012 point 8)
func exit_game() -> void       # VS (ADR-0012): handed to SaveLoad.setup as a Callable; runs shutdown()

## Session & Composition. Built first; a child of Main, injected everywhere it is used.
class_name Session extends Node
const HOST: int = 0
const WORLD: int = -1                        # game_dt for world timers (the clock)
func setup(config: SessionConfig) -> void    # seeds per stream; tests pass fixed ones
func players() -> Array[int]
func local_player() -> int
func is_host() -> bool                       # true in solo
func is_solo() -> bool
func rng(stream: StringName) -> RandomNumberGenerator
func register_stream(stream: StringName, saved: bool) -> void   # build time only
func close_registration() -> void              # Main, once every module is built; register_stream is refused after it (added in story SC-001, 2026-12-16)
func rng_section() -> Dictionary              # saved streams' seed and state, as strings; Main registers it with SaveRegistry at step 5
func restore_rng(section: Dictionary) -> void # seed first, then state
func game_dt(delta: float, player: int = WORLD) -> float
func stop_time(reason: StringName, player: int = WORLD) -> void # WORLD = every player
func resume_time(reason: StringName, player: int = WORLD) -> void
func has_stop(reason: StringName) -> bool   # a stop with this reason is in place (added by ADR-0012; SaveLoad play time and Audio query only &"settings", the solo pause)
func register_command(kind: StringName, handler: Callable) -> void   # build time only; kept in a Dictionary[StringName, Callable]
func request(command: GameCommand) -> void   # solo: handler runs now; never returns a result

class_name GameCommand extends RefCounted     # plain values only, so it can cross the network
var kind: StringName
var player: int
var args: Dictionary                          # untyped on purpose: ints, floats, strings, StringNames, arrays, dicts

class_name SessionConfig extends RefCounted
var stream_seeds: Dictionary[StringName, int] # empty = derive from a fresh master seed
var defer_commands: bool = false              # session_defer_commands debug setting

class_name Services extends RefCounted        # what a scene root receives in bind()
var session: Session
var events: EventHub
# … typed fields for each module a scene object may call; ADR-0007 fixes the list (MVP: session, events, day, interaction)
```

### Implementation Guidelines
- Main must be the only code that constructs a module or calls its `setup`, and must call `setup` before `add_child`. No module may be placed statically in `main.tscn`.
- `project.godot` must never have an `[autoload]` entry. A module must never reach another module through `get_node`, `/root`, `get_tree().get_first_node_in_group`, a static variable or a global.
- Every per-player method, event and save record must carry the `int` slot. A module must never store "the player" as a single value.
- A change to shared state must go through `Session.request`. Code that sends a command must never read its effect in the same call; it reacts to the resulting event or state.
- Every timer on game time must use `Session.game_dt(delta, player)`; raw `delta` must never advance game-time state. `SceneTree.paused` and `Engine.time_scale` must never be used to stop game time.
- A module that rolls dice must take the `RandomNumberGenerator` from `Session.rng` (or as a parameter, for pure content functions) and must never create its own or call the global `randf`/`randi`.
- Test fakes overriding a typed method must include an explicit `return` of the declared type (Godot 4.7); `return null` fits only Object or Variant returns. Seam methods a fake must override may be marked `@abstract` (4.5+).
- A game-time module must never implement `_process`; `Main` ticks it.
- Quit-time work (saving, releasing) must live in the module's `teardown()`, which only `Main.shutdown()` calls; never in a module's `_exit_tree` or its own close-request notification.
- A 64-bit value in a save (seeds, RNG states) must never be stored as a JSON number.
- StringName keys read back from a save arrive as `String` and must be converted back to `StringName`.
- Build order changes only by editing this ADR's diagram and `architecture.md` §6 together, because it is also the event subscriber order.

## Alternatives Considered

### Alternative 1: One autoload per system
- **Description**: Each module is an autoload (`Clock`, `Inventory`, `Economy`…) that any script calls by name.
- **Pros**: Godot's most common pattern; no wiring code; easy to reach from any scene.
- **Cons**: Global state everywhere; tests must replace engine singletons; boot order is the autoload list order, hidden in `project.godot`; per-player state tends to become "the player". The parse-check quirk with autoload names (`current-best-practices.md`) affects every script.
- **Rejection Reason**: Contradicts the coding standard (DI over singletons) and the owner's 2026-12-02 decision.

### Alternative 2: A service-locator autoload
- **Description**: One autoload `Services` that modules query by name (`Services.get(&"economy")`).
- **Pros**: One global instead of many; modules can be swapped at runtime.
- **Cons**: Dependencies are hidden inside method bodies rather than declared in `setup`; lookups by string fail at run time, not parse time; tests must populate a global.
- **Rejection Reason**: It keeps the hidden-dependency problem while looking like DI. The owner chose zero autoloads.

### Alternative 3 (game time): Engine pause (`SceneTree.paused` with `process_mode`)
- **Description**: Pause the tree for game-time stops and mark the phone, HUD, menus and fades `PROCESS_MODE_ALWAYS`.
- **Pros**: Less code in each timer.
- **Cons**: Also stops physics and anything not flagged; three different stop reasons and a per-player co-op case do not fit one global flag; every presentation node needs a flag to keep working.
- **Rejection Reason**: Owner chose `Session.game_dt`; the engine pause cannot express per-player stops.

## Consequences

### Positive
- Every module is testable with fakes passed to `setup`; fixed-seed tests are repeatable per stream.
- One rule stops all game time, for three owners, without touching the engine pause.
- Co-op at Alpha adds a transport behind `request` and remote slots in `players()`; systems keep their calls.
- Boot, subscription and tick order are one list in one place.

### Negative
- `Main` grows a long build function, and every new module edits it.
- Each module's `setup` signature lists its dependencies, which is verbose.
- The asynchronous-command discipline must be followed in solo, where breaking it goes unnoticed without the defer setting.
- Scene objects need a `bind` pass instead of reaching for what they need.

## Risks
- **Code assumes a synchronous `request` in solo and breaks in co-op.** *Mitigation:* `session_defer_commands` on in the test suite's integration tests and in one playtest per milestone.
- **A timer uses raw `delta`.** *Mitigation:* the control manifest forbids it; a grep check in `/code-review` for `delta` advancing state in modules on the game-time list.
- **`RandomNumberGenerator.state` does not resume a sequence exactly on 4.7.2** (verification item 1). *Mitigation:* none needed in the expected case: `state` is the documented mechanism. A draw counter is not a fallback, because bounded draws such as `randi_range` may use rejection sampling and advance the state more than once. If the item fails, this ADR is revised before any save story.
- **64-bit seeds or states lose precision in a save.** *Mitigation:* the exact round-trip rule above, and a save round-trip test with values above 2^53 and below 0.
- **Teardown order on quit** (verification item 2). *Mitigation:* `auto_accept_quit = false` and `Main.shutdown()` on the close request, not `_exit_tree`.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| settings-input.md | Rule 17: solo Settings pause stops everything on game time; never in co-op (TR-settings-input-006) | `&"settings"` stop placed only when `is_solo()`; every game-time timer reads `game_dt` |
| day-night-sleep.md | Rules 1–2: one clock, advancing only in Gameplay/Phone and unpaused; stopped in solo transitions and the overnight (TR-day-night-sleep-001) | The clock ticks on `game_dt(delta, WORLD)`; `&"settings"`, `&"transition"`, `&"overnight"` stops |
| scene-flow-loading.md | Rule 7: in solo, game time stops for the whole transition | `&"transition"` stop placed for Cover → Reveal |
| fish-database-spawn-tables.md | Random source injected; same seed and requests give the same results, AC-28 (TR-fish-database-spawn-tables-003) | `roll(request, rng)` takes `Session.rng(&"catch")`; tests pass a seeded generator |
| fish-database-spawn-tables.md | The host rolls every catch (TR-fish-database-spawn-tables-004) | `catch` is a host stream; the roll runs in the host's handler behind `request` |
| bite-timing.md | Rule 2, Formulas 1–2: wait drawn from its own wait dice (TR-bite-timing-001) | Separate `&"wait"` stream with its own derived seed |
| bite-timing.md | Rule 7, edge cases, AC-27: catch request from a separate catch-dice stream; simultaneous bites in player order (TR-bite-timing-002) | `&"catch"` stream; player order = ascending `int` slot |
| shade-sweet-spots.md | Rule 10: same shade for every peer; the host's `in_shade` counts (TR-shade-sweet-spots-004) | Shade is shared state answered by the host; queries for rolls run in the host's handler |
| economy.md | Rule 15: the host runs every transaction (TR-economy-004) | Every transaction is a `GameCommand` handled by Economy on the host |
| interaction.md | Rule 15: `query`/`use` routed to the object's owner; shared objects answered by the host (TR-interaction-002) | `use` on a shared object becomes a `GameCommand`; `query` stays a local read |
| deliveries-drop-box.md | One Drop Box world section keyed by player, run by the host (TR-deliveries-drop-box-001) | Drop, take back, order and cancel are commands; the section is keyed by `int` slot |

## Performance Implications
- **CPU**: One `game_dt` call per ticking module per frame (a set lookup); one dictionary per command. Negligible against 16.67 ms.
- **Memory**: A few `RandomNumberGenerator` objects and a small stop set.
- **Load Time**: Building ~25 modules in `_ready`; content loading (step 4) dominates and is ADR-0004's.
- **Network**: None at MVP. At Alpha, commands are the unit sent to the host (ADR-0015).

## Migration Plan
No game code exists (`src/` holds only its CLAUDE.md), so there is nothing to migrate. The prototypes (`prototypes/`) are throwaway and are not ported.

## Validation Criteria
- Unit tests (`tests/unit/session/`): `game_dt` returns 0 while any stop applies and `delta` otherwise, per reason and per player; fixed stream seeds give the same draws every run; drawing from `wait` never changes the `catch` sequence; a registered command's handler runs exactly once per `request` in solo; with `defer_commands` it runs on the next frame; `rng` state saved and restored resumes the same sequence (verification item 1), including through a string round trip with values above 2^53 and below 0; the FNV-1a hash matches a published vector. Tests that construct `Session` (a `Node`) free it, or gdUnit4 exits 101 for orphan nodes (`current-best-practices.md`).
- Integration test: `Main` builds every MVP module in the §6 order and the Event Hub's subscriber order matches it; `Main.shutdown()` calls each `teardown()` once, in reverse build order.
- Scans: `project.godot` has no `[autoload]` section; no module script contains `get_node("/root`, `get_first_node_in_group` or a global `randf`/`randi` call.

## Related
- `docs/architecture/architecture.md`: Module Ownership (Session & Composition), Data Flow §1 and §6, API Boundaries
- ADR-0001 Rendering Pipeline (Accepted 2026-12-15): `RetroFrame` is built at step 7
- ADR-0003 (Event Hub), ADR-0004 (content data), ADR-0005 (input and settings file): Accepted 2026-12-15
- To write: ADR-0007 (scene structure), ADR-0008 (save sections), ADR-0015 (net transport)
- Owner decisions: `production/decisions/2026-11-30-technical-setup-owner-decisions.md` (D1, D2); the 2026-12-02 architecture decisions in `architecture.md` Document Status
- GDDs: settings-input.md, day-night-sleep.md, scene-flow-loading.md, fish-database-spawn-tables.md, bite-timing.md, shade-sweet-spots.md, economy.md, interaction.md, deliveries-drop-box.md
