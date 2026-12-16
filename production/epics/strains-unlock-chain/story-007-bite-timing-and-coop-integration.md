# Story 007: Bite Timing and co-op integration

> **Epic**: Strains & Unlock Chain
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/strains-unlock-chain.md` (rules 11, 13)
**Requirement**: `TR-strains-unlock-chain-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Bite Timing builds the catch request, asks Chill for the strain in effect and Strains for `tier_for(strain, pond)`, then calls Fish DB `roll(request, Session.rng(&"catch"))`. Each player's unlocks are derived from their own log; `strain_unlocked` and the catalogue are local to the player.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Fish DB `roll` is the only fish roll.
- Forbidden: Never let `tier_for` raise a tier above the strain's own.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/strains-unlock-chain.md`, scoped to this story:*

- [ ] **AC-15:** a stub Bite Timing building a catch request with Bluegill Dream in effect in Lil' Puffin' Pond has effective tier 1, and 1,000 seeded Fish Database rolls are all Common or Uncommon, never Rare, Epic or Legendary.
- [ ] **AC-16:** with two players, the host with Reggie Unlocked and the guest without, the host's catalogue shows Reggie Unlocked and the guest's shows it Teased; when the guest lands the third Common only the guest receives `strain_unlocked` and the host's catalogue is unchanged.

---

## Implementation Notes

- Use the real Fish DB with its MVP fixture and a seeded `catch` stream; Bite Timing is a stub that only builds the request.
- Per-player logs: two Log stubs keyed by player index; the networked version is Multiplayer's (Alpha).

---

## Out of Scope

- Bite Timing's own state machine
- Networked co-op

---

## Files

- tests/integration/strains/strains_bite_timing_test.gd
- tests/integration/strains/strains_players_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/strains/strains_bite_timing_test.gd` and `strains_players_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/strains-unlock-chain/story-002-effective-tier.md`, `story-006-the-catalogue.md`, `production/epics/fish-database-spawn-tables/story-010-catch-request-and-roll-budget.md`
- Unlocks: None
