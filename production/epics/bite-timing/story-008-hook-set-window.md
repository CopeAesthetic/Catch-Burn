# Story 008: The hook-set window

> **Epic**: Bite Timing
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/bite-timing.md` (rules 8, 9; Edge Cases)
**Requirement**: `TR-bite-timing-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File (with ADR-0003 for `fish_hooked`)
**ADR Decision Summary**: A button's `pressed` edge is read at `_process` time (the game-time `tick`), never in physics; a `fish` already down before an event is not a new press. Bite Timing sends `fish_hooked(player, result)` to Reel-in Needle through the hub; the press that sets the hook is consumed here and is never also the Needle's first press.
**ADR Version**: 2026-12-14 (ADR-0005); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for input (4.5 SDL3, 4.6 dual focus, 4.7 device ids)
**Engine Notes**: The window runs on game time; the phone open at FISH ON does not stop it (`game_time_paused` stays false).

**Control Manifest Rules (this layer)**:
- Required: The Needle reads only `fish` presses that come after `fish_hooked`.
- Forbidden: Never read `pressed` in a physics step.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/bite-timing.md`, scoped to this story:*

- [ ] **AC-8:** with Biting and a 1.5 s window, `fish` pressed at 1.49 s sends `fish_hooked` to the fake Needle with the held catch result and the state is Hooked; no press by 1.5 s ends as `hook_missed`; `fish` held since before FISH ON and never re-pressed ends as `hook_missed`; a press in the same step as FISH ON is Hooked.
- [ ] **AC-23:** with Biting and a 1.5 s window, `fish` pressed in the step the window runs out is Hooked; pressed one step later it is `hook_missed`.
- [ ] **AC-25:** with Hold mode on and `fish` held through FISH ON, the presses Hold mode adds never hook and the outcome is `hook_missed`, while a real new press hooks; with the phone open at FISH ON the window runs on (`game_time_paused` false) and with no press the outcome is `hook_missed`.
- [ ] **AC-29:** a press that sets the hook (including one in the FISH ON step) is not delivered to a fake Needle as a `fish` press, and the next press is.

---

## Implementation Notes

- Any press in the window counts: no "too early", no penalty for mashing (before FISH ON a press already means reel in).
- On `hook_missed` the fish is gone and nothing else is lost; the end routine is story 009's.

---

## Out of Scope

- Story 009: what happens after the outcome
- Reel-in Needle epic: the gauge

---

## Files

- src/bite_timing/bite_timing.gd
- tests/integration/bite_timing/bite_timing_hook_set_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/bite_timing/bite_timing_hook_set_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/bite-timing/story-004-hookset-window-and-knob-checks.md`, `story-006-fish-on-sequence.md`; `production/epics/settings-input/story-009-two-presses-one-frame.md`
- Unlocks: `story-009-ending-a-catch.md` (in `production/epics/bite-timing/`)
