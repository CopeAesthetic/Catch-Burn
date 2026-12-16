# Story 024: Rebinding list screen

> **Epic**: Settings & Input
> **Status**: Blocked — BLOCKED: ADR-0011 (HUD and UI layer) is not written; the epic routes the rebinding screens to it. Run `/architecture-decision` for ADR-0011, accept it, then add it to this story's ADR fields (`/create-stories` never rewrites an existing story).
> **Layer**: Foundation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/settings-input.md` (rules 10–14)
**Requirement**: `TR-settings-input-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011: HUD and UI layer (not yet written); ADR-0005: Input Actions, Contexts and Settings File
**ADR Decision Summary**: ADR-0005 owns capture, conflicts, Clear, the unbound block and Reset (stories 016–018); this story only draws them. Layering, theme and scaling are ADR-0011's.
**ADR Version**: 2026-12-14 (ADR-0005); ADR-0011 unversioned (not written)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH — 4.6 dual focus
**Engine Notes**: Key names come from `binding_label` / `OS.get_keycode_string` and differ by platform (macOS shows "Command"); screenshot on macOS.

**Control Manifest Rules (this layer)**:
- Required: Menus call `grab_focus()` on their first item when they open.
- Forbidden: Never draw UI inside any SubViewport of the chain.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/settings-input.md`, scoped to this story:*

- [ ] **AC-57:** the keyboard & mouse list shows `move` as four rows (Up, Down, Left, Right) each with a primary and a secondary slot, `look` as "Mouse motion" read-only, and `menu` as Esc read-only; the gamepad list has no `move` row and shows `look` as "Right stick" read-only (screenshots of both lists retained).
- [ ] **AC-23 (screen part):** with `interact` unbound, trying to leave the list shows a refusal naming `interact` and offering E; back, `menu` and other tabs are all refused.
- [ ] **AC-21 (screen part):** a conflict shows "Also used by interact" with Swap and Cancel; capture shows "Press a key, or Esc to cancel" or "Press a button, or Menu to cancel" (screenshots retained).

---

## Implementation Notes

- The screen calls stories 016–018's logic and holds no binding state.
- Reset per family asks for confirmation (rule 14).

---

## Out of Scope

- Stories 016–018: the logic behind each row

---

## Files

- src/settings_input/ui/rebinding_screen.tscn
- src/settings_input/ui/rebinding_screen.gd
- production/qa/evidence/rebinding-screen-*.png

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: a retained screenshot of each screen touched, in `production/qa/evidence/`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: ADR-0011 (not written); `production/epics/settings-input/story-017-conflicts-and-swap.md`, `story-018-clear-unbound-reset.md`, `story-023-settings-screen.md`
- Unlocks: None
