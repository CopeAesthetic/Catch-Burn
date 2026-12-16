# Story 012: HUD CPU budget check

> **Epic**: HUD & Catch Banner
> **Status**: Ready — unblocked 2026-12-16: ADR-0011 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hud-catch-banner.md` (AC-20)
**Requirement**: `TR-hud-catch-banner-004` (provisional ID)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011: HUD and UI Layer (Accepted)
**ADR Decision Summary**: The HUD is passive and redraws only on change inside the `UiFrame`; its update and draw share a CPU budget of 0.5 ms per frame, a starting value with no project frame budget split behind it yet.
**ADR Version**: 2026-12-16 (ADR-0011)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH
**Engine Notes**: Min-spec hardware is the platform decision of 2026-12-14 (P2); the machine is not yet available.

**Control Manifest Rules (this layer)**:
- Guardrail: ≤ 0.5 ms CPU per frame average for HUD update and draw.

---

## Acceptance Criteria

*From GDD `design/gdd/hud-catch-banner.md`, scoped to this story:*

- [ ] **AC-20:** on min-spec hardware with the meters, FISH ON, the gauge, a message and a banner all active, 600 profiled frames show the HUD's update and draw averaging no more than 0.5 ms of CPU a frame; the profile output is retained.

---

## Implementation Notes

- A scripted profile scene under `tests/performance/`; the 0.5 ms figure is tuned from the first run.
- Until a min-spec PC exists, run on the owner's Mac and mark the min-spec run as owed.

---

## Out of Scope

- Retro Rendering's GPU budget (Retro Rendering story 015)

---

## Files

- tests/performance/hud_profile.gd
- production/qa/evidence/hud-catch-banner-012-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Check: `production/qa/evidence/hud-catch-banner-012-evidence.md` — profile output

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hud-catch-banner/story-008-line-state-cues-and-context.md`, `story-005-catch-banner-content.md`
- Unlocks: None
