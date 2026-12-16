# Story 015: Cast-power bar and tangle prompt

> **Epic**: Casting & Tangle
> **Status**: Ready — unblocked 2026-12-16: ADR-0011 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Feature
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/casting-tangle.md` (UI Requirements; Game Feel)
**Requirement**: `TR-casting-tangle-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011 (Accepted; HUD and UI screens), with ADR-0005 for the bound glyph
**ADR Decision Summary**: ADR-0011 is not Accepted, so how the HUD draws the cast-power bar and the tangle prompt, and its layers, are undecided. ADR-0001 puts UI in root-viewport CanvasLayers above the upscale; ADR-0005 supplies the bound-action glyph through Settings & Input.
**ADR Version**: 2026-12-16 (ADR-0011); 2026-12-14 (ADR-0005)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (UI and input changed in 4.6–4.7; ADR-0011 pending)
**Engine Notes**: Re-read ADR-0011's Engine Compatibility once Accepted.

**Control Manifest Rules (this layer)**:
- Required: UI lives only in root-viewport CanvasLayers above the upscale; the HUD buffers a frame's events and acts in its own `_process`.
- Forbidden: Never put game logic in the HUD: it reads this module's state and events.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/casting-tangle.md`, scoped to this story:*

- [ ] **AC-32:** the cast-power bar at `c` 0, 0.5 and 1 on a 1280 × 800 and a 1920 × 1080 window at the default UI scale, converted to greyscale, shows the full state (all ticks lit, pulsing end cap) differing from `c` 0.95 by shape alone; screenshots are retained.
- [ ] **AC-33:** a tangle needing 15 presses with 7 counted shows 7 of 15 ticks and the prompt "MASH" with the bound glyph in Mash mode and "HOLD" in Hold mode; rebinding `fish` to the left mouse button or the gamepad's right trigger changes the glyph the same frame; screenshots are retained.
- [ ] **AC-34:** at 60 fps in Kayak state with `can_fish` true, `fish` pressed in Idle makes the line Charging and draws the cast-power bar in that frame (at most 16.7 ms later) in the frame log; `fish` pressed in Flying or Recovering queues nothing and starts no cast afterwards.

---

## Implementation Notes

- Finalise from ADR-0011's Implementation Guidelines once Accepted; do not start before then. The HUD's own epic may own the drawing: confirm the split at readiness.
- The `cast_refused` line wording is the HUD and writer's (GDD Open Question 9).

---

## Out of Scope

- Stories 001–011: the behaviour the UI shows

---

## Files

- src/casting_tangle/ui/cast_power_bar.gd
- src/casting_tangle/ui/tangle_prompt.gd
- production/qa/evidence/casting-ui-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: a retained screenshot of each screen touched, in `production/qa/evidence/`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/casting-tangle/story-002-charge-and-release.md`, `story-006-tangle-press-count.md`, `story-007-tangle-hold-mode.md`; ADR-0011 accepted
- Unlocks: None
