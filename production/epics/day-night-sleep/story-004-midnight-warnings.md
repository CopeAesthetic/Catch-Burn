# Story 004: Midnight warnings

> **Epic**: Day, Night & Sleep
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/day-night-sleep.md` (rule 4, Formula 2)
**Requirement**: `TR-day-night-sleep-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Day, Night & Sleep emits `warning_raised(player, which)` with `which` ∈ {`&"getting_late"`, `&"last_call"`}, once per player per warning, never to a player in bed (closes C5-01).
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Every per-player signal takes `player: int` first; reasons from the closed list beside the signal.
- Forbidden: Never call `emit` on the hub's signal directly.
- Guardrail: ≤ 0.05 ms per frame.

---

## Acceptance Criteria

*From GDD `design/gdd/day-night-sleep.md`, scoped to this story:*

- [ ] **AC-6 (logic part):** at the defaults, `warning_raised(player, &"getting_late")` is announced once for each player when `time_of_day` reaches 21.0 and `warning_raised(player, &"last_call")` once at 23.0; neither takes input or stops the clock.
- [ ] A player in bed at 21.0 gets neither warning.
- [ ] After a save loaded at 22.5, "Getting late" is not raised and "Last call" is raised at 23.0; each warning fires at most once a day and re-arms at the new day.

---

## Implementation Notes

*Derived from GDD rule 4:*

- Warnings are set in real seconds (`warn1_lead_s`, `warn2_lead_s`), so they land at `night_start_hour` and `warn2_hour` (story 003) at any day length.
- "In bed" comes from Player Controller's published state (story 010 reads it); with Player Controller not built, test with a fake state source.
- A missed warning shown on getting up during Night (GDD Open Question 11) is the HUD's (HUD rule 13).
- The banner and chime are the HUD's and Audio's; AC-6's screenshots wait on HUD & Catch Banner.

---

## Out of Scope

- HUD & Catch Banner epic: the banners and their screenshots
- Audio epic: the chime

---

## Files

- src/day_night_sleep/day_night_sleep.gd
- tests/unit/day_night_sleep/day_night_sleep_warnings_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/day_night_sleep/day_night_sleep_warnings_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/day-night-sleep/story-003-phases-and-published-values.md`
- Unlocks: None
