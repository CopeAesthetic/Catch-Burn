# Story 003: What counts: non-landings, Lost Legends, sales and permanence

> **Epic**: Fishing Log & Unc
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fishing-log-unc.md` (rules 3, 4, 5)
**Requirement**: `TR-fishing-log-unc-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: The log fills only from `fish_landed`, `fish_sold(player, entry)` and `item_received(player, item)`; every other event (bite, escape, tangle, spoilage, blackout, capsize) is ignored by it. Events are plain values and listeners connect in `setup`.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Listeners are bound methods connected in `setup()`.
- Forbidden: Never connect to events that do not feed the log (bite, escape, tangle).
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/fishing-log-unc.md`, scoped to this story:*

- [ ] **AC-4:** with an empty log, a bite, an escape, a tangle loss and a junk catch (no `fish_landed` for a fish) leave every row unchanged and emit no event.
- [ ] **AC-5:** the pond's Lost Legend landed logs its row with `caught` 1 and `best_trophy` false, emits `entry_logged` but no `rarity_completed` and no `trophy_landed`; landed again no heavier, `caught` is 2 and nothing is emitted; landed a third time heavier than its best, `caught` is 3, `best_lb` is the new weight with `best_trophy` false and only `personal_best_set` is emitted.
- [ ] **AC-6:** a Pumpkinseed row with `caught` 2 reported sold twice has `sold` 2 and `caught` 2; a Brown Bullhead row with `caught` 0 reported sold once has `sold` 1 and is still unlogged.
- [ ] **AC-7:** with 4 logged rows, a sale, a spoilage overnight, a blackout `place` and a capsize leave every `caught` and logged state unchanged.

---

## Implementation Notes

- A sale never makes an entry logged; `sold` may exceed `caught` (shared Drop Box, Economy's rule). A Lost Legend reported sold is ignored with a warning (Edge Cases).
- Nothing removes a landing or lowers a count: only Delete or New Sesh empties a log (rule 5).

---

## Out of Scope

- Story 002: the normal landing and personal best
- Economy epic: crediting a sale in a shared box

---

## Files

- src/fishing_log_unc/fishing_log_unc.gd
- tests/unit/fishing_log_unc/fishing_log_unc_counting_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fishing_log_unc/fishing_log_unc_counting_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fishing-log-unc/story-002-landing-logs-an-entry.md`
- Unlocks: None
