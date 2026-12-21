# ADR-0003: Event Hub and Interface Contracts

## Status
Accepted

## Date
2026-12-14

## Last Verified
2026-12-14

## Decision Makers
The owner (three choices on 2026-12-14: the midnight drift-off ends a line when the overnight starts; every Event Hub signal is past tense and the GDDs are renamed to match; dispatch relies on Godot's connection order, proven by a test in the first Event Hub story), on top of the owner decision of 2026-12-02 (a typed Event Hub for announcements plus direct calls for queries and commands). Drafted with `/architecture-decision`.

Amended 2026-12-16 on the acceptance of ADR-0009 to ADR-0015 (owner, as written); additions only, no decision reversed. The accepting ADR is the source for each. Folded into Key Interfaces 2026-12-16 (architecture review of ADR-0009–0015, finding C2), each line marked with its source:

Amended 2026-12-16 by story EH-002 (owner): `CatchResult` gains `rarity_index` and `pond`, which the pre-alpha already carried and Economy, Fishing Log and Inventory read. Both are plain values or ids, so Decision 3 holds. `from_dict` refuses a missing field and ignores an unknown one. Additions only.

Amended 2026-12-16 by story EH-003 (owner): the signal table gains `focus_changed` (Interaction), `stash_changed` (Inventory & Storage) and `message_posted` (any module, for the HUD message line). The pre-alpha already emitted all three. `message_posted` carries free English text, so localization is owed. Additions only.

Amended 2026-12-21 (owner request "make Get out refused while a line is out"): the signal table gains `prompt_refused` and `use_refused` (Interaction), which Interaction rules 5 and 11 name: the dimmed "Get out" while a paddle hold is up, and the press on it that sends no `use`. Additions only.
- ADR-0014: the Scene Flow signal block gains `transition_phase_changed`; the registration list gains the HUD's `register_quip_player`.

## Summary
Catch n' Burn's ~25 modules need one agreed way to tell each other things: which facts are announced to many listeners, which are direct calls to one owner, what each announcement carries and in what order listeners hear it. This ADR makes the Event Hub one `Node` of typed, past-tense Godot signals with plain-value payloads, subscribed at build time in ADR-0002's build order and dispatched synchronously, and fixes the rule that a module calls only modules built before it, so everything said "up" or "forward" goes as an event or through a registered callable. It also names the signals the GDDs left unnamed (the midnight warnings, the overnight start, the wake) and ends a line in the water when the overnight starts.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (stable, official), GDScript |
| **Domain** | Core / Scripting |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH for the engine version (post-cutoff, `VERSION.md`); the APIs used (`signal`, `Signal.connect`/`emit`, `Callable`, `RefCounted`) are unchanged since 4.0 (LOW) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`. No module file covers signals or core scripting |
| **Post-Cutoff APIs Used** | None. The `announce_*` wrappers return `void`, so the 4.7 typed-return rule for overrides (ADR-0002) does not touch them; tests use the real hub, not a fake |
| **Verification Required** | (1) `emit` calls every connected `Callable` synchronously, before `emit` returns, for connections made without `CONNECT_DEFERRED` (NOT SOURCEABLE locally). (2) Connections are called in the order they were made: observed engine behaviour, not a documented guarantee (NOT SOURCEABLE locally; architecture.md QQ-01). (3) An `emit` from inside a listener runs its own listeners to completion before the outer dispatch continues (depth-first) (NOT SOURCEABLE locally). (4) Typed signal parameters (`signal x(player: int)`) are not enforced at `emit` time; a wrong type fails at the typed listener's call instead, so the hub's typed `announce_*` wrappers are what type-check emitters (NOT SOURCEABLE locally: whether the 4.5–4.7 analyzer checks `emit` is not covered by `breaking-changes.md`, so the test checks both outcomes). (5) A listener whose argument count does not match its signal is not refused at `connect`; it errors at `emit`, and dispatch goes on to the other listeners (NOT SOURCEABLE locally; `Callable.get_argument_count()` is not in the reference and is unverified). Items 1–5 are proven by `tests/unit/event_hub/` in the first Event Hub story, before any story that subscribes to `fish_landed` |
| **Verification Result** | 2026-12-16, story EH-001, Godot 4.7.2.stable on macOS (`tests/unit/event_hub/event_hub_dispatch_test.gd`, 9 tests). (1) VERIFIED: listeners run synchronously, before `emit` returns. (2) VERIFIED: in connection order, both orders tested. (3) VERIFIED: a nested `emit` runs depth-first. (4) VERIFIED, with one addition: typed signal parameters are not checked at `emit`; a String sent to an `int` listener errors for that listener only and the others still run, but a **float sent to an `int` listener is silently truncated** (2.7 arrives as 2) with no error. A typed `announce_*` wrapper refuses a String (a runtime error at the call, nothing emitted; a String literal is a parse error) and converts a float to `int` before the emit, so the wrappers are the type boundary and emitters must never `emit` hub signals directly (control manifest). (5) VERIFIED: an arity mismatch is not refused at `connect`; it errors at `emit` and dispatch reaches the other listeners. `Callable.get_argument_count()` reports the bound method's count, minus bound arguments, so story EH-005's arity check can use it. gdUnit4's `auto_free()` and `assert_error(...).is_runtime_error` work on 6.2.3; `monitor_signals` / `assert_signal` remain unchecked |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 (Game Composition, Session and Game Time; Accepted 2026-12-15): the build order is the subscriber order, players are `int` slots, payloads must survive the `request` seam |
| **Enables** | ADR-0004 (content data: `CatchResult` carries content ids), ADR-0005 (input: Settings & Input's three machine-local events), ADR-0007 (scene structure: interactable objects register with their owners), ADR-0015 (net transport: plain-value payloads can be replicated) |
| **Blocks** | Every Core and Feature story that emits or listens to an event. No epics or stories exist yet |
| **Ordering Note** | Must not be Accepted before ADR-0002. This ADR swaps Hunger ahead of Chill in ADR-0002's build order (see Decision 2); that edit to ADR-0002 and architecture.md §6 lands in the same changeset |

## Context

### Problem Statement
The 12 loop GDDs name about 70 announcements and calls between systems, but they disagree on which are events and which are calls (architecture.md lists `bite_started` and `catch_ended` as Bite Timing events; Bite Timing and Casting describe them as calls), about a dozen names break the project's past-tense signal rule, several per-player events carry no player, and five carried review warnings are about missing or unrouted signals: C5-01 (no warning, overnight or wake signal), C2-03 (Chill not told of a blackout wake), C5-02 and C5-03 (the HUD's catch rows), S-10 (when the midnight drift-off ends a line) and C3-08 (the payout route). Without one contract, Foundation modules would reach up to Feature modules, two same-layer modules would hold references to each other, and listener order would differ between runs and tests.

### Constraints
- ADR-0002: zero autoloads, everything injected through `setup()` in one build order; players are `int` slots; game logic is ticked by `Main`.
- architecture.md rule 3, "announce up, call down": a module never calls up or names an upper-layer type.
- `project.yaml` `naming.signals: past_tense`.
- Co-op at Alpha: anything announced may later cross the network.
- One developer: the rule must be checkable by reading a module's `setup` signature.

### Requirements
- Synchronous, ordered delivery inside the emitting call (Reel-in Needle rule 9: the landing is announced before the catch ends; HUD rule 11: the banner collects the frame's follow-on events).
- Every per-player event carries the `int` slot first.
- No reference cycles between modules.
- Negligible per-frame cost.

## Decision

**1. One Event Hub of typed signals.** `EventHub` is a `Node` built second by `Main` (ADR-0002) and injected into every module that emits or listens. It declares one typed `signal` per announcement (the table in Key Interfaces) and nothing else: no game state, no logic, no queue (its only state is a debug-only re-entrancy set, see Risks). Emitters call the hub's typed wrapper `announce_<signal>(...)`, which only calls `<signal>.emit(...)`. The wrapper lets the analyzer check an emitter's argument types when the emitter holds a typed `EventHub` reference (verification item 4); it does not catch a `String` passed where a `StringName` is declared (implicit conversion), so closed-list reasons are also asserted in debug builds. Listeners connect directly to the hub's signals.

**2. Calls go only to modules built earlier; everything else is an event or a registration.** A module may call a query or command only on a module passed to its `setup`, and `Main` passes only modules already built. Therefore:
- A **direct call** is used for a query (side-effect free: `is_water`, `can_fish`, `tier_for`, `catch_in_progress`) or a command (`take_mg`, `wake_in_bed`, `catch_resolved`) to a module **earlier** in the build order. It has exactly one receiver.
- A command that changes **shared** state (ADR-0002 Decision 4: catch and wait rolls, Economy transactions, the Drop Box, shared interactables, shade) is never called directly by the module that wants the change. That module sends a `GameCommand` through `Session.request`; the owner's host-side handler makes the change, and any direct call it needs (Economy's `add_cash`, `order_strain`) is made only inside a host-side handler. Of the commands above, `take_mg`, `wake_in_bed` and `catch_resolved` change per-player state and stay direct calls. (If Inventory & Storage Open Question 12 is adopted at Alpha, the host applies `take_mg` to every player's containers and it becomes a `GameCommand` like `add_cash`; ADR-0015.)
- An **event** is used for an announcement with zero or more listeners, and for anything a module must tell a module built **after** it. The emitter never knows who listens.
- A **registration** (a `Callable` handed to an earlier module at build time) is used when an earlier, lower module must *ask* a later one something or have it act at a set point: overnight steps (Day, Night & Sleep), save sections (Save/Load), `catch_in_progress` reporters (Bite Timing and Casting register with Day, Night & Sleep), the wake placement (Player Controller registers its `place` with Day, Night & Sleep), transition owners (Scene Flow), interactable objects (ADR-0007).
- Two modules never hold references to each other.

This fixes the catch chain as follows. Casting → Bite Timing: events `line_landed`, `line_lost`, `line_reeled_in` (Bite Timing listens). Bite Timing → Casting: calls `bite_started(player)`, `catch_ended(player)`. Bite Timing → Reel-in Needle: events `fish_hooked`, `catch_cancelled` (the Needle listens). Reel-in Needle → Bite Timing: call `catch_resolved(player, outcome)`. Bite Timing → Chill: call `yak_bonus_spent(player)`.

One existing call runs against the order: Chill asks Hunger `can_smoke` but was built before it. **Hunger is moved ahead of Chill** in the build order (ADR-0002 diagram step 11, architecture.md §6). Hunger calls nothing on Chill; it hears `smoked` as an event. No other GDD call runs against the order.

**3. Payloads are plain values.** A signal's parameters are `int`, `float`, `bool`, `StringName`, `String`, `Vector3`, or `CatchResult`. Never a `Node`, a `Resource` that is not content, a `Callable` or a live module object, so any event can be replicated at Alpha (ADR-0015) and recorded in tests. `CatchResult` is a `RefCounted` of plain values produced by Fish DB's `roll`; it crosses the wire through `to_dict()` / `from_dict()` (plain values), never as an Object (Godot's RPCs do not encode Objects by default, and the opt-in is unsafe). Listeners treat it as read-only; that is a convention, not enforced. The wrappers assert a `CatchResult` argument is not `null`. Reasons and outcomes are `StringName` from a closed list per signal (in the table); an emitter never sends a value outside it, and a debug build asserts it (`assert` is stripped from release builds, which is intended). Reasons are written as `&"..."` literals and compared against `Array[StringName]` lists.

**4. Dispatch is synchronous and in build order.** Every module connects its listeners in `setup()`, never later, and never with `CONNECT_DEFERRED` or `CONNECT_ONE_SHOT`. Because `Main` calls `setup` in build order, every signal's listeners run in build order. Owner choice: the hub relies on Godot's own connection-order dispatch, and the first Event Hub story proves verification items 1–3 on 4.7.2. If item 1 or 2 fails, this ADR is revised to an ordered list in the hub before any listener story.

A listener must not depend on another listener of the same signal having run. Where a later step needs an earlier listener's result, the earlier listener announces its own follow-on event (as the Fishing Log and Inventory do after `fish_landed`). The HUD and Audio buffer the events of a frame and act on them in their own `_process`, so they are order-independent by construction (HUD rule 11). Ordering obligations sit on **emitters**, and are listed in the table: Reel-in Needle emits `fish_landed` before it calls `catch_resolved`; Chill emits `sobered` before `bonus_lapsed(player, &"sober")`; Day, Night & Sleep emits `overnight_started` before it starts the overnight transition.

A listener may emit other events (dispatch is depth-first, verification item 3) and may call commands on earlier modules. It must never connect or disconnect during dispatch, and must never cause the signal it is handling to be emitted again.

An event emitted during the build reaches only modules built earlier. A module therefore pulls the initial state it needs by query in `setup()` and never learns it from a build-time event.

**5. Past-tense names, GDDs renamed.** Every signal is named in the past tense (`project.yaml` `naming.signals`). The GDD names that break the rule are renamed here and in the GDDs (wording only; the GDDs stay Approved):

| GDD name | Signal |
|---|---|
| `fish_on(player)` | `fish_bit(player)` |
| `catch_over(player, outcome)` | `catch_finished(player, outcome)` |
| `line_in_shade(player, bool)` | `line_shade_checked(player, in_shade)` |
| `needle_stop(player, result, pulls, pulls_needed)` | `needle_stopped(...)` |
| `personal_best(entry, …)` | `personal_best_set(player, entry, …)` |
| `blackout(player)` | `blacked_out(player)` |
| `bonus_not_ready(player)` | `bonus_withheld(player)` |
| "`strain_next` changes" | `kind_chosen(player, strain, form)` |

Direct calls keep their verb names (`bite_started`, `catch_ended`, `catch_resolved`, `yak_bonus_spent`): the rule is for signals.

**6. Every per-player event carries the slot first.** The Fishing Log's events gain `player` as their first parameter (its GDD lists `entry_logged(entry, weight_lb, is_trophy)` and similar). World events (`phase_changed`, `day_started`, `overnight_started`) carry no player. Settings & Input's three events (`input_context_changed`, `active_device_changed`, `setting_changed`) carry none either: they are machine-local, about the local player only, and never replicated.

**7. The night's signals (closes C5-01, C2-03).** Day, Night & Sleep emits `warning_raised(player, which)` with `which` ∈ {`&"getting_late"`, `&"last_call"`}, once per player per warning, never to a player in bed (its rule 4); `overnight_started(reason)` with `reason` ∈ {`&"bed"`, `&"midnight"`}, on the frame the handover begins, before the transition's Cover and before input is read (its rule 8); and `woke_in_bed(player, reason)` with `reason` ∈ {`&"overnight"`, `&"blackout"`}, after the wake's `place`, the last act of the Hold (its rule 9). Chill's blackout reset (its rule 13) listens to `woke_in_bed(player, &"blackout")`; its night reset stays on `day_started`. Audio's sleep cue is `overnight_started`, its wake cue `woke_in_bed`.

**8. The drift-off ends the line when the overnight starts (closes S-10).** Casting & Tangle listens to `overnight_started`. For every player whose line is not Idle it cancels the line exactly as its rule 12 does for leaving the kayak: a charge raises `charge_cancelled`; a thrown line raises `line_lost(player, &"left_kayak")`. Bite Timing (its rules 10 and 12) ends a wait silently (a wait is not a catch: no `catch_finished`) and ends a Biting or Hooked catch as `catch_finished(player, &"line_lost")`, emitting `catch_cancelled` for the Needle only when the catch was Hooked. Bite Timing and Casting then report `catch_in_progress` false for every player. No line, wait or catch survives into overnight steps 1–4, the wake-up save or a co-op Hold. At midnight this follows the grace: `overnight_started(&"midnight")` is emitted only when no catch is in progress or the grace has run out (Day, Night & Sleep rule 6), so it cuts only a catch the grace could not wait for. A bed overnight finds every line already Idle (the player left the kayak to reach the bed). The blackout `place` keeps ending a line through Casting rule 12 as now.

**9. The HUD's catch rows (closes C5-02, C5-03).** The HUD closes the needle gauge on `catch_finished(player, outcome)` for every outcome, not on `catch_cancelled`, which only the Needle listens to. The HUD reads `catch_in_progress(player)` from Bite Timing and from Casting as a query (it is Presentation, built last, and queries are side-effect free); both GDDs' HUD rows add it.

**10. The payout goes through Deliveries (closes C3-08).** Overnight step 2 is a handler Deliveries registers with Day, Night & Sleep. It calls Economy's `price_box` (a query; Economy is earlier in the build order), keeps the payout in the box and announces nothing until the player collects. Overnight steps run on the host. The collect is a `GameCommand` that Deliveries handles; only that host-side handler calls Economy's `add_cash`, which announces `cash_changed`. Economy and Day, Night & Sleep exchange nothing directly about the payout; their GDD rows are corrected.

### Architecture Diagram

```
build order (ADR-0002) = setup order = connect order = dispatch order per signal

 earlier ◄──────── direct calls (queries, commands) ───────── later
 earlier ────────► events (EventHub)  ───────────────────────► any listener
 earlier ◄──────── registrations (Callables handed over at build time)

 the catch, per player:
 Casting ──event line_landed──► Bite Timing ──call bite_started──► Casting
                                  │ event fish_bit, line_shade_checked ──► HUD, Audio
                                  │ event fish_hooked(result) ──► Reel-in Needle
 Reel-in Needle ──event needle_stopped──► HUD, Audio
 Reel-in Needle ──event fish_landed(result)──► Inventory, Fishing Log, HUD, Audio
                ──call catch_resolved(landed)──► Bite Timing ──call catch_ended──► Casting
                                                  ──event catch_finished(landed)──► HUD, Audio
 the night:
 Day, Night & Sleep ──event overnight_started──► Casting (cancel lines) ─► line_lost ─► Bite Timing
                    ──transition(overnight) … steps 1–4 (registered handlers) … wake place
                    ──event woke_in_bed──► Chill (blackout reset), Hunger, HUD, Audio
```

### Key Interfaces

```gdscript
## Event Hub (Foundation). Built second by Main. Typed announcements only: no state, no logic.
class_name EventHub extends Node
# Each signal has a wrapper `func announce_<name>(<same typed params>) -> void` that only emits.
func setup() -> void   # nothing at MVP; Main calls it at build step 2 so every module is built the same way (added 2026-12-16, story EH-006)

# Day, Night & Sleep
signal phase_changed(phase: StringName)                         # &"dawn", &"day", &"dusk", &"night"
signal day_started(day_number: int)                              # overnight step 4
signal warning_raised(player: int, which: StringName)           # &"getting_late", &"last_call"
signal overnight_started(reason: StringName)                    # &"bed", &"midnight"; before the transition
signal woke_in_bed(player: int, reason: StringName)             # &"overnight", &"blackout"; after place
# Scene Flow & Loading
signal load_started(kind: StringName)
signal load_finished(kind: StringName, ok: bool)
signal transition_finished(player: int, kind: StringName, ok: bool)
signal transition_phase_changed(player: int, kind: StringName, phase: StringName)   # &"cutscene", &"fade_out", &"hold", &"reveal", &"idle"; raised by Scene Flow as each phase starts, a forced cancel's fade included; Audio's cover audio (added by ADR-0014 point 8)
signal area_ready(area_id: StringName)                          # after bind, add_child and the area check; before placement (added by ADR-0007)
# Player Controller
signal player_state_changed(player: int, state: StringName)     # &"on_foot", &"kayak", &"boarding", &"disembarking", &"capsized", &"in_bed"
signal capsized(player: int)
# Interaction
signal focus_changed(player: int, verb: String, label: String)   # the prompt's verb and target label, &"" verb when nothing is in focus; listener: HUD (added 2026-12-16, story EH-003: pre-alpha signal, owner decision)
signal prompt_refused(player: int, refused: bool, text: String)   # after focus_changed when the prompt turns Refused (dimmed; the owner's text, or "" for the verb) or back; listener: HUD (added 2026-12-21, Interaction rule 5 / AC-25)
signal use_refused(player: int)                                   # a press on a dimmed prompt sends no use (Interaction rule 11); listener: Audio (added 2026-12-21)
# Inventory & Storage
signal catch_kept(player: int, caught: CatchResult)
signal catch_let_go(player: int, caught: CatchResult, reason: StringName)   # &"stringer_full", &"bumped"
signal stash_changed(player: int)                               # the stringer, cooler or stash contents changed; listeners re-read Inventory (added 2026-12-16, story EH-003: pre-alpha signal, owner decision)
# Fishing Log & Unc
signal entry_logged(player: int, entry: StringName, weight_lb: float, is_trophy: bool)
signal personal_best_set(player: int, entry: StringName, weight_lb: float, is_trophy: bool, previous_best_lb: float)
signal trophy_landed(player: int, entry: StringName, weight_lb: float)
signal rarity_completed(player: int, pond: StringName, rarity: StringName)
signal pond_completed(player: int, pond: StringName)
signal area_completed(player: int, area: StringName)
signal log_completed(player: int, total: int)
signal title_raised(player: int, step: int)
signal story_unlocked(player: int, story: StringName)
# Strains & Unlock Chain
signal strain_unlocked(player: int, strain: StringName)
# Economy (cents are int)
signal cash_changed(player: int, cash: int, delta: int, reason: StringName)
signal fish_sold(player: int, entry: StringName)
# Deliveries & Drop Box
signal item_received(player: int, item: StringName)
# Chill Meter & Smoking
signal smoked(player: int, strain: StringName, chill_gain: float, mg_taken: int)
signal smoke_refused(player: int, reason: StringName)          # &"yak_locked", &"no_weed", &"no_item", &"munchies"
signal kind_chosen(player: int, strain: StringName, form: StringName)
signal yak_locked(player: int)
signal yak_ended(player: int)
signal sobered(player: int)                                     # before bonus_lapsed(&"sober")
signal bonus_raised(player: int)
signal bonus_withheld(player: int)
signal bonus_lapsed(player: int, reason: StringName)           # &"tier", &"sober", &"left_pond"
# Hunger, Munchies & Drunk
signal munchies_started(player: int)
signal munchies_maxed(player: int)
signal munchies_cleared(player: int)
signal ate(player: int, food: StringName, munchies_before: float, munchies_after: float)
signal eat_refused(player: int, reason: StringName)            # &"no_food", &"stuffed"
signal drank(player: int, drunk: float)
signal blacked_out(player: int)
# Casting & Tangle
signal cast_refused(player: int, reason: StringName)           # Casting's closed list
signal charge_cancelled(player: int)
signal line_landed(player: int, point: Vector3)
signal line_reeled_in(player: int)
signal line_lost(player: int, reason: StringName)              # &"left_kayak" and Casting's other reasons
signal line_tangled(player: int)
signal tangle_freed(player: int)
# Bite Timing
signal line_shade_checked(player: int, in_shade: bool)
signal fish_bit(player: int)                                     # FISH ON
signal fish_hooked(player: int, result: CatchResult)            # listener: Reel-in Needle
signal catch_cancelled(player: int)                             # listener: Reel-in Needle
signal catch_finished(player: int, outcome: StringName)        # &"landed", &"lost", &"hook_missed", &"line_lost"
# Reel-in Needle (emits fish_landed before calling Bite Timing's catch_resolved)
signal needle_stopped(player: int, result: StringName, pulls: int, pulls_needed: int)
signal fish_escaped(player: int)
signal fish_landed(player: int, result: CatchResult)
# Any module: the HUD message line
signal message_posted(player: int, text: String)                # one line of player-facing text; free English for now, localization owed (added 2026-12-16, story EH-003: pre-alpha signal, owner decision)
# Settings & Input (ADR-0005). Machine-local: no player parameter (ADR-0005 point 10), never replicated (ADR-0015 skips them)
signal input_context_changed(context: StringName)               # ADR-0005 point 4's seven contexts
signal active_device_changed(family: StringName)                # &"keyboard_mouse", &"gamepad"
signal setting_changed(setting: StringName)                     # a Settings value was applied; listeners re-read SettingsInput.value(setting)

## Catch result (Fish DB). Plain values, read-only once rolled. ADR-0004 may add fields, never remove.
class_name CatchResult extends RefCounted
var is_junk: bool
var entry: StringName          # stable id of the fish or junk item
var rarity: StringName
var rarity_index: int          # 0 Common .. 4 Legendary, 5 Lost Legend; junk 0 (added 2026-12-16, story EH-002: Economy prices, Fishing Log completion, Inventory keep rank)
var pond: StringName           # pond id the catch came from; &"" for junk (added 2026-12-16, story EH-002)
var weight_lb: float
var weight_fraction: float     # 0..1 up the entry's range
var is_trophy: bool
var is_lost_legend: bool
var flag_spent: StringName     # &"none", &"yak_bonus", &"lost_legend"
func to_dict() -> Dictionary    # plain values, for the network (ADR-0015) and the save
static func from_dict(d: Dictionary) -> CatchResult   # missing field, wrong type or unknown flag: push_error, null; unknown extra key ignored (EH-002)

## Registrations named by this ADR (on Day, Night & Sleep; built before the modules that register)
func register_catch_reporter(reporter: Callable) -> void   # (player: int) -> bool; Bite Timing, Casting
func register_wake_placer(placer: Callable) -> void        # (player: int, point: Transform3D) -> void; Player Controller
func register_bed_handlers(lie_down: Callable, get_up: Callable) -> void   # (player: int, bed: StringName) / (player: int); Player Controller (added by ADR-0006)
func register_transitions(request: Callable, current_area: Callable) -> void # Scene Flow; also on Save/Load (added by ADR-0007)

## Registration on Interaction (added by ADR-0007)
func register_owner(owner_kind: StringName, query: Callable, use: Callable) -> void   # interactable owners built after Interaction

## Registration on HUD (added by ADR-0014 point 9)
func register_quip_player(play: Callable) -> void   # (player: int, line_id: StringName) -> void; Audio, built after HUD within step 12
```

### Implementation Guidelines
- A module must call queries and commands only on modules passed to its `setup`; `Main` must pass only modules built before it. Two modules must never hold references to each other.
- A change to shared state (ADR-0002 Decision 4) must go through `Session.request`; a direct call that changes shared state (for example `add_cash`) must only be made inside a host-side command or overnight-step handler.
- Anything a module tells a module built after it, or announces to more than one listener, must be an Event Hub signal.
- Emitters must use the hub's `announce_*` wrapper, never `emit` on the hub's signal directly.
- Listeners must connect in `setup()` only, with default flags; never `CONNECT_DEFERRED` or `CONNECT_ONE_SHOT`, never connect or disconnect during dispatch. `setup()` runs once (asserted), so a listener is never connected twice; no `is_connected` checks.
- Listeners must be bound methods of the module, never lambdas: a bound method is disconnected when its object is freed, a lambda without an owner is not.
- A module must pull its initial state by query in `setup()`, never from an event emitted during the build.
- `CatchResult` must cross the network only through `to_dict()` / `from_dict()`, never as an Object.
- A listener must never depend on another listener of the same signal having run. An emitter's ordering obligation must be written beside its signal in this ADR.
- Signal parameters must be plain values or `CatchResult`; never a node, live module object or `Callable`. Listeners must never modify a `CatchResult`.
- Every per-player signal must take `player: int` as its first parameter. Settings & Input's machine-local signals are the only exception and must never be replicated.
- Every signal name must be past tense. Reasons and outcomes must be `StringName` from the closed list beside the signal.
- Adding a signal, a parameter or a reason value is an edit to this ADR's table first.
- The HUD and Audio must buffer a frame's events and act on them in their own `_process`.
- A test must free any `EventHub` it constructs (it is a `Node`; gdUnit4 exits 101 on orphans, `current-best-practices.md`). Order and depth tests record into a shared `Array` (lambdas capture locals by value, `current-best-practices.md`).

## Alternatives Considered

### Alternative 1: Signals on each module, connected by Main
- **Description**: Each module declares its own signals; `Main` connects emitters to listeners in its build function.
- **Pros**: No central list; signals live beside the code that raises them; Godot's most idiomatic shape.
- **Cons**: A listener needs a reference to every emitter it hears, which re-creates the references-to-later-modules problem (the HUD would hold 12 modules); `Main`'s build function becomes a wiring table of ~70 connects; order depends on where in `Main` each connect sits.
- **Rejection Reason**: Contradicts the owner's 2026-12-02 choice of a typed hub, and makes "never call or reference a later module" unenforceable.

### Alternative 2: A message bus keyed by strings
- **Description**: `bus.publish(&"fish_landed", {player = 0, result = r})`; listeners subscribe by name.
- **Pros**: Adding a message needs no hub edit; payloads are trivially serialisable.
- **Cons**: No parse-time check of names or payload types; typos fail silently at run time; payload shape lives only in prose.
- **Rejection Reason**: Gives up the static typing the project requires for no gain the typed hub lacks.

### Alternative 3 (dispatch): The hub keeps its own ordered listener lists
- **Description**: `subscribe(signal_name, priority, callable)`; the hub calls listeners itself.
- **Pros**: Order does not depend on an engine guarantee.
- **Cons**: More code than typed signals, loses typed parameters and the editor's signal tooling.
- **Rejection Reason**: Owner chose Godot's connection order, proven by test; this remains the fallback if verification items 1–2 fail.

### Alternative 4 (S-10): End the line only when the wake places the player
- **Description**: Keep the line until Player Controller's `place` at overnight step 5.
- **Pros**: One trigger (rule 12) for every case.
- **Cons**: A line and `catch_in_progress` survive overnight steps 1–4 and the wake-up save; once step 4 resets the clock, Bite Timing's midnight freeze no longer holds and a co-op Hold could reach FISH ON on a black screen (cross-review S-10).
- **Rejection Reason**: Owner chose the overnight start.

## Consequences

### Positive
- One table answers "who tells whom what, carrying what": the HUD, Audio and tests read it instead of 12 GDDs.
- No reference cycles: every module's dependencies are visible in its `setup` signature and point backwards.
- Listener order is the same in every run and test, and no listener relies on it.
- Five carried review warnings close (C5-01, C2-03, C5-02, C5-03, S-10) and C3-08's route is fixed.
- Plain-value payloads are ready for co-op replication.

### Negative
- The hub file lists every signal and its wrapper (~70 pairs), and every new announcement edits it and this ADR.
- The rename edits eight GDDs and changes names designers already know.
- Bite Timing → Reel-in Needle is an event, though it has one listener, because the Needle is built later.
- Hunger and Chill swap build places, editing ADR-0002 and architecture.md §6.

## Risks
- **Godot 4.7.2 does not dispatch in connection order, or not synchronously** (items 1–2). *Mitigation:* the first Event Hub story proves both before any listener story; if either fails, the hub switches to Alternative 3 behind the same `announce_*` wrappers, so emitters do not change.
- **A listener quietly depends on another's side effect.** *Mitigation:* the rule above; the integration test for `fish_landed` runs its listeners with the subscription order reversed and expects the same HUD banner.
- **A synchronous chain re-enters the emitter** (a listener's command causes the original signal again). *Mitigation:* the never-re-emit rule; a debug-build guard in each `announce_*` asserting it is not already dispatching that signal.
- **Typed signal parameters are not checked at emit** (item 4). *Mitigation:* the typed `announce_*` wrappers, with typed `EventHub` references in every emitter.
- **A listener with the wrong argument count** fails only at emit (item 5). *Mitigation:* a test compares every hub connection's argument count with `get_signal_list()`.
- **An event emitted during the build is missed** by modules built later. *Mitigation:* the pull-by-query rule above.
- **gdUnit4's `monitor_signals` / `assert_signal` and `auto_free()`** are NOT SOURCEABLE locally. *Mitigation:* the first Event Hub story's tests record into arrays and free the hub by hand until those helpers are checked.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| reel-in-needle.md | Rule 9: the landing is announced before the catch ends; `fish_landed(player, catch_result)` (TR-reel-in-needle-002/003) | Synchronous dispatch; emitter obligation: `fish_landed` before `catch_resolved` |
| hud-catch-banner.md | Rule 11: one banner collecting the frame's follow-on events; rule 15 midnight lines (TR-hud-catch-banner-002) | Synchronous ordered events; HUD buffers per frame; `catch_in_progress` query; gauge closes on `catch_finished` (C5-02, C5-03) |
| day-night-sleep.md | Rules 3, 4, 8, 9: phase, warnings, overnight, wake (TR-day-night-sleep-002/003/006) | `phase_changed`, `day_started`, `warning_raised`, `overnight_started`, `woke_in_bed` (C5-01); registrations for catch reporters and the wake placer |
| casting-tangle.md | Rule 12: leaving the kayak ends the line; midnight edge case (TR-casting-tangle-003) | Lines cancelled on `overnight_started` (S-10); Casting → Bite Timing by event, Bite Timing → Casting by call |
| bite-timing.md | Rules 11, 13: report a spent flag once; `catch_over` for HUD and Audio (TR-bite-timing-003) | `catch_finished`; `yak_bonus_spent` a direct call to Chill; `fish_hooked`/`catch_cancelled` events to the Needle |
| chill-meter-smoking.md | Rule 13: resets on `day_started` and on the blackout wake (TR-chill-meter-smoking-003) | `woke_in_bed(player, &"blackout")` (C2-03); Chill's events typed |
| fishing-log-unc.md | Log events and milestones (TR-fishing-log-unc-001/002) | Typed, per-player Log events; `personal_best_set` |
| economy.md | `cash_changed`, `fish_sold`; the payout (TR-economy-001/003/005) | Typed events in whole cents; payout through Deliveries (C3-08) |
| audio.md | Plays cues on every system's events (TR-audio-002) | One hub to listen to; sleep and wake cues named |
| hunger-munchies-drunk.md | Its events; the blackout wake | Typed events; `blacked_out`; build order ahead of Chill |
| inventory-storage.md | `catch_kept`, `catch_let_go(reason)` | Typed events carrying the `CatchResult` |
| strains-unlock-chain.md | `strain_unlocked(player, strain)` | Typed event |
| deliveries-drop-box.md | `item_received(player, item)`; overnight steps 2–3 | Typed event; registered step handlers; calls Economy `price_box` |
| scene-flow-loading.md | `load_started`, `load_finished`, `transition_finished` | Typed events |
| player-controller.md | Its published state; capsize | `player_state_changed`, `capsized`; wake placement by registration |

## Performance Implications
- **CPU**: A synchronous `emit` per announcement with a handful of listeners; a few dozen events per second at most. Negligible against 16.67 ms.
- **Memory**: One hub node; one `CatchResult` per catch.
- **Load Time**: ~70 connects at build. Negligible.
- **Network**: None at MVP. At Alpha the plain-value payloads are what ADR-0015 replicates.

## Migration Plan
No game code exists. The GDD renames and the four warning fixes are made in the same changeset as this ADR (wording only; every GDD stays Approved). ADR-0002's build-order diagram and architecture.md §6 swap Hunger ahead of Chill; architecture.md's API sketch and Data Flow §2 are updated to this table.

## Validation Criteria
- Unit tests (`tests/unit/event_hub/`): verification items 1–5 on 4.7.2 (synchronous, connection-ordered, depth-first nested emits; how a wrongly typed `emit` behaves; a wrong-arity listener errors without stopping the others); `CatchResult.to_dict()` → `from_dict()` round trip.
- Integration test: `Main` builds every MVP module; for `fish_landed` the recorded listener order equals the build order; with the order reversed the HUD's banner is identical.
- Integration test: `overnight_started(&"midnight")` with a line Waiting, Biting and Fighting on three fake players leaves every line Idle, every `catch_in_progress` false and `catch_finished(…, &"line_lost")` for the two catches, before overnight step 1 runs.
- Scan: no module's `setup` takes a module built after it; no `emit(` on the hub outside `event_hub.gd`; no `CONNECT_DEFERRED` or `CONNECT_ONE_SHOT` on a hub signal.

## Related
- ADR-0002 Game Composition, Session and Game Time (Accepted 2026-12-15): build order, `int` slots, the `request` seam
- architecture.md: Data Flow §2 and §4, API Boundaries, rule 3, QQ-01
- Carried warnings closed: C5-01, C2-03, C5-02, C5-03, S-10, C3-08 (`design/gdd/gdd-cross-review-2026-11-30.md`)
- ADR-0004 (content data: `CatchResult` source fields), ADR-0005 (Settings & Input's machine-local events): Accepted 2026-12-15
- To write: ADR-0007 (interactables), ADR-0015 (replication, and `take_mg` if Inventory Open Question 12 is adopted)
