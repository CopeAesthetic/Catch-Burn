# Story 014: Co-op: each player keeps their own log

> **Epic**: Fishing Log & Unc
> **Status**: Ready — unblocked 2026-12-16: ADR-0015 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Core
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fishing-log-unc.md` (rule 8)
**Requirement**: `TR-fishing-log-unc-???` — no TR covers co-op; the GDD marks AC-21 "cannot run until Multiplayer exists".
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — nothing matches)*

**ADR Governing Implementation**: ADR-0015 (Accepted; net transport and replication)
**ADR Decision Summary**: ADR-0015 is not Accepted, so how the host applies a guest's landing to the guest's own record is undecided. ADR-0002 already keeps per-player state keyed by slot and routes shared-state changes through the host; ADR-0008 binds slots to records.
**ADR Version**: 2026-12-16 (ADR-0015)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (networking; ADR-0015 pending)
**Engine Notes**: Re-read ADR-0015's Engine Compatibility once Accepted.

**Control Manifest Rules (this layer)**:
- Required: Every per-player call and event carries the slot; the host applies every landing to the right player's log.
- Forbidden: Never merge or share rows between players (Pillar 5).
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/fishing-log-unc.md`, scoped to this story:*

- [ ] **AC-21:** with a host and a guest with empty logs, the guest landing a Yellow Perch logs only the guest's row and leaves the host's log unchanged; both landing a Pumpkinseed in the same step logs each log's own row once.

---

## Implementation Notes

- Until ADR-0015 is Accepted, the per-slot isolation is already proved by story 002 with two fake slots; this story adds the real host, guest and replication path.
- A guest's catches on a friend's pond count only in the host's save (GDD Open Question 5).

---

## Out of Scope

- Story 002: single-process per-slot landing

---

## Files

- tests/integration/fishing_log_unc/fishing_log_unc_coop_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/fishing_log_unc/fishing_log_unc_coop_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fishing-log-unc/story-002-landing-logs-an-entry.md`; ADR-0015 accepted
- Unlocks: None
