# Story 008: Line-state cues, context hide and pause behaviour

> **Epic**: HUD & Catch Banner
> **Status**: Ready — unblocked 2026-12-16: ADR-0011 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hud-catch-banner.md` (rules 5, 8, States and Transitions, Edge Cases)
**Requirement**: `TR-hud-catch-banner-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011: HUD and UI Layer (Accepted), with ADR-0003, ADR-0005, ADR-0007
**ADR Decision Summary**: The HUD shows the elements rule 8's table names for each line state, shows the glyph of the active device through ADR-0005's glyph source, is hidden in the Cutscene / Loading context with its queues emptied, and during Settings keeps drawing (solo: timers stop with game time; co-op: timers run on).
**ADR Version**: 2026-12-16 (ADR-0011)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH
**Engine Notes**: As story 007.

**Control Manifest Rules (this layer)**:
- Required: Game-time timers use `Session.game_dt`; the pause is a named time stop.
- Guardrail: ≤ 0.5 ms CPU per frame (story 013).

---

## Acceptance Criteria

*From GDD `design/gdd/hud-catch-banner.md`, scoped to this story:*

- [ ] **AC-8:** fakes driving the line through Charging, Tangled, Waiting, Biting, Fighting and Idle show in each state exactly the elements rule 8's table gives, with the active device's `fish` glyph; Waiting with `line_shade_checked(player, true)` shows "Line in the SHADE: quick bites" and with `false` "Line on OPEN WATER: slower bites", once each; Casting Busy while Bite Timing is Biting then Hooked shows FISH ON, the hook-set bar and the gauge per the Biting and Fighting rows; Casting in Flying and Recovering shows none of the cues.
- [ ] **AC-5:** a banner showing, one queued and a message showing, with the context becoming Loading, hides the HUD and empties both queues, and on return to Gameplay only the meters show; a save loading with Munchies Maxed and cash 500 shows MAXED with the lock and hatching and raises no message, banner or warning; solo Settings opened and closed 10 s later leaves the HUD drawn, queues intact, resuming where they stopped; co-op leaves both timers running on.
- [ ] **AC-19:** the "PRESS [glyph]" prompt with a keyboard changes to the gamepad glyph in the frame a gamepad button is pressed without restarting; solo paused 1.0 s into a banner's hold and resumed 10 s later has 3.0 s of hold left.

---

## Implementation Notes

- Fakes for Casting & Tangle, Bite Timing, Reel-in Needle, Settings & Input.

---

## Out of Scope

- Story 006: midnight lines and banner persistence through the overnight

---

## Files

- src/hud/hud.gd
- src/hud/hud_line_cues.gd
- tests/integration/hud/hud_line_cues_and_context_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/hud/hud_line_cues_and_context_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hud-catch-banner/story-003-message-queue.md`, `story-007-passive-hud-and-focus.md`
- Unlocks: None
