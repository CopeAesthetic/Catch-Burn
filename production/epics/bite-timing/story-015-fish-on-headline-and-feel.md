# Story 015: The FISH ON headline and feel

> **Epic**: Bite Timing
> **Status**: Ready — unblocked 2026-12-16: ADR-0011 Accepted by the owner (as written). Its acceptance evidence is owed by the ADR's first story.
> **Layer**: Feature
> **Type**: Visual/Feel
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/bite-timing.md` (Visual/Audio Requirements; Game Feel; UI Requirements)
**Requirement**: `TR-bite-timing-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0011 (Accepted; HUD and UI screens), with ADR-0003 for `fish_bit`
**ADR Decision Summary**: ADR-0011 is not Accepted, so how the HUD draws the FISH ON headline, bar and ripple, and its layers, are undecided. ADR-0003 already makes `fish_bit(player)` the announcement the HUD and Audio buffer and act on in their own `_process`; ADR-0001 puts UI in root-viewport CanvasLayers above the upscale.
**ADR Version**: 2026-12-16 (ADR-0011); 2026-12-14 (ADR-0003)

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH (UI and rendering; ADR-0011 pending)
**Engine Notes**: Re-read ADR-0011's Engine Compatibility once Accepted. The sound's audio ADR, if any, is separate: confirm at readiness.

**Control Manifest Rules (this layer)**:
- Required: The HUD and Audio buffer a frame's events and act in their own `_process`; UI lives only in root-viewport CanvasLayers above the upscale.
- Forbidden: Never put game logic in the HUD: it reads `fish_bit`.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/bite-timing.md`, scoped to this story:*

- [ ] **AC-21:** with a FISH ON at Sober and at YAK LOCKED vibrance, a retained screenshot shows the headline at `#D8342B`, brighter than any world pixel, the bar in Label Cream on Plate, and the ripple inside 1.2 m of the bobber.
- [ ] **AC-22:** on the Godot prototype, FISH ON's sound and headline appear in the same frame as the wait ends (frame capture, retained), and a retained playtest note records each tester's misses while looking at the screen: pass when attentive testers miss at most 1 FISH ON in 20 (a starting target, untuned; the owner confirms or changes it at the first playtest). The note also answers playtest questions 1 to 3, which are findings, not criteria.

---

## Implementation Notes

- An attentive tester is told to watch the screen, with the phone closed and no second task; the build logs each FISH ON as hooked or missed, and a miss counts only when the tester confirms they were looking.
- Finalise from ADR-0011's Implementation Guidelines once Accepted; do not start before then.

---

## Out of Scope

- Stories 006–008: the behaviour behind FISH ON
- Audio epic: the sound asset

---

## Files

- src/bite_timing/ui/fish_on_headline.gd
- production/qa/evidence/bite-timing-fish-on-evidence.md

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**:
- Visual/Feel: a retained screenshot in `production/qa/evidence/` + sign-off in `production/qa/evidence/bite-timing-fish-on-evidence.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/bite-timing/story-006-fish-on-sequence.md`, `story-008-hook-set-window.md`; ADR-0011 accepted
- Unlocks: None
