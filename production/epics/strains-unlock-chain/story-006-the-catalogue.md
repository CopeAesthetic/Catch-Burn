# Story 006: The catalogue for The Guy

> **Epic**: Strains & Unlock Chain
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/strains-unlock-chain.md` (rules 9, 10; Formula 3)
**Requirement**: `TR-strains-unlock-chain-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: `catalogue(player)` is a side-effect-free direct query built from the Log's per-rarity counts and Fish DB's pond structure; it is recomputed on demand, so there is no cache to invalidate when `strain_unlocked` is raised. The screen and its wording belong to the phone and the writer.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Queries change nothing and raise nothing.
- Forbidden: none specific to this story.
- Guardrail: `catalogue` under 1 ms for 32 listed ponds (story 008).

---

## Acceptance Criteria

*From GDD `design/gdd/strains-unlock-chain.md`, scoped to this story:*

- [ ] **AC-11:** a new player with nothing logged gets Lil' Puffin' Pond only, Reggie Teased showing Commons 0 / 3 and Home Grown, Top Shelf and Straight Fire Hidden; two Commons logged show 2 / 3; with Reggie Unlocked, Reggie is Unlocked and Home Grown is Teased showing Uncommons 0 / 2.
- [ ] **AC-12:** an entry logged in Lake Winnipe-SMOKE-ee lists that pond with its own Reggie Teased; with tiers 1 to 3 Unlocked nothing in the pond is Teased and Straight Fire is Hidden; logging Silver Trout makes Straight Fire Unlocked.
- [ ] **AC-13:** with the Rares logged and the Commons not (the stub fires `rarity_completed` for rares only), Top Shelf is Unlocked, Reggie is Teased, Home Grown is Hidden and nothing errors.

---

## Implementation Notes

- Formula 3 gives progress as `logged / n` per rarity from the Log's counts; the module supplies rarity, pond and the two counts, never wording (rule 10).
- At most one strain per pond is Teased: the lowest locked tier from 1 to 3; Straight Fire is never Teased.

---

## Out of Scope

- The order screen and the unlock banner (phone, HUD)

---

## Files

- src/strains/strain_catalogue.gd
- tests/unit/strains/strains_catalogue_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/strains/strains_catalogue_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/strains-unlock-chain/story-003-unlock-from-the-log.md`
- Unlocks: `story-008-catalogue-and-tier-for-budgets.md`
