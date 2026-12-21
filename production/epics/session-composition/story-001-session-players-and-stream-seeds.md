# Story 001: Session players, stream seeds and FNV-1a derivation

> **Epic**: Session & Composition
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: none (architecture module; ADR-0002 is the design record)
**Requirement**: `TR-session-composition-???` — no TR exists: this module has no GDD. Traces to ADR-0002 Decision 3 (int slots) and Decision 5 (named dice streams).
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — nothing is registered for this system)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time
**ADR Decision Summary**: Session is built first and holds the player list (`int` slots, 0 = host), plus one dedicated, injectable `RandomNumberGenerator` per named stream (`&"catch"`, `&"wait"`, `&"audio"` at MVP). Each stream's seed is derived in our own code (FNV-1a over the stream name, XOR a master seed drawn from the clock), never from `hash()`.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used (`Node`, `RandomNumberGenerator`, `Dictionary`) are unchanged since 4.0 (LOW)
**Engine Notes**: Verification items 4 and 5 of ADR-0002 are rules for this story: GDScript `int` multiplication wraps at 64 bits (so FNV-1a gives the published vectors), and typed `Dictionary[K, V]` (4.4) works for the seed map. Neither is sourceable from the local engine reference. Since 4.7, a test fake overriding a typed method needs an explicit `return` of the declared type.

**Control Manifest Rules (this layer)**:
- Required: Dice come from `Session.rng(stream)`; seeds derive from FNV-1a over the stream name in our own code. Tests build `Session` with fixed per-stream seeds.
- Required: Players are `int` slots (0 = host); every per-player method, event and save record carries the slot.
- Forbidden: Never create your own `RandomNumberGenerator` or call global `randf`/`randi` for game dice.
- Guardrail: Game-time ticks cost one `game_dt` call per ticking module per frame, negligible against 16.67 ms.

---

## Acceptance Criteria

*From ADR-0002 Decisions 3 and 5, its Validation Criteria and its Verification Required items 4 and 5, scoped to this story:*

- [ ] With fixed `stream_seeds` in `SessionConfig`, `rng(&"catch")` and `rng(&"wait")` give the same draws on every run, and drawing from `&"wait"` never changes the `&"catch"` sequence.
- [ ] Each stream's seed is `FNV-1a-64(String(stream).to_utf8_buffer()) XOR master_seed`, computed in our code (offset basis written as `-3750763034362895579`); the hash matches a published FNV-1a 64-bit test vector, which also proves `int` multiplication wraps at 64 bits on 4.7.2.
- [ ] With empty `stream_seeds`, the master seed is drawn from `Time.get_unix_time_from_system()` mixed with `Time.get_ticks_usec()` and is the only nondeterministic input; `&"catch"`, `&"wait"` and `&"audio"` exist at MVP, and `register_stream(stream, saved)` adds another at build time only. `stream_seeds` is a typed `Dictionary[StringName, int]` and works on 4.7.2.
- [ ] In solo, `players()` returns `[0]`, `local_player()` is `0`, `is_host()` and `is_solo()` are true, `HOST` is `0` and `WORLD` is `-1`.

---

## Implementation Notes

*Derived from ADR-0002 Decisions 3 and 5 and its Implementation Guidelines:*

- `class_name Session extends Node` with `const HOST: int = 0` and `const WORLD: int = -1`. `setup(config: SessionConfig)` seeds each stream; tests pass fixed seeds. `SessionConfig` is a `RefCounted` with `stream_seeds: Dictionary[StringName, int]` and `defer_commands: bool` (the latter is used by story 004).
- The seed derivation must not use `hash()`: its value may change between engine versions. Write the FNV-1a loop in GDScript over `String(stream).to_utf8_buffer()`; the offset basis `0xcbf29ce484222325` exceeds `INT64_MAX`, so use its signed literal `-3750763034362895579`. Unit-test the hash against a published vector.
- `catch` and `wait` are host streams whose state is saved (story 002); `audio` is local and never saved. `register_stream(stream, saved: bool)` records which is which; story 002 reads that flag.
- A module that rolls dice takes the generator from `Session.rng` (or as a parameter, for pure content functions) and never creates its own.
- A slot is runtime only. Per-player state elsewhere is a `Dictionary` keyed by slot inside the owning module; this story only provides the player list.
- Tests that construct `Session` (a `Node`) must free it (`auto_free`), or gdUnit4 exits 101 for orphan nodes.

---

## Out of Scope

*Handled by neighbouring stories — do not implement here:*

- Story 002: `rng_section()` / `restore_rng()` and the exact 64-bit round trip
- Story 003: `game_dt`, `stop_time`, `resume_time`
- Story 004: `GameCommand`, `register_command`, `request`
- Story 005: `Main` constructing Session

---

## Files

*The code and test files this story creates or changes. `/create-stories` lists the planned ones; `/dev-story` replaces the list with the files it changed; `/story-done` checks scope against it.*

- src/session/session.gd (master seed, `derive_seed`, `draw_master_seed`, `close_registration`, error paths, doc comments)
- src/main/main.gd (one line: `session.close_registration()` at the end of the build)
- tests/unit/session/session_streams_test.gd (new, 11 tests)
- tests/unit/session/session_time_test.gd (its two stream tests moved to session_streams_test.gd)
- docs/architecture/adr-0002-game-composition-session-and-game-time.md (Key Interfaces: `close_registration`)
- src/session/session_config.gd unchanged (already matched)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*Governed by `qa.level` (standard).*

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/session/session_streams_test.gd` — must exist and pass

**Status**: [x] Created 2026-12-16; 11/11 pass (full suite 35/35, `commands.test`); headless boot clean

---

## Dependencies

- Depends on: None (the first story; it needs the test framework from `/test-setup`)
- Unlocks: `production/epics/session-composition/story-002-session-rng-save-section.md`, `story-003-game-time-and-time-stops.md`, `story-004-game-command-request-seam.md`, `story-005-main-composition-root.md`, `story-008-services-bundle-and-bind.md`
