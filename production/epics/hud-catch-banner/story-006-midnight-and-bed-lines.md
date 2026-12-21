# Story 006: Midnight warnings, bed lines and banners through the overnight

> **Epic**: HUD & Catch Banner
> **Status**: Ready — unblocked 2026-12-16: ADR-0011 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hud-catch-banner.md` (rules 13, 15)
**Requirement**: `TR-hud-catch-banner-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011: HUD and UI Layer (Accepted), with ADR-0003 and ADR-0007
**ADR Decision Summary**: The HUD sits in the layer stack below the cover (layer 100) and is hidden in Cutscene / Loading; banners queued during a hide are kept and shown first after the wake. The HUD draws the lines the hub's warning and catch-in-progress events request and decides nothing.
**ADR Version**: 2026-12-16 (ADR-0011)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH
**Engine Notes**: As story 005.

**Control Manifest Rules (this layer)**:
- Required: Covers sit above the HUD (`UILayers.COVER` 100); the cover's `ColorRect` uses `MOUSE_FILTER_IGNORE`.
- Guardrail: ≤ 0.5 ms CPU per frame (story 013).

---

## Acceptance Criteria

*From GDD `design/gdd/hud-catch-banner.md`, scoped to this story:*

- [ ] **AC-12:** in co-op with Sam in bed through both warnings, Sam gets up at 23:10 and sees "Last call" once for `warning_hold_s` and never "Getting late"; Sam in bed with Alex and Jo up sees "Waiting for Alex, Jo", Alex sees "Sam's in bed", and both lines change in the frame `players_in_bed` changes.
- [ ] **AC-14:** a fight at 24:00 shows "Midnight. Land it and you're out." still showing 10 s later and gone when the catch ends; a first catch landed with `catch_kept` shows no banner before the overnight and its NEW banner with the quip "Didn't keep till morning." first after the wake, followed by "All Commons logged" and "New at The Guy: [name]" when it completes a rarity.
- [ ] **AC-14:** a tangle at 24:00 shows "Midnight. Get free and you're out."; another player's flag shows "Midnight. Waiting on [name]." (never in solo) and the local tangle replaces it in place; a queued own-fish line is replaced in place by the waiting line or dropped; a fish landing and Loading in the same frame, in either delivery order, queues the banners, keeps them through the hide and shows them first after the wake; the grace cases (boot, let-go fish, co-op restart after the wake) show the quips and stringer lines the GDD lists.

---

## Implementation Notes

- Fakes for Day, Night & Sleep, Casting & Tangle and Inventory; co-op via fake players (real co-op is Alpha).

---

## Out of Scope

- Story 004: queue ordering maths
- Story 008: the general context hide and pause behaviour

---

## Files

- src/hud/hud_warnings.gd
- tests/integration/hud/hud_midnight_and_bed_lines_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/hud/hud_midnight_and_bed_lines_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hud-catch-banner/story-003-message-queue.md`, `story-004-banner-queue-and-timeline.md`
- Unlocks: None
