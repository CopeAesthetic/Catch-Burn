# Story 005: The same shade for every peer

> **Epic**: Shade Sweet Spots
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/shade-sweet-spots.md` (rule 10)
**Requirement**: `TR-shade-sweet-spots-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time
**ADR Decision Summary**: Shade is listed among the shared state the host answers: the host's `in_shade` is the one that counts because the host rolls every catch. Shade is a pure function of the pond's casters, `pond_north_deg` and the host's clock, so every peer computes the same wedges. A guest never rolls its own answer.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Shared-state questions are answered by the host; no shared random or clock inside the module.
- Forbidden: Never read a random source or the wall clock in Shade.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/shade-sweet-spots.md` and ADR-0002, scoped to this story:*

- [ ] **AC-9:** two instances with the same pond data, given the same `time_of_day`, compute identical shapes and every `in_shade` test agrees.
- [ ] A guest slot's `in_shade` question is answered by the host instance's result (a fake session routes it), and a local guest instance given a different clock value does not change the answer the host gave.

---

## Implementation Notes

- The module has no `randf` and no `Time` calls; a scan test greps the shade source directory for them.
- True co-op agreement across a network waits for Multiplayer (GDD gap): this story proves determinism and routing locally.

---

## Out of Scope

- The transport (ADR-0015, Multiplayer epic)

---

## Files

- src/shade/shade_sweet_spots.gd
- tests/unit/shade/shade_determinism_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/shade/shade_determinism_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/shade-sweet-spots/story-002-shade-test-and-water.md`, `production/epics/session-composition/story-004-game-command-request-seam.md`
- Unlocks: None
