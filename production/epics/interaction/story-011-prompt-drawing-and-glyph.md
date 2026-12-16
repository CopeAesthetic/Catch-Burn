# Story 011: Prompt drawing, glyph and dimming

> **Epic**: Interaction (E)
> **Status**: Ready — unblocked 2026-12-16: ADR-0011 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Core
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/interaction.md` (rules 8, 9; UI Requirements)
**Requirement**: `TR-interaction-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011 (Accepted; HUD and UI: theme, layers, glyphs and the prompt), with ADR-0006 for the cast
**ADR Decision Summary**: ADR-0011 is Accepted, so its decisions are not embedded here. Known from the GDD: the prompt is drawn on the UI layer at native resolution (no fog, dither or tint), fixed at `prompt_y_frac` of the window height, showing the active device's glyph, the verb and the name, dimmed to `prompt_dim_alpha` when Refused.
**ADR Version**: 2026-12-16 (ADR-0011)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (UI scaling and accessibility changes in 4.5 to 4.7 are NOT SOURCEABLE locally)
**Engine Notes**: None until ADR-0011.

**Control Manifest Rules (this layer)**:
- Required: The prompt is on the UI layer through the project's `UILayers` constants.
- Forbidden: Never draw the prompt in the world pass.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/interaction.md`, scoped to this story; to be refined when ADR-0011 is Accepted:*

- [ ] **AC-17:** with a usable target, retained screenshots at 16:9, 16:10 and 21:9, keyboard and mouse then gamepad active, show the glyph E then A, the verb and the name at 0.62 (±0.02) of the window height; at UI scale 80% then 150% at 16:10 and 21:9 the three items do not overlap or clip and the plate lies wholly inside the window; with the YAK LOCKED blur on then off the prompt's pixels are identical.
- [ ] **AC-18:** a dimmed (Refused) prompt has opacity 0.5 (±0.02 of the usable prompt) and the object has no tint.
- [ ] **AC-20:** an 80-character text from the owner shows as one line cut with an ellipsis at the prompt's width and never wraps.

---

## Implementation Notes

- The prompt model is story 007's; this story draws it.
- Evidence: retained screenshots in `production/qa/evidence/interaction-prompt-evidence.md`.

---

## Out of Scope

- Wording of verbs and names (GDD Open Question 4)

---

## Files

- src/interaction/prompt_view.gd
- tests/unit/interaction/interaction_prompt_text_test.gd
- production/qa/evidence/interaction-prompt-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: retained screenshot of each screen touched in `production/qa/evidence/interaction-prompt-evidence.md`; AC-20: `tests/unit/interaction/interaction_prompt_text_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/interaction/story-007-owner-answers-and-states.md`
- Unlocks: None
