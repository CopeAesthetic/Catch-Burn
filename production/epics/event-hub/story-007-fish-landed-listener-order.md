# Story 007: fish_landed listener order equals build order

> **Epic**: Event Hub
> **Status**: Blocked — BLOCKED: needs the real `fish_landed` emitter and listeners (Reel-in Needle, Inventory & Storage, Fishing Log & Unc, HUD & Catch Banner, Audio), which are not written or built yet. ADR-0003 is Accepted; unblock when those modules exist.
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: none (architecture module; ADR-0003 is the design record)
**Requirement**: `TR-event-hub-???` — no TR exists: this module has no GDD. Traces to ADR-0003 Decision 4 and its Validation Criteria; the behaviour it guards serves TR-reel-in-needle-002/003 and TR-hud-catch-banner-002.
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — nothing is registered for this system)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Every signal's listeners run in build order. A listener must not depend on another listener of the same signal having run; where a later step needs an earlier listener's result, the earlier listener announces its own follow-on event. The HUD and Audio buffer a frame's events and act in their own `_process`, so they are order-independent by construction. Reel-in Needle emits `fish_landed` before it calls `catch_resolved`.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Relies on connection-order dispatch (story 001). Reversing the subscription order means building listeners in a test-only order, not changing `Main`.

**Control Manifest Rules (this layer)**:
- Required: Emitters honour the ordering obligations: Reel-in Needle emits `fish_landed` before calling `catch_resolved`. HUD and Audio buffer a frame's events and act in their own `_process`.
- Forbidden: Never rely on another listener of the same signal having run.
- Guardrail: Event dispatch is synchronous, a few dozen events per second.

---

## Acceptance Criteria

*From ADR-0003 Validation Criteria and Decision 4, scoped to this story:*

- [ ] With `Main` building every MVP module, the recorded order of `fish_landed` listeners equals the build order.
- [ ] With the `fish_landed` subscription order reversed, the HUD's catch banner for the same landing is identical.
- [ ] `fish_landed` is emitted before `catch_resolved` is called, and `catch_finished(player, &"landed")` follows it in the same frame.

---

## Implementation Notes

*Derived from ADR-0003 Decision 4 and Risks:*

- Record into a shared `Array` from thin recording wrappers around each real listener, or from a probe listener at each build position.
- The reversed-order case builds the listeners in reverse in the test only; it proves no listener depends on another's side effect.
- Compare the banner as the HUD's rendered text or its view-model, whichever the HUD epic exposes.
- Re-read ADR-0003 when unblocking: the signal table may have grown.

---

## Out of Scope

*Handled by neighbouring stories — do not implement here:*

- The emitting and listening epics: their own `fish_landed` handling
- Session & Composition story 009: the full build order itself

---

## Files

*The code and test files this story creates or changes. `/dev-story` replaces the list with the files it changed; `/story-done` checks scope against it.*

- tests/integration/event_hub/fish_landed_order_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*Governed by `qa.level` (standard).*

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/event_hub/fish_landed_order_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/event-hub/story-006-main-builds-event-hub.md`, `production/epics/session-composition/story-009-mvp-build-order-and-boot-tail.md`, and the `fish_landed` stories of the Reel-in Needle, Inventory & Storage, Fishing Log & Unc, HUD & Catch Banner and Audio epics (not yet written)
- Unlocks: None
