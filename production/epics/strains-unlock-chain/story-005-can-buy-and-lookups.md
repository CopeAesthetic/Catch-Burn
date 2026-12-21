# Story 005: `can_buy` and the lookups

> **Epic**: Strains & Unlock Chain
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/strains-unlock-chain.md` (rules 8, 12)
**Requirement**: `TR-strains-unlock-chain-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: `can_buy(player, strain)`, `strain_of(pond, tier)`, `pond_of(strain)`, `tier_of(strain)` and `highest_unlocked_tier(player, pond)` are side-effect-free direct queries. Economy and the order screen ask Strains; Strains never calls them back.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Queries change nothing and raise nothing.
- Forbidden: Money restocks, never unlocks.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/strains-unlock-chain.md`, scoped to this story:*

- [ ] **AC-8:** `can_buy` for Reggie Locked is false even with a stub Economy holding unlimited cash; Unlocked it is true for both forms.
- [ ] **AC-14:** `strain_of(Lil' Puffin' Pond, 1)` to `(…, 4)` return Bluegill Dream, Devil Driftwood, Trout Runtz and Silver Smoke; with nothing unlocked `highest_unlocked_tier` is 0, with Reggie 1, and with only Top Shelf (out of order) 3.

---

## Implementation Notes

- `highest_unlocked_tier` is the maximum tier unlocked in that pond, not a count; Open Question 1 (Ask Unc) confirms the phone passes it.
- `can_buy` takes no price or cash argument.

---

## Out of Scope

- Story 006: the catalogue's display states
- Economy's sale

---

## Files

- src/strains/strain_catalogue.gd
- tests/unit/strains/strains_lookups_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/strains/strains_lookups_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/strains-unlock-chain/story-003-unlock-from-the-log.md`
- Unlocks: None
