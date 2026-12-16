# Story 005: Main composition root, zero autoloads, ordered build

> **Epic**: Session & Composition
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: none (architecture module; ADR-0002 is the design record)
**Requirement**: `TR-session-composition-???` — no TR exists: this module has no GDD. Traces to ADR-0002 Decision 1 (composition root, zero autoloads).
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — nothing is registered for this system)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time (with ADR-0003 for the build-order rule)
**ADR Decision Summary**: `res://src/main/main.tscn` is the main scene; its script `Main` builds every module in the documented order, calling `setup(...)` with exactly the references the module needs and then `add_child` for a `Node` module. Pure `RefCounted` modules are held by `Main`, never added to the tree. There are no autoloads and no module is placed statically in `main.tscn`. Build order = setup order = Event Hub subscriber order = tick order.
**ADR Version**: 2026-12-14 (ADR-0002); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used (`Node`, `add_child`, `RefCounted`) are LOW
**Engine Notes**: ADR-0002 verification item 3 is a rule for this story: the project has no `[autoload]` section, and the framework's parse check loads every script (`--check-only` mis-reports scripts that name an autoload; with none, the quirk cannot apply). Run the parse check with `godot-parse-check.gd`, not `--check-only`. A fresh clone needs `godot --headless --path . --import` first.

**Control Manifest Rules (this layer)**:
- Required: `Main` is the only code that constructs a module or calls its `setup`; `setup` before `add_child`; pure `RefCounted` modules are held, not added.
- Forbidden: Never add an `[autoload]` entry. Never reach another module via `get_node`, `/root`, `get_first_node_in_group`, a static variable or a global. Never place a module statically in `main.tscn`.
- Guardrail: change the build order only by editing ADR-0002's diagram and `architecture.md` §6 together.

---

## Acceptance Criteria

*From ADR-0002 Decision 1, its Implementation Guidelines and Validation Criteria (scans), scoped to this story:*

- [ ] `project.godot` sets `res://src/main/main.tscn` as the main scene and has no `[autoload]` section; `main.tscn` contains no module nodes.
- [ ] `Main.build()` builds modules from one ordered build list, with Session as step 1; each module gets `setup(...)` before `add_child`, a pure `RefCounted` module is held but never added to the tree, and stub modules prove the recorded order equals the list order.
- [ ] No script under `src/` contains `get_node("/root`, `get_first_node_in_group`, or a global `randf`/`randi` call (scan test), and no module is constructed outside `Main`.
- [ ] `godot --headless --quit-after 5` boots `Main` with no errors (smoke).

---

## Implementation Notes

*Derived from ADR-0002 Decision 1 and its Implementation Guidelines:*

- `class_name Main extends Node`. `_ready()` calls `build()`. Later epics add their module to the build list at its documented step (1 Session, 2 EventHub, 3 data, 4 SettingsInput, 5 SaveRegistry, 6 DayNightSleep, 7 RetroFrame, 8 SceneFlow, 10 Core, 11 Feature with Hunger before Chill, 12 Presentation); this story builds step 1 and the mechanism, tested with stub modules.
- A module never finds another module itself: `Main` passes exactly the references the module needs. Modules built later never appear in an earlier module's `setup`.
- This story creates `project.godot` (none exists yet) and `main.tscn`. Set `get_tree().auto_accept_quit = false` in story 007, not here.
- The data pass at step 3 and `Main.build()` returning a `DataReport` belong to the content-data stories (ADR-0004); keep `build()` open to that return value rather than shaping it here.
- Tests free any `Node` they build (gdUnit4 exits 101 on orphans). The test framework comes from `/test-setup`.

---

## Out of Scope

*Handled by neighbouring stories — do not implement here:*

- Story 006: `Main._process` / `_physics_process` tick drivers
- Story 007: `shutdown()` and `teardown()`
- Story 008: `Services` and `bind`
- Story 009: the full MVP build order and the boot tail
- The data epics: step 3 loading and the `DataReport`

---

## Files

*The code and test files this story creates or changes. `/dev-story` replaces the list with the files it changed; `/story-done` checks scope against it.*

- src/main/main.gd (one build list, `mvp_build_list`, run by `run_build_list`: setup before `add_child`, RefCounted held, `build_order`, stop on the first data error; data pass is step 3's own step; `module()`, `build_on_ready`)
- src/retro_rendering/retro_frame.gd (window-resize hook moved from `setup()` to `_ready()`)
- tests/integration/session/main_build_order_test.gd (new, 8 tests)
- project.godot and src/main/main.tscn unchanged (already met AC 1)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*Governed by `qa.level` (standard).*

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/session/main_build_order_test.gd` OR playtest doc

**Status**: [x] Created 2026-12-16; 8/8 pass (full suite 55/55); headless boot clean; regression capture 13/13 in `production/qa/evidence/sprint-001/sc-005/`

---

## Dependencies

- Depends on: `production/epics/session-composition/story-001-session-players-and-stream-seeds.md`
- Unlocks: `production/epics/session-composition/story-006-main-tick-drivers.md`, `story-007-main-shutdown-teardown.md`, `story-009-mvp-build-order-and-boot-tail.md`
