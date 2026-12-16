# Story 001: Per-player line and the start of a charge

> **Epic**: Casting & Tangle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/casting-tangle.md` (rules 1, 2)
**Requirement**: `TR-casting-tangle-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File
**ADR Decision Summary**: Settings & Input keeps per-action state (held flag plus this frame's pressed, released and cancelled edges) under exactly one active context of seven; button edges are read only in `_process` time (game-time `tick`), never in a physics step. A context change cancels held actions and announces `input_context_changed`.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for input (4.5 SDL3, 4.6 dual focus, 4.7 device ids)
**Engine Notes**: Read `pressed(&"fish")` and `held(&"fish")` from `tick(delta)`, never `_physics_process`; a `fish` already down when Gameplay began is not a new press.

**Control Manifest Rules (this layer)**:
- Required: Per-player state keyed by the `int` slot; shared-state changes are `GameCommand`s, per-player private state (the line) changes in this module. Game-time timers read `Session.game_dt(delta, player)`.
- Forbidden: Never read input devices; never read a button edge in a physics step.
- Guardrail: ≤ 0.05 ms with four lines (story 013).

---

## Acceptance Criteria

*From GDD `design/gdd/casting-tangle.md`, scoped to this story:*

- [ ] **AC-1:** two lines with the same origin, direction, charge, loadout and outline land on the same point exactly; with two players each with a line, one tangling leaves the other's state, hold and signals unchanged.
- [ ] **AC-2:** with Player Controller state Kayak, the Gameplay context, an Idle line and `can_fish` true, pressing `fish` makes the line Charging with the hold `casting` up; in each of On foot, Boarding, Disembarking, Capsized and In Bed, and in the Phone or Settings context, the line stays Idle with no signal and no hold.
- [ ] **AC-3:** with `fish` already down when the Gameplay context begins, no charge starts until it is released and pressed again; with the Spincast Combo when a charge starts, a loadout change before the throw leaves this throw on `R` 25.3 m and the next charge resolves again.

---

## Implementation Notes

*Derived from GDD rules 1–2 and ADR-0005 Decision 3:*

- Line states: Idle, Charging, Flying, Tangled, Waiting, Busy, Recovering. A charge starts only when Player Controller's state is Kayak, the context is Gameplay, the line is Idle, the press is new, and `can_fish` is true.
- At charge start resolve `cast_distance` and `tangle_escape` once through `GearDB.resolve` with the player's `loadout` and keep them until the line is Idle again.
- No random numbers anywhere in this module: the same inputs always give the same landing point.
- The `casting` hold with Player Controller is story 010's; here assert the call through a fake.

---

## Out of Scope

- Story 002: charge rise, release and cancel
- Story 010: the hold and leaving the kayak
- Story 011: `can_fish` refusal

---

## Files

- src/casting_tangle/casting_tangle.gd
- src/casting_tangle/line_state.gd
- tests/unit/casting_tangle/casting_tangle_charge_start_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/casting_tangle/casting_tangle_charge_start_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/settings-input/story-002-per-action-state.md`, `story-006-seven-contexts.md`; `production/epics/session-composition/story-003-game-time-and-time-stops.md`; the Gear & Item Database and Player Controller epics for `resolve` and the player state (stories not yet created: use fakes)
- Unlocks: `story-002-charge-and-release.md` (in `production/epics/casting-tangle/`)
