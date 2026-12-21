# Story 008: Wedge quads handed to the frame

> **Epic**: Shade Sweet Spots
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/shade-sweet-spots.md` (rule 3 "What is handed over")
**Requirement**: `TR-shade-sweet-spots-???` (the epic's provisional ID is `-003`; no registry entry matches yet)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0001: Rendering Pipeline
**ADR Decision Summary**: The pond's water plane uses `retro_water.gdshader` (unshaded, never snapped), whose colour is `in_shade ? shade_water : lit_water`. Shade hands the frame the raw list of wedges, at most `max_casters` quads of four points each in water-plane metres, each frame; Retro Rendering fills each flat (overdraw is the union, so overlap is never darker) and draws only the part on the water plane. No union or clip per frame.
**ADR Version**: 2026-11-30

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (rendering; see ADR-0001)
**Engine Notes**: How the quads reach the shader (a uniform array, a texture or a mesh) is the Retro Rendering side's choice in ADR-0001's frame build; this story provides the data through the interface that side defines.

**Control Manifest Rules (this layer)**:
- Required: Hand over raw quads each frame; the handoff is limited to `max_casters`.
- Forbidden: Never union or clip wedges per frame; never snap the water or shade.
- Guardrail: ≤ 0.2 ms with 128 casters and 100 tests a frame (story 010).

---

## Acceptance Criteria

*From GDD rule 3 and ADR-0001 Decision 5, scoped to this story:*

- [ ] Each frame by day the handoff holds exactly one quad per caster (four points, base left, base right, tip right, tip left, in water-plane metres), at most `max_casters`, in caster data order; at night it holds none.
- [ ] The handed quads equal story 001's wedges for the same `time_of_day` and the shade drawn on the water plane matches the `in_shade` test for a land point and a water point under one wedge (the full on-screen comparison is story 009).
- [ ] No quad is unioned, clipped or sorted per frame (a test counts the calls to the polygon helpers: zero at run time).

---

## Implementation Notes

- The handoff is a method the frame polls or a signal-free setter on `RetroFrame` (the owner of the shader inputs); keep it behind one function so the choice stays in one place.
- Casters flagged off (dock, shack) contribute no quad.

---

## Out of Scope

- The shader and how Shade Water is coloured (Retro Rendering epic)
- Story 009: on-screen verification

---

## Files

- src/shade/shade_sweet_spots.gd
- src/shade/shade_handoff.gd
- tests/integration/shade/shade_handoff_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/shade/shade_handoff_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/shade-sweet-spots/story-002-shade-test-and-water.md`, `story-003-night-clock-and-continuity.md`, `production/epics/retro-rendering/EPIC.md` (the frame and water shader; no story file yet)
- Unlocks: `story-009-drawn-shade-matches-the-test.md`
