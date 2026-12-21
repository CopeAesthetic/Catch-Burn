# Story 013: Dock objects, menu state and the running clock

> **Epic**: Inventory & Storage
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/inventory-storage.md` (rules 14, 15; States and Transitions)
**Requirement**: `TR-inventory-storage-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File (with ADR-0007 for the dock interactables)
**ADR Decision Summary**: The Dock Menu is the seventh input context: `ui_*` and `menu` live, `phone` not live, game time runs. Gameplay moves to Dock Menu when Inventory opens Smoke & Tackle or Stash (an `interact` use); it returns on `menu` or `ui_cancel` at the first page. Every context change goes through `set_context`, which cancels holds. Interactables are `StaticBody3D`s registered by the area's `bind`; owners built after Interaction answer `query` and `use` through `register_owner(owner_kind, query, use)`.
**ADR Version**: 2026-12-14 (ADR-0005); 2026-12-16 (ADR-0007)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for input (4.5 SDL3, 4.6 dual focus, 4.7 device ids)
**Engine Notes**: Read button edges only in `_process` time; menu focus uses `grab_focus()` under 4.6 dual focus. The menu here is a model with fake UI; screens are story 015.

**Control Manifest Rules (this layer)**:
- Required: Smoke & Tackle and Stash use the Dock Menu context through `set_context`. Owners answer `query`/`use` via `register_owner`.
- Forbidden: Never read input devices; never pause game time for a dock menu.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/inventory-storage.md`, scoped to this story:*

- [ ] **AC-19:** at the MVP dock with a player On foot targeting the Cooler, Interaction's `query` answers usable with no `text`; `interact` opens Stash for that player only, and in co-op no other player's menu state changes; the same for the Tackle Box and Smoke & Tackle.
- [ ] **AC-20:** in a solo game with Stash open, 60 s of real time advances `time_of_day` as in Gameplay (60 in-game minutes at the default day length) and `game_time_paused` is false.
- [ ] **AC-21:** with Stash open and 7,000 mg just moved into the Cooler, the overnight starting closes the menu and the Cooler still holds the 7,000 mg.

---

## Implementation Notes

- Register two owners with Interaction (`&"tackle_box"`, `&"cooler"`) through `register_owner`; `query` always usable with no `text`, `use` calls `set_context(&"dock_menu")` and records menu state per player slot (Closed, Smoke & Tackle, Stash).
- Interaction is built before Inventory, so these registrations are Inventory's calls on an earlier module (ADR-0007 point 5). Interaction's stories are not created yet: fake `register_owner`.
- The menu closes on `overnight_started` (Day, Night & Sleep story 011 cancels holds and closes menus); moves already made stay (they are immediate, rule 6).

---

## Out of Scope

- Story 006: the stack and move arithmetic
- Story 015: the Smoke & Tackle and Stash screens
- Interaction epic: the prompt itself

---

## Files

- src/inventory_storage/inventory_storage.gd
- src/inventory_storage/dock_menu_state.gd
- tests/integration/inventory_storage/inventory_storage_dock_menu_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/inventory_storage/inventory_storage_dock_menu_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/inventory-storage/story-005-loadout-capacities-and-equipping.md`, `story-006-cooler-stacks-and-room.md`, `story-010-blackout-and-home-stores.md`; `production/epics/settings-input/story-006-seven-contexts.md`; `production/epics/day-night-sleep/story-011-drift-off-closes-menus.md`
- Unlocks: `story-015-dock-menu-screens.md` (in `production/epics/inventory-storage/`)
