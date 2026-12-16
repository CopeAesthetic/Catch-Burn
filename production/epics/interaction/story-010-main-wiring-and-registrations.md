# Story 010: Main wiring and handler registrations

> **Epic**: Interaction (E)
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/interaction.md` (Interactions with Other Systems)
**Requirement**: `TR-interaction-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts (with ADR-0006 and ADR-0007)
**ADR Decision Summary**: Interaction is built at step 10 after Player Controller; `Main._physics_process` calls `physics_tick` in build order. Because earlier modules are built before Interaction, Interaction registers their handlers itself in its own `setup` from the references it is given: Day, Night & Sleep's `bed_query`/`bed_use` and Player Controller's kayak handlers. Later owners register through `register_owner`.
**ADR Version**: 2026-12-14 (ADR-0003); 2026-12-16 (ADR-0006, ADR-0007)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: `Main` constructs and `setup`s the module; direct calls go only to modules built earlier; later modules register.
- Forbidden: Never call a module built later.
- Guardrail: ≤ 0.1 ms per local player per step.

---

## Acceptance Criteria

*From ADR-0003 and ADR-0007 Decision 5, scoped to this story:*

- [ ] `Main.build()` constructs Interaction at step 10 after Player Controller with its knobs, and its `setup` registers the bed owner (from Day, Night & Sleep's `bed_query`/`bed_use`, story 005 there) and the kayak and "Get out" owner (from Player Controller).
- [ ] One physics step through `Main._physics_process` runs Player Controller's tick, then Interaction's, for each local player.
- [ ] `Main.shutdown()` calls `teardown()`, removes every registered interactable, and leaves no orphan nodes.

---

## Implementation Notes

- A fake later owner calling `register_owner` after `setup` proves late registration.
- The bed and kayak handlers are the only registrations Interaction makes for earlier modules.

---

## Out of Scope

- The other owners' own `register_owner` calls (their epics)

---

## Files

- src/main/main.gd
- src/interaction/interaction.gd
- tests/integration/interaction/interaction_main_wiring_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/interaction/interaction_main_wiring_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interaction/story-004-kayak-and-bed-targets.md`, `story-006-one-press-one-use-and-lockout.md`, `story-009-config-knobs-and-budget.md`, `production/epics/day-night-sleep/story-005-bed-starts-overnight.md`, `production/epics/player-controller/story-020-main-wiring-step-10.md`
- Unlocks: `production/epics/session-composition/story-009-mvp-build-order-and-boot-tail.md`
