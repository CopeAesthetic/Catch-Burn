# Story 007: Overnight handover in Scene Flow's Hold

> **Epic**: Day, Night & Sleep
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/day-night-sleep.md` (rule 8)
**Requirement**: `TR-day-night-sleep-005`, `TR-day-night-sleep-008` (the overnight budget, a first-story criterion per the epic)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Scene Structure and Transitions (with ADR-0003 for `overnight_started`, `day_started` and the step registrations)
**ADR Decision Summary**: Scene Flow hands this module `register_transitions(request, current_area)` at build time. On the frame the handover begins this module announces `overnight_started(reason)`, then requests a `TransitionRequest` of kind `&"overnight"` for `Session.WORLD`. Scene Flow sets the Cutscene / Loading context on acceptance (before later modules read input), stops time in solo and fades. In `on_hold` this module runs steps 1–3 (registered handlers, `register_overnight_step(slot, handler)`), step 4 (new day, `day_started`), the wake-up save, then the wake's `place`, and calls `release`.
**ADR Version**: 2026-12-16 (ADR-0007); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM (ADR-0007: no API used post-dates the cutoff)
**Engine Notes**: Scene Flow's cover runs on real time; the Hold watchdog uses `Time.get_ticks_msec()`. The steps run synchronously inside `on_hold` unless a handler takes time; AC-12's fakes take 1 s each, so the handover must wait on each step's completion, not on a frame.

**Control Manifest Rules (this layer)**:
- Required: A transition is `SceneFlow.transition(TransitionRequest)`. The owner places the player as its last act before `release(player)`, only inside Hold. Earlier modules reach Scene Flow only through `register_transitions`. Day, Night & Sleep emits `overnight_started` before the transition's Cover.
- Forbidden: Never place a player outside a transition's Hold (except the listed exceptions).
- Guardrail: Overnight ≤ 3.3 s, black hold ≤ 1.5 s for steps 1–4 (TR-day-night-sleep-008).

---

## Acceptance Criteria

*From GDD `design/gdd/day-night-sleep.md`, scoped to this story:*

- [ ] **AC-12:** with fakes for Inventory, Economy and Deliveries registered at slots 1–3, each logging its call and taking 1 s, and a fake wake-up save, the overnight's log reads spoilage, payout, deliveries, new day, wake-up save, wake, each starting only after the one before has finished.
- [ ] **AC-14:** at the end of day 1's overnight, `day_number` is 2, `time_of_day` is 6.0, and `day_started` is announced exactly once.
- [ ] **AC-22:** with the defaults and fakes that each take 0.5 s plus a 1.0 s wake-up save, and Scene Flow's fade-only stub at `cover_fade_s` 0.4, the time from the start of the fade out to the end of the fade up is ≤ 3.3 s, and the player can move on the frame the fade up ends.
- [ ] `overnight_started(reason)` is announced before the transition is requested, and an action pressed in the handover's first frame is dropped (the context changes before later modules read input).

---

## Implementation Notes

*Derived from ADR-0007 Decisions 6, 7 and 9, ADR-0003 Decision 7 and GDD rule 8:*

- `register_overnight_step(slot: int, handler: Callable)` for slots 1–3 (architecture.md API); step 4 is this module's own (`day_started`). Handlers run in slot order, then registration order.
- **The wake-up save** is Save/Load's (its rule 5). SaveRegistry is built at step 5, before this module, so it is passed in `setup`. ADR-0008 does not say what the wake-up save does at MVP (files are ADR-0012's): call it through an injected `Callable` and use a fake in tests; confirm its MVP form at `/story-readiness`.
- Steps 1 and 4 touch players in the session only, read as each step runs (`Session.players()` at that moment), never from a list taken at the start.
- Until Scene Flow exists, use a fake `request` Callable that calls `on_hold` and accepts `release`; the real fade is Scene Flow's.
- Place `&"overnight"` stop (story 002) for the handover's life.
- GDD Open Question 13 (an aborted overnight) is story 013, blocked.

---

## Out of Scope

- Story 008: the wake routine and `place`
- Story 013: the Aborted outcome
- Inventory, Deliveries, Economy, Hunger, Chill epics: their step handlers and `day_started` resets (AC-10, AC-13)

---

## Files

- src/day_night_sleep/day_night_sleep.gd
- src/day_night_sleep/overnight.gd
- tests/integration/day_night_sleep/day_night_sleep_overnight_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/day_night_sleep/day_night_sleep_overnight_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/day-night-sleep/story-005-bed-starts-overnight.md`, `story-006-midnight-grace.md`; `production/epics/scene-flow-loading/story-002-transition-phases.md` (the fade-only transition AC-22 times; until it lands, use the fake `request` Callable in Implementation Notes)
- Unlocks: `production/epics/day-night-sleep/story-008-wake-in-bed.md`, `story-011-drift-off-closes-menus.md`, `story-013-aborted-overnight.md`, `story-014-quit-during-overnight.md`; `production/epics/event-hub/story-008-midnight-drift-off.md`
