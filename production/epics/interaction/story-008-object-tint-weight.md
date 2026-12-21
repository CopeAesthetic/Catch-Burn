# Story 008: Object tint weight (Formula 3)

> **Epic**: Interaction (E)
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/interaction.md` (rules 8, 9; Formula 3)
**Requirement**: `TR-interaction-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0001: Rendering Pipeline
**ADR Decision Summary**: The focus tint goes through `RetroTint`: Interaction outputs `tint_colour` and the weight `w = highlight_strength × a` per frame, and Retro Rendering blends it in linear light before fog. Interaction does not draw the blend.
**ADR Version**: 2026-11-30

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (rendering; see ADR-0001)
**Engine Notes**: The blend is Retro Rendering's AC-33; this story tests only `a` and `w`.

**Control Manifest Rules (this layer)**:
- Required: The tint is handed to Retro Rendering through `RetroTint`; per-frame, on the frame clock.
- Forbidden: Never write the blend in Interaction.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/interaction.md`, scoped to this story:*

- [ ] **AC-19:** with `highlight_strength` 0.25 and `highlight_fade_s` 0.1, when an object becomes the target `w` is 0.125 (±0.0025) after 0.05 s and 0.25 (±0.0025) from 0.1 s on, with `tint_colour` equal to `highlight_colour`; when the target is lost or turns not usable `w` returns to 0 over 0.1 s.
- [ ] With `highlight_fade_s` 0, `w` is at full on the next frame, `a` is exactly 1 or 0 and no division by zero is made; with `highlight_strength` 0.5 the full `w` is 0.5; a Refused target gets no tint (`a` fades to 0).

---

## Implementation Notes

- A stepped frame clock drives the test.
- Only the target object carries `w > 0`; on a target change the old one fades out as the new one fades in.

---

## Out of Scope

- Retro Rendering's blend (its AC-33)

---

## Files

- src/interaction/object_tint.gd
- tests/unit/interaction/interaction_tint_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/interaction/interaction_tint_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interaction/story-007-owner-answers-and-states.md`, `production/epics/retro-rendering/EPIC.md` (the `RetroTint` receiver; no story file yet)
- Unlocks: None
