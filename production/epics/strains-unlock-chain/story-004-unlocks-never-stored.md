# Story 004: Unlocks never stored, never relock

> **Epic**: Strains & Unlock Chain
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/strains-unlock-chain.md` (rules 6, 7, 14; Edge Cases)
**Requirement**: `TR-strains-unlock-chain-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: The unlock is derived from the Log's `has_reached` on demand, so a load, back-fill or data change raises no event; Strains registers no save section. Only a live `rarity_completed` or `entry_logged` event raises `strain_unlocked`.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Strains registers no save section.
- Forbidden: Never raise `strain_unlocked` on a load, a back-fill or the debug toggle.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/strains-unlock-chain.md`, scoped to this story:*

- [ ] **AC-7:** with a stub log where the Commons milestone was reached before a save, saving and loading leaves Bluegill Dream Unlocked, raises no `strain_unlocked` on the load, and the save data holds no key written by this system.
- [ ] **AC-10:** Reggie Unlocked stays Unlocked when the data adds a fourth Common (the live "all logged" check goes false) with no event; Reggie Locked with two of three Commons logged becomes Unlocked, silently, when a data update removes the unlogged Common and the game loads (the stub back-fills `rarity:<pond_id>:common`); a new game with an empty log has every strain Locked.
- [ ] **AC-17:** with `debug_unlock_straight_fire` set in a development build every tier-4 strain is Unlocked and tiers 1 to 3 follow the log, and logging Silver Trout afterwards raises no `strain_unlocked`; with it set in a release build the load is refused, naming `debug_unlock_straight_fire`.

---

## Implementation Notes

- The debug toggle is a knob read only when `OS.is_debug_build()`; the release refusal is a REFUSE-policy check at load.
- Assert "no save key" against the in-memory registry's section list (ADR-0008).

---

## Out of Scope

- Story 003: live unlock events

---

## Files

- src/strains/strain_unlocks.gd
- data/tuning/strains.json
- tests/unit/strains/strains_persistence_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/strains/strains_persistence_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/strains-unlock-chain/story-003-unlock-from-the-log.md`
- Unlocks: None
