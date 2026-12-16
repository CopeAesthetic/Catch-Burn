# Story 009: Full MVP build order and boot tail

> **Epic**: Session & Composition
> **Status**: Blocked — BLOCKED: needs the module stories of other epics (Event Hub, Settings & Input, Save/Load, Day, Night & Sleep, Retro Rendering, Scene Flow, Player Controller and the rest of the MVP modules), which are not written or built yet. All three governing ADRs are Accepted; unblock when those modules exist.
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: none (architecture module; ADR-0002 is the design record)
**Requirement**: `TR-session-composition-???` — no TR exists: this module has no GDD. Traces to ADR-0002 Decision 1 and Validation Criteria (build order), ADR-0007 Decision 4 (the boot tail) and ADR-0008 (the `rng` section registration).
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — nothing is registered for this system)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time (with ADR-0007: Scene Structure and Transitions and ADR-0008: Save Section Registry and State Ownership)
**ADR Decision Summary**: `Main` builds every MVP module in ADR-0002's order, so build order = setup order = Event Hub subscriber order = tick order. After step 12 it loads the initial area through Scene Flow, registers Session's `rng` section with SaveRegistry right after building it (step 5), closes registration, runs `new_game()`, places slot 0 at the wake point and reveals the boot. Session never calls SaveRegistry itself.
**ADR Version**: 2026-12-14 (ADR-0002); 2026-12-16 (ADR-0007); 2026-12-16 (ADR-0008)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: No post-cutoff API is used. Outside the tree global transforms are identity, so the area check and `wake_point()` run only after the area is added under `AreaSlot` (ADR-0007).

**Control Manifest Rules (this layer)**:
- Required: build order is 1 Session, 2 EventHub, 3 FishDB/GearDB/strains/tuning/action table, 4 SettingsInput, 5 SaveRegistry, 6 DayNightSleep, 7 RetroFrame, 8 SceneFlow, 10 Core modules, 11 Feature modules (Hunger before Chill), 12 Presentation; the initial area is loaded after step 12.
- Required: `Main` registers Session's `rng` section right after building the registry; Main closes registration (`close_registration()`) after the area is bound, then `new_game()`.
- Forbidden: Never add an `[autoload]` entry; never place a player outside a transition's Hold except `Main`'s boot placement.
- Guardrail: change the build order only by editing ADR-0002's diagram and `architecture.md` §6 together.

---

## Acceptance Criteria

*From ADR-0002 Validation Criteria and Decision 1, ADR-0007 Decision 4 and ADR-0008 Decision 2, scoped to this story:*

- [ ] `Main` builds every MVP module in ADR-0002's order (above), and a probe signal on the Event Hub reaches the modules' listeners in that same order.
- [ ] The boot tail runs in order: Session's `rng` section is registered right after SaveRegistry is built; after step 12, `Main` loads the initial area, calls `close_registration()`, then `new_game()`, then places slot 0 at `wake_point(0)` (a direct call that raises no `woke_in_bed`), then calls `reveal_boot()`.
- [ ] `Main.shutdown()` calls each real module's `teardown()` once, in reverse build order, and CI scans find no `[autoload]` section in `project.godot`.

---

## Implementation Notes

*Derived from ADR-0002 Decision 1 and ADR-0007 Decision 4:*

- Stories 005–007 build the mechanism and prove it with stubs. This story replaces the stubs with the real modules, adding each to the build list at its step, and keeps the order assertion in one test that lists every MVP module.
- The first test to fail when someone reorders the build list is the point of this story's first AC; it should name the module that moved.
- Wire `Session.rng_section` and `Session.restore_rng` into SaveRegistry from `Main` (story 002 provides them). SaveRegistry's own contract is the Save/Load epic's.
- Re-read ADR-0002, ADR-0007 and `architecture.md` §6 when unblocking: other epics may have amended the order or the boot tail.
- Run the Event Hub probe through the real hub, not a fake.

---

## Out of Scope

*Handled by neighbouring stories — do not implement here:*

- Stories 001–008: the Session, the `Main` mechanism and its stub-based tests
- Each module's own epic: its internals
- Vertical Slice boot (Start and Repack replace the MVP boot path; ADR-0013)

---

## Files

*The code and test files this story creates or changes. `/dev-story` replaces the list with the files it changed; `/story-done` checks scope against it.*

- src/main/main.gd
- tests/integration/session/main_mvp_boot_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*Governed by `qa.level` (standard).*

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/session/main_mvp_boot_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/session-composition/story-002-session-rng-save-section.md`, `story-005-main-composition-root.md`, `story-006-main-tick-drivers.md`, `story-007-main-shutdown-teardown.md`, `story-008-services-bundle-and-bind.md`, and the module stories of the other Foundation, Core, Feature and Presentation epics (not yet written)
- Unlocks: None
