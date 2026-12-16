# Story 009: Unc's stories

> **Epic**: Fishing Log & Unc
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fishing-log-unc.md` (rule 10; Edge Cases: content)
**Requirement**: `TR-fishing-log-unc-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format (with ADR-0003 for `item_received`, `story_unlocked`)
**ADR Decision Summary**: Content is JSON under `res://data/`, loaded once at step 3 into read-only records, and any broken rule refuses the load naming every error; nothing is repaired silently. `item_received(player, item)` (Deliveries) and `fish_landed` are the triggers; `story_unlocked(player, story)` is announced once.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Verify per ADR-0004 that `res://data/**` content files are readable in an exported pack on the first export (NOT SOURCEABLE locally).

**Control Manifest Rules (this layer)**:
- Required: Content lives in data; a story names one trigger; load checks name the offending line.
- Forbidden: Never hardcode story text or triggers.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/fishing-log-unc.md`, scoped to this story:*

- [ ] **AC-17:** with the content file's three stories, `item_received` reporting Jack Herring for the first time unlocks that story and emits `story_unlocked` once; it arriving again emits nothing; landing Les Anderson's King unlocks its story.
- [ ] **AC-18:** content with a story whose trigger names a strain not in the data, a tip with an unknown condition, or no quotes is refused at load with a message naming the line.

---

## Implementation Notes

- A trigger is a strain arriving for the first time in the player's Drop Box (either form) or an entry being logged; once unlocked a story never locks and is saved with the section (story 011).
- A strain-triggered story cannot be back-filled on load (the log does not keep arrivals); it unlocks at the next arrival.
- Stories unlock from the MVP though nothing shows them until the Flip Phone.
- The content text is a draft (GDD Open Question 3): treat the ids and triggers, not the wording, as the contract.

---

## Out of Scope

- Story 010: Ask Unc
- Flip Phone & FishMail: showing stories

---

## Files

- src/fishing_log_unc/unc_content.gd
- data/content/unc.json
- tests/unit/fishing_log_unc/fishing_log_unc_stories_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fishing_log_unc/fishing_log_unc_stories_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fishing-log-unc/story-002-landing-logs-an-entry.md`; `production/epics/fish-database-spawn-tables/story-001-data-reader-and-report.md`
- Unlocks: `story-010-ask-unc.md` (in `production/epics/fishing-log-unc/`)
