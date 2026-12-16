# Story 016: YAK LOCKED screenshot

> **Epic**: Chill Meter & Smoking
> **Status**: Blocked — BLOCKED: ADR-0011 is Proposed — accept it with `/architecture-decision accept ADR-0011` once decided (HUD and UI layer; the criterion needs the HUD and "YAK LOCKED" text)
> **Layer**: Feature
> **Type**: UI
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/chill-meter-smoking.md` (Visual/Audio Requirements; UI Requirements)
**Requirement**: `TR-chill-meter-smoking-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011: HUD and UI Layer (Proposed; not yet a file), with ADR-0001: Rendering Pipeline
**ADR Decision Summary**: Not yet decided for the HUD. ADR-0001 draws the UI at native resolution with no world effects, so the HUD stays crisp over a blurred world. Add ADR-0011's summary here once accepted.
**ADR Version**: unversioned (ADR-0011 has no file yet); 2026-11-30 (ADR-0001)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version
**Engine Notes**: Verify against ADR-0011 once written.

**Control Manifest Rules (this layer)**:
- Required: UI drawn after the world post, at native resolution.
- Forbidden: Never apply a world effect to the HUD.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/chill-meter-smoking.md`, scoped to this story:*

- [ ] **AC-30:** with YAK LOCKED on the pond at noon, a screenshot 2 s in shows the world blurred and saturated, the HUD and "YAK LOCKED" text crisp, and the shade still visibly darker than lit water. Retain it in `production/qa/evidence/`.

---

## Implementation Notes

- Evidence: `production/qa/evidence/chill-meter-smoking-yak-locked.png` and a note in `chill-meter-smoking-evidence.md`.
- Procedure: `.claude/docs/run-and-observe.md`.

---

## Out of Scope

- The setters (story 014)
- The HUD's own screens

---

## Files

- production/qa/evidence/chill-meter-smoking-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: retained screenshot in `production/qa/evidence/chill-meter-smoking-evidence.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/chill-meter-smoking/story-014-hunger-gate-and-retro-setters.md`; the HUD & Catch Banner and Retro Rendering epics
- Unlocks: None
