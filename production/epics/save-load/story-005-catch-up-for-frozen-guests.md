# Story 005: Catch-up for frozen guest records

> **Epic**: Save/Load (Repack)
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/save-load.md` (rule 14; owner decision W-1)
**Requirement**: `TR-save-load-005` (partial: catch-up is decided; the co-op half is ADR-0015's, Alpha)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0008: Save Section Registry and State Ownership
**ADR Decision Summary**: An absent guest's record is frozen: `snapshot` keeps it exactly as restored. When a guest record is restored into a slot and the save's `day_number` > its `left_day`, the registry runs every registered `catch_up(player)` once, ordered by `catch_up_step` (1, then 4) and then registration order, after that record's `from_plain`s and before the player is placed. It raises no `day_started` and sets `left_day` to `day_number`. MVP builds and tests this on a synthetic guest record.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Every round-trip test uses the canonical form.
- Forbidden: Nothing but `SaveRegistry` writes `left_day`. `from_plain` raises no event.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From ADR-0008 Decision 7 and GDD AC-35/AC-36, scoped to this story (fake sections, synthetic guest):*

- [ ] A synthetic guest record with `left_day` 3 restored into slot 1 with the save's `day_number` 7 runs a fake step-1 `catch_up` before a fake step-4 `catch_up`, each once (one night, not four), raises no `day_started`, and sets `left_day` 7.
- [ ] A guest record with `left_day` equal to `day_number` catches nothing up; an absent record is written back byte-identical by every snapshot, over several fake overnights.
- [ ] **AC-36 (last part):** a guest record with no `left_day` gets `day_number` with no warning; one with `left_day` above `day_number` gets `day_number` with one warning; a restore that day catches nothing up.

---

## Implementation Notes

- How the registry learns the save's `day_number`: it is Day, Night & Sleep's `day` section. Read it from the restored world data (the `day` section's `day_number`) or have the caller pass it; settle which at `/story-readiness` and avoid a direct dependency on Day, Night & Sleep's object.
- The overnight-joiner order (a guest joining between steps 1 and 4, AC-34/AC-36 first parts) is ADR-0015's.

---

## Out of Scope

- ADR-0015 (Alpha): joins, leaves, the after-step-4 copy, the overnight joiner (AC-34, AC-35/36 co-op parts)
- Inventory & Storage and Hunger epics: their real catch-up steps

---

## Files

- src/save/save_registry.gd
- tests/unit/save_registry/save_registry_catch_up_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/save_registry/save_registry_catch_up_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/save-load/story-003-new-game-snapshot-and-slots.md`
- Unlocks: None
