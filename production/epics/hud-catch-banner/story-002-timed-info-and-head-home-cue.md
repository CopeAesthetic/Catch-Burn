# Story 002: Cash and stringer fades, and the "Head home" cue

> **Epic**: HUD & Catch Banner
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hud-catch-banner.md` (rules 7, 14, Formula 2)
**Requirement**: `TR-hud-catch-banner-001` (provisional ID)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: The HUD reacts to published events (`cash_changed`, stringer counts, `warning_raised`, `day_started`) and owns only its timers and queues; timers use game time.
**ADR Version**: 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the pure timers are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Game-time timers use `Session.game_dt(delta, player)`; tests pass a fixed `dt`.
- Guardrail: ≤ 0.5 ms CPU per frame (story 013).

---

## Acceptance Criteria

*From GDD `design/gdd/hud-catch-banner.md`, scoped to this story:*

- [ ] **AC-7:** with `info_hold_s` 3 and `fade_s` 0.4, `cash_changed` at t 0 and t 2 shows cash from t 0, fully faded at 5.4; a delta of 0 shows nothing; a further change at 5.1 restores full opacity and fades fully at 8.5; a single change at 0 fades fully at 3.4; a full stringer in the Kayak state stays shown until not full or not Kayak, then fades after `info_hold_s`.
- [ ] **AC-13:** a cap-5 stringer filling in the Kayak state at 15:10 raises "Head home: 5/5 on the stringer" once, not again the same day after empty-and-refill; "Getting late" with 2 on the stringer raises it once more, with 0 or with the player in bed or on foot it does not; after `day_started` both can fire again.
- [ ] **AC-13:** a stringer carried in full (5/5) and a better fish landed (`catch_let_go(bumped)` then `catch_kept`, 5/5) raises no cue and leaves `fired_full_today` clear; selling one (4/5) then landing another (5/5) raises it once; a save loading with a full stringer in the Kayak state, or boarding the kayak, raises none.

---

## Implementation Notes

- `InfoFade` and `HeadHomeCue` pure classes with explicit state; no scene.
- Warning text and thresholds come from the string table and tuning data.

---

## Out of Scope

- Story 006: the "Last call" and bed lines
- Story 003: the message queue the cue is raised into

---

## Files

- src/hud/hud_info_fade.gd
- src/hud/hud_head_home_cue.gd
- tests/unit/hud/hud_info_fade_test.gd
- tests/unit/hud/hud_head_home_cue_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/hud/hud_info_fade_test.gd` and `tests/unit/hud/hud_head_home_cue_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hud-catch-banner/story-001-formatters-formulas-and-config.md`
- Unlocks: None
