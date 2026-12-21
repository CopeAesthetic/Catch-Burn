# Story 002: Effective tier — `tier_for`

> **Epic**: Strains & Unlock Chain
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/strains-unlock-chain.md` (rules 4, 5, 11; Formula 2)
**Requirement**: `TR-strains-unlock-chain-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: `tier_for(strain, pond)` is a side-effect-free direct query (0 to 4) that Bite Timing, built later, calls on Strains, built earlier. It reads only the strain's own tier and pond; it never reads the Chill meter and does not check unlock state.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Queries change nothing and raise nothing.
- Forbidden: No gear, price, item, Chill state or money may raise a tier (Pillar 1).
- Guardrail: `tier_for` under 0.01 ms (story 008).

---

## Acceptance Criteria

*From GDD `design/gdd/strains-unlock-chain.md`, scoped to this story:*

- [ ] **AC-3:** Bluegill Dream in effect gives `tier_for` 1 at Lil' Puffin' Pond and 0 at Lake Winnipe-SMOKE-ee; each of the pond's four strains in turn gives 1, 2, 3 and 4 in its own pond; no strain gives 0 in every pond; an unknown strain id gives 0 and one warning naming the id.
- [ ] **AC-4:** Bluegill Dream at Lil' Puffin' Pond returns 1 with the Chill state at each of 1 to 4 (Chill, High, Stoned, Zonked), with YAK LOCKED (which Fish Database counts as 4) and with a stub lure bias at its cap.

---

## Implementation Notes

- Formula 2 is `tier_of(strain)` if `pond_of(strain) == pond`, else 0; the function takes no other input, so AC-4 passes by construction. Keep its signature to two arguments so no input can leak in.
- The warning goes through the debug log once per unknown id.

---

## Out of Scope

- Story 007: Bite Timing's real request

---

## Files

- src/strains/strain_catalogue.gd
- tests/unit/strains/strains_tier_for_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/strains/strains_tier_for_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/strains-unlock-chain/story-001-strain-data-and-load-checks.md`
- Unlocks: `story-007-bite-timing-and-coop-integration.md`
