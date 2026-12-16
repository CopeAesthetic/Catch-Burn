# Story 004: GameCommand and the request seam

> **Epic**: Session & Composition
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: none (architecture module; ADR-0002 is the design record)
**Requirement**: `TR-session-composition-???` — no TR exists: this module has no GDD. Traces to ADR-0002 Decision 4, the mechanism behind the host-authority TRs in other epics (TR-economy-004, TR-interaction-002, TR-deliveries-drop-box-001, TR-fish-database-spawn-tables-004).
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — nothing is registered for this system)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time (with ADR-0003 for which calls stay direct)
**ADR Decision Summary**: A change to shared state is a `GameCommand` (plain values: `kind`, `player`, `args`) passed to `Session.request(command)`. The owner registers a handler per kind at build time. In solo, `request` runs the handler synchronously on the host; callers never read a result from the call. A debug setting queues commands in solo so tests catch code that assumed a synchronous result.
**ADR Version**: 2026-12-14 (ADR-0002); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used (`Callable`, `Dictionary`, `RefCounted`) are LOW
**Engine Notes**: A typed `Dictionary[StringName, Callable]` for the handler map is a typed-collection feature from 4.4 that the local engine reference does not cover (ADR-0002 verification item 5, checked in story 001). Since 4.7 a test fake overriding a typed method needs an explicit `return`.

**Control Manifest Rules (this layer)**:
- Required: A change to shared state is a `GameCommand` through `Session.request(command)`; the sender reacts to the resulting event or state, never to a return value.
- Forbidden: Never read the effect of a `GameCommand` in the same call that sent it.
- Guardrail: command dispatch is synchronous in solo; no per-frame allocation is added by this story.

---

## Acceptance Criteria

*From ADR-0002 Decision 4 and its Validation Criteria, scoped to this story:*

- [ ] A handler registered with `register_command(kind, handler)` runs exactly once per `request(command)` of that kind in solo, synchronously on the host, and `request` returns nothing.
- [ ] With `SessionConfig.defer_commands` true, `request` queues the command and the handler runs once, when `Main._process` drains the queue at the start of the next frame (not through `call_deferred`, which runs at the end of the current frame).
- [ ] `GameCommand` holds only plain values (`kind: StringName`, `player: int`, `args: Dictionary` of ints, floats, strings, StringNames, arrays and dictionaries), and the handler receives the `player` slot the sender gave it.

---

## Implementation Notes

*Derived from ADR-0002 Decision 4 and its Implementation Guidelines:*

- `GameCommand extends RefCounted` with `kind`, `player`, `args` (`args` untyped on purpose). `register_command(kind: StringName, handler: Callable)` is build time only, stored in a `Dictionary[StringName, Callable]`.
- Add a method on `Session` for `Main._process` to call that drains the deferred queue; this story fixes its name (for example `drain_commands()`) and documents it. Wiring it into `Main._process` is story 006.
- ADR-0002 is silent on a `request` whose kind has no registered handler. This story proposes treating it as a programming error: `push_error` naming the kind, and drop the command. Record that in the method's doc comment.
- Which state is shared (catch and wait rolls, Economy transactions, the Drop Box, shared interactables, shade) is decided in those owners' epics; per-player private state never goes through `request`.
- Tests free any `Session` they build. Integration tests across the suite should run with `defer_commands` on at least once (ADR-0002 Risks).

---

## Out of Scope

*Handled by neighbouring stories — do not implement here:*

- Story 006: `Main._process` calling the drain
- The owning epics (Economy, Deliveries & Drop Box, Interaction, Fish DB): registering their own handlers
- Alpha transport: making `request` asynchronous (ADR-0015, Accepted 2026-12-16)

---

## Files

*The code and test files this story creates or changes. `/dev-story` replaces the list with the files it changed; `/story-done` checks scope against it.*

- src/session/session.gd (`register_command` refused after `close_registration` or twice; `request` drops unknown kinds and non-plain args with `push_error`; `drain_commands` named and documented)
- src/session/game_command.gd (doc comments; `GameCommand.is_plain`)
- tests/unit/session/session_commands_test.gd (new, 12 tests)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*Governed by `qa.level` (standard).*

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/session/session_commands_test.gd` — must exist and pass

**Status**: [x] Created 2026-12-16; 12/12 pass (full suite 47/47, `commands.test`); headless boot clean

---

## Dependencies

- Depends on: `production/epics/session-composition/story-001-session-players-and-stream-seeds.md`
- Unlocks: `production/epics/session-composition/story-006-main-tick-drivers.md`
