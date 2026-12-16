# Story 014: The bobber reads at 29.9 m

> **Epic**: Casting & Tangle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/casting-tangle.md` (Visual/Audio Requirements)
**Requirement**: `TR-casting-tangle-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0001: Rendering Pipeline: Retro Frame in Godot 4.7 Forward+
**ADR Decision Summary**: The world renders into a low-resolution SubViewport (the 270-line frame) with fog, 5-bit dither and Vertex wobble, then upscales with nearest filtering to the used rectangle; UI lives only in root-viewport CanvasLayers above the upscale. Only RetroFrame touches the frame.
**ADR Version**: 2026-11-30

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (rendering pipeline; ADR-0001 verification items 3–6 open in its first rendering story)
**Engine Notes**: The bobber is a world mesh drawn into the retro frame, not a UI node; check at both fields of view with fog on.

**Control Manifest Rules (this layer)**:
- Required: Visual stories retain screenshots in `production/qa/evidence/` plus a lead sign-off.
- Forbidden: Never draw the bobber from UI layers; never touch the frame outside RetroFrame.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/casting-tangle.md`, scoped to this story:*

- [ ] **AC-31:** with a bobber at 29.9 m, fog, 5-bit dither and Vertex wobble On, a frame captured at a field of view of 75° and of 100° shows the bobber covering at least 2 × 2 internal pixels at rest and its pale band visible; both screenshots are retained.

---

## Implementation Notes

- The bobber is placed at the landing point and floats without a tell until the bite (Bite Timing rule 4). Size and band colour are the technical artist's to tune (GDD Open Question 2).
- Retro Rendering's prototype (`prototypes/retro-shade-concept/`) is the reference for the scene setup.

---

## Out of Scope

- Retro Rendering epic: the frame, fog and wobble themselves
- Bite Timing epic: the FISH ON ripple

---

## Files

- src/casting_tangle/bobber.tscn
- src/casting_tangle/bobber.gd
- production/qa/evidence/casting-bobber-75-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**:
- Visual/Feel: a retained screenshot in `production/qa/evidence/` + sign-off in `production/qa/evidence/casting-bobber-evidence.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/casting-tangle/story-004-flight-and-water-test.md`; the Retro Rendering epic (stories not yet created)
- Unlocks: None
