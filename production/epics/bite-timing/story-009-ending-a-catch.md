# Story 009: Ending a catch and a lost line

> **Epic**: Bite Timing
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/bite-timing.md` (rules 9, 10, 12; Edge Cases)
**Requirement**: `TR-bite-timing-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Reel-in Needle calls Bite Timing's `catch_resolved(player, outcome)` after emitting `fish_landed`; Bite Timing then sets `catch_in_progress` false, calls Casting's `catch_ended(player)` (not after `line_lost`), sends the flag report and emits `catch_finished(player, outcome)` with outcome `&"landed"`, `&"lost"`, `&"hook_missed"` or `&"line_lost"`. On `overnight_started` a wait ends silently and a Biting or Hooked catch ends as `line_lost`, emitting `catch_cancelled` for the Needle only when Hooked.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: `catch_finished` closes the HUD's needle gauge for every outcome, not `catch_cancelled`.

**Control Manifest Rules (this layer)**:
- Required: Bite Timing ends a wait silently and ends a Biting/Hooked catch as `catch_finished(player, &"line_lost")` on `overnight_started`.
- Forbidden: Never emit `catch_finished` for a wait that ends silently; never leave a catch alive into overnight steps.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/bite-timing.md`, scoped to this story:*

- [ ] **AC-9:** with Hooked, `catch_resolved(landed)` sets `catch_in_progress` false, sends `catch_ended` to Casting, emits `catch_finished(landed)` and leaves state Idle; the same for `lost` and `hook_missed`; `line_lost` while Biting or Hooked gives outcome `line_lost`, no `catch_ended`, and (Hooked) `catch_cancelled` to the Needle.
- [ ] **AC-24:** a wait reaching 0 and `line_lost` arriving in the same step produces no FISH ON, no request, no `catch_in_progress`, no `catch_finished` and no flag report; the wait ends silently.

---

## Implementation Notes

- One routine ends every catch, in the GDD's order: flag false, `catch_ended` (except after `line_lost`), flag report (story 010), `catch_finished`.
- A wait that ends without a bite (reel-in, line lost) is not a catch: no `catch_finished`, `catch_ended` or report.
- `line_lost` ordering within a step is deterministic: process lost lines before wait expiry.

---

## Out of Scope

- Story 010: the flag report content
- Reel-in Needle epic: producing `catch_resolved`

---

## Files

- src/bite_timing/bite_timing.gd
- tests/unit/bite_timing/bite_timing_ending_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/bite_timing/bite_timing_ending_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/bite-timing/story-006-fish-on-sequence.md`, `story-008-hook-set-window.md`
- Unlocks: `story-010-flags-spent-only-when-landed.md` (in `production/epics/bite-timing/`)
