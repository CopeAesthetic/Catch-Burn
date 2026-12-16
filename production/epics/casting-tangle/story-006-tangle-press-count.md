# Story 006: The tangle: press count and freeing

> **Epic**: Casting & Tangle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/casting-tangle.md` (rule 7, Formula 5)
**Requirement**: `TR-casting-tangle-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0005: Input Actions, Contexts and Settings File
**ADR Decision Summary**: The tangle mash reads `fish` `pressed` edges, at most one per frame per action, from Settings & Input's per-action state; two presses in one frame are handled by Settings & Input's own rule (its AC for two presses in one frame), not by this module.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for input (4.5 SDL3, 4.6 dual focus, 4.7 device ids)
**Engine Notes**: Compute `ceil(base / w)` with the float guard the GDD names (1.5 gives exactly 10, not 11).

**Control Manifest Rules (this layer)**:
- Required: Read `pressed` in `tick`, not physics; per-player private state.
- Forbidden: Never give a tangle a timer or lose progress: it cannot be failed.
- Guardrail: ≤ 0.05 ms with four lines (story 013).

---

## Acceptance Criteria

*From GDD `design/gdd/casting-tangle.md`, scoped to this story:*

- [ ] **AC-14:** with `tangle_presses_base` 15, `presses_needed` for `w` 1.0, 1.1, 1.25, 1.4, 1.5, 2.0 and 0.5 is 15, 14, 12, 11, 10, 8 and 30 (10 exactly for 1.5: the float guard).
- [ ] **AC-15:** a Tangled line needing 15 presses in Mash mode is still Tangled after 14 presses over 30 s with long gaps (no loss, no timeout); the 15th raises `tangle_freed` once and leaves the line Recovering; two presses in one step both count.

---

## Implementation Notes

*Derived from GDD rule 7 and Formula 5:*

- Every counted press adds `w` to the tangle's progress; the line frees at `tangle_presses_base`. The press that frees the line is used up and does not start a charge.
- While Tangled the player's `catch_in_progress` is true (story 008).

---

## Out of Scope

- Story 007: Hold mode and `assist_mash_rate`
- Story 008: the midnight drift-off interaction

---

## Files

- src/casting_tangle/casting_tangle.gd
- src/casting_tangle/cast_math.gd
- tests/unit/casting_tangle/casting_tangle_tangle_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/casting_tangle/casting_tangle_tangle_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/casting-tangle/story-004-flight-and-water-test.md`; `production/epics/settings-input/story-009-two-presses-one-frame.md`
- Unlocks: `story-007-tangle-hold-mode.md`, `story-008-catch-reporter-midnight-and-context.md` (in `production/epics/casting-tangle/`)
