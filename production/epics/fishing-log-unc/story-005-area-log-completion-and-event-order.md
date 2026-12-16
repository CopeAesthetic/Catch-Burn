# Story 005: Area and log completion, and the fixed event order

> **Epic**: Fishing Log & Unc
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fishing-log-unc.md` (rules 6, 12; Edge Cases: order of events)
**Requirement**: `TR-fishing-log-unc-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: The log emits `area_completed(player, area)` and `log_completed(player, total)`; an emitter's ordering obligations are its own, written beside the signal. Dispatch is synchronous and depth-first, so the order of `announce_*` calls inside one landing is the order listeners see.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Depth-first dispatch is proven by `production/epics/event-hub/story-001-dispatch-verification-probes.md`.

**Control Manifest Rules (this layer)**:
- Required: Ordering obligations sit on the emitter and are tested with a recording listener.
- Forbidden: Never rely on a listener's order within one signal.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/fishing-log-unc.md`, scoped to this story:*

- [ ] **AC-11:** on the fixture data (one area of 4 ponds, 40 entries; reachable title steps 0, 1, 2 and 7 at thresholds 0, 9, 36 and 40) with every non-Lost-Legend entry logged except the last pond's last Common and no Lost Legend logged, landing that Common records in order, each once: `entry_logged`, `rarity_completed` (Common), `pond_completed`, `area_completed`, `title_raised`; no `log_completed`. Landing the four Lost Legends then emits `entry_logged` each, and the fourth also `log_completed(40)` then `title_raised`; none emits `rarity_completed`.
- [ ] **AC-12:** on the MVP data (one pond, its whole area) with 8 of the 9 other entries logged and the Lost Legend not, landing the 9th emits `area_completed` once, `has_reached` the area's key is true, Unc's screen data includes the Lost Legend row (rarity and "???"), and `log_completed` has not been emitted; landing the Lost Legend emits `log_completed(10)` once.

---

## Implementation Notes

*Derived from GDD Edge Cases:*

- The fixed order for one landing, each at most once: `entry_logged` or `personal_best_set` (never both), `trophy_landed`, `rarity_completed`, `pond_completed`, `area_completed`, `log_completed`, `title_raised`, `story_unlocked`.
- Pond and area completion never count Lost Legends; an area's Lost Legends open when its other entries (36 in the full game) are logged. The screen-data part of AC-12 is a plain function returning rows; the screen itself is story 015.

---

## Out of Scope

- Story 004: rarity and pond milestones
- Story 008: the title step and its event
- Story 015: Unc's screen

---

## Files

- src/fishing_log_unc/fishing_log_unc.gd
- tests/unit/fishing_log_unc/fishing_log_unc_event_order_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fishing_log_unc/fishing_log_unc_event_order_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fishing-log-unc/story-004-rarity-and-pond-completion.md`, `story-008-title-steps.md`
- Unlocks: None
