# Story 002: Plain values and the canonical form

> **Epic**: Save/Load (Repack)
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/save-load.md` (rule 9)
**Requirement**: `TR-save-load-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0008: Save Section Registry and State Ownership
**ADR Decision Summary**: A plain value is `null`, `bool`, `int` (|n| ≤ 2^53), finite `float`, `String`, `Array` of plain values, or `Dictionary` with `String` keys and plain values. No `Object`, `Resource`, `NodePath`, `StringName`, vectors, `Callable` or packed arrays; a 64-bit value is a decimal `String`. `is_plain` checks `typeof`, since a round trip can't catch a `StringName`. The canonical form is `JSON.stringify(value, "", true, true)` parsed back with `JSON.new().parse()`, with every integral `float` within ±2^53 turned back into an `int`. Sizes and test equality use it. `section_size` is the UTF-8 byte length of the canonical string.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW
**Engine Notes**: Verified on 4.7.2: with `full_precision` every float round-trips exactly; every number parses as `float`, exact to 2^53; NaN becomes `null`, INF invalid JSON; `StringName` comes back `String` and `&"a" == "a"` is true; non-String keys are stringified silently; `{"n": 1} != {"n": 1.0}`.

**Control Manifest Rules (this layer)**:
- Required: Tests parse with `JSON.new().parse()` and compare canonical forms.
- Forbidden: Never let `to_plain` return a node, `StringName`, vector, NaN, INF or a 64-bit JSON number. Never compare saves with raw `==`.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From ADR-0008 Decision 3 and Validation Criteria, and GDD AC-11, scoped to this story:*

- [ ] `is_plain` accepts every allowed type and refuses a `StringName` (value or key), a `Vector2`, a node, a `Resource`, a non-String key, NaN, INF and an int beyond 2^53, naming the path of the first bad value.
- [ ] `canonical()` of `{"b": 1, "a": [2.0, 0.1]}` sorts keys, keeps 0.1 exact and returns `2` as an `int`; an `int` written into a section comes back integral after `JSON.stringify` (full precision) and `JSON.new().parse()`.
- [ ] **AC-11 (registry check):** a debug `snapshot()` runs `is_plain` on every section and lists each section and field it inspected; a section with an engine object fails with its name.
- [ ] `section_size(name, player)` returns the UTF-8 byte length of the section's canonical string.

---

## Implementation Notes

- ADR-0008's guidelines say both "never `JSON.parse_string`" and, in one line, "pass the snapshot through `JSON.parse_string`". Follow `JSON.new().parse()` (Decision 3 and the test rule); ask for the ADR line to be corrected.
- `canonical` is static and pure; make it the one place that walks values.

---

## Out of Scope

- Story 003: the snapshot that uses it
- ADR-0012: the encoding on disk

---

## Files

- src/save/save_registry.gd
- tests/unit/save_registry/save_registry_plain_values_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/save_registry/save_registry_plain_values_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/save-load/story-001-section-registration.md`
- Unlocks: `story-003-new-game-snapshot-and-slots.md`, `story-006-budgets-and-fill-test.md` (in `production/epics/save-load/`)
