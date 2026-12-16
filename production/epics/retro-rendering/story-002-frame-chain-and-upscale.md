# Story 002: Frame chain, nearest upscale and the native UI layer

> **Epic**: Retro Rendering
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Visual/Feel
> **Estimate**: L
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/retro-rendering.md` (rules 1, 2)
**Requirement**: `TR-retro-rendering-001` (provisional ID; no registry entry yet)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0001: Rendering Pipeline
**ADR Decision Summary**: `RetroFrame` owns a chain of `WorldViewport` (W_int × 270), `BlurViewport` (not rendered while σ = 0), `PostViewport` (Brightness, vibrance, dither), then the root viewport draws the nearest upscale, the UI `CanvasLayer`s and the CRT (layer 110). The UI is outside the chain, so it takes no fog, tint, dither, vibrance, blur or Brightness. `RetroFrame.world_to_window` maps 3D anchors to window pixels.
**ADR Version**: 2026-11-30 (ADR-0001)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH
**Engine Notes**: The SubViewport chain is a deliberate departure from the engine reference's Compositor advice; do not "fix" it. Verify in this story: no frame of lag between the world SubViewport and the window; the CRT on `hint_screen_texture` in the topmost layer sees every lower layer; the root viewport (no Camera3D) renders no 3D.

**Control Manifest Rules (this layer)**:
- Required: UI lives only in root-viewport `CanvasLayer`s above the upscale, laid out inside the used rectangle; UI anchored to 3D maps through `RetroFrame.world_to_window`.
- Forbidden: Never put a world post effect at window resolution.
- Guardrail: post + upscale + CRT ≤ 1.0 ms GPU (story 015).

---

## Acceptance Criteria

*From GDD `design/gdd/retro-rendering.md`, scoped to this story:*

- [ ] **AC-1:** at Sober, Brightness 1.0 and at YAK LOCKED (`vibrance` 1.0, blur on), Brightness 1.2, CRT off, every fully opaque HUD pixel (mask captured from the UI layer alone) is identical between the two and no HUD pixel shows a dither pattern, while the world pixels differ. Screenshots and the mask retained.
- [ ] **AC-5:** a 1280×800 window shows no bars and pixel blocks about 3 screen pixels wide; a 3840×1080 window shows side bars with every HUD element inside the world's rectangle. Screenshots retained.
- [ ] The four ADR-0001 engine checks (no frame of lag; CRT sees lower layers; wedge data capacity is story 008's; root viewport renders no 3D) are recorded in the evidence file.

---

## Implementation Notes

- Build `RetroFrame` as one scene from ADR-0001 §1; build order step 7 (`Main` calls `setup`).
- Use a fake HUD plate and fixed `vibrance` / Brightness setters for AC-1; the real HUD arrives with the HUD epic.
- Blur and post passes are stubs here (pass-through); stories 010–012 fill them.

---

## Out of Scope

- Story 001: the grid maths
- Stories 010, 011, 012: vibrance, blur, Brightness and dither contents
- Story 013: the CRT contents

---

## Files

- src/retro_rendering/retro_frame.gd
- src/retro_rendering/retro_frame.tscn
- production/qa/evidence/retro-rendering-002-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**:
- Visual/Feel: `production/qa/evidence/retro-rendering-002-evidence.md` — retained screenshots and UI-layer mask, plus lead sign-off

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/retro-rendering/story-001-internal-resolution.md`
- Unlocks: `story-004`, `story-008`, `story-010`, `story-011`, `story-012`, `story-013`, `story-015`
