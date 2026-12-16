# Story 008: Unc's title steps

> **Epic**: Fishing Log & Unc
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fishing-log-unc.md` (rule 9, Formula 2)
**Requirement**: `TR-fishing-log-unc-???` — no TR matches the title ladder (the registry covers rows, events, logged set, budget and session-only); flag for `/architecture-review`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — nothing matches)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: Tuning values live in `data/tuning/<system>.json`, checked at build step 3 by the system's `knob_schema()` with a failure policy; a bad list refuses the load and names the problem. `title_raised(player, step)` is announced through ADR-0003's hub.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: A threshold list is not a scalar knob: the check is a custom validation on the loaded array, reported through the same `DataReport`.

**Control Manifest Rules (this layer)**:
- Required: Tuning values come from `data/tuning/fishing_log_unc.json` via `knobs` in `setup()`.
- Forbidden: Never hardcode the thresholds.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/fishing-log-unc.md`, scoped to this story:*

- [ ] **AC-14:** with thresholds `[0, 9, 36, 72, 144, 216, 288, all]` and full-game data the step is 0 at 0 logged, 1 at 9, 1 at 35, 2 at 36 and 7 at 320; with the MVP data the reachable steps are 0, 1 and 7 (thresholds 0, 9, 10) and landing the 10th entry raises the step from 1 to 7.
- [ ] **AC-15:** a threshold list `[5, 9, all]`, `[0, 9, 9, all]`, `[0, 9, 36]` or `[0]` is each refused at config load with a message naming the problem.
- [ ] **AC-16:** a player at the last step with every entry of a 10-entry fixture logged, when the data grows to 20 entries, still shows the last step reached, emits no `log_completed` or `title_raised` again, and `has_reached` the 10-entry log's key stays true; logging the 10 new entries emits `log_completed(20)` once and no `title_raised`.

---

## Implementation Notes

- `title_step = max{k : threshold[k] <= logged_count(every entry)}`, Lost Legends counted. The shown step is the higher of this and the highest step reached (saved as an index into the configured list); `title_raised` only when the shown step rises.
- `all` resolves at load to the data's entry total. A threshold at or above the total (other than `all`) is skipped with no renumbering.
- The title is cosmetic: nothing reads it to unlock anything.

---

## Out of Scope

- Story 011: the load catch-up of the step (AC-28)
- Writer: step names (GDD Open Question 1)

---

## Files

- src/fishing_log_unc/title_ladder.gd
- data/tuning/fishing_log_unc.json
- tests/unit/fishing_log_unc/fishing_log_unc_title_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fishing_log_unc/fishing_log_unc_title_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fishing-log-unc/story-002-landing-logs-an-entry.md`; `production/epics/fish-database-spawn-tables/story-002-knob-schema.md`
- Unlocks: `story-005-area-log-completion-and-event-order.md` (in `production/epics/fishing-log-unc/`)
