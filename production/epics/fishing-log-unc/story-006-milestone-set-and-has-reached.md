# Story 006: The milestone set and `has_reached`

> **Epic**: Fishing Log & Unc
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fishing-log-unc.md` (rule 6: milestones fire once)
**Requirement**: `TR-fishing-log-unc-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: `has_reached(key)` is a query other modules call on an earlier-built module (Pond & Area Travel, Lost Legends, Strains read it); the milestone events are announcements. Keys are plain strings built from the Fish Database's ids.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Queries are side-effect free; keys are plain strings.
- Forbidden: Never remove a key; never emit from a query.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/fishing-log-unc.md`, scoped to this story:*

- [ ] **AC-26:** with the first Common of Lil' Puffin' Pond completed, saved and loaded, landing another Common repeats no `rarity_completed`; with the 10-entry fixture log complete (`log:10` reached), growing the data to 20 entries and logging a new pond's entries fires the new pond's milestones once each, `has_reached` for the old pond and `log:10` stays true, and `complete` queries for the old log read false only while entries are missing.
- [ ] *(rule 6)* milestone keys are `rarity:<pond>:<rarity>` (rarity lowercase), `pond:<pond>`, `area:<area>` and `log:<total>`; a landing emits a milestone only if its key is not in the set and then adds it; keys are never removed.

---

## Implementation Notes

- The set is part of the player section (story 011); this story owns it in memory and exposes `has_reached(player, key)`.
- Owners who mean "has ever been complete" read `has_reached`; the live `complete(scope)` query may go false after a data update.
- `log_completed` fires once more for a new total after a data update (`log:20`).

---

## Out of Scope

- Story 011: saving the set and the silent catch-up on load

---

## Files

- src/fishing_log_unc/fishing_log_unc.gd
- src/fishing_log_unc/milestone_set.gd
- tests/unit/fishing_log_unc/fishing_log_unc_milestones_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fishing_log_unc/fishing_log_unc_milestones_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fishing-log-unc/story-004-rarity-and-pond-completion.md`
- Unlocks: `story-011-log-save-section.md` (in `production/epics/fishing-log-unc/`)
