# Story 021: Remote pushes and co-op controller state

> **Epic**: Player Controller
> **Status**: Ready — unblocked 2026-12-16: ADR-0015 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Core
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/player-controller.md` (rules 18, 21; Open Question 6)
**Requirement**: `TR-player-controller-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0015 (Accepted; multiplayer: how remote pushes and the controller's plain state are sent and smoothed), with ADR-0006 for the host-only `apply_push`
**ADR Decision Summary**: ADR-0006 settles `apply_push` on the host only and leaves remote players' pose smoothing to ADR-0015. ADR-0015 is not Accepted, so its decisions are not embedded here.
**ADR Version**: 2026-12-16 (ADR-0015); ADR-0006 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (networking behaviour not yet decided)
**Engine Notes**: None until ADR-0015.

**Control Manifest Rules (this layer)**:
- Required: `apply_push` is called on the host only; a player's own look is applied on their own machine the same frame.
- Forbidden: Never wait for the network before moving the local camera.
- Guardrail: ≤ 0.2 ms per physics step for four controllers on the host.

---

## Acceptance Criteria

*From GDD rules 18 and 21 and ADR-0006 Decision 6, scoped to this story; to be refined when ADR-0015 is Accepted:*

- [ ] A push sent by a remote peer's kayak is delivered to the host's `apply_push(impulse, source)` with the source slot named, and is summed with local pushes of the same step before the single tip test.
- [ ] A guest's controller state (mode, position, heading, `head_yaw`, pitch, velocity, capsize timer, hold count, and In Bed's slot and `bed_head_yaw`) reaches the host and other peers and is drawn at the smoothing ADR-0015 chooses.
- [ ] A capsize decided by the host shows on every peer, and no item changes on any peer.

---

## Implementation Notes

- GDD gap noted by QA: rule 21 has no criterion that can run before Multiplayer exists; Multiplayer's GDD must add the replicated version.
- Formula 6's numbers are provisional until Multiplayer (Open Question 6).

---

## Out of Scope

- Everything at MVP: solo never calls `apply_push`; this story is Alpha.

---

## Files

- src/player_controller/player_controller.gd
- tests/integration/player_controller/player_controller_remote_push_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/player_controller/player_controller_remote_push_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/player-controller/story-014-push-tip-and-capsize.md`
- Unlocks: None
