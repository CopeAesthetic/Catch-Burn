# Story 007: Main.shutdown and reverse-order teardown

> **Epic**: Session & Composition
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: none (architecture module; ADR-0002 is the design record)
**Requirement**: `TR-session-composition-???` — no TR exists: this module has no GDD. Traces to ADR-0002 Decision 1 (teardown) and its verification item 2.
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — nothing is registered for this system)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time
**ADR Decision Summary**: A parent's `_exit_tree` runs after its children's, so quit-time work cannot live there. `Main` sets `auto_accept_quit = false`; on `NOTIFICATION_WM_CLOSE_REQUEST`, `Main.shutdown()` calls `teardown()` on every module that has one, in reverse build order, frees the modules, then calls `get_tree().quit()`. Settings & Input's `teardown()` is its quit request (it saves the settings file when Settings is open; ADR-0005 point 9).
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: ADR-0002 verification item 2 is a rule for this story: the exit order of a parent's and children's `_exit_tree` is NOT SOURCEABLE locally, and the shutdown path is checked here. When `quit` takes effect under a headless test runner is also not sourceable, so tests call `shutdown()` directly instead of quitting the runner.

**Control Manifest Rules (this layer)**:
- Required: every module with quit-time work implements `teardown()`; `Main.shutdown()` (on `NOTIFICATION_WM_CLOSE_REQUEST`, `auto_accept_quit = false`) calls it in reverse build order, frees the modules, then quits.
- Forbidden: Never put quit-time work in `_exit_tree` or a module's own close-request notification.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From ADR-0002 Decision 1, its Validation Criteria and verification item 2, scoped to this story:*

- [ ] `Main` sets `get_tree().auto_accept_quit = false` and calls `shutdown()` on `NOTIFICATION_WM_CLOSE_REQUEST`.
- [ ] `shutdown()` calls `teardown()` exactly once on each module that has one, in reverse build order (a module without `teardown()` is skipped without error), then frees the modules, then calls `get_tree().quit()`; recording stubs prove the order.
- [ ] The real exit order on 4.7.2 is observed and recorded (verification item 2): `teardown()` runs before any module's `_exit_tree`, and no module script handles `NOTIFICATION_WM_CLOSE_REQUEST` itself (scan test).

---

## Implementation Notes

*Derived from ADR-0002 Decision 1 and its Implementation Guidelines:*

- Only `Main.shutdown()` calls `teardown()`. A module that needs to write or release something on quit implements `teardown()`; it never does so in `_exit_tree`.
- Reverse build order means the last module built is torn down first, so a module can still call the modules it was given in `setup` (all built earlier) while it tears down.
- Test by calling `shutdown()` on a `Main` built from stubs with `quit` injectable or guarded, so the gdUnit4 runner itself is not quit.
- If the observed exit order contradicts the ADR's assumption, revise ADR-0002 before relying on it.

---

## Out of Scope

*Handled by neighbouring stories — do not implement here:*

- Story 005: building the modules
- Settings & Input epic: its `teardown()` body (the settings-file save on a quit request)
- Story 009: shutdown against the real MVP modules

---

## Files

*The code and test files this story creates or changes. `/dev-story` replaces the list with the files it changed; `/story-done` checks scope against it.*

- src/main/main.gd (`auto_accept_quit = false` in `_ready`; a close request marks the quit and the next `_process` runs `shutdown()`; `shutdown()` runs once: `teardown()` in reverse build order, frees Node modules last-built-first, then calls `quit_game`, a Callable tests replace)
- tests/integration/session/main_shutdown_test.gd (new, 8 tests)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*Governed by `qa.level` (standard).*

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/session/main_shutdown_test.gd` OR playtest doc

**Status**: [x] Created 2026-12-16; 8/8 pass (full suite 106/106, `commands.test`); headless boot clean; real-game quit check (window close and pause-menu Quit) clean in `production/qa/evidence/sprint-001/sc-007/`

**Completion notes (Godot 4.7.2, verification item 2)**: every `teardown()` runs before any module's `_exit_tree`, and a parent's `_exit_tree` runs after its children's, as ADR-0002 assumes; no ADR revision needed. Addition (owner decision 2026-12-16): the close request does not run `shutdown()` at once. It marks the quit, and the next frame's `_process` runs `shutdown()` first, because the pause menu's Quit sends the request from inside the HUD's tick, and an immediate free would free the HUD mid-call and leave `Main._process` calling a freed module. The scan treats only handling the request (`==` or a `match` arm) as forbidden; the HUD sending it is allowed.

---

## Dependencies

- Depends on: `production/epics/session-composition/story-005-main-composition-root.md`
- Unlocks: `production/epics/session-composition/story-009-mvp-build-order-and-boot-tail.md`
