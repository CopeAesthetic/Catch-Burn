# ADR-0004: Content Data Format

## Status
Accepted

## Date
2026-12-14

## Last Verified
2026-12-14

## Decision Makers
The owner (two choices on 2026-12-14: JSON for every content catalogue and every tuning file; the fish catalogue split one file per area). Drafted with `/architecture-decision`.

## Summary
The Fish Database, Gear & Item Database, Strains and every system's tuning knobs must live in data, never in code, and the GDDs left the file format open (Fish DB Open Question 6, Gear Open Question 8, architecture QQ-03). This ADR stores all of it as JSON under `res://data/` (the fish catalogue one file per area), loads and validates it once at build step 3 into typed, read-only records keyed by stable `StringName` ids, and refuses to start the game, naming every broken value, when any content rule fails.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (stable, official), GDScript |
| **Domain** | Core / Scripting |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH for the engine version (post-cutoff, `VERSION.md`); `JSON`, `FileAccess` reading and `RefCounted` are long-standing APIs, but no engine-reference file covers them (see Verification) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md` (4.4 `FileAccess.store_*` returns `bool`; this ADR only reads), `deprecated-apis.md`, `current-best-practices.md` (Resources 4.5+, `duplicate_deep`; not used). No module file covers file I/O, JSON or export filters |
| **Post-Cutoff APIs Used** | None |
| **Verification Required** | (1) `JSON.new().parse(text)` returns an `Error` and exposes `get_error_line()` / `get_error_message()`; every JSON number parses as `float`; a top-level value that is not an object is caught by a `typeof` check; `get_file_as_string` returns `""` on failure, reported with `FileAccess.get_open_error()`, not as a JSON error (NOT SOURCEABLE locally). (2) A parsed JSON object keeps its key order, and a JSON array keeps its element order (NOT SOURCEABLE locally; arrays are relied on, object order is not). (3) `res://data/**` is present in an exported pack (NOT SOURCEABLE locally: Godot 4 may import `.json` as a JSON resource, so whether the include filter is needed depends on the export mode; checked on the first macOS and Windows export), and `tests/**` is not. (4) `FileAccess.get_file_as_string(path)` reads a `res://` file inside an exported pack (NOT SOURCEABLE locally). Items 1, 2 and 4 are proven in the first content story; item 3 on the first export |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 (Accepted 2026-12-15): content loads at build step 3, before Save/Load and every gameplay module; `roll` takes the injected `RandomNumberGenerator`. ADR-0003 (Accepted 2026-12-15): `CatchResult` carries content ids, not records |
| **Enables** | ADR-0008 (save sections store content ids only), ADR-0011 (HUD tuning file), every system's tuning file |
| **Blocks** | The first Fish DB, Gear DB and Strains stories; any story that reads a tuning knob |
| **Ordering Note** | None beyond ADR-0002 being Accepted first |

## Context

### Problem Statement
The coding standard says gameplay values are data-driven, never hardcoded. The Fish Database holds 32 ponds and 320 entries (Lil' Puffin' Pond alone at the MVP), the Gear Database every item, stat key, band, food and the starting kit, Strains four strains per pond, and every GDD lists tuning knobs whose source is "data file". The Fish DB and Gear GDDs both require that the data is checked when it loads, every failure is reported by name, the game never starts on bad data and nothing is silently repaired (Fish DB data rules 4 and 8, owner decision 2026-11-16; Gear's Checking → Failed state). Both left the file format to this ADR. Without one, each system would invent its own format, loader and error handling, and saves would risk holding something other than stable ids.

### Constraints
- Godot 4.7.2, GDScript, typed; one developer, content largely written from `design/catch-n-burn/content-areas-fish-strains.md` with scripts and Claude.
- Content rules belong to the GDDs; data may never widen a rule (Fish DB rule 6: which rarities a tier opens is fixed).
- Load happens once at boot, build step 3, before any gameplay module (ADR-0002).
- Draws take choices in data order (Fish DB rule 7, AC-26), so ordered lists must stay ordered.
- macOS and Windows exports (platform decision 2026-12-14).

### Requirements
- Stable ids that never change or get reused; retired items load as inert (Gear AC-32); unknown ids in a logged set change nothing (Fish DB AC-41).
- Every content rule and every knob range checked at load, all failures reported together by name.
- Renaming a fish or item in data changes the game with no code edit (Fish DB AC-6, Gear AC-8).
- Readable diffs; files a script can generate.
- Load fast enough to be unnoticed at boot.

## Decision

**1. JSON for everything, under `res://data/`.** Owner choice. Layout:

```
res://data/
  content/
    world.json            # areas and their area-file names (no folder scan), the closed lure-family tag list, the shared junk pool (Fish DB rules 9, 10)
    fish/<area_id>.json   # one file per area: its ponds, each pond's entries in data order, its regional junk
    gear.json             # items (incl. foods and smoking items), stat keys and their bands, the starting kit
    strains.json          # one row per strain: id, name, pond, tier, forms
  tuning/
    <system>.json         # one file per system that has knobs: fish_db.json, gear_db.json, bite_timing.json, hud.json, …
  input/
    actions.json          # the action table (ADR-0005 point 2), read at step 3 and checked by SettingsInput.check_actions(), like a tuning file
```

**Scope.** This ADR's rules govern files under `res://data/`. The settings file `user://settings.json` is not game data: Settings & Input reads it with `DataReader` at its own setup (step 4) and writes it at run time, under ADR-0005 point 9's rules (clamp and repair, never refuse to start).

The MVP ships `world.json`, one area file holding Lil' Puffin' Pond, `gear.json`, `strains.json` and the tuning files of the MVP systems. Areas are added as files. A tuning file holds only knobs; content holds only content.

**2. JSON shape rules.**
- Every file has a top-level object with `"format": <int>`, the file's schema version. A loader refuses a version it does not know (files under `res://data/`; the settings file loads its defaults instead, ADR-0005 point 9).
- Ordered lists (entries in a pond, junk in a pool, rarities, tier rows) are JSON **arrays**, never objects keyed by id, because draws take choices in data order. Lookup tables are built from the arrays at load.
- Ids are snake_case strings, unique within their catalogue, converted to `StringName` at load. An id is never changed or reused once shipped. A removed item stays in the data with `"retired": true` (Gear rule; it loads as an inert item, sells for nothing and adds no stat).
- Cross-references are by id (an entry's `pond`, a pond's `area`, a lure's `tags`, a strain's `pond`), and each is checked to exist.
- Every JSON number arrives as a `float`. A field declared `int` (counts, tiers, cents) must be integral and is converted; a non-integral value fails the check. Every field's JSON type is checked before it is assigned to a typed variable (a float assigned to an `int` truncates silently).
- Keys from parsed JSON are `String`; lookups into parsed data use `String(name)`, and lookup tables built from it are typed `Dictionary[StringName, …]`.
- Files are UTF-8 without a byte-order mark. The tools script that writes them rejects duplicate keys (the parser's handling of them is NOT SOURCEABLE locally). No value in content or tuning exceeds 2^53, so JSON numbers are exact here (the 64-bit rule of ADR-0002 is for saves).
- Display names are data (`"name"`), English at the MVP. A localisation ADR may later key them by id in string tables; the id never changes.

**3. One loader and validator pattern.** Everything under `res://data/` loads at build step 3: Fish DB, then Gear DB (which checks lures against Fish DB's tag list and `lure_bias_cap`; Gear GDD load order), then the strain catalogue (checked against Fish DB's ponds), then every tuning file (point 5). So every data error is known before any gameplay module is built. The content databases are pure `RefCounted` objects, held by `Main` and injected, never added to the tree. ADR-0002's step 3 and its "then adds it as a child" rule are amended to match (Node modules are added as children; pure modules are held). Each database moves Unloaded → Checking → Ready or Failed (the GDDs' states).
- A shared `DataReader` reads a file (`FileAccess.get_file_as_string`), parses it with a `JSON` instance (not `JSON.parse_string`, which loses the error line) and collects errors into a `DataReport` instead of stopping at the first. Each error names the file, the path inside it (`ponds[0].entries[4].weight_max`) and the rule (`Fish DB rule 8: weight_skew 3.4 outside 1–3`).
- Each database owns its own checks (its GDD's data rules) as a pure function `check(parsed, report)`, unit-tested on fixtures.
- After a clean check the parsed data is converted to typed records (`Pond`, `FishEntry`, `JunkItem`, `GearItem`, `StatKey`, `Strain`), and the raw Dictionaries are dropped. Lookups are typed `Dictionary[StringName, …]` tables keyed by id. Records are read-only: their fields are properties over private members with a getter and a setter that reports an error (a property with only a getter may still accept an assignment silently; unverified, checked in the first content story), and every `Array` and `Dictionary` in a record or lookup table gets `make_read_only()` before the database reaches Ready (`make_read_only` is NOT SOURCEABLE locally; proven in the first content story).

**4. Bad content: the game does not start.** If any database or tuning file fails, `Main.build()` stops after step 3 and returns the `DataReport`. The game's real start then prints every error with `printerr` and shows them on a standalone error screen (a plain `Control` on the default theme, because RetroFrame and the HUD theme do not exist yet). Only when the display server is headless (`DisplayServer.get_name() == "headless"`) does the real start call `get_tree().quit(1)` and return at once; tests call `Main.build()` and inspect the report, so the test runner is never quit (when `quit` takes effect is NOT SOURCEABLE locally). Nothing is clamped, defaulted or repaired. This is Fish DB data rules 4 and 8 and Gear's Failed state, applied to all content.

**5. Tuning knobs: one file per system, ranges in code.** Each system that has knobs declares a knob schema in its own code: name, type, the safe range from its GDD's Tuning Knobs table, and its failure policy. A knob is a float or an int with a range, a bool, or one of a closed list of choices (`enum_knob`, read as `StringName`). The schema is a `static func knob_schema() -> KnobSchema` on the system's class, so `Main` can check every tuning file at step 3, before the system exists. The values live only in `res://data/tuning/<system>.json`. `Main` keeps the validated knobs and passes each system its own in `setup()`; a system never opens its own file. Ranges sit in code on purpose: they are design rules, and data may not widen them.
- Policy `refuse` (the default, and every content database): an out-of-range or missing knob fails the load as in point 4.
- Policy `fallback`, only where a GDD says so (HUD AC-18: "each is refused, naming the value; the defaults load"): the bad value is reported and the knob takes the GDD's start value, which that schema also declares. The report still lists it, and a debug build shows it on screen.
- Policy `clamp`, only for the settings file (Settings & Input rule 16, ADR-0005 point 9): an out-of-range number is clamped to the range; a missing or mistyped value, or a choice not in its list, takes its start value; each repair is reported. It never fails a load and is never used under `res://data/`.

**6. Saves hold ids only.** A save, a `CatchResult` and every event carry content ids, never records (ADR-0003, ADR-0008). A save naming a retired id loads it as inert (Gear AC-32); a save or logged set naming an id the data does not know at all is ignored and reported in the log (Fish DB AC-41). Neither stops the game.

**7. Export.** Every macOS and Windows export preset includes `data/*.json` and `data/**/*.json` in its non-resource include filter and excludes `tests/*` (so failing fixtures never ship), whatever the export mode (verification item 3). The first export story checks that a release build reaches Ready. Data ships as plain text unless PCK encryption is later turned on for it; that is accepted.

### Architecture Diagram

```
build step 3 (ADR-0002)
 res://data/content/world.json ─┐
 res://data/content/fish/*.json ─┼─► DataReader (FileAccess + JSON) ─► FishDB.check ─► typed records ─► FishDB Ready
 res://data/content/gear.json ───┼─► DataReader ─► GearDB.check (needs FishDB tags, lure_bias_cap) ─► GearDB Ready
 res://data/content/strains.json ┘─► DataReader ─► StrainCatalogue.check (needs FishDB ponds) ─► Ready
 res://data/tuning/<system>.json ──► DataReader ─► <System>.knob_schema().check ─► knobs held by Main ─► system.setup(…, knobs) at its build step

 any Failed ─► Main.build() stops after step 3, returns DataReport ─► game start: printerr + error screen (headless: quit(1))
 at run time: lookups by StringName id; records read-only; saves and events carry ids only
```

### Key Interfaces

```gdscript
## Reads and parses one data file; never throws, always reports.
class_name DataReader extends RefCounted
static func read(path: String, report: DataReport) -> Dictionary   # {} on failure, with the error in report
static func exists(path: String) -> bool                           # FileAccess.file_exists: tells a missing file from a broken one before read

## Collected load errors, each naming file, path and rule.
class_name DataReport extends RefCounted
func add(file: String, at: String, rule: String) -> void
func ok() -> bool
func lines() -> PackedStringArray

## A system's knob schema: ranges from its GDD, values from data/tuning/<system>.json.
class_name KnobSchema extends RefCounted
enum Policy { REFUSE, FALLBACK, CLAMP }   # CLAMP: the settings file only (ADR-0005)
func _init(policy: Policy = Policy.REFUSE) -> void          # the policy belongs to the schema
func float_knob(name: StringName, lo: float, hi: float) -> KnobSchema
func int_knob(name: StringName, lo: int, hi: int) -> KnobSchema
func bool_knob(name: StringName) -> KnobSchema
func enum_knob(name: StringName, values: Array[StringName]) -> KnobSchema   # a closed list of choices, stored as JSON strings
func start(name: StringName, value: Variant) -> KnobSchema  # FALLBACK and CLAMP schemas: the GDD's start value
func check(data: Dictionary, file: String, report: DataReport) -> Dictionary  # validated values

## Fish Database (Foundation). Pure after load.
class_name ContentState extends RefCounted
enum Value { UNLOADED, CHECKING, READY, FAILED }

class_name FishDB extends RefCounted     # held by Main, never added to the tree
func load_catalogue(world_path: String, knobs: Dictionary, report: DataReport) -> ContentState.Value   # area files are listed in world.json
func pond(id: StringName) -> Pond
func entry(id: StringName) -> FishEntry               # null for an unknown id; callers treat null as "ignore"
func roll(request: CatchRequest, rng: RandomNumberGenerator) -> CatchResult   # unchanged from architecture.md

## Gear & Item Database (Foundation). Loads only after FishDB is READY.
class_name GearDB extends RefCounted     # held by Main, never added to the tree
func load_catalogue(path: String, fish: FishDB, knobs: Dictionary, report: DataReport) -> ContentState.Value
func item(id: StringName) -> GearItem                 # a retired id returns its inert record
func resolve(stat_key: StringName, base: float, loadout: Loadout) -> float

## Typed, read-only records (fields abridged; each GDD's data rules list them in full)
class_name FishEntry extends RefCounted
var _id: StringName
var id: StringName:
	get: return _id
	set(_value): push_error("FishEntry.id is read-only")
# … name, pond, rarity, tags (Array[StringName], read-only), weight_min_lb, weight_max_lb: same read-only shape
```

### Implementation Guidelines
- Every gameplay value must come from a file under `res://data/`; no fish, item, strain, price, rate or knob value may be written in code. Safe ranges and closed rule tables from a GDD may be.
- Content, tuning and the action table must be read only through `DataReader`, only at build step 3. A system must never open a file under `res://data/` itself, and nothing may read one after boot. The settings file (`user://`) is outside this rule (ADR-0005 point 9).
- Ordered content must be a JSON array; code must never rely on a JSON object's key order.
- Every id must be a snake_case string converted to `StringName`; an id must never be renamed or reused. A removed item must stay with `"retired": true`.
- A field declared `int` must be checked integral before conversion.
- A failed check must be reported, never clamped or repaired, except a knob whose system's schema is `FALLBACK` because its GDD says so, and the settings file's `CLAMP` schema.
- Record fields must be read-only properties (a getter, and a setter that reports an error), and every Array or Dictionary a record or lookup holds must be made read-only before Ready. Saves, events and `CatchResult` must carry ids, never records.
- Every file must carry `"format"`, and a loader of a file under `res://data/` must refuse a version it does not know.
- Each database's checks must be a pure function, unit-tested on fixture files under `tests/fixtures/data/`, including one failing fixture per data rule.

## Alternatives Considered

### Alternative 1: JSON catalogues, `.tres` tuning resources
- **Description**: Catalogues in JSON; each system's knobs as a typed custom `Resource` edited in the inspector.
- **Pros**: Typed knobs with inspector editing; resources export without a filter.
- **Cons**: Two formats and two load paths; range checks still needed (the inspector does not enforce GDD ranges unless `@export_range` duplicates them); `.tres` diffs are noisier.
- **Rejection Reason**: Owner chose one format.

### Alternative 2: Godot `.tres` Resources for everything
- **Description**: Typed custom `Resource` classes for ponds, entries, items and knobs.
- **Pros**: Typed fields, inspector editing, automatic export, `ResourceLoader` caching.
- **Cons**: 320 entries are slow to author in the inspector; generating `.tres` from the content document means writing Godot's text format from scripts; resources referencing each other by path make ids second-class; resource files can embed scripts, which matters if mods ever load data.
- **Rejection Reason**: Owner chose JSON; the content is authored outside the editor.

### Alternative 3 (layout): One file per catalogue
- **Description**: A single `fish.json` with 32 ponds and 320 entries.
- **Pros**: Simplest loader.
- **Cons**: A very large file to diff, review and edit; every area's change touches the same file.
- **Rejection Reason**: Owner chose one file per area.

## Consequences

### Positive
- One loader, one error report and one failure screen for all content and tuning.
- Content can be generated from the design document by script and reviewed as a text diff.
- Renames, rebalances and new areas need no code change.
- Saves are robust to content change: ids are stable and retired items load inert.

### Negative
- Values are untyped until the validator runs; every field needs an explicit check.
- Each system writes a knob schema that repeats its GDD's ranges.
- JSON files need the export include filter, a step that is easy to forget.
- No inspector editing of content or knobs.

## Risks
- **An export ships without `data/`** (verification item 3). *Mitigation:* the include filter in every preset; the first export story launches a release build and checks it reaches Ready.
- **An `int` field silently becomes a float** (verification item 1). *Mitigation:* the integral check in point 2; a fixture with `3.5` in an int field must fail.
- **Code relies on JSON object order** (verification item 2). *Mitigation:* ordered data is always an array; a scan in `/code-review` for iteration over parsed objects in draw code.
- **A GDD range and its schema drift apart.** *Mitigation:* each schema cites its GDD's Tuning Knobs table; `/consistency-check` compares them.
- **A content class name clashes with an engine class in 4.7** (NOT SOURCEABLE). *Mitigation:* the first content story checks each with `ClassDB.class_exists`.
- **Load time grows with 32 ponds.** *Mitigation:* none needed expected: ~320 entries parse in milliseconds; measured in the first content story against the boot budget.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| fish-database-spawn-tables.md | Catalogue in data files; JSON or resources open, OQ6 (TR-fish-database-spawn-tables-001) | JSON, one file per area plus `world.json`; closes OQ6 |
| fish-database-spawn-tables.md | Data rules 4, 5, 8: checked at load, reported by name, never repaired, nothing in code | `DataReader` + `DataReport`; `FishDB.check`; refuse-to-start |
| fish-database-spawn-tables.md | Stable ids; an unknown id in a logged set changes nothing, AC-41 (TR-fish-database-spawn-tables-006) | snake_case `StringName` ids; unknown ids ignored and logged |
| fish-database-spawn-tables.md | Rule 7, AC-26: choices taken in data order | Ordered lists are JSON arrays |
| gear-item-database.md | Catalogue with stable ids, retired flag, starting kit, in data files; OQ8 (TR-gear-item-database-001) | `gear.json`; `"retired": true`; closes OQ8 |
| gear-item-database.md | `resolve` rule and per-key bands in data (TR-gear-item-database-002/003) | Stat keys and bands in `gear.json`; `GearDB.resolve` |
| gear-item-database.md | A retired id loads as inert, AC-32 (TR-gear-item-database-004) | Retired records kept; saves hold ids |
| gear-item-database.md | Checking only after Fish DB is Ready; Failed on any rule | Load order in point 3 |
| strains-unlock-chain.md | Four strains per pond from data; one row per strain (TR-strains-unlock-chain-001) | `strains.json`, checked against Fish DB ponds |
| hud-catch-banner.md | AC-18: bad knob refused by name, defaults load | `KnobSchema` policy `FALLBACK` |
| every GDD with a Tuning Knobs table | Knob values in a data file, within safe ranges | `res://data/tuning/<system>.json` + `KnobSchema` |

## Performance Implications
- **CPU**: None at run time (lookups by id in Dictionaries). Fish DB AC-49 (a roll's cost) is unaffected.
- **Memory**: Typed records for ≤ 320 entries and the item catalogue: well under 1 MB.
- **Load Time**: Parsing and checking all content once at boot: expected a few milliseconds; measured in the first content story.
- **Network**: None. At Alpha, events carry ids, so peers need the same data version (ADR-0015).

## Migration Plan
No game data exists. The draft content document (`design/catch-n-burn/content-areas-fish-strains.md`) is converted to `data/content/` by a tools script in the first content story; AC-1 was already run against it by script (Fish DB, 2026-11-16).

## Validation Criteria
- Unit tests (`tests/unit/content/`): each Fish DB and Gear data rule fails on its own fixture with an error naming file, path and rule; a clean fixture reaches Ready; Gear stays Unloaded while Fish DB is not Ready (Gear AC-34); a retired id loads inert; an unknown id is ignored; an int field holding `3.5` fails; an unknown `format` fails; a HUD knob out of range takes its start value and is reported; assigning a record field reports an error and leaves the value unchanged; a `CLAMP` schema clamps a number and gives an unknown choice or a mistyped bool its start value.
- Integration: `Main.build()` with one broken fixture stops after step 3 and returns a report naming it; no module past step 3 exists. A separate headless smoke run of the real start with a broken data folder exits 1.
- Export: a macOS and a Windows release build reach Ready with the shipped data (verification item 3).
- Scan: no `FileAccess.open` or `JSON` outside `DataReader`, Save/Load and Settings & Input's settings-file writer (ADR-0005 point 9); no read of `res://data/` after build step 3.

## Related
- ADR-0002 (build step 3, injected rng), ADR-0003 (`CatchResult` carries ids)
- To write: ADR-0008 (saves hold ids), ADR-0011 (HUD knobs), a localisation ADR if scoped
- architecture.md: Module Ownership (Fish DB, Gear DB), QQ-03, Required ADRs row 3
- GDDs: fish-database-spawn-tables.md, gear-item-database.md, strains-unlock-chain.md, hud-catch-banner.md
