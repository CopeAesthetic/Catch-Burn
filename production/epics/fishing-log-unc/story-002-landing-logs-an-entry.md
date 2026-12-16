# Story 002: A landing logs an entry: personal best and trophy

> **Epic**: Fishing Log & Unc
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fishing-log-unc.md` (rule 3, Formula 4)
**Requirement**: `TR-fishing-log-unc-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: The log listens to `fish_landed(player, result)` and announces `entry_logged(player, entry, weight_lb, is_trophy)`, `personal_best_set(player, entry, weight_lb, is_trophy, previous_best_lb)` and `trophy_landed(player, entry, weight_lb)` through the hub's `announce_*` wrappers. Listeners connect in `setup`, are bound methods, and never depend on another listener of `fish_landed` having run.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Typed signal parameters are not enforced at `emit`: use the typed wrappers.

**Control Manifest Rules (this layer)**:
- Required: Emitters use `announce_*`; listeners connect in `setup()` only with default flags.
- Forbidden: Never modify a `CatchResult`; never rely on listener order within one signal.
- Guardrail: ≤ 0.5 ms per landing (story 012).

---

## Acceptance Criteria

*From GDD `design/gdd/fishing-log-unc.md`, scoped to this story:*

- [ ] **AC-2:** on day 3 with an empty log, a landed 1.2 lb Yellow Perch gives its row `caught` 1, `best_lb` 1.2, `first_day` 3, and exactly one `entry_logged` (Yellow Perch, 1.2 lb, not a trophy), with no `personal_best_set` and no `trophy_landed`.
- [ ] **AC-3:** a Yellow Perch row (range 0.3–1.4 lb) with `best_lb` 1.1, landing a 1.1 lb one raises `caught` by 1, keeps `best_lb` 1.1 with its original trophy flag, and emits nothing; landing a 1.38 lb trophy sets `best_lb` 1.38, `best_trophy` true and emits one `personal_best_set` and one `trophy_landed`.
- [ ] **AC-27:** with an empty log, a 1.38 lb Yellow Perch (a trophy) landed first emits `entry_logged` then `trophy_landed` and no `personal_best_set`; a lighter 1.36 lb trophy emits only `trophy_landed`; a non-trophy catch or the Lost Legend emits no `trophy_landed`.

---

## Implementation Notes

*Derived from GDD rule 3 and Formula 4:*

- `new_best = (caught_before = 0) or (weight_lb > best_lb)`; `personal_best_set` only when `caught_before >= 1` and heavier. A tie keeps the earlier catch and its trophy flag.
- `first_day` comes from Day, Night & Sleep's `day_number` (a query on a module built earlier).
- `trophy_landed` is independent of the best, first catch or not; a Lost Legend is never a trophy.
- Junk (`is_junk`) never reaches the log.

---

## Out of Scope

- Story 003: non-landings, the Lost Legend rules, sales, permanence
- Stories 004–006: milestone events

---

## Files

- src/fishing_log_unc/fishing_log_unc.gd
- tests/unit/fishing_log_unc/fishing_log_unc_landing_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fishing_log_unc/fishing_log_unc_landing_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fishing-log-unc/story-001-rows-and-new-game.md`; `production/epics/event-hub/story-003-event-hub-signals-and-wrappers.md`; `production/epics/day-night-sleep/story-003-phases-and-published-values.md`
- Unlocks: `story-003-what-counts-and-what-does-not.md`, `story-004-rarity-and-pond-completion.md` (in `production/epics/fishing-log-unc/`)
