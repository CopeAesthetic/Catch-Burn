# Story 001: Cover layer and fade alpha

> **Epic**: Scene Flow & Loading
> **Status**: Ready
> **Layer**: Foundation
> **Type**: UI
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/scene-flow-loading.md` (rule 11, Formula 3)
**Requirement**: `TR-scene-flow-loading-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Scene Structure and Transitions
**ADR Decision Summary**: Scene Flow owns one `CanvasLayer` in the root viewport at `layer` 100 (`UILayers.COVER`) holding a full-screen black `ColorRect` whose alpha follows Formula 3. Its `mouse_filter` is `IGNORE` and the layer is hidden while every player is Idle. ADR-0001's CRT stays topmost at `layer` 110 (`UILayers.CRT`), so black stays black under the scanlines. `UILayers` is one constants script; every other UI layer is below 100 (ADR-0011).
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM
**Engine Notes**: Verified on 4.7.2: a `CanvasLayer` at `layer` 100 draws above the upscale `TextureRect` and above lower UI layers. Still to check (ADR-0007 Verification item 1, assigned to the first Scene Flow story): the cover under the CRT layer with the CRT on, as a screenshot.

**Control Manifest Rules (this layer)**:
- Required: `UILayers` is one constants script; the cover is layer 100, the CRT layer 110. The cover's `ColorRect` uses `MOUSE_FILTER_IGNORE`. Cover timers run on real `delta` in `SceneFlow.tick`.
- Forbidden: Never use a `CanvasLayer` with `layer` ≥ 100 except the cover (100) and the CRT (110).
- Guardrail: Scene Flow's tick is a few comparisons and one alpha per frame.

---

## Acceptance Criteria

*From GDD `design/gdd/scene-flow-loading.md` and ADR-0007, scoped to this story:*

- [ ] **AC-17 (alphas):** with `cover_fade_s` 0.4, `alpha_out` at 0.1 s is 0.25 and at 0.4 s is 1.0; `alpha_in(t) = 1 − clamp(t / cover_fade_s, 0, 1)`.
- [ ] **AC-24:** with CRT on and Brightness at its maximum, a fully black cover samples as 0, sits above every layer below 100, and is drawn at native resolution. Screenshots of a mid-fade (alpha about 0.5) and of the fully black frame are retained (ADR-0007 Verification item 1).
- [ ] **AC-37:** with the cover fully black, a window resize or display-mode change leaves no gap from the next frame.
- [ ] The cover layer is hidden while no transition runs, and its `ColorRect` never takes a mouse click.

---

## Implementation Notes

*Derived from ADR-0007 point 8 and GDD Formula 3:*

- `alpha_out(t) = clamp(t / cover_fade_s, 0, 1)`. A pure static function for the unit test; the layer only applies it.
- The fade is linear in display value; no linear-light claim (GDD Formula 3).
- Add `UILayers.COVER = 100` and `UILayers.CRT = 110` to the constants script, or use them if RetroFrame's story already created it. `UILayers.PLAYER_FADE` is ADR-0006's.
- AC-37's display-change countdown revert is Settings & Input's (its story 020); here check only the cover's size.
- The HUD and phone don't exist yet, so "above the HUD and the phone" is checked by layer number. The visual check waits on ADR-0011.

---

## Out of Scope

- Story 002: the phases that drive the alpha
- Vertical Slice: the loading card and the skip ring on this layer (stories 013 and 016)

---

## Files

- src/scene_flow/scene_flow.gd
- src/scene_flow/cover.gd
- src/ui/ui_layers.gd
- tests/unit/scene_flow/scene_flow_fade_alpha_test.gd
- production/qa/evidence/scene-flow-cover/

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: retained screenshots (mid-fade and fully black, CRT on) in `production/qa/evidence/scene-flow-cover/`; `tests/unit/scene_flow/scene_flow_fade_alpha_test.gd` for the alpha values

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: the Retro Rendering RetroFrame story (CRT layer 110; in `production/epics/retro-rendering/`, no stories yet)
- Unlocks: `production/epics/scene-flow-loading/story-002-transition-phases.md`
