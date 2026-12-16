# Story 007: Owner answers, states and the prompt model

> **Epic**: Interaction (E)
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/interaction.md` (rules 6, 9; States and Transitions)
**Requirement**: `TR-interaction-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time (with ADR-0007 for `register_owner`)
**ADR Decision Summary**: `query(player)` returns `usable` and optional `text`, answered by the object's owner (shared objects by the host); Interaction asks once per target change and again when the owner signals a change. Until the first answer arrives there is no prompt and no tint. Owners built after Interaction register through `register_owner`.
**ADR Version**: 2026-12-14 (ADR-0002); 2026-12-16 (ADR-0007)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Owners answer `query`/`use` via `register_owner`; the answer is kept until the target changes or the owner signals.
- Forbidden: Never call a module built later (owners register in).
- Guardrail: ≤ 0.1 ms per local player per step.

---

## Acceptance Criteria

*From GDD `design/gdd/interaction.md`, scoped to this story:*

- [ ] **AC-16:** with a stub owner answering usable the state is Ready; answering not usable with "Not yet" gives Refused with that text; with no answer yet the state is Idle with no prompt model and no tint and a press is dropped, and when the answer arrives the state is Ready or Refused on the next step; a stub bed owner answering "Go to bed" shows that text in place of the row's verb, and then "Sleep" shows "Sleep"; the answer is asked once per target change and again when the owner signals a change, except `kayak_get_out` which is asked every step.
- [ ] **AC-26:** with a usable interactable (stub owner answering at once) 1.5 m ahead and 0.5 m off the view line, turning the view onto it in one step and holding still makes it the target, the state Ready and `target_gained` raised on the first physics step after the turn.

---

## Implementation Notes

- The prompt model is a plain object (`glyph_action`, `verb`, `name`, `text`, `state`, `opacity`) that the prompt view in story 011 draws; this story builds and tests the model only.
- Transitions follow the States and Transitions table: Ready and Refused are other-object switches when a different interactable is nearest within `reach_m`.
- The stepped physics clock drives AC-26.

---

## Out of Scope

- Story 011: drawing the prompt (ADR-0011)
- Story 012: owners across the network

---

## Files

- src/interaction/interaction.gd
- src/interaction/prompt_model.gd
- tests/unit/interaction/interaction_states_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/interaction/interaction_states_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interaction/story-001-sphere-cast-and-reach.md`, `story-003-interactable-registration-and-data.md`
- Unlocks: `story-006-one-press-one-use-and-lockout.md`, `story-008-object-tint-weight.md`, `story-011-prompt-drawing-and-glyph.md`
