# Story 010: Overnight through Scene Flow

> **Epic**: Scene Flow & Loading
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/scene-flow-loading.md` (rules 4 and 5; Day, Night & Sleep rules 8–9)
**Requirement**: `TR-scene-flow-loading-002`, `TR-scene-flow-loading-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Scene Structure and Transitions
**ADR Decision Summary**: Day, Night & Sleep requests `&"overnight"` for `Session.WORLD` through its registered `request` Callable. Its `on_hold` runs steps 1–4, the wake-up save, then `wake_in_bed`'s place, then calls `release`. Scene Flow's fade-only stub covers it; the fade up begins on a placed player.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: The owner places as its last act before `release(player)`, only inside Hold. Day, Night & Sleep emits `overnight_started` before the transition's Cover.
- Forbidden: Never place a player outside a transition's Hold.
- Guardrail: Overnight ≤ 3.3 s (Day, Night & Sleep AC-22, tested in its story 007).

---

## Acceptance Criteria

*From GDD `design/gdd/scene-flow-loading.md`, scoped to this story:*

- [ ] **AC-11:** with the real Day, Night & Sleep and fake step handlers, the overnight's steps run only while alpha is 1; `wake_in_bed`'s `place` is the last act of Hold, after the wake-up save and before `release`, while alpha is still 1; the first Reveal frame shows the placed player; the context is Gameplay when the fade up completes.
- [ ] A blackout wake (`wake_in_bed(player, &"blackout")`) runs through the same contract and a handover requested during it is refused, then accepted on `transition_finished`.

---

## Implementation Notes

- This is the real-module version of Day, Night & Sleep stories 007–008, which test against a fake Scene Flow.
- The HUD half (AC-26: the Midnight Grace banner shown after the wake) waits on the HUD epic.

---

## Out of Scope

- Day, Night & Sleep stories 007 and 008: the steps and the wake routine
- HUD & Catch Banner epic: AC-26

---

## Files

- tests/integration/scene_flow/scene_flow_overnight_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/scene_flow/scene_flow_overnight_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/scene-flow-loading/story-004-first-request-and-forced-overnight.md`, `story-009-boot-and-main-wiring.md`; `production/epics/day-night-sleep/story-007-overnight-handover.md`, `story-008-wake-in-bed.md`
- Unlocks: None
