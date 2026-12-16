# Story 011: Per-player meters and shared hits

> **Epic**: Chill Meter & Smoking
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/chill-meter-smoking.md` (rules 16, 17)
**Requirement**: `TR-chill-meter-smoking-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time
**ADR Decision Summary**: Per-player private state (meters, line, needle) lives in the owning module, keyed by player index; each player's timers use their own `game_dt`. A remote player is represented by another player index, so the same code runs with fake players at MVP.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Per-player private state changes inside its own module.
- Forbidden: Never share one player's meter with another.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/chill-meter-smoking.md`, scoped to this story:*

- [ ] **AC-23:** with two players, three Trout Runtz hits by player 1 leave player 2's meter, state, vibrance and Cooler unchanged; `apply_shared_hit(player 2, Trout Runtz, 26.0, player 1)` raises player 2's meter by 26.0, sets their strain in effect to Trout Runtz, leaves their Cooler unchanged and takes no hold for player 2; with Trout Runtz not unlocked for player 2 the meter still rises by 26.0 but their strain in effect is none, `tier_for` gives 0 and a YAK LOCKED they reach raises no bonus flag.

---

## Implementation Notes

- Fake the second player in the test; no network is involved.
- `apply_shared_hit` skips the Cooler, the hold and the Hunger cost (Hunger hears `smoked` only from real hits).
- The wire form for a peer is story 012 (Blocked).

---

## Out of Scope

- Story 012: serialising for a peer
- Multiplayer's transport (Alpha)

---

## Files

- src/chill_meter/chill_meter.gd
- tests/unit/chill_meter/chill_meter_players_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/chill_meter/chill_meter_players_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/chill-meter-smoking/story-002-a-hit-gain-weed-and-strain.md`, `story-008-yak-bonus-raised-or-withheld.md`
- Unlocks: `story-012-meter-serialised-for-a-peer.md`
