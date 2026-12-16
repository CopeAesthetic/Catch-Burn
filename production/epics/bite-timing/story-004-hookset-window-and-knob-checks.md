# Story 004: Hook-set window formula and knob load checks

> **Epic**: Bite Timing
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/bite-timing.md` (Formulas 1, 3; Tuning Knobs)
**Requirement**: `TR-bite-timing-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Content Data Format
**ADR Decision Summary**: Each system declares `static func knob_schema() -> KnobSchema` (name, type, GDD range, policy `refuse`) so `Main` checks `data/tuning/bite_timing.json` at step 3 before the system exists; a refused value fails the load and every error names the knob; cross-knob rules are checks in the same pass.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; no engine API beyond `JSON` reading
**Engine Notes**: The GDD labels AC-17 Config; refusal logic is code, so this story is Logic with unit tests.

**Control Manifest Rules (this layer)**:
- Required: Tuning values come from `data/tuning/bite_timing.json` via `knobs` in `setup()`.
- Forbidden: Never repair a refused knob silently.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/bite-timing.md`, scoped to this story:*

- [ ] **AC-16:** with no gear the hook-set window is 1.5 s; one +0.2 flat gives 1.7; three +0.2 flats with `flat_max` 0.5 give 2.0; a negative flat reaching this system (a test passes −0.3) still gives 1.5 (held at `hookset_window_base` or more), and the Gear load check refuses such data.
- [ ] **AC-17:** data with `bite_shade_base` not at least 1 s below `bite_open_base`, or any knob outside its range, fails the load naming the knob; `bite_shade_base` at or below `bite_open_base` × `cap` ÷ (1 + `cap`) (with `cap` +0.5: open 10 with shade 2, open 5 with shade 1.6, open 6 with shade 2) fails naming `bite_shade_base`; open 5 with shade 2 (above the floor of 1.667) loads, and at `sweet_spot_bonus` +0.5 the shaded `base_wait` is 0.5 so the `max(0, …)` guard is never reached for data that loads.

---

## Implementation Notes

*Derived from GDD Formula 3 and the Tuning Knobs table:*

- `hookset_window = hookset_window_base + min(sum of flats, flat_max)`, never below the base. Base 1.5 s.
- The window runs on game time (story 002) and opens in the FISH ON step (story 006); the press logic is story 008.

---

## Out of Scope

- Story 008: reading the press inside the window
- Gear & Item Database epic: its own load check on negative flats

---

## Files

- src/bite_timing/wait_math.gd
- src/bite_timing/bite_timing.gd
- data/tuning/bite_timing.json
- tests/unit/bite_timing/bite_timing_window_and_knobs_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/bite_timing/bite_timing_window_and_knobs_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/bite-timing/story-003-wait-formulas.md`; `production/epics/fish-database-spawn-tables/story-002-knob-schema.md`
- Unlocks: `story-008-hook-set-window.md` (in `production/epics/bite-timing/`)
