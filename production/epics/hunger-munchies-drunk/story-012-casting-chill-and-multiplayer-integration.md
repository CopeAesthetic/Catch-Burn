# Story 012: Casting, Chill and multi-player integration

> **Epic**: Hunger, Munchies & Drunk
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/hunger-munchies-drunk.md` (rules 1, 7; Dependencies)
**Requirement**: `TR-hunger-munchies-drunk-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Casting asks Hunger `can_fish`, Chill asks `can_smoke` (direct queries to an earlier module); Casting owns `cast_refused` and Chill owns `smoke_refused`. Maxed gates only the start of a new charge or hit and never cancels a line already out. Each player's record is independent.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Hunger is built before Casting and Chill.
- Forbidden: Never share one player's meters with another.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/hunger-munchies-drunk.md`, scoped to this story:*

- [ ] **AC-6:** a line Flying, Waiting or Busy when the player becomes Maxed is not cancelled and the catch continues; Maxed with an Idle line and a `fish` press starts no charge and raises one `cast_refused`; Maxed leaves paddling, `interact`, the phone and `eat` working.
- [ ] **AC-24:** Maxed with `smoke` pressed gives no hit and `smoke_refused(munchies)`; `munchies` filling while the Chill meter is 60 leaves the meter draining at 0.5 points/s, not reset; `can_smoke` true but the player YAK LOCKED gives Chill's refusal, no `smoked` raised and nothing charged.
- [ ] **AC-25:** with two players, player A eating and smoking leaves player B's values unchanged; a guest who joins on day 4 gets a new record and the top-up.

---

## Implementation Notes

- Matches Chill's AC-27 from the other side; share fixtures where the epics allow.
- Co-op is tested with fake players; the networked version is Multiplayer's (Alpha).

---

## Out of Scope

- Chill's meter logic and Casting's charge logic

---

## Files

- tests/integration/hunger/hunger_casting_gate_test.gd
- tests/integration/hunger/hunger_chill_gate_test.gd
- tests/integration/hunger/hunger_players_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/hunger/hunger_casting_gate_test.gd`, `hunger_chill_gate_test.gd` and `hunger_players_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/hunger-munchies-drunk/story-003-the-gates.md`, `story-011-save-section-and-guest-catch-up.md`; the Casting & Tangle epic's charge story
- Unlocks: None
