# Story 004: Banner queue, timeline and quip rotation (Formula 4)

> **Epic**: HUD & Catch Banner
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hud-catch-banner.md` (rules 11, 12, Formula 4)
**Requirement**: `TR-hud-catch-banner-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: The HUD collects a landing's follow-on events (catch rows C5-02, C5-03: `entry_logged`, `catch_kept`, `rarity_completed`, `strain_unlocked`) in the same frame and orders them catch, milestone, unlock; it is hidden in Cutscene / Loading.
**ADR Version**: 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the queue is LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Events are consumed through the hub in subscriber order; the HUD makes no calls into publishers.
- Guardrail: ≤ 0.5 ms CPU per frame (story 013).

---

## Acceptance Criteria

*From GDD `design/gdd/hud-catch-banner.md`, scoped to this story:*

- [ ] **AC-11:** `rarity_completed`, `strain_unlocked` and the landing's own catch events in one frame show catch, milestone, unlock starting at 0, 4.6 and 7.7 s and ending at 10.8 s at the defaults.
- [ ] **AC-11:** three catch banners waiting and one showing queue a fourth with `minor_banner_hold_s`; a milestone arriving with the queue full of a milestone and two catches is dropped (the newest); an unlock arriving into the same queue drops the milestone and is queued.
- [ ] **AC-22:** a string table with 2 quips for a rarity gives no two consecutive banners with the same quip id over 20 catches; a set with 1 quip repeats and nothing loops or fails.

---

## Implementation Notes

- `BannerQueue` pure class ordering by frame batch and kind; the banner's slide and hold timeline follows Formula 4.

---

## Out of Scope

- Story 005: banner content and layout
- Story 006: banners kept through the overnight and Loading hide

---

## Files

- src/hud/hud_banner_queue.gd
- tests/unit/hud/hud_banner_queue_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/hud/hud_banner_queue_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hud-catch-banner/story-001-formatters-formulas-and-config.md`
- Unlocks: `story-005`, `story-006`
