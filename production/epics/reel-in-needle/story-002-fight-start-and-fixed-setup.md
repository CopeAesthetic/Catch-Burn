# Story 002: Fight start and fixed setup

> **Epic**: Reel-in Needle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/reel-in-needle.md` (rules 1, 2, 16; States and Transitions)
**Requirement**: `TR-reel-in-needle-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts (with ADR-0002 for the per-player game-time fight)
**ADR Decision Summary**: Bite Timing → Reel-in Needle runs by the events `fish_hooked` and `catch_cancelled`; Reel-in Needle → Bite Timing by the call `catch_resolved(player, outcome)`. A direct call goes only to a module built earlier (here Gear, Chill's `yak_locked` query). Game-time modules never implement `_process`; `Main` calls `tick(delta)` and the module asks `Session.game_dt(delta, player)`.
**ADR Version**: 2026-12-14 (ADR-0003); 2026-12-14 (ADR-0002)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: The catch chain follows ADR-0003 D2; per-player private state (the needle) changes inside its own module.
- Forbidden: Never leave a line, wait or catch alive into overnight steps 1–4.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/reel-in-needle.md`, scoped to this story:*

- [ ] **AC-1:** with a fake Bite Timing and a fake Gear returning the bases, `fish_hooked(p, Common)` gives state Fighting, pulls 1, spare 0, the needle at 0 moving right and no stop scored in that step; the next `fish` press is the first stop.
- [ ] **AC-2:** in a fight under way, a fake Chill's `yak_locked` turning true and the fake Gear's answers changing leave the speed (before the per-stop speed-up), zone widths, pulls needed and spare unchanged; Gear was asked exactly once for each of the four keys at the start.
- [ ] **AC-13:** a second `fish_hooked` during a fight is ignored and the fight goes on unchanged; `catch_cancelled` in Idle changes and emits nothing.

---

## Implementation Notes

- One fight record per player (rule 16): `state`, `class`, `pulls`, `pulls_needed`, `spare`, `speed`, `needle`, `dir`, `zones`, `pause_left`, `stops`.
- The fight reads Gear's four keys (`needle_speed`, `green_zone`, `blue_zone`, `line_forgiveness`) once, in the `fish_hooked` step, and Chill's `yak_locked(player)` once. Hold them in the record; never re-query.
- The press that set the hook belongs to Bite Timing; count only `fish` presses delivered after `fish_hooked` (Bite Timing AC-29).
- Numbers come from stories 003 and 004; use the bases directly here.

---

## Out of Scope

- Story 003: Formula 1 and 2 values
- Story 004: YAK LOCKED, junk, out-of-range rarity
- Story 005: press handling and the pause

---

## Files

- src/reel_in_needle/reel_in_needle.gd
- src/reel_in_needle/fight.gd
- tests/unit/reel_in_needle/reel_in_needle_fight_start_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/reel_in_needle/reel_in_needle_fight_start_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/reel-in-needle/story-001-fight-knobs-and-data-checks.md`
- Unlocks: stories 003–010 in `production/epics/reel-in-needle/`
