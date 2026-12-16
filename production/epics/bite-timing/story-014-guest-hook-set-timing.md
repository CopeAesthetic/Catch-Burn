# Story 014: Host authority and a guest's hook-set timing

> **Epic**: Bite Timing
> **Status**: Ready — unblocked 2026-12-16: ADR-0015 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/bite-timing.md` (rule 17; qa gaps)
**Requirement**: `TR-bite-timing-006` (provisional ID; no entry in the registry yet)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0015 (Accepted; net transport and replication, Alpha)
**ADR Decision Summary**: ADR-0015 is not Accepted, so how a guest's `fish` press reaches the host and how its timing is judged against network delay are undecided. ADR-0002 already puts rolls on the host through `GameCommand`s, and ADR-0003 keeps events plain-valued so they can be replicated.
**ADR Version**: 2026-12-16 (ADR-0015)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (networking; ADR-0015 pending)
**Engine Notes**: Re-read ADR-0015's Engine Compatibility once Accepted.

**Control Manifest Rules (this layer)**:
- Required: The host runs every wait and makes every roll; a guest's request carries the guest's own tier, Chill state, logged set, lure and flags.
- Forbidden: Never let network delay change the rolled catch.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*The GDD has no acceptance criterion for this: its AC list says the guest's hook-set timing waits on Multiplayer (AC-27 tests only the host's own per-player handling). Provisional criteria from rule 17, to be replaced when ADR-0015 is Accepted:*

- [ ] A guest's line has its own wait, request, window and outcome on the host, and the host's per-player ordering (story 005) holds with a guest in the session.
- [ ] A guest's hook-set press is judged against the hook-set window with a stated allowance for network delay, set by ADR-0015, and never changes the rolled catch.

---

## Implementation Notes

- Write the final criteria after ADR-0015 and the Multiplayer GDD; do not implement before then.
- Co-op is Alpha; the epic stays solo and host-local until then.

---

## Out of Scope

- Stories 001–013: the solo and host-local behaviour

---

## Files

- tests/integration/bite_timing/bite_timing_guest_timing_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/bite_timing/bite_timing_guest_timing_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/bite-timing/story-005-separate-streams-and-player-order.md`, `story-008-hook-set-window.md`; ADR-0015 accepted
- Unlocks: None
