# Story 008: Catalogue and `tier_for` budgets

> **Epic**: Strains & Unlock Chain
> **Status**: Blocked — BLOCKED: the criterion names the Steam Deck, which is not a first-release target (Mac/Windows-first decision, 2026-12). Owner decision needed: measure on the min-spec Mac as Day, Night & Sleep's AC-20 does, or wait for the Deck. Not an ADR block
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/strains-unlock-chain.md` (AC-18)
**Requirement**: `TR-strains-unlock-chain-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: N/A — a budget with no architectural content (`architecture.md` sends TR-strains-unlock-chain-003 to the first story as an acceptance criterion)
**ADR Decision Summary**: N/A
**ADR Version**: N/A

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: none specific to this story.
- Forbidden: none specific to this story.
- Guardrail: `catalogue` under 1 ms; `tier_for` under 0.01 ms.

---

## Acceptance Criteria

*From GDD `design/gdd/strains-unlock-chain.md`, scoped to this story:*

- [ ] **AC-18:** with a player who has 32 ponds listed, `catalogue` takes under 1 ms on the Steam Deck and `tier_for` under 0.01 ms (a starting budget, confirmed in the first Godot profile).

---

## Implementation Notes

- A headless timing test on a dev machine can give an early figure; do not close the story on it without the owner changing the AC.
- Record numbers in `production/qa/evidence/`.

---

## Out of Scope

- Any other system's budget

---

## Files

- tests/unit/strains/strains_budget_test.gd
- production/qa/evidence/strains-unlock-chain-budget.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/strains/strains_budget_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/strains-unlock-chain/story-002-effective-tier.md`, `story-006-the-catalogue.md`
- Unlocks: None
