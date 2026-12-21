# Story 003: One-line message queue and priorities

> **Epic**: HUD & Catch Banner
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hud-catch-banner.md` (rules 9, 10)
**Requirement**: `TR-hud-catch-banner-001` (provisional ID)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: The HUD collects refusal, hint, result and capsize events from the hub and shows them one at a time; it decides nothing about play. Queue and priority rules are pure logic.
**ADR Version**: 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the queue is LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Game-time timers use `Session.game_dt`; message text comes from the string table.
- Guardrail: ≤ 0.5 ms CPU per frame (story 013).

---

## Acceptance Criteria

*From GDD `design/gdd/hud-catch-banner.md`, scoped to this story:*

- [ ] **AC-9:** with `message_queue_max` 2 a hint showing is replaced at once by a refusal and not queued; a refusal showing with two results then a hint queued holds the two results and drops the hint; the showing refusal arriving again restarts its hold with the queue unchanged.
- [ ] **AC-9:** a priority 1 message showing and two priority 1 queued drop an arriving priority 3; a third priority 1 drops the oldest queued priority 1; `smoke_refused(no_item)` arriving twice more while one waits keeps one copy and shows once; `cast_refused` and `smoke_refused(munchies)` in one frame show "Munchies maxed. Eat first." once.
- [ ] **AC-24:** `capsized` shows the capsize line as priority 3 for `message_hold_s`, never in Warning red, and it waits behind a priority 2 refusal.

---

## Implementation Notes

- `MessageQueue` pure class: `push(kind, key, priority)`, `tick(dt)`, `current()`.
- Text keys come from the string table.

---

## Out of Scope

- Story 006: the midnight line replacement rules (they use this queue)

---

## Files

- src/hud/hud_message_queue.gd
- tests/unit/hud/hud_message_queue_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/hud/hud_message_queue_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hud-catch-banner/story-001-formatters-formulas-and-config.md`
- Unlocks: `story-006`, `story-008`
