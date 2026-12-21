# Story 008: Services bundle and the bind() entry point

> **Epic**: Session & Composition
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: none (architecture module; ADR-0002 is the design record)
**Requirement**: `TR-session-composition-???` — no TR exists: this module has no GDD. Traces to ADR-0002 Decision 2 (scene objects get dependencies from their scene root).
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — nothing is registered for this system)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time (with ADR-0007 for the `Services` field list)
**ADR Decision Summary**: A scene Scene Flow instantiates (a pond, the shack) has a root script with `bind(services: Services)`. `Services` is a `RefCounted` bundle of typed references the root holds; the scene root hands each child only the references that child uses. Scene Flow calls `bind` before the scene enters the tree. ADR-0002 owns only that `bind` is the one entry point; ADR-0007 owns the scene layout and fixes the field list (MVP: `session`, `events`, `day`, `interaction`).
**ADR Version**: 2026-12-14 (ADR-0002); 2026-12-16 (ADR-0007)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Outside the tree a node's global transforms are identity (verified in ADR-0007), so `bind` reads only references and ids. No post-cutoff API is used.

**Control Manifest Rules (this layer)**:
- Required: a scene root Scene Flow instantiates has `bind(services: Services)`; it runs before the scene enters the tree and reads only references and ids.
- Forbidden: Never read a global transform or the world inside `bind` or `add_interactable`. Never reach another module through a group or `get_node`.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From ADR-0002 Decision 2 and ADR-0007 Decision 4, scoped to this story:*

- [ ] `Services` is a `RefCounted` with a typed `session: Session` field and a doc comment that states the rule; each later module story adds its own typed field (`events`, `day`, `interaction` at MVP) in the same change that introduces the module.
- [ ] A fixture scene root with `bind(services: Services)` receives the bundle while it is not yet in the tree, without error, and hands each of its children only the references that child uses.

---

## Implementation Notes

*Derived from ADR-0002 Decision 2 and ADR-0007 Decision 4:*

- Only `session` is a field now. `events` (EventHub), `day` (Day, Night & Sleep) and `interaction` do not exist yet; declaring them would not parse. The owning epics add the fields.
- `bind` is the one entry point for dependencies into a scene. It runs before `add_child`, so it must not touch positions or area queries; those run after `add_child`.
- Scene Flow calling `bind` is that epic's story; this story ships the `Services` class, the documented contract and a fixture root for the test.
- Tests free any `Node` they build.

---

## Out of Scope

*Handled by neighbouring stories — do not implement here:*

- Scene Flow & Loading epic: instantiating a scene and calling `bind`
- Story 005: `Main` building the `Services` object it hands to Scene Flow (when Scene Flow exists)

---

## Files

*The code and test files this story creates or changes. `/dev-story` replaces the list with the files it changed; `/story-done` checks scope against it.*

- src/areas/services.gd (already existed there from the pre-alpha; doc comments added: the bind rule and one line per field; `frame` marked as a pre-alpha addition owed an ADR-0007 amendment)
- tests/unit/session/services_bind_test.gd (new, 5 tests)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*Governed by `qa.level` (standard).*

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/session/services_bind_test.gd` — must exist and pass

**Status**: [x] Created 2026-12-16; 5/5 pass (full suite 60/60, `commands.test`); headless boot clean

---

## Dependencies

- Depends on: `production/epics/session-composition/story-001-session-players-and-stream-seeds.md`
- Unlocks: `production/epics/session-composition/story-009-mvp-build-order-and-boot-tail.md`
