# Story 012: Meter serialised for a peer

> **Epic**: Chill Meter & Smoking
> **Status**: Blocked — BLOCKED: ADR-0015 is Proposed — accept it with `/architecture-decision accept ADR-0015` once decided (net transport and replication; co-op is Alpha)
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/chill-meter-smoking.md` (rule 17)
**Requirement**: `TR-chill-meter-smoking-???` (no registry entry covers the co-op wire form; the registry has 001–006 only)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0015: Net Transport and Replication (Proposed; not yet a file)
**ADR Decision Summary**: Not yet decided. Add the ADR's summary here once accepted.
**ADR Version**: unversioned (ADR-0015 has no file yet)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (GodotSteam on 4.7 untested here)
**Engine Notes**: Verify against ADR-0015 once written.

**Control Manifest Rules (this layer)**:
- Required: Plain values only; no object references cross a peer.
- Forbidden: none specific to this story.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/chill-meter-smoking.md`, scoped to this story:*

- [ ] **AC-24:** any meter state serialised for another peer holds only the meter value, the strain id, `yak_left_s`, the window time left, the bonus flag and whether it is armed, and a peer rebuilding from it publishes the same `chill_state` and `yak_locked`.

---

## Implementation Notes

- The shape of the dictionary is fixed by the GDD; its encoding and send path wait on ADR-0015.
- Round-trip test: serialise at each state in AC-16 and AC-13, rebuild into a fresh instance, compare published values.

---

## Out of Scope

- The transport and Multiplayer (Alpha)

---

## Files

- src/chill_meter/chill_meter.gd
- tests/unit/chill_meter/chill_meter_peer_form_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/chill_meter/chill_meter_peer_form_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/chill-meter-smoking/story-011-per-player-meters-and-shared-hits.md`
- Unlocks: None
