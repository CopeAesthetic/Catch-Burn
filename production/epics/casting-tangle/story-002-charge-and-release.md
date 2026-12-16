# Story 002: Charge, release and cancel (Hold and Toggle)

> **Epic**: Casting & Tangle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/casting-tangle.md` (rule 3, Formula 1)
**Requirement**: `TR-casting-tangle-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File
**ADR Decision Summary**: Edges `pressed`, `released` and `cancelled` are per-frame, read at `_process` time; a context change cancels held actions, including the Toggle-mode `fish` cancel. The assist and mode settings (Cast charge Hold or Toggle) are read through `SettingsInput.value(setting)` in `setup()` and again on `setting_changed`, never polled.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for input (4.5 SDL3, 4.6 dual focus, 4.7 device ids)
**Engine Notes**: The charge time runs on `Session.game_dt(delta, player)`, so the solo pause freezes it.

**Control Manifest Rules (this layer)**:
- Required: Apply a setting by reading `value(setting)` in `setup()` and on `setting_changed`.
- Forbidden: Never poll a setting; never use raw `delta`.
- Guardrail: ≤ 0.05 ms with four lines (story 013).

---

## Acceptance Criteria

*From GDD `design/gdd/casting-tangle.md`, scoped to this story:*

- [ ] **AC-4:** in Hold mode, `fish` held 0.65 s then released gives `c` 0.5 and a Flying line; held 3 s the line is still Charging at `c` 1 until the release, with no auto-throw.
- [ ] **AC-5:** in Cast charge Toggle mode, `fish` pressed, released and pressed again 0.8 s after the first press throws exactly one cast with `t_charge` 0.8 s (`c` 0.615).
- [ ] **AC-6:** in Hold mode with a charge under way, `fish` *cancelled* throws nothing, raises `charge_cancelled` once, leaves the line Idle and the hold released; in Toggle mode with no charge, `fish` *cancelled* changes nothing.
- [ ] **AC-7:** `fish` pressed and released inside one step throws with `c` 0 and a distance of 5.0 m.

---

## Implementation Notes

*Derived from GDD rule 3 and Formula 1:*

- `c` rises 0 to 1 over `cast_charge_s` of game time; at `c` = 1 it waits at full (no auto-throw, no overcharge). A release always throws, even at 0; the shortest cast is `cast_min_m`.
- In Toggle mode the charge is the time between the two presses; nothing else differs.
- `charge_cancelled(player)` goes through the hub's `announce_charge_cancelled`.

---

## Out of Scope

- Story 003: the distance and the landing point
- Story 004: flight and the water test

---

## Files

- src/casting_tangle/casting_tangle.gd
- tests/unit/casting_tangle/casting_tangle_charge_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/casting_tangle/casting_tangle_charge_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/casting-tangle/story-001-line-state-and-charge-start.md`; `production/epics/settings-input/story-007-context-exit-cancels-holds.md`, `story-011-setting-values.md`
- Unlocks: `story-003-cast-distance-and-landing-point.md`, `story-004-flight-and-water-test.md` (in `production/epics/casting-tangle/`)
