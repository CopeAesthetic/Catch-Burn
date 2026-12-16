# Story 013: Pillar 1 with Strains, Bite Timing and Fish Database

> **Epic**: Chill Meter & Smoking
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/chill-meter-smoking.md` (rules 11, 14)
**Requirement**: `TR-chill-meter-smoking-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Bite Timing assembles the catch request: it asks Chill for the strain in effect and Strains for `tier_for(strain, pond)`, then calls Fish DB `roll(request, Session.rng(&"catch"))`, the only fish roll. A strain from another pond is effective tier 0; no gear or Chill state raises a tier.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Fish DB `roll(request, Session.rng(&"catch"))` is the only fish roll.
- Forbidden: Never let gear or YAK LOCKED open a rarity (Pillar 1).
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/chill-meter-smoking.md`, scoped to this story:*

- [ ] **AC-25:** the Top Shelf strain of Lake Winnipe-SMOKE-ee smoked at Lil' Puffin' Pond to 78 gives `chill_state` 4, `vibrance` 0.60 and Strains' `tier_for` tier 0 for the catch request; YAK LOCKED starting then raises no bonus flag.
- [ ] **AC-26:** with Reggie at Zonked, the Dab Rig and Gas Mask, YAK LOCKED starting and 1,000 seeded catches through Bite Timing are all Common or Uncommon and none reports the YAK LOCK bonus spent.

---

## Implementation Notes

- Use the real Strains, Bite Timing and Fish DB where built, fakes for the rest; seed the `catch` stream in the test.
- The data fixture needs a second pond with a Top Shelf strain (Fish DB's test fixture, `fish-database-spawn-tables/story-009-mvp-content-and-fixture.md`).

---

## Out of Scope

- Story 008 and 009: the flag's own rules
- Fish DB's roll odds

---

## Files

- tests/integration/chill_meter/chill_meter_pillar_1_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/chill_meter/chill_meter_pillar_1_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/chill-meter-smoking/story-008-yak-bonus-raised-or-withheld.md`, `story-009-yak-bonus-spent-or-cleared.md`, `production/epics/strains-unlock-chain/story-002-effective-tier.md`, `production/epics/fish-database-spawn-tables/story-012-yak-lock-bonus-split.md`
- Unlocks: None
