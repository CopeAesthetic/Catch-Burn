# Story 004: Title items, default highlight and Quit

> **Epic**: Main Menu & Intro
> **Status**: Ready — unblocked 2026-12-16: ADR-0011 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/main-menu-intro.md` (rules 2, 18, 19)
**Requirement**: `TR-main-menu-intro-001` (provisional ID; not in `tr-registry.yaml`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011: HUD and UI Layer (Accepted)
**ADR Decision Summary**: UI sits in root-viewport `CanvasLayer`s, each with one `UiFrame` root sized to the used rectangle; one project `Theme`; screens follow a `ScreenBase` focus contract (menus grab focus on their first item).
**ADR Version**: 2026-12-16 (ADR-0011)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (ADR-0011 knowledge risk: 4.5 AccessKit, 4.6 dual focus, 4.7 stretch defaults)
**Engine Notes**: Menus grab focus on their first item; 4.6 keeps mouse and keyboard focus separate.

**Control Manifest Rules (this layer)**:
- Required: Menus grab focus on their first item; UI scale is Settings & Input Formula 5's job.
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: 60 fps on min-spec Mac (M1) and PC (GTX 1060-class).

---

## Acceptance Criteria

*From GDD `design/gdd/main-menu-intro.md`, scoped to this story:*

- [ ] **AC-2:** with no used slot the items are New Sesh, Help, Credits and Quit, the highlight is on New Sesh and Join a friend is hidden; with one used slot Repack is first and highlighted; when the only used slot is Damaged Repack still shows and is highlighted, and picking it loads nothing (AC-14).
- [ ] **AC-19:** accepting Quit exits the game with no dialog and no file in the save folder changes.
- [ ] **AC-20:** in a Vertical Slice build with Steam signed in, Join a friend is hidden. *The shown case waits on Multiplayer (Alpha), out of scope here.*

---

## Implementation Notes

*Derived from GDD rules 2, 18 and 19:*

- Build the item list from a slot-summary input (used, Damaged, empty) so the logic tests need no save files.
- Quit calls the engine exit through a seam the test can fake.
- The Settings icon is story 005.

---

## Out of Scope

- Story 005: fade-in, context, back behaviour, Settings icon
- Story 011: the Repack list

---

## Files

- src/main_menu_intro/title_items.gd
- tests/unit/main_menu_intro/main_menu_intro_title_items_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/main_menu_intro/main_menu_intro_title_items_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/main-menu-intro/story-005-title-screen-flow.md`, `story-007-new-sesh-slot-list.md`
