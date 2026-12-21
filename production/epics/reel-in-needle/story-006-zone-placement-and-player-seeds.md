# Story 006: Zone placement and per-player dice

> **Epic**: Reel-in Needle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/reel-in-needle.md` (rules 4, 17; Formula 3)
**Requirement**: `TR-reel-in-needle-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time
**ADR Decision Summary**: `Session.rng(stream)` returns a dedicated `RandomNumberGenerator` per named stream; a module may register another at build time, seeded by 64-bit FNV-1a of the stream name XOR the master seed. Tests construct `Session` with fixed seeds per stream. Shared-state rolls (catch, wait) are host commands; per-player private state changes inside its own module.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Per-player private state (meters, line, needle) changes inside its own module.
- Forbidden: Never use the `catch` stream for needle dice (Fish DB's roll is the only fish roll).
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/reel-in-needle.md`, scoped to this story:*

- [ ] **AC-4:** with a fixed seed and Common zones at best gear (green 0.325, blue 0.0875), 10,000 placements keep every green and blue inside [0.04, 0.96], never overlap, leave at least 0.02 between them, and put blue left of green in 50% ± 2%; u1 0.5 and u2 0.25 with green 0.26 and blue 0.07 give green 0.37–0.63 and blue 0.16–0.23.
- [ ] **AC-23:** two players' fights with fixed seeds, both stopping in the same step, each score on their own in player order and each player's next zone places are the same on every run, whichever is scored first; when one fish escapes, the other fight and every later draw of its zones equal a run where the first player never fought.

---

## Implementation Notes

- Formula 3 is a pure static function of `(u1, u2, green, blue, edge_margin, zone_gap)`.
- Each player's fight holds its own `RandomNumberGenerator`, seeded from a per-player stream registered with Session at build (`needle_p<N>`); this keeps one player's draws independent of the other's. Confirm the stream-registration call at readiness.
- Needle dice are not saved at MVP; a reload starts a fresh fight state anyway (Idle).

---

## Out of Scope

- Story 008: when the zones are re-placed
- Shipped guest handling (Multiplayer, Alpha)

---

## Files

- src/reel_in_needle/zone_placement.gd
- src/reel_in_needle/fight.gd
- tests/unit/reel_in_needle/reel_in_needle_zone_placement_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/reel_in_needle/reel_in_needle_zone_placement_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/reel-in-needle/story-002-fight-start-and-fixed-setup.md`
- Unlocks: `story-007-scoring-a-stop.md`, `story-008-speed-up-and-re-zone.md`
