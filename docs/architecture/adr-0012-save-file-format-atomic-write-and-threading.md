# ADR-0012: Save File Format, Atomic Write and Threading

## Status
Accepted

## Date
2026-12-16

## Last Verified
2026-12-16

## Decision Makers
Drafted by technical-director with `/architecture-decision` in a non-interactive run the owner pre-approved (2026-12-16: "write every ADR listed as not yet written"). No owner choice has been taken on this ADR yet. Every decision marked **Owner-confirmed default (2026-12-16):** was taken as the recommended option and must be confirmed or changed at acceptance (`/architecture-decision accept ADR-0012`).

Accepted 2026-12-16 by the owner, as written: every default this ADR proposed for the owner to confirm is confirmed, and each is now marked *Owner-confirmed default (2026-12-16)*. Engine-specialist validation was not run (lean review mode).

Amended 2026-12-16 on the acceptance of ADR-0015: from Alpha the profile folder takes `NetTransport.local_steam_id()`, and an existing `offline` folder is offered for import once (ADR-0015 point 7).

## Summary
Save/Load (Approved) leaves its file format, checksum and off-thread write to an ADR (Open Question 4), and ADR-0008 built only the in-memory section registry, so the Vertical Slice has no envelope, slots, safe write, save moments, quit queue or play time. This ADR wraps `SaveRegistry` in a `SaveLoad` Foundation module: one canonical-JSON file per slot behind a one-line head (magic, envelope version, SHA-256, byte length), three slots plus one backup each under a per-profile folder, a write that goes to `.tmp`, is read back and verified, then rotated in with renames to empty names only, all on one worker `Thread` that receives a finished, deep-copied plain-value snapshot; it also fixes the three save moments, the quit queue, Formula 2's play time in the header and the guest-record cap on the registry's record map.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (stable, official), GDScript |
| **Domain** | Core (persistence, file I/O, threading) |
| **Layer** | Foundation |
| **Knowledge Risk** | MEDIUM. File I/O, `Thread`, `HashingContext` and `JSON` all predate the cutoff, and the only listed post-cutoff change (4.4: `FileAccess.store_*` return `bool`) is handled. But threaded file writes, rename semantics and `flush` durability are **NOT SOURCEABLE** in the local reference (architecture.md, NOT SOURCEABLE row 2: "threaded file writes"); every one is a verification item below |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md` (4.4 `FileAccess.store_*` return `bool`), `deprecated-apis.md`, `current-best-practices.md`; no `modules/core.md` exists. ADR-0002 (teardown, `auto_accept_quit`), ADR-0005 point 9 (tmp-then-rename settings file; "whether Windows renames over an existing file atomically is NOT SOURCEABLE"), ADR-0007 (transitions, `transition_finished`), ADR-0008 (snapshot shape, canonical form, budgets; verified JSON facts) |
| **Post-Cutoff APIs Used** | `FileAccess.store_buffer()` returning `bool` (4.4, sourced in `breaking-changes.md`). Typed `Dictionary[K, V]` (4.4) in `SaveLoadConfig`. Nothing from 4.5–4.7 |
| **Verification Required** | **All NOT SOURCEABLE locally; each is checked in the first story named, on 4.7.2, macOS (M1 min-spec) and Windows before outside testers.** (1) `Thread.start(callable)` / `is_alive()` / `wait_to_finish()` run a GDScript `Callable` on a worker and return its value; story 011. (2) `JSON.stringify(value, "", true, true)`, `JSON.new().parse()`, `HashingContext` (`HASH_SHA256`), `String.to_utf8_buffer()`, `FileAccess` and `DirAccess` are safe to call from that worker while the main thread runs the game, given the worker touches no `Object` the main thread uses; story 011. (3) `DirAccess.rename_absolute(from, to)` to a name that does **not** exist succeeds on macOS (APFS) and Windows (NTFS); this ADR never relies on rename over an existing file; story 011. (4) `FileAccess.flush()` and `close()` make the bytes readable by a fresh `FileAccess.open(READ)` in the same process (durability across power loss is not claimed); story 011. (5) `FileAccess.open()` on a read-only folder returns `null` and `FileAccess.get_open_error()` reports it; `store_buffer` returns `false` on a full disk (test hook); story 011 (AC-12). (6) `Dictionary.duplicate(true)` of a 0.6 MB plain snapshot costs ≤ 4 ms on the M1 (the main-thread share of the frame budget); story 013 (AC-25). (7) `OS.get_user_data_dir()` / `user://` resolve to the per-user application folder on macOS and Windows; story 008. (8) `ProjectSettings.get_setting("application/config/version")` returns the build's version string in an exported build; story 012. (9) Closing the window while the worker is writing: `Main.shutdown()`'s `wait_to_finish()` blocks until the write ends and the process then exits cleanly; story 010 |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0002 (Accepted): step 5, `Main.shutdown()` and `teardown()`, `auto_accept_quit = false`, `Session.stop_time` reasons. ADR-0003 (Accepted): `overnight_started`, `load_started`, `load_finished`, `transition_finished`. ADR-0004 (Accepted): the tuning file and knob schema. ADR-0007 (Accepted): `register_transitions`, back to the menu, the `area` section. ADR-0008 (Accepted): `snapshot()`, `restore()`, canonical form, record fields, budgets. ADR-0013 (Accepted): Repack's read-then-load order and the Start/Repack/back-to-menu Holds. ADR-0015 (Accepted): Steam IDs and the profile folder at Alpha, joins and leaves |
| **Enables** | Save/Load stories 008–014; Main Menu & Intro's slot screens (TR-main-menu-intro-003); Scene Flow stories 015–017 (Start's first save, Repack's read, back to the menu); Day, Night & Sleep's wake-up save at the Vertical Slice |
| **Blocks** | `production/epics/save-load/story-008` to `story-014` (014 also waits on ADR-0015); `production/epics/scene-flow-loading/story-015`, `story-016`; the Main Menu & Intro slot-list stories |
| **Ordering Note** | No build step moves. `SaveLoad` is built at step 5 with the `SaveRegistry` it wraps. At the Vertical Slice `Main` no longer calls `new_game()` after the build: registration closes at the end of the build, and Start (`new_game()`) or Repack (`restore()`) runs in its transition's Hold (ADR-0013) |

## Context

### Problem Statement
ADR-0008 decided what a save contains (sections, records, plain values, budgets) and built it in memory for the MVP (owner decision D1). The Vertical Slice must write it to disk under Save/Load's rules: three slots per user (rule 1), saves only at three moments (rule 5), a quit queue (rule 6), a write that is never half-done with one backup and a checksum (rules 10–11), a header the slot list can show (rule 8; Main Menu & Intro rules 6, 13), play time that ignores pauses and laptop sleeps (Formula 2), and a cap on guest records (Formula 1). The write must finish within 1 s at the worst-case size and never push a frame past 16.67 ms on the min-spec M1 (AC-25; platform decision P2). Save/Load Open Question 4 asks how; ten Save/Load stories are Blocked on the answer.

### Constraints
- ADR-0008's snapshot is plain values whose canonical form is sorted, full-precision JSON; every JSON number parses as `float`; 64-bit values are decimal strings.
- ADR-0002: no autoloads; quit-time work only in `teardown()`, called by `Main.shutdown()`; a thread receives a finished plain-value snapshot, never a live object (architecture.md, Data Flow).
- ADR-0005 already writes `settings.json` with tmp-then-rename and found Windows rename-over-existing NOT SOURCEABLE.
- MVP uses no Steam API (architecture.md, NOT SOURCEABLE row 3); Steam IDs and Steam user folders arrive with ADR-0015 (Alpha).
- Budget: < 2 MB, ≤ 1 s, no frame > 16.67 ms at 1 host + 24 guest records of 20 KB plus the declared world sections (AC-25).

### Requirements
- The envelope: header (format version, game version, slot summary, no host id), world sections, player records with host flag, Steam ID, `last_seen_s`, `left_day` (rule 8; TR-save-load-002).
- Save only at wake-up, Turn & Burn and a quit request; none in the overnight (except the wake-up save) or a load (except Start's first save); the quit queue (rules 5–6; TR-save-load-003).
- Never half-written: beside, read back, replace, one backup, checksum; ≤ 2 MB, ≤ 1 s, no frame > 16.67 ms (rules 10–11, AC-25; TR-save-load-004).
- Guest record cap and least-recently-seen eviction (Formula 1, rule 18; TR-save-load-006).
- Play time with a 1 s per-frame cap, not while paused (Formula 2; TR-save-load-007).
- Slot summaries and Damaged and newer-version states for the menu (TR-main-menu-intro-003).

## Decision

**1. `SaveLoad` wraps `SaveRegistry` at step 5.** `SaveLoad` is a Foundation `Node` (it ticks and owns a thread) built at step 5 right after the `SaveRegistry` it holds; modules keep registering sections on the registry exactly as ADR-0008 says, and nothing that registers a section changes. `SaveLoad` owns the slots, the files, the worker thread, the save moments, the quit queue, play time and the guest-record cap. It is the only code that touches `user://saves/`. Its state follows the GDD's table: `NO_SAVE`, `LOADING`, `IN_PLAY`, `SAVING`. At the MVP it is not built (D1 stands); `Main` keeps calling `new_game()` on the registry.

**2. The file: one head line and a canonical-JSON body.**
```
CNBSAVE <envelope> <sha256-hex> <body_bytes>\n
<body: UTF-8 canonical JSON of { "header": {…}, "save": <SaveRegistry.snapshot()> }>
```
- `envelope` is this ADR's file version (starts at 1); the body's `save.format` stays ADR-0008's registry version. A file whose `envelope` or `format` is newer than the build is refused as "newer version" (rule 11) without parsing the body further.
- `sha256-hex` is SHA-256 (`HashingContext`) of the body bytes; `body_bytes` is their count. The checksum detects damage, not tampering.
- The body is `JSON.stringify(body, "", true, true)` (compact, sorted keys, full precision; ADR-0008 point 3). **Owner-confirmed default (2026-12-16):** plain UTF-8 JSON, no compression and no obfuscation. The AC-25 worst case is about 0.6 MB (25 × 20 KB records + the ~101 KB of declared world sections), a third of the 2 MB cap, so compression buys nothing that is needed; readable saves make support and the AC-11 scan simple. The cost: a player can hand-edit a save (and a host can edit guests' records). Compressing later is an envelope bump with an upgrade, not a rewrite.
- `header`: `{ "game_version": String, "summary": { "day_number": int, "area_id": String, "pond_id": String, "play_time_s": float, "saved_unix": int } }`. `day_number` and `area_id` are copied from the `day` and `area` world sections when the save is built; `pond_id` is `""` until Pond & Area Travel registers it; `saved_unix` is `Time.get_unix_time_from_system()` for display only (it decides nothing: Formula 1 uses `last_seen_s`). No host id (rule 8).
- `play_time_s` lives in the header, not a section, because the slot list must show it without restoring a save (point 9).

**3. Slots and the profile folder.** `user://saves/<profile>/slot_<n>.save`, `slot_<n>.bak` and, during a write only, `slot_<n>.tmp`, for `n` in 1..`save_slot_count` (3). **Owner-confirmed default (2026-12-16):** at the Vertical Slice `<profile>` is always `offline` (no Steam API before Alpha; Save/Load edge case "no Steam user"); from Alpha (ADR-0015) it is the signed-in Steam ID as a decimal string, and `offline` when none is signed in. Moving an `offline` folder into a Steam folder at Alpha is ADR-0015's migration. Steam Cloud (GDD Open Question 2) stays open; the layout keeps one folder per user under `user://`, which Steam Auto-Cloud can sync by path if the owner chooses it. The folder is created only by the first write (AC-27). Delete removes `.bak` first, then `.save` (Main Menu & Intro rule 15).

**4. Never half-written: the write sequence.** All file work runs on the worker (point 6):
1. Write `slot_n.tmp`: `FileAccess.open(WRITE)`, `store_buffer(head + body)`, check the `bool`, `flush()`, `close()`. Any failure → delete the tmp if it exists, report `ERR_FILE_CANT_WRITE`.
2. **Read back**: reopen `slot_n.tmp`, parse the head line, check the byte count and SHA-256 of the body as read, and that the body parses (`JSON.new().parse()`). Any mismatch → delete the tmp, report a failure.
3. **Rotate**, with renames only to names that do not exist (verification item 3): delete `slot_n.bak` if present; rename `slot_n.save` → `slot_n.bak` if present; rename `slot_n.tmp` → `slot_n.save`. For **New Sesh's first save** (rule 2) the old `.bak` and `.save` are deleted instead of kept, then the tmp is renamed.
4. Report `OK`.
A failure at step 1 or 2 leaves `.save` and `.bak` untouched (rule 10). A crash between the two renames of step 3 leaves `.bak` (the previous save) and `.tmp`, with no `.save`; per the GDD edge case the next start deletes any `.tmp` **without reading it**, and the slot loads its backup with "Loaded the backup from Day N" (rule 11). The newest save is lost only in that window of two renames; this is accepted. A crash inside New Sesh's step 3 leaves the slot empty (the old game was being replaced; the new one is seconds old).

**5. Loading checks before it trusts.** `read_slot(n)` (worker): if `.save` is missing or fails the head, length, SHA-256 or JSON parse, try `.bak` the same way; a newer `envelope` or `format` in either is **Newer** (refused, never falls back to an older backup, rule 11); both failing is **Damaged**. On the main thread `SaveLoad` then calls `registry.restore(save)` (ADR-0008 point 7). If restore fails (an upgrade returns `null`, a `from_plain` errors) and the failing file was `.save`, it reads `.bak` and restores that instead (restore touches every registered section, so a second restore overwrites a partial one); if that fails too, the slot is Damaged and the caller discards the session. When the backup was used, the notice "Loaded the backup from Day N" is posted on the first Gameplay frame and the **promotion** (copy `.bak` over the damaged `.save`, by the same tmp, read-back and rename steps) runs on `transition_finished` of that Repack, never inside it (rule 11; Scene Flow AC-35). A host's Steam ID found on a guest record drops that record with one warning (AC-32; Alpha, ADR-0015). A guest record with no `left_day`, or one above the save's `day_number`, takes `day_number` (one warning for the value above), as ADR-0008's restore is extended to do.

**6. One worker `Thread`, fed a finished snapshot.** `SaveLoad` owns one `Thread`, started per job and joined when it ends; one job runs at a time. A job is a `SaveJob` (`RefCounted`) holding only plain values: the kind (`WRITE`, `READ`, `SUMMARIES`, `PROMOTE`, `DELETE`), the slot, the profile path and, for a write, the body. **The hand-off:** on the main thread `SaveLoad` calls `registry.snapshot()`, then `duplicate(true)` on the result (a section's `to_plain` may return its own arrays by reference), adds the header, and hands that dictionary to the job; from then on only the worker touches it. The worker stringifies, hashes, writes, reads back and rotates. `SaveLoad.tick()` checks `is_alive()` each frame and, once false, calls `wait_to_finish()` for the result and runs the job's `on_done` Callable on the main thread. The worker never calls a module, raises an event or touches a `Node`. **Budget split** (AC-25): the main thread's snapshot plus deep copy ≤ 4 ms at the worst case (verification item 6), the worker's whole job ≤ 1 s. If item 6 fails, the fallback is to build the snapshot one record per frame: every save moment runs with game time stopped and input in Cutscene / Loading or the save's own state (rules 5–6, States table), so state cannot change between those frames.

**7. Save moments.** Exactly three callers may start a write, plus Start's first save:
- **Wake-up:** Day, Night & Sleep's overnight `on_hold`, after step 4, calls `save_load.save_wake_up(on_done)` and waits for `on_done(ok)` before `wake_in_bed`'s place and `release` (the 1.0 s share of the overnight budget). At MVP the same Callable is the in-memory snapshot and calls `on_done(true)` at once (Save/Load story 009 note). A failure shows "Couldn't save" once and play continues (rule 10).
- **Turn & Burn:** `save_load.turn_and_burn()` (the phone, Vertical Slice): `stop_time(&"save")`, write, then on success ask Scene Flow for back to the menu through the registered `request` (ADR-0007 point 9); on failure the notice offers Try again / Quit without saving.
- **Quit request:** point 8.
- **Start's first save:** `save_load.save_first(slot, on_done)`, called by Main Menu & Intro as the last act of Start's Hold (Scene Flow rule 12), written with New Sesh's rotation (point 4). A failure does not fail the Start.
A request while `SAVING` joins the running job (its `on_done` is queued on the same result); a second write never starts (States table, AC-26). `SaveLoad` refuses a write outside these moments (`ERR_UNAVAILABLE`, logged), and refuses every write between `load_started` and its `load_finished` except Start's first save (rule 6).

**8. The quit queue.** `Main`'s `NOTIFICATION_WM_CLOSE_REQUEST` handler no longer calls `shutdown()` directly: it calls `settings_input`'s rule 20 forced exit (ADR-0005), then `save_load.on_quit_requested()`, and `SaveLoad` calls `Main`'s `exit_game: Callable` (given in `setup`) when the quit may proceed, which runs `Main.shutdown()` (ADR-0002) unchanged. `SaveLoad` decides from its own state and what it has heard (`overnight_started`, `load_started`/`load_finished`, `transition_finished`, and its own roles as Repack's owner and back to the menu's requester):

| Situation when the quit arrives | What happens (Save/Load rules 5–6) |
|---|---|
| `NO_SAVE` (menu, a slot `LOADING`, Start before its first save begins, a Repack from request to fade up, back to the menu, a failed Repack's fade up) | Exit at once, nothing written |
| `IN_PLAY`, no transition, or a push-off / climb-out | Write as Turn & Burn, then exit |
| The overnight, before or during the wake-up save | Queued: the handover finishes, the wake-up save is the quit's save, then exit without the fade up (`SaveLoad` calls `exit_game` from the wake-up save's `on_done`, before `release`) |
| The overnight ends Aborted (`transition_finished(…, &"overnight", false)`) with a quit queued, or a quit arrives in that fade up | Exit, nothing written |
| A Travel (cutscene, load, fades) | Queued until its `transition_finished` (ok or failed), then write and exit |
| `SAVING` (any write, Start's first save included) | The write finishes, then exit; if Start's first save fails, exit silently |
| "Couldn't save" up with Try again / Quit without saving | Counts as Quit without saving |
| A backup promotion running | The copy finishes, then the rules above |
A queued quit is timed on the wall clock (`Time.get_ticks_msec()`, like ADR-0007's watchdog) and exits without saving at `quit_wait_cap_s` (10 s). **Owner-confirmed default (2026-12-16):** the cap stays 10 s until Save/Load Open Question 5 (does Steam's Exit Game or the Deck overlay kill the process sooner) is measured on Steam at Alpha; macOS and Windows window-close never kill the process (`auto_accept_quit = false`). Scene Flow Open Question 12 (a Travel longer than the cap) stays with Pond & Area Travel.

**9. Play time (Formula 2).** `SaveLoad.tick(delta)` is called by `Main._process` with the **real** `delta` and adds `min(delta, play_dt_cap_s)` to the in-memory `play_time_s` while `IN_PLAY` (overnight, loads and cutscenes included) and while `Session.has_stop(&"settings")` is false (the solo pause, ADR-0005 point 8). Play time is not game time and decides no gameplay, so this is not an exception to ADR-0002's one-game-time rule; it is the second module, after Scene Flow, that reads real `delta`, and the rule names it. `Session.has_stop(reason) -> bool` is a one-line query added to ADR-0002's `Session` (Migration Plan). `play_time_s` is written to the header at each save and read back on restore; a new game starts at 0.

**10. Guest records (Formula 1) on the registry's record map.** `SaveRegistry.evict_for_join(present: Array[String], cap: int) -> Array[String]` removes, while `guest_count + 1 > cap`, the absent guest record with the lowest `last_seen_s`, ties to the lower Steam ID (compared as decimal strings by length, then lexically, never as numbers), never the host's; it returns the removed keys and logs one warning naming the count. It is a pure function of the records, built and tested at the Vertical Slice (story 014, AC-23) and called by ADR-0015's join at Alpha. `last_seen_s` takes the header's `play_time_s` when a guest leaves or is saved while present; `left_day` takes `day_number` at the same moments (rule 14).

**11. Data.** `res://data/tuning/save_load.json` (ADR-0004, with `SaveLoad.knob_schema()`): `guest_record_cap` (default 24, range 3–64; outside it the value is refused, 24 is used and one warning names the key, AC-23), `quit_wait_cap_s` (10, 5–30), `play_dt_cap_s` (1.0, constant 0.25–5.0), `save_slot_count` (3, fixed for 1.0). The GDD's "save config resource" is this JSON file (ADR-0004).

**12. Slot summaries for the menu.** `save_load.list_slots(on_done)` runs a `SUMMARIES` job: for each slot it applies point 5's file checks (not `restore`) and returns a `SlotInfo` per slot (`state`: `EMPTY`, `OK`, `BACKUP_ONLY`, `DAMAGED`, `NEWER`; the summary of the file that would load, or none). The lists re-read every time they open and never cache from boot (Main Menu & Intro edge case); the pick re-reads the slot (its rule 7). Main Menu & Intro draws the rows; this module owns what they hold. A Damaged or Newer slot with an unreadable header gets no summary (its edge case).

### Architecture Diagram

```
step 5:  SaveRegistry (ADR-0008) ◄── held by ── SaveLoad (Node, this ADR)
                                                  │ tick(real delta): play time; poll worker
save moment (main thread)                         │
  wake-up (DNS on_hold) │ Turn & Burn │ quit │ Start's first save
        └──► SaveLoad: snapshot() → duplicate(true) → + header ──► SaveJob(plain) ──► worker Thread
                                                                       stringify (canonical) → sha256
                                                                       write .tmp → flush → read back → verify
                                                                       del .bak; .save→.bak; .tmp→.save
        ◄── on_done(ok) on the main thread ◄── tick(): !is_alive() → wait_to_finish()

Repack Hold: READ job (.save, else .bak; Newer / Damaged) → area id → ADR-0013 loads the area
             → registry.restore() (main) → [fail: restore .bak] → place → release
             → transition_finished → PROMOTE job if the backup was used

close request → SettingsInput forced exit → SaveLoad.on_quit_requested() → (table, point 8) → Main.exit_game → shutdown()

user://saves/<offline | steam-id>/slot_1.save  slot_1.bak  [slot_1.tmp only mid-write]
```

### Key Interfaces

```gdscript
## Save/Load (Foundation, Vertical Slice). Built at step 5 with the registry it wraps.
class_name SaveLoad extends Node
enum State { NO_SAVE, LOADING, IN_PLAY, SAVING }
enum SlotState { EMPTY, OK, BACKUP_ONLY, DAMAGED, NEWER }
const ENVELOPE := 1
static func knob_schema() -> KnobSchema
func setup(session: Session, events: EventHub, registry: SaveRegistry, knobs: Dictionary,
		exit_game: Callable) -> void                     # exit_game: () -> void, Main's
func tick(delta: float) -> void                          # Main._process, real delta: play time, worker poll
func teardown() -> void                                  # waits for a running job (wait_to_finish)
func state() -> State
func list_slots(on_done: Callable) -> void               # (infos: Array[SlotInfo]) -> void
func new_game(slot: int) -> void                         # Start's Hold: registry.new_game(), play time 0, IN_PLAY
func read_slot(slot: int, on_done: Callable) -> void     # Repack's Hold: (result: Error, area_id: String) -> void
func apply_read() -> Error                               # main thread: registry.restore() of the read (backup on failure)
func save_wake_up(on_done: Callable) -> void             # (ok: bool) -> void; DNS's overnight
func save_first(slot: int, on_done: Callable) -> void    # Start's last act; New Sesh rotation
func turn_and_burn() -> void
func on_quit_requested() -> void                         # Main's close-request handler
func delete_slot(slot: int, on_done: Callable) -> void   # .bak first, then .save
func discard() -> void                                   # back to NO_SAVE (menu, failed Start)
func play_time_s() -> float

class_name SlotInfo extends RefCounted
var slot: int
var state: SaveLoad.SlotState
var summary: Dictionary                                  # header.summary, or {} when unreadable

## SaveRegistry additions (ADR-0008)
func evict_for_join(present: Array[String], cap: int) -> Array[String]   # Formula 1; pure on records
func set_record_seen(record_key: String, play_time_s: float, day_number: int) -> void

## Session addition (ADR-0002)
func has_stop(reason: StringName) -> bool
```

### Implementation Guidelines
- Only `SaveLoad` may read or write under `user://saves/`; no other module opens a save file.
- A save must be written only at wake-up, Turn & Burn, a quit request or as Start's first save; `SaveLoad` must refuse any other write and any write between `load_started` and `load_finished` except Start's first save.
- The worker must receive only a deep-copied plain-value dictionary (`duplicate(true)` of the snapshot plus header) and must never call a module, raise an event, or touch a `Node` or `Resource`.
- The main thread must never touch a dictionary after handing it to a `SaveJob`.
- Every `FileAccess.store_*` return value must be checked (4.4: `bool`); a `false` is a failed write.
- A write must go to `.tmp`, be read back and verified (length, SHA-256, JSON parse), then rotated with renames to names that do not exist; never rename over an existing file and never write `.save` in place.
- A leftover `.tmp` must be deleted on the next slot read without being read.
- A backup promotion must run only after the Repack's `transition_finished`, never inside a Repack.
- A newer `envelope` or `format` must be refused without falling back to an older backup.
- Quit-time waiting must use `Time.get_ticks_msec()` against `quit_wait_cap_s`, never summed `delta`.
- `SaveLoad.teardown()` must `wait_to_finish()` a running job; a running write is never abandoned.
- Steam IDs must be decimal strings in records, file names and comparisons; never JSON numbers or floats.
- Play time must add `min(delta, play_dt_cap_s)` of real `delta` only while `IN_PLAY` and not `has_stop(&"settings")`.
- The slot lists must re-read summaries each time they open; nothing caches them from boot.
- Tests must use a test profile folder under `user://` created and removed by the test, and a hook to fail `store_buffer` and to stop a write after half the bytes (AC-13).

## Alternatives Considered

### Alternative 1: Godot binary `store_var` / `FileAccess.open_compressed`
- **Description**: Serialise the snapshot with `store_var` or a compressed file.
- **Pros**: Smaller; faster to parse.
- **Cons**: Not ADR-0008's canonical JSON, so the MVP round-trip tests stop proving the file; `store_var` can carry objects if misused; unreadable for support and the AC-11 scan; compression is unnecessary at 0.6 MB.
- **Rejection Reason**: The canonical JSON form is already the contract the MVP tests; size is a third of the budget.

### Alternative 2: Write on the main thread
- **Description**: Stringify, hash and write synchronously at each save moment, behind the cover.
- **Pros**: No thread; simplest.
- **Cons**: Stringifying and hashing 0.6 MB plus a read-back on the M1 is likely tens of ms; AC-25 forbids any frame over 16.67 ms even behind black.
- **Rejection Reason**: Fails the frame budget the GDD fixes.

### Alternative 3: `WorkerThreadPool.add_task`
- **Description**: Submit the job to the engine's shared pool.
- **Pros**: No thread object to manage.
- **Cons**: Shares the pool with the engine's own work (including ADR-0013's threaded loads); the quit path needs a join the pool exposes less directly.
- **Rejection Reason**: One dedicated thread is easier to reason about at quit; revisit if verification item 1 fails.

### Alternative 4: Rename over the existing `.save`
- **Description**: `tmp → save` atomically replacing, with the old save copied to `.bak` first.
- **Pros**: No window without a `.save`.
- **Cons**: Rename-over-existing on Windows is NOT SOURCEABLE (ADR-0005); a copy doubles the I/O.
- **Rejection Reason**: Renames to empty names are portable; the window is two renames and recovers to the backup.

### Alternative 5: Checksum by CRC32 or none
- **Description**: A cheaper or no integrity check.
- **Pros**: Less code and CPU.
- **Cons**: GDScript has no built-in CRC32; without a checksum a damaged-but-parsable file loads.
- **Rejection Reason**: `HashingContext` SHA-256 is built in and fast enough off-thread.

## Consequences

### Positive
- Every Save/Load file rule has one mechanism; the MVP registry and its tests carry over unchanged.
- The main thread pays only the snapshot and a deep copy; everything slow is on the worker.
- A crash or full disk never loses more than the last save, and recovers to the backup with the GDD's notice.
- The slot list, Damaged and Newer states come from one file check.
- Saves are human-readable for support.

### Negative
- Saves are editable by players (owner-confirmed default).
- A deep copy of the whole snapshot each save; measured, with a per-record fallback.
- `Main`'s close-request handler changes, and `Session` gains `has_stop`.
- A second real-time module (play time) beside Scene Flow.
- The newest save is lost if the process dies between two renames.

## Risks
- **The deep copy breaks the frame budget** (item 6). *Mitigation:* story 013 measures it at the AC-25 worst case; fallback to one record per frame behind the stopped game.
- **A GDScript call on the worker is not thread-safe** (item 2). *Mitigation:* the worker touches only plain values, `JSON`, `HashingContext`, `FileAccess` and `DirAccess`; story 011 runs 1,000 writes under a running game with a race detector build if available.
- **Windows rename fails while antivirus holds the file.** *Mitigation:* a failed rename is a failed write (old files untouched); Try again; measured on Windows before outside testers.
- **`flush` does not reach disk before power loss.** *Mitigation:* not claimed; the read-back proves the bytes, the backup covers the rest.
- **Steam Exit Game kills the process before `quit_wait_cap_s`** (GDD OQ5). *Mitigation:* measured at Alpha with ADR-0015; the cap is a knob.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| save-load.md | Envelope: header, world sections, player records with host flag, Steam ID, `last_seen_s`, `left_day` (rule 8; TR-save-load-002, provisional ID) | Point 2 wraps ADR-0008 point 4's snapshot |
| save-load.md | Save only at wake-up, Turn & Burn, quit; none in the overnight or a load; quit queue (rules 5–6; TR-save-load-003, provisional ID) | Points 7, 8 |
| save-load.md | Never half-written; one backup; checksum; ≤ 2 MB, ≤ 1 s, no frame > 16.67 ms (rules 10–11, AC-25; TR-save-load-004, provisional ID) | Points 2, 4, 5, 6 |
| save-load.md | Guest record cap and eviction (Formula 1, rule 18; TR-save-load-006, provisional ID) | Point 10 (joins: ADR-0015) |
| save-load.md | Play time, 1 s per-frame cap, not when paused (Formula 2; TR-save-load-007, provisional ID) | Point 9 |
| save-load.md | Slots under the Steam user; offline folder (rule 1, edge cases, AC-1, AC-27, AC-29) | Point 3 (Steam folder at Alpha) |
| main-menu-intro.md | Slot summaries, Damaged and newer-version states (TR-main-menu-intro-003, provisional ID) | Point 12 |
| scene-flow-loading.md | Start's first save as Hold's last act; Repack writes nothing; promotion after `transition_finished` (rules 9, 12; AC-32, AC-33, AC-35) | Points 5, 7, 8 |
| day-night-sleep.md | The wake-up save after step 4, before the wake (rule 8; AC-17, AC-22's 1.0 s) | Point 7 |

## Performance Implications
- **CPU**: Main thread: snapshot + deep copy ≤ 4 ms per save at the worst case (verification item 6); `tick` is a few comparisons. Worker: ≤ 1 s per save at the worst case, off the frame.
- **Memory**: Two copies of the snapshot while saving (about 1.2 MB at the worst case) plus the body string; freed when the job ends.
- **Load Time**: Repack's read (worker) plus `restore` (main thread) sit inside Repack's Hold alongside ADR-0013's area load.
- **Network**: None. Guest records arrive through ADR-0015.

## Migration Plan
No save code beyond ADR-0008's registry exists. When this ADR is Accepted, in the same changeset:
- ADR-0002: `Session.has_stop(reason)`; `Main`'s close-request handler calls Settings & Input's forced exit, then `SaveLoad.on_quit_requested()`, which calls `Main.exit_game` → `shutdown()`; the real-`delta` module list names `SaveLoad.tick` (play time) beside Scene Flow.
- ADR-0008: `evict_for_join`, `set_record_seen`; `restore` clamps a missing or too-high `left_day` (rule 11); at the Vertical Slice `Main` closes registration at the end of the build and Start/Repack call `new_game`/`restore` (ADR-0013).
- ADR-0007 / Day, Night & Sleep: the wake-up save is `save_load.save_wake_up(on_done)` and the overnight waits for `on_done` before the wake.
- save-load.md: Open Question 4 closed (this ADR); "save config resource" reads `data/tuning/save_load.json`.
- architecture.md: Required ADRs row 11 written (Accepted); NOT SOURCEABLE row 2's "threaded file writes" points here; Save and load path (§5) names the file.
- Stories 008–014: add ADR-0012 to their ADR fields once Accepted.

## Validation Criteria
- Unit (`tests/unit/save_load/`): head line round trip; one changed byte → backup with notice; both changed → Damaged; envelope or format newer → Newer, no fallback; read-only folder → old files unchanged, notice (AC-12); write stopped halfway by hook → old save loads, `.tmp` deleted unread (AC-13); New Sesh rotation leaves no old backup (AC-2, AC-31); Delete order (AC-4); quit table, every row (AC-8, AC-26, AC-33) with fake transitions; play time (AC-24); eviction (AC-23); summaries (AC-27).
- Integration: wake-up save after `day_started`, before the fade up, exactly one write (AC-5); Turn & Burn and close request saves (AC-6, AC-7).
- Measured (story 013, `production/qa/evidence/`): AC-25 on the M1 and a min-spec Windows PC: file < 2 MB, worker ≤ 1 s, no frame > 16.67 ms, main-thread share ≤ 4 ms.
- Scan: no `FileAccess`/`DirAccess` on `user://saves` outside `src/save/`; no `store_*` call whose return is ignored.

## Related
- ADR-0002 (teardown, Session), ADR-0003 (events), ADR-0004 (tuning file), ADR-0005 (settings file's tmp-then-rename), ADR-0007 (transitions), ADR-0008 (registry, snapshot, canonical form)
- ADR-0013 (Repack's read-then-load; Start's and back to the menu's Holds), ADR-0015 (Steam profile folder, joins, leaves, host Steam ID on a guest record)
- GDDs: save-load.md, main-menu-intro.md, scene-flow-loading.md, day-night-sleep.md, settings-input.md
- architecture.md: Required ADRs row 11, QQ-05, NOT SOURCEABLE row 2
