# Story 002: Landing a catch and keep-the-best

> **Epic**: Inventory & Storage
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/inventory-storage.md` (rule 3, Formula 2)
**Requirement**: `TR-inventory-storage-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Inventory listens to `fish_landed(player, result)` (connected in `setup`, default flags, bound method) and announces `catch_kept(player, caught)` and `catch_let_go(player, caught, reason)` with reason `&"stringer_full"` or `&"bumped"` through the hub's `announce_*` wrappers. A listener never depends on another listener of the same signal having run: Inventory announces its own follow-on events.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Typed signal parameters are not enforced at `emit`: use the typed `announce_*` wrappers, and assert the `reason` is on the closed list in debug builds.

**Control Manifest Rules (this layer)**:
- Required: Listeners connect in `setup()` only, are bound methods, and never use `CONNECT_DEFERRED`. Reasons are `StringName` from the closed list.
- Forbidden: Never rely on another listener of `fish_landed` having run; never modify a `CatchResult`.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/inventory-storage.md`, scoped to this story:*

- [ ] **AC-3:** with a stringer of 2 of 5 slots free, a landed fish takes a slot, `catch_kept` is emitted exactly once and no `catch_let_go` is emitted.
- [ ] **AC-4:** a full Rope Stringer of five fresh, non-trophy Commons at weight fractions 0.12, 0.30, 0.50, 0.70, 0.90, landing a fresh Rare: the 0.12 Common is removed, the Rare is last in the list, the stringer still holds 5, and exactly two events are emitted in order: `catch_let_go(…, bumped)` for the 0.12 Common, then `catch_kept` for the Rare.
- [ ] **AC-5:** a full stringer of five fresh, non-trophy Commons each at 0.50, landing a fresh, non-trophy Common at 0.50: the new catch is let go with reason `stringer_full` and the stringer is unchanged.

---

## Implementation Notes

*Derived from GDD rule 3, Formula 2 and ADR-0003 Decisions 3–4:*

- The stringer is an ordered list, oldest landing first; a kept catch is appended, a bumped one removed, so list order is landing order.
- Keep rank (Formula 2): spoiled first, then rarity, trophy, weight fraction; the new catch must strictly outrank the lowest to bump it. Ties and spoiled/junk cases are story 003.
- A bump emits two events in the order `catch_let_go` then `catch_kept`; nothing is asked of the player and no menu opens on the water.
- Per ADR-0003, the Fishing Log logs the landing whatever happens here; order between the two listeners is proven by `production/epics/event-hub/story-007-fish-landed-listener-order.md`.

---

## Out of Scope

- Story 003: equal ranks, spoiled fish, junk
- Story 004: Lost Legend, Drop Box take-back
- Story 005: capacity from `loadout`

---

## Files

- src/inventory_storage/inventory_storage.gd
- src/inventory_storage/keep_rank.gd
- tests/unit/inventory_storage/inventory_storage_landing_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/inventory_storage/inventory_storage_landing_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/inventory-storage/story-001-containers-and-starting-kit.md`; `production/epics/event-hub/story-003-event-hub-signals-and-wrappers.md`
- Unlocks: `story-003-keep-rank-ties-spoiled-and-junk.md`, `story-004-lost-legend-and-take-back.md` (in `production/epics/inventory-storage/`)
