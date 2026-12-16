# Story 003: Unlock from the log

> **Epic**: Strains & Unlock Chain
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/strains-unlock-chain.md` (rules 6, 7; Formula 1)
**Requirement**: `TR-strains-unlock-chain-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Strains listens to the Log's events `rarity_completed(player, pond, rarity)` and `entry_logged(player, entry)` (typed hub signals) and answers from the Log's `has_reached(key)` and `is_logged(entry)` queries; it raises `strain_unlocked(player, strain)` once, typed, for HUD and Audio. Unlocks are derived per player and per pond.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Unlock state is read from the log, never stored.
- Forbidden: Never raise `strain_unlocked` twice for one strain.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/strains-unlock-chain.md`, scoped to this story:*

- [ ] **AC-5:** with a stub log where Pumpkinseed and Yellow Perch are logged, Bluegill Dream is Locked; when the stub fires `rarity_completed(Lil' Puffin' Pond, common)` it is Unlocked in that same step (also with a stub that adds the milestone key only after emitting) and exactly one `strain_unlocked(player, Bluegill Dream)` is raised; both Uncommons complete unlocks Devil Driftwood while Trout Runtz stays Locked; both Rares complete unlocks Trout Runtz.
- [ ] **AC-6:** with tiers 1 to 3 unlocked and Silver Trout not logged, Silver Smoke is Locked (finishing the pond does not unlock it); `entry_logged(Silver Trout)` unlocks it and raises one `strain_unlocked`.
- [ ] **AC-9:** a fixture pond with exactly one Rare unlocks its Top Shelf when that Rare is landed; strain data for a pond with no Common entry in Fish Database, or a tier-4 strain whose pond has no Lost Legend, is refused at load naming the pond.

---

## Implementation Notes

- Compute the unlock from `has_reached` at event time as well, so a stub that emits before the key exists still unlocks (AC-5's second clause).
- The load refusals in AC-9 extend story 001's `check` with Fish DB's per-rarity counts.

---

## Out of Scope

- Story 004: load, back-fill and debug paths that never raise the event

---

## Files

- src/strains/strain_catalogue.gd
- src/strains/strain_unlocks.gd
- tests/unit/strains/strains_unlock_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/strains/strains_unlock_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/strains-unlock-chain/story-001-strain-data-and-load-checks.md`
- Unlocks: `story-004-unlocks-never-stored.md`, `story-005-can-buy-and-lookups.md`, `story-006-the-catalogue.md`
