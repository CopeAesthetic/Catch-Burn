# Story 013: Main wiring: step 10, listeners and registrations

> **Epic**: Fishing Log & Unc
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fishing-log-unc.md` (rules 1, 3, 8)
**Requirement**: `TR-fishing-log-unc-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time (with ADR-0003)
**ADR Decision Summary**: `Main` builds modules in a fixed order, passing each only modules already built; the Fishing Log is built at step 10, before Inventory and the Feature modules, so its listeners run ahead of the HUD and Audio. Listeners connect in `setup` and the module pulls initial state by query.
**ADR Version**: 2026-12-14 (ADR-0002); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: `setup()` runs once (asserted). No autoloads.

**Control Manifest Rules (this layer)**:
- Required: `fish_landed`, `fish_sold` and `item_received` listeners connect in `setup()`; the section registers in `setup`.
- Forbidden: Never hold a reference to a module built later; never connect during dispatch.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*Derived from ADR-0002, ADR-0003 and ADR-0008 (the GDD has no acceptance criterion for build wiring); scoped to this story:*

- [ ] `setup()` is given only earlier modules (Session, EventHub, SaveRegistry, Fish Database, Day, Night & Sleep), asserts it runs once, and connects `fish_landed`, `fish_sold` and `item_received` as bound methods in `setup` only.
- [ ] After the build, the `fishing_log` section is registered (10 KB) and a duplicate or late registration is a build error.
- [ ] After `new_game()`, slot 0's log is empty (story 001) and the fish-landed listener order records Fishing Log before Inventory.

---

## Implementation Notes

- The Ask Unc random stream is not fixed by ADR-0002: ask the technical-director whether to register an `&"unc"` stream (unsaved) or reuse `&"audio"`, and record the answer here before building the story.
- Order test: `production/epics/event-hub/story-007-fish-landed-listener-order.md`.

---

## Out of Scope

- Session & Composition epic: `Main` itself

---

## Files

- src/fishing_log_unc/fishing_log_unc.gd
- tests/integration/fishing_log_unc/fishing_log_unc_main_wiring_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/fishing_log_unc/fishing_log_unc_main_wiring_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fishing-log-unc/story-011-log-save-section.md`; `production/epics/session-composition/story-008-services-bundle-and-bind.md`
- Unlocks: None
