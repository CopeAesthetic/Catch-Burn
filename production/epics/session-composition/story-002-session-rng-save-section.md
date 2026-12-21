# Story 002: Session rng save section, exact 64-bit round trip

> **Epic**: Session & Composition
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: none (architecture module; ADR-0002 is the design record)
**Requirement**: `TR-session-composition-???` — no TR exists: this module has no GDD. Traces to ADR-0002 Decision 5 (saved streams) and ADR-0008 Decision 3 (plain values).
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — nothing is registered for this system)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time (with ADR-0008: Save Section Registry and State Ownership for the plain-value rule)
**ADR Decision Summary**: The `catch` and `wait` streams are saved, so a reload repeats the same rolls. Session exposes `rng_section()` and `restore_rng(section)`; `Main` registers them with SaveRegistry at build step 5, so Session never calls SaveRegistry. Seeds and states are full 64-bit values and must round-trip exactly, as strings, never as JSON numbers.
**ADR Version**: 2026-12-14 (ADR-0002); 2026-12-16 (ADR-0008)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: ADR-0002 verification item 1 is a rule for this story: `RandomNumberGenerator.state` read and written back resumes the exact same sequence on 4.7.2 (NOT SOURCEABLE locally). If it fails, ADR-0002 is revised before any save story. ADR-0008 verified on 4.7.2: every JSON number parses as `float`, exact only to 2^53; `StringName` keys come back as `String`.

**Control Manifest Rules (this layer)**:
- Required: `to_plain` returns only plain values; a 64-bit value is a decimal `String`. Every round-trip test passes the snapshot through `JSON.stringify` (full precision) and `JSON.new().parse()` before restore.
- Forbidden: Never store a 64-bit value (seed, RNG state) as a JSON number; `StringName` keys read back from a save arrive as `String` and must be converted.
- Guardrail: the `rng` world section budget is 512 bytes (ADR-0008 D6).

---

## Acceptance Criteria

*From ADR-0002 Decision 5, its Validation Criteria and verification item 1, and ADR-0008 Decision 3, scoped to this story:*

- [ ] `rng_section()` returns only plain values: for each saved stream (`catch`, `wait`) its `seed` and `state` as decimal strings, and nothing for `audio`; its canonical JSON is at most 512 bytes.
- [ ] After `restore_rng(section)`, a stream resumes the exact same sequence it would have drawn without the save, including seeds and states above 2^53 and below 0, through a string round trip and through `JSON.stringify` (full precision) then `JSON.new().parse()`.
- [ ] `restore_rng` sets `seed` first and `state` second (setting `seed` resets the state), and only a value read from `state` is ever written back to it; stream names read back as `String` are converted to `StringName`.

---

## Implementation Notes

*Derived from ADR-0002 Decision 5 and its Implementation Guidelines:*

- The section holds each saved stream's `seed` and `state`. Store them as decimal strings (or via `var_to_str`); never as JSON numbers, which come back as floats and lose precision above 2^53.
- Session is built before SaveRegistry and only calls modules built earlier, so it never registers the section itself. This story only provides `rng_section() -> Dictionary` and `restore_rng(section: Dictionary) -> void`; story 009 wires them into SaveRegistry from `Main`.
- Which streams are saved comes from the `saved` flag given to `register_stream` (story 001).
- Do not use a draw counter as a fallback for `state`: bounded draws such as `randi_range` may use rejection sampling and advance the state more than once.
- Tests free any `Session` they build.

---

## Out of Scope

*Handled by neighbouring stories — do not implement here:*

- Story 001: seeds, streams, `register_stream`
- Story 009: registering the section with SaveRegistry (`Main`, step 5)
- Save files, slots and encoding (ADR-0012, Accepted 2026-12-16)

---

## Files

*The code and test files this story creates or changes. `/dev-story` replaces the list with the files it changed; `/story-done` checks scope against it.*

- src/session/session.gd
- tests/unit/session/session_rng_section_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*Governed by `qa.level` (standard).*

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/session/session_rng_section_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/session-composition/story-001-session-players-and-stream-seeds.md`
- Unlocks: `production/epics/session-composition/story-009-mvp-build-order-and-boot-tail.md`
