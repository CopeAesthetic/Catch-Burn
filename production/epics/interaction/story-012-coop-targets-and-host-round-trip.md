# Story 012: Co-op targets and the host round trip

> **Epic**: Interaction (E)
> **Status**: Ready — unblocked 2026-12-16: ADR-0015 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Core
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/interaction.md` (rules 14, 15; Edge Cases; Open Question 6)
**Requirement**: `TR-interaction-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0015 (Accepted; how `query` and `use` reach the host and how a stale answer is refused), with ADR-0002 for host authority
**ADR Decision Summary**: ADR-0002 settles that shared objects are answered by the host and `use` of shared state is a `GameCommand` through `Session.request`. ADR-0015 is not Accepted, so the wire format and stale-answer handling are not embedded here.
**ADR Version**: 2026-12-16 (ADR-0015); ADR-0002 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (networking behaviour not yet decided)
**Engine Notes**: None until ADR-0015.

**Control Manifest Rules (this layer)**:
- Required: Each player's target, prompt and tint are decided on that player's machine the same frame; shared objects are answered by the host.
- Forbidden: Never make the prompt wait on the network for the cast.
- Guardrail: ≤ 0.1 ms per local player per step.

---

## Acceptance Criteria

*From GDD `design/gdd/interaction.md`, scoped to this story; to be refined when ADR-0015 is Accepted:*

- [ ] **AC-22:** two players on foot both facing the Drop Box (a stub owner answering usable): when one presses `interact` one `use` is sent and the other's prompt is still Ready; when both press in the same step two `use` requests reach the owner; tint and prompt show only on the machine of the player who faces the object.
- [ ] A guest's `query` for a shared object reaches the host and the answer returns; the guest shows no prompt until the first answer, then Ready or Refused, never dim then bright.
- [ ] A press whose answer is a round trip old and has since changed is refused by the owner and the guest sees the dimmed prompt on the next answer.

---

## Implementation Notes

- AC-22 can be run locally with two stub players before the network exists; the other two criteria wait for the transport.
- GDD gap: Multiplayer's GDD must add the networked version including the stale-answer case.

---

## Out of Scope

- The transport and replication (ADR-0015 and the Multiplayer epic, Alpha)

---

## Files

- src/interaction/interaction.gd
- tests/integration/interaction/interaction_coop_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/interaction/interaction_coop_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interaction/story-006-one-press-one-use-and-lockout.md`, `story-007-owner-answers-and-states.md`
- Unlocks: None
