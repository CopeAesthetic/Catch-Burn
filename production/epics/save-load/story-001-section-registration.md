# Story 001: Section definitions and registration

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
**ADR Decision Summary**: `SaveRegistry` is a Foundation `RefCounted` built at step 5. `register_section(def: SectionDef)` takes one section per call, in the owner's `setup`. `SectionDef` holds `name`, `scope` (`WORLD`/`PLAYER`), `version` (from 1), `to_plain`/`from_plain`/`new_game` Callables (player sections take `player: int` first), `upgrades: Dictionary[int, Callable]`, `catch_up` and `catch_up_step` (player only), and `budget_bytes`. A duplicate name or a registration after `close_registration()` is a build error. Every Callable must be a bound method, never a lambda; registration checks each one's `get_argument_count()` and that `budget_bytes` > 0. Sections run in registration order, which is build order.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW at MVP (nothing touches disk)
**Engine Notes**: Verified on 4.7.2: a bound method's `is_valid()` turns false when its node is freed; a lambda's does not. Still to check here (ADR-0008 Verification Required): `Dictionary[int, Callable]` declares, accepts and type-checks as `upgrades` uses it (typed Dictionary is 4.4, not in the local reference).

**Control Manifest Rules (this layer)**:
- Required: A module registers at most one section per scope it owns, in its own `setup`. Section Callables are bound methods.
- Forbidden: Never register a lambda. Never write another module's section.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From ADR-0008 Decision 2 and Validation Criteria, scoped to this story:*

- [ ] Fake sections registered in order A, B, C are run in that order by every registry call; a duplicate name, and any registration after `close_registration()`, is a build error naming the section.
- [ ] A lambda Callable, a Callable with the wrong argument count for its scope, a `budget_bytes` ≤ 0, or a `catch_up` on a world section (or a `catch_up_step` other than 1 or 4) is refused at registration with the field named.
- [ ] `upgrades: Dictionary[int, Callable]` accepts an int-keyed Callable and refuses a wrongly typed key or value (the 4.4 typed-Dictionary check, recorded in the story's evidence).

---

## Implementation Notes

- "Build error" means the same path as ADR-0004's refused data at boot: a fatal error with a report, and in tests a returned error to assert on.
- A lambda is detected by `Callable.is_custom()` or by its object being null; confirm which is reliable on 4.7.2 and note it.
- `SectionDef` is a `RefCounted` of fields, no behaviour.

---

## Out of Scope

- Stories 002–006: what the registry does with the sections

---

## Files

- src/save/save_registry.gd
- src/save/section_def.gd
- tests/unit/save_registry/save_registry_registration_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/save_registry/save_registry_registration_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None (test setup from `/test-setup`)
- Unlocks: `story-002-plain-values-and-canonical-form.md`, `story-003-new-game-snapshot-and-slots.md` (in `production/epics/save-load/`)
