# ADR-0008: Save Section Registry and State Ownership

## Status
Accepted

## Date
2026-12-16

## Last Verified
2026-12-16

## Decision Makers
The owner (two choices on 2026-12-16: per-section byte budgets inside the 20 KB player record, so the Fishing Log uses a compact shape; the Deliveries world section declares a 100 KB budget that its owner keeps, rather than a new merge rule now). Owner decision D1 (2026-11-30): at MVP the save is an in-memory stub on the real section contract. Drafted with `/architecture-decision`.

Amended 2026-12-16 after `architecture-review-2026-12-16.md` (owner approved; E1 Engine Compatibility): additions and wording, no decision reversed.

Amended 2026-12-16 on the acceptance of ADR-0009 to ADR-0015 (owner, as written); additions only, no decision reversed. The accepting ADR is the source for each:
- ADR-0012: `evict_for_join` and `set_record_seen`; `restore` clamps a missing or too-high `left_day`; at the Vertical Slice `Main` closes registration at the end of the build and Start/Repack call `new_game`/`restore`.
- ADR-0013: at the Vertical Slice `new_game`/`restore` run in Start's/Repack's Holds, and every `new_game`/`from_plain` must reset runtime state no section holds.

## Summary
Save/Load (Approved) says each stateful system owns a versioned save section, world or player scoped, with upgrade and catch-up steps, but no ADR defined the contract, how players map to records, what "plain values" means, or who owns the player-record budget that the Fishing Log already overruns (C3-06) and the unbounded Drop Box section (C3-07). This ADR builds `SaveRegistry` at MVP as an in-memory Foundation stub: each module registers one section of Callables in its `setup`, `snapshot()` / `restore()` / `new_game()` run them in build order, plain values are restricted to what survives a JSON round trip, and every section declares a byte budget that a CI fill test enforces.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (stable, official), GDScript |
| **Domain** | Core (persistence) |
| **Layer** | Foundation |
| **Knowledge Risk** | LOW at MVP: nothing touches disk (D1); only `JSON` and core types are used. Files, threading and the format are ADR-0012's |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md` (4.4 `FileAccess.store_*` return `bool`: ADR-0012's), `deprecated-apis.md` (typed collections preferred), `current-best-practices.md`; ADR-0004 (every JSON number parses as `float`; the integral check) |
| **Post-Cutoff APIs Used** | None after the cutoff. Typed `Dictionary[K, V]` (`SectionDef.upgrades`) is from 4.4, before the May 2025 cutoff but not covered by the local reference; confirmed in the first SaveRegistry story (Verification Required) |
| **Verification Required** | Verified on 4.7.2 headless (2026-12-16, godot-specialist probes; not in the local reference): `JSON.stringify(data, indent, sort_keys, full_precision)`; with `full_precision` every float round-trips exactly (without it `0.1 + 0.2` returns `0.3`); every number parses as `float`, exact to 2^53 (2^53 + 1 silently becomes 2^53); NaN becomes `null` and INF becomes invalid JSON; `StringName` values and keys come back `String`, and `&"a" == "a"` is true, so only a type check catches them; int, `Vector2` and Object keys are stringified silently and can collide; a runtime error inside a Callable makes `.call()` return `null` and the caller continues; Dictionary `==` is deep and order-free but `{"n": 1} != {"n": 1.0}`; a bound method's `is_valid()` turns false when its node is freed, a lambda's does not; assigning a parsed Array to a typed one needs `assign()`, which truncates `1.5` to `1` silently. Still to check in the first SaveRegistry story: the canonical write-back of kept records (point 3) is byte-stable over two load–save cycles; `Dictionary[int, Callable]` declares, accepts and type-checks as `upgrades` uses it |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 (Accepted): `SaveRegistry` at build step 5, `int` slots mapped to persistent identities here, the `rng` section, `new_game()` after the build. ADR-0003 (Accepted): Day, Night & Sleep's overnight steps (catch-up order mirrors them). ADR-0004 (Accepted): stable ids, retired ids load inert, the integral check on JSON numbers. ADR-0007 (Accepted 2026-12-16): the area is bound before `new_game()`; Scene Flow registers `register_transitions` on this registry and an `area` world section |
| **Enables** | ADR-0012 (save file format, atomic write, threading: it serialises `snapshot()` and feeds `restore()`), ADR-0015 (guest records keyed by Steam ID; joins and leaves), the stories of every stateful system |
| **Blocks** | The first story of each system that registers a section: Day, Night & Sleep, Economy, Inventory & Storage, Hunger, Munchies & Drunk, Deliveries & Drop Box, Fishing Log & Unc |
| **Ordering Note** | No build step moves. Modules register in their own `setup`; `Main` closes registration after the area is bound (ADR-0007) and then calls `new_game()` (MVP) or `restore()` (Vertical Slice) |

## Context

### Problem Statement
Save/Load rule 9 gives each stateful system a section: its name, world or player scope, a version, upgrade steps from older versions, and for a player section that overnight step 1 or 4 changes, a catch-up step for a frozen guest record (rule 14, W-1). Owner decision D1 builds only this contract at MVP, in memory, so that the Log, Deliveries, Economy, Inventory, Hunger and Day, Night & Sleep are written against the real interface. Three things are undecided: the interface itself (ADR-0002 sketched it), what "plain values" means precisely enough that a section built against memory still works from a file, and who owns size. Save/Load gives each player record 20 KB, but the Fishing Log estimates about 22 KB as text and Inventory claims 8 KB (C3-06), and The Drop Box's world section has no bound at all (C3-07).

### Constraints
- D1: no disk, slots, envelope, checksum, backups or save moments at MVP; progress lasts one session.
- ADR-0002: no autoloads, `int` slots at run time, the `rng` section, `new_game()` after the build.
- ADR-0004: saves hold stable ids only; every JSON number parses as `float`; 64-bit values are never JSON numbers.
- Save/Load's budgets: a player record within 20 KB; a save under 2 MB at 24 guest records plus 100 KB of world sections (AC-25).

### Requirements
- One registration per section with scope, version, upgrades, new-game values and an optional catch-up step (TR-save-load-001).
- Load upgrades old sections in order, keeps unknown sections and ids, and creates missing sections from new-game values (rule 11; TR-save-load-009).
- Frozen guest records catch up once, in overnight order (rule 14; TR-save-load-005, catch-up part).
- A player record within 20 KB, every owner fitting inside it (TR-save-load-008, TR-fishing-log-unc-004, TR-inventory-storage-005); the Drop Box section bounded (TR-deliveries-drop-box-005).
- Day, Night & Sleep's `day_number` and `time_of_day` saved and clamped on load (TR-day-night-sleep-009); Inventory's and Hunger's catch-up steps (TR-inventory-storage-003, TR-hunger-munchies-drunk-004); the Log session-only at MVP (TR-fishing-log-unc-005).

## Decision

**1. `SaveRegistry` is a Foundation `RefCounted`, built at step 5.** `Main` constructs it after Settings & Input and passes it to every module that registers a section (ADR-0002). It owns the registrations, the slot-to-record map and the snapshot shape; it never reads a module's state except through that module's Callables. At MVP it is the whole of Save/Load (D1). At the Vertical Slice the Save/Load module (ADR-0012) wraps it with slots, files and save moments, and the interface below does not change. Scene Flow's `register_transitions` (ADR-0007) lands on this object at MVP and moves with it.

**2. One section per registration, registered in the owner's `setup`.** `register_section(def: SectionDef)`; a duplicate name or a registration after `close_registration()` is a build error. `SectionDef` holds:
- `name: StringName` (snake_case, never renamed), `scope` (`WORLD` or `PLAYER`), `version: int` (starts at 1);
- for `WORLD`: `to_plain: Callable` `() -> Variant`, `from_plain: Callable` `(data: Variant) -> Error`, `new_game: Callable` `() -> void`;
- for `PLAYER`: the same three taking `player: int` first;
- `upgrades: Dictionary[int, Callable]`, where the Callable at key `n` turns version-`n` data into version-`n + 1` data (`(data: Variant) -> Variant`, pure; `null` means it failed);
- `catch_up: Callable` `(player: int) -> void` and `catch_up_step: int` (1 or 4, the overnight step it mirrors), player sections only;
- `budget_bytes: int` (point 6).
`from_plain` must validate what it reads: clamp or repair a bad value the way its GDD says (Day, Night & Sleep clamps `time_of_day`), keep unknown ids (Gear: a retired id loads inert), and never raise an event (Hunger rule 17). It returns `OK`, or an error for data it cannot use; because a runtime error inside a Callable only makes `.call()` return `null` (verified), the registry treats anything but `OK` from `from_plain`, and `null` from an upgrade, as a failure. Every Callable must be a bound method of its module, never a lambda (a freed module's bound method reports `is_valid()` false; a lambda does not), and `register_section` checks each one's `get_argument_count()` and that `budget_bytes` > 0. Sections are run in registration order, which is build order.

**3. Plain values are what survives a JSON round trip.** A `to_plain` result may contain only `null`, `bool`, `int` (|n| ≤ 2^53), `float` (finite), `String`, `Array` of plain values, and `Dictionary` with `String` keys and plain values. No `Object`, `Resource`, `NodePath`, `StringName` (written as `String`), vectors, `Callable` or typed packed arrays; a 64-bit value is a decimal `String` (registry: `json_number_for_64bit_values`). `from_plain` must accept an integral `float` wherever it wrote an `int` (ADR-0004's integral check). **The canonical form** of a plain value is `JSON.stringify(value, "", true, true)` (sorted keys, full precision) parsed back with `JSON.new().parse()`, with every integral `float` within ±2^53 turned back into an `int`. `restore` canonicalises everything it reads, so records and sections it keeps without understanding (absent guests, unknown sections) are written back as they were read, never with every int grown into `N.0`; `from_plain` must therefore accept an `int` wherever it wrote a `float` too. Sizes (point 6) and test equality use the canonical form. Every MVP round-trip test passes the snapshot through it before `restore`, so a section that only works in memory fails at MVP, not when ADR-0012 writes the first file. `is_plain` checks `typeof` against the allowed list, because a round trip cannot catch a `StringName` (`&"a" == "a"` is true) and stringifies a non-String key silently. Compact shapes are allowed and expected where size matters: an array of rows that are themselves arrays of short ids and ints, instead of a dictionary of named fields per row.

**4. The snapshot shape.**
```
{ "format": 1,
  "world":   { "<section>": { "v": <int>, "data": <plain> }, … },
  "players": { "<record_key>": { "host": <bool>, "steam_id": "<decimal string, guests only>",
                                 "left_day": <int>, "last_seen_s": <float>,
                                 "sections": { "<section>": { "v": <int>, "data": <plain> }, … } }, … } }
```
`format` is the registry's own version; ADR-0012 wraps this dictionary in the envelope (header, checksum). The record fields `host`, `steam_id`, `left_day` and `last_seen_s` are the registry's (Save/Load rules 8, 14; Formula 1), not a section's.

**5. Slots map to records.** At run time a player is an `int` slot (ADR-0002); in a save a player is a record. `bind_player(slot, record_key)` maps one to the other; `snapshot` writes a present player's sections from their slot and keeps every absent record exactly as it was restored (frozen, rule 14). At MVP, solo, slot 0 is bound to the host record (`record_key` `"host"`, `host` true) by `new_game()`. Guest keys are their Steam ID as a decimal string; joins, leaves, `last_seen_s`, eviction (Formula 1) and the overnight joiner (rule 18) are built with ADR-0015 on this map.

**6. Every section declares a byte budget; the record budget is the sum.** A section's size is the UTF-8 byte length (`to_utf8_buffer().size()`) of its canonical form's string (point 3). Player sections share the 20 KB record (Save/Load's record budget): **Fishing Log & Unc 10 KB, Inventory & Storage 8 KB, every other player section together 2 KB** (Economy, Hunger, Munchies & Drunk and any later one; each declares its own share and the registry asserts the player budgets sum to at most 20 KB minus 256 bytes of record fields). World sections declare their own: **Deliveries & Drop Box 100 KB** (the stand-in AC-25 already assumes), Day, Night & Sleep, `rng` and `area` a few hundred bytes each. The owner is responsible for staying inside its budget, by shape (point 3) or by a design rule its GDD adds; this resolves C3-06 (the Log's compact rows, about 30 bytes each, fit 320 rows in 10 KB) and C3-07 (the Drop Box has a bound and an owner). **The fill test** (CI, `tests/integration/save_registry/`): each owner supplies a worst-case fixture (its GDD's worst case: the full log, Inventory AC-26's worst case, the largest Drop Box its rules allow over the nights it names); the test fills every section, measures it, and fails on any section over its budget or a record over 20 KB. In a debug build `snapshot()` also warns once per section that exceeds its budget. ADR-0012's encoding may make sections smaller, never larger.

**7. `new_game()`, `restore()` and catch-up.**
- `new_game()`: binds slot 0 to the host record, then calls each world section's `new_game()` and each player section's `new_game(0)`, in registration order. Called once after the build at MVP (ADR-0002); at the Vertical Slice by New Sesh.
- `restore(data)`: canonicalises `data` (point 3) and converts every saved version with `int()` after the integral check; refuses a `format` or a section version newer than it knows ("This save is from a newer version of the game", rule 11) before touching any module; for each registered section present, runs its upgrades from the saved version up, oldest first, then `from_plain`; for a registered section missing from the data, calls its `new_game` (rule 11); keeps every unregistered section and every absent record exactly as read, to write them back unchanged. Every upgrade runs before any `from_plain`, so a failed upgrade (or a newer version) refuses the restore with no module touched. A `from_plain` that fails after earlier sections were applied leaves the modules partly restored: `restore` returns the error and the caller must discard the session (at the Vertical Slice: try the backup, else the slot is Damaged and the game returns to the menu, rule 11). At MVP restore runs only in tests.
- **Catch-up** (rule 14): when a guest record is restored into a slot and the save's `day_number` > its `left_day`, the registry runs every registered `catch_up(player)` once, ordered by `catch_up_step` (1 then 4) and then registration order, after that record's `from_plain`s and before the player is placed. It raises no `day_started`, and sets `left_day` to `day_number`. MVP builds and tests this on a synthetic guest record; joins are ADR-0015's.

**8. Who registers what (MVP).**

| Section | Scope | Owner (build step) | Budget | Catch-up |
|---|---|---|---|---|
| `rng` | World | Session, registered by `Main` (5) | 512 B | — |
| `day` | World | Day, Night & Sleep (6) | 256 B | — |
| `area` | World | Scene Flow (8), until Pond & Area Travel exists | 256 B | — |
| `inventory` | Player | Inventory & Storage (10) | 8 KB | step 1 (spoil the stringer) |
| `fishing_log` | Player | Fishing Log & Unc (10) | 10 KB | — |
| `economy` | Player | Economy (11) | from the 2 KB share | — |
| `deliveries` | World | Deliveries & Drop Box (11) | 100 KB | — |
| `hunger` | Player | Hunger, Munchies & Drunk (11) | from the 2 KB share | step 4 (one night's charge, `drunk` reset, top-up) |

Chill Meter & Smoking and Player Controller register nothing (they save nothing; position is never saved). A new stateful system adds a row and a budget, never a rule.

### Architecture Diagram

```
setup (build order):  Session ─┐  DayNightSleep ─┐  SceneFlow ─┐  Inventory ─┐ … Hunger ─┐
                               ▼                 ▼             ▼             ▼          ▼
                        SaveRegistry.register_section(SectionDef)   (step 5 object, passed in)
after the area is bound (ADR-0007):  close_registration() → new_game()   [VS: restore(data)]

snapshot():  world sections' to_plain() ─┐
             per present slot: player to_plain(slot) ├─► { format, world{…}, players{record{…}} } + absent records verbatim
restore(d):  version check → per section: upgrades (oldest first) → from_plain │ missing → new_game │ unknown → kept
             guest record behind: catch_up(slot) by step 1, 4 → left_day = day_number
MVP tests:   snapshot → JSON.stringify → JSON.parse_string → restore → snapshot (equal)
CI fill test: worst-case fixtures → per-section size ≤ budget_bytes, record ≤ 20 KB
```

### Key Interfaces

```gdscript
## Save section registry (Foundation). Built at step 5; RefCounted, held by Main.
class_name SaveRegistry extends RefCounted
enum Scope { WORLD, PLAYER }
const FORMAT := 1
const RECORD_BUDGET_BYTES := 20480
func register_section(def: SectionDef) -> void          # build time only; duplicate name = build error
func close_registration() -> void                       # Main, after the area is bound; asserts budget sums
func new_game() -> void
func snapshot() -> Dictionary                           # plain values only (point 3)
func restore(data: Dictionary) -> Error                 # OK; a newer version or failed upgrade: nothing applied; a failed from_plain: discard the session
static func canonical(value: Variant) -> Variant        # point 3: sorted, full precision, integral floats -> int
func bind_player(slot: int, record_key: String) -> void
func record_key(slot: int) -> String
func section_size(name: StringName, player: int = -1) -> int   # bytes of compact JSON; tests and debug warnings
static func is_plain(value: Variant) -> bool            # point 3's check, used by tests and the debug snapshot
# Registration named by ADR-0007 (Scene Flow, built after this object)
func register_transitions(request: Callable, current_area: Callable) -> void

class_name SectionDef extends RefCounted
var name: StringName
var scope: SaveRegistry.Scope
var version: int = 1
var to_plain: Callable                                  # WORLD: () -> Variant;  PLAYER: (player: int) -> Variant
var from_plain: Callable                                # WORLD: (data) -> Error; PLAYER: (player: int, data) -> Error
var new_game: Callable                                  # WORLD: () -> void;     PLAYER: (player: int) -> void
var upgrades: Dictionary[int, Callable] = {}            # n -> (data_v_n) -> data_v_n+1, pure
var catch_up: Callable = Callable()                     # (player: int) -> void; PLAYER only
var catch_up_step: int = 0                              # 1 or 4 when catch_up is set
var budget_bytes: int                                   # > 0, asserted at registration
```

### Implementation Guidelines
- A module must register at most one section per scope it owns, in its own `setup`; it must never write another module's section.
- `to_plain` must return only point 3's plain values; never a node, resource, `StringName`, vector, NaN, INF or 64-bit JSON number.
- Section Callables must be bound methods of the module, never lambdas.
- `from_plain` must return `OK` or an error, and must run the integral check before `assign()` into a typed array (`assign()` truncates `1.5` to `1` silently).
- Tests must parse with `JSON.new().parse()` (an `Error` and a message), never `JSON.parse_string` (`null` for both bad input and a valid `null`), and must compare canonical forms, never raw `==` (`{"n": 1} != {"n": 1.0}`).
- `from_plain` must accept an integral `float` for every `int` it wrote and an `int` for every `float`, validate and clamp as its GDD says, keep unknown ids, and raise no event.
- An upgrade step must be pure (data in, data out) and must never read live module state.
- A section's version must go up whenever its plain shape changes, with an upgrade from the old version in the same change.
- Every round-trip test must pass the snapshot through `JSON.stringify` (full precision) and `JSON.parse_string` before `restore`.
- Every section must declare `budget_bytes` and supply a worst-case fixture to the CI fill test; a section over budget is a bug its owner fixes.
- Position, held actions, open menus and catches in progress must never be saved (Save/Load rule 7).
- Nothing but `SaveRegistry` may write the record fields `host`, `steam_id`, `left_day` and `last_seen_s`.

## Alternatives Considered

### Alternative 1: A `Saveable` interface found by a scan
- **Description**: Each stateful node implements `save()` / `load()`; the registry finds them through a group or a tree walk.
- **Pros**: No registration call.
- **Cons**: Lookup by group or tree walk is banned (ADR-0002); order would follow the tree, not the build.
- **Rejection Reason**: Breaks composition and gives no fixed order.

### Alternative 2: `Resource` sections with `ResourceSaver`
- **Description**: Each section is a custom `Resource` saved as `.tres`.
- **Pros**: Typed fields; the editor can inspect saves.
- **Cons**: Not plain values; loading a resource can run scripts; ADR-0004 chose JSON for data the game reads.
- **Rejection Reason**: Unsafe to load from a shared save and inconsistent with ADR-0004.

### Alternative 3 (record size): Raise the record to 40 KB
- **Description**: No compact shapes; the record grows.
- **Pros**: Sections stay readable.
- **Cons**: `guest_record_cap`'s range must fall from 64 to about 45 to stay under 2 MB; AC-25 and the knob change.
- **Rejection Reason**: Owner choice; per-section budgets keep the existing numbers.

### Alternative 4 (Drop Box): Merge waiting payouts now
- **Description**: A new Deliveries rule merges payouts waiting more than a night into one total per player.
- **Pros**: A hard bound by design.
- **Cons**: A design change before anyone has measured the worst case.
- **Rejection Reason**: Owner choice; the budget names the owner and the first story measures it.

## Consequences

### Positive
- Every stateful MVP system is written against the contract the Vertical Slice ships; ADR-0012 adds files without changing a caller.
- Canonical JSON round trips in MVP tests catch int/float and precision slips before any file exists; `is_plain` catches `StringName`s and non-String keys.
- Size has an owner per section and a CI check; C3-06 and C3-07 are closed.
- Absent guest records and unknown sections survive untouched.

### Negative
- The Fishing Log's section is not human-readable in its compact shape.
- Each owner must maintain a worst-case fixture.
- `from_plain` code must handle floats for ints everywhere.
- Budgets are estimates until the first stories measure them; an owner that overruns must change its shape or its design.

## Risks
- **The Log cannot fit 10 KB even when compact.** *Mitigation:* the fill test in the first Fishing Log story (its AC-25); if it fails, the owner reopens the split with Inventory (8 KB) before the record budget moves.
- **A float loses precision through JSON.** *Mitigation:* `full_precision` in the canonical form (verified); a test with a float that needs 17 digits.
- **Kept records grow on every load and save** (int → `N.0`, verified). *Mitigation:* the canonical form turns integral floats back into ints on restore; a test loads and saves an absent record twice and compares bytes.
- **An upgrade step reads live state and breaks old saves.** *Mitigation:* upgrades are pure and tested from fixture files of each old version.
- **Registration order changes and catch-up order with it.** *Mitigation:* catch-up is ordered by `catch_up_step` first; a test asserts Inventory's runs before Hunger's.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| save-load.md | Section registry: name, scope, version, upgrades, catch-up; stable ids and plain values (rule 9; TR-save-load-001) | Points 2–3 |
| save-load.md | Co-op records: guest records by Steam ID; absent records frozen, catch up once (rules 12–14; TR-save-load-005, catch-up part) | Points 4, 5, 7 (joins and transport: ADR-0015) |
| save-load.md | A player record within 20 KB (AC-25; TR-save-load-008; C3-06) | Point 6 |
| save-load.md | Load: upgrades in order, unknown kept, missing created from new-game values (rule 11; TR-save-load-009) | Point 7 |
| inventory-storage.md | Spoilage catch-up for a frozen guest (TR-inventory-storage-003); section about 8 KB (TR-inventory-storage-005) | Points 6, 8 |
| hunger-munchies-drunk.md | A catch-up step; plain-value section (TR-hunger-munchies-drunk-004) | Points 3, 7, 8 |
| fishing-log-unc.md | Section size measured, ~22 KB vs a 10 KB gate (TR-fishing-log-unc-004); session-only at MVP (TR-fishing-log-unc-005) | Points 3, 6 (compact rows), D1 |
| day-night-sleep.md | `day_number` and `time_of_day` saved, clamped on load (TR-day-night-sleep-009) | Points 2, 8 |
| deliveries-drop-box.md | Section size unbounded (TR-deliveries-drop-box-005; C3-07) | Point 6: 100 KB budget, owner keeps it |
| chill-meter-smoking.md | Saves nothing (TR-chill-meter-smoking-005) | Point 8 |

## Performance Implications
- **CPU**: `snapshot()` and `restore()` run only behind a cover or at a save moment; at MVP only in tests. Building a 20 KB record's plain values is well under a frame; ADR-0012 owns the write budget (Save/Load rule 10).
- **Memory**: One snapshot dictionary while saving; absent records held as plain dictionaries (at 24 guests about 0.5 MB, Save/Load Formula 1's example).
- **Load Time**: None at MVP.
- **Network**: None at MVP; guest records travel with ADR-0015.

## Migration Plan
No game code exists. In the same changeset:
- fishing-log-unc.md: Open Question 4 closed (10 KB budget in a compact shape, ADR-0008); AC-25's gate stays 10 KB.
- inventory-storage.md: Open Question 6 closed (8 KB confirmed, ADR-0008).
- deliveries-drop-box.md: its section's budget is 100 KB (ADR-0008); the first story measures the worst case, and an overrun is fixed by Deliveries.
- save-load.md: the record budget note names the per-section split (ADR-0008); AC-25's 100 KB world stand-in becomes the declared budgets.
- architecture.md: QQ-05 answered; Required ADRs row 7 written (Proposed); the Save/Load interface sketch matches Key Interfaces.

## Validation Criteria
- Unit tests (`tests/unit/save_registry/`) with fake sections: registration order; duplicate and late registration refused; `new_game` calls every section; snapshot → JSON → restore → snapshot is equal; an `int` written comes back integral; a `StringName`, vector or node in `to_plain` fails `is_plain`; upgrades run oldest first from v1 to v3; a newer version is refused with nothing applied; a missing section gets `new_game`; an unknown section and an absent record are written back byte-identical over two load–save cycles; an upgrade returning `null` refuses the restore with no `from_plain` called, and a `from_plain` returning an error makes `restore` return that error; a lambda or a wrong argument count is refused at registration; catch-up runs Inventory's (step 1) before Hunger's (step 4) once, raises no `day_started`, and sets `left_day`.
- CI fill test (`tests/integration/save_registry/`): every registered section's worst-case fixture within its budget; the player record within 20 KB.
- Each owner's first story: its section round-trips through JSON and passes the fill test.

## Related
- ADR-0002 (build order, slots, `rng`, `new_game()`), ADR-0003 (overnight steps), ADR-0004 (ids, JSON numbers), ADR-0007 (area binding, `register_transitions`, the `area` section)
- To write: ADR-0012 (format, envelope, atomic write, threading), ADR-0015 (guest joins and leaves, eviction, transport)
- GDDs: save-load.md, fishing-log-unc.md, inventory-storage.md, deliveries-drop-box.md, hunger-munchies-drunk.md, day-night-sleep.md, economy.md, chill-meter-smoking.md
- architecture.md: QQ-05, Required ADRs row 7, the Save/Load interface sketch
