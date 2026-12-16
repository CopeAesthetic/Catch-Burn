# Story 003: Average wait and the drawn wait (Formulas 1 and 2)

> **Epic**: Bite Timing
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/bite-timing.md` (rule 13, Formulas 1, 2)
**Requirement**: `TR-bite-timing-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Game Composition, Session and Game Time
**ADR Decision Summary**: `Session.rng(&"wait")` is a dedicated, seedable `RandomNumberGenerator`; every landing takes exactly one draw from it, in player order for lines landing in the same step. Tests inject a fixed seed or a fixed source.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: Compare formula results within 0.0001 and times within one physics step.

**Control Manifest Rules (this layer)**:
- Required: Gameplay values (`bite_open_base`, `bite_shade_base`, `night_bite_mult`, `bite_jitter_s`, the floor and caps) come from `data/tuning/bite_timing.json`.
- Forbidden: Never hardcode a base or a cap; never take a second draw.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/bite-timing.md`, scoped to this story:*

- [ ] **AC-14:** with no gear the average wait is 5.0 s open day, 2.0 s shade and 7.5 s night; `sweet_spot_bonus` +0.2 in shade gives 1.4; that plus `bite_wait` −0.15 gives 1.19; `sweet_spot_bonus` +0.9 (clamped +0.5) in shade gives 0.5; `bite_wait` −0.5 (clamped −0.3) on open water gives 3.5; `bite_wait` +1.0 at night gives 15.0.
- [ ] **AC-15:** with mean 5 and `u` 0, 0.5 and 0.999999 the waits are 4.0, 5.0 and about 6.0; mean 1.4 and `u` 0 gives 0.7; mean 0.35 and any `u` gives 0.6; mean 1.2 and `u` 0 gives 0.6 (the floor untouched) while mean 1.19 and `u` 0 gives 0.6 (raw 0.595, floor applied); mean 0.4 and `u` just under 1 gives 0.6; `bite_jitter_s` 0 makes every wait equal the mean.

---

## Implementation Notes

*Derived from GDD Formulas 1–2:*

- The jitter is ±`bite_jitter_s` capped at half the mean; the floor is 0.6 s; every landing takes exactly one wait draw, whatever the jitter or floor do with it.
- Night multiplies the average by `night_bite_mult` (1.5); Shade reports no shade at night, so a night wait is always open water.
- Keep the maths as pure static functions so the table tests need no scene.

---

## Out of Scope

- Story 004: the hook-set window and the knob load checks
- Story 012: averages with the real Shade and clock

---

## Files

- src/bite_timing/wait_math.gd
- tests/unit/bite_timing/bite_timing_wait_formulas_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/bite_timing/bite_timing_wait_formulas_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/bite-timing/story-001-landing-starts-a-wait.md`
- Unlocks: `story-005-separate-streams-and-player-order.md` (in `production/epics/bite-timing/`)
