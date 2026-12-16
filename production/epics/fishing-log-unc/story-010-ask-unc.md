# Story 010: Ask Unc

> **Epic**: Fishing Log & Unc
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/fishing-log-unc.md` (rule 11, Formula 3)
**Requirement**: `TR-fishing-log-unc-???` — no TR matches Ask Unc; flag for `/architecture-review`.
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — nothing matches)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time
**ADR Decision Summary**: Random numbers come from named streams `Session.rng(stream)` (`catch`, `wait`, `audio` at MVP; a module may register another at build time), seedable and injectable so tests pass fixed ones. A function that draws takes its random source as an argument.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Which stream feeds Ask Unc is not fixed by ADR-0002: the function takes the source as an argument; the technical-director picks the stream at the wiring story (014 notes).

**Control Manifest Rules (this layer)**:
- Required: The random source is always passed in; a press takes `u` then `v` in that order, even when only one line is possible.
- Forbidden: Never read a global random function; never read another system for the tip conditions: the phone passes them in the request.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/fishing-log-unc.md`, scoped to this story:*

- [ ] **AC-19:** with an injected random source, `tip_chance` 0.7, two tips whose conditions are true and four quotes, 10,000 presses give tips between 68% and 72% of lines, no line equal to the one before, and no tip whose condition is false; with `u` 0.5 and `v` 0 the first fitting tip in content order is given.
- [ ] **AC-20:** `tip_chance` 0 gives only quotes over 1,000 presses; `tip_chance` 1 with one fitting tip alternates between that tip and a quote; one quote, no fitting tip and that quote as the previous line gives it again; a saved previous line id the content file no longer has excludes no line and raises no error.

---

## Implementation Notes

- Formula 3: `line = pick(T', v)` if `u < tip_chance` and `T'` is non-empty, else `pick(Q', v)`; `T'` is the fitting tips minus the previous, `Q'` the quotes minus the previous; `pick(L, v)` is index `floor(v * |L|)` in content order.
- Tip conditions (a fixed list this system owns): `missing_in_tier`, `needs_next_strain`, `next_pond_picture`, `night`, read once per press from the request the phone assembles. Each tip's per-condition Logic test waits for the Flip Phone's request shape (GDD qa gap); the AC-19 fixtures use the list as is.
- The previous line is saved by id (story 011).

---

## Out of Scope

- Flip Phone & FishMail: the request and Unc's screen
- Writer: the lines (GDD Open Question 2)

---

## Files

- src/fishing_log_unc/ask_unc.gd
- tests/unit/fishing_log_unc/fishing_log_unc_ask_unc_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fishing_log_unc/fishing_log_unc_ask_unc_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fishing-log-unc/story-009-unc-stories.md`; `production/epics/session-composition/story-001-session-players-and-stream-seeds.md`
- Unlocks: None
