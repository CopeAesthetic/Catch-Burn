# Story 010: Bonus flags are spent only when the fish is landed

> **Epic**: Bite Timing
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/bite-timing.md` (rule 11; Edge Cases)
**Requirement**: `TR-bite-timing-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: Bite Timing calls Chill's `yak_bonus_spent(player)` directly (a command on an earlier-built module, changing per-player state). ADR-0003 routes the call but does not state "only when landed": this story fixes it as a rule from the GDD (owner decision 2026-11-22). The catch result's `flag_spent` (`&"none"`, `&"yak_bonus"`, `&"lost_legend"`) says which flag the roll used.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: A flag is reported only when the outcome is `landed` and the result's `flag_spent` names it.
- Forbidden: Never report a flag on `lost`, `hook_missed` or `line_lost`; never call a shared-state command outside a host-side handler.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/bite-timing.md`, scoped to this story:*

- [ ] **AC-10:** a catch result that spent the YAK LOCK bonus with outcome `landed` sends `yak_bonus_spent` to the fake Chill once; outcome `lost`, `hook_missed` or `line_lost` sends nothing and the next FISH ON's request still carries the flag; the same with Lost Legend due and `lost_legend_spent`; a result reporting a raised flag as not spent sends nothing on any outcome.
- [ ] **AC-20:** with the YAK LOCK bonus raised, a cast tangling builds no request and leaves the bonus raised; the next cast landing and biting at tier 3 with the fish landed lowers the bonus once.
- [ ] **AC-26:** with Lost Legend due and the YAK LOCK bonus both raised and a fake Fish Database that gives the cast to the Legend, landing the fish sends only `lost_legend_spent` and `yak_bonus_due` is still raised for the next request; a Fish Database that refuses the request ends the catch as `hook_missed` and sends `catch_ended` in a release build (the line is never left Busy), and stops with the error in a debug build.

---

## Implementation Notes

- A flag that lapsed in the meantime is simply absent from the next request (Chill's own rules). Letting a bonus fish go to reroll it is accepted (GDD Edge Cases).
- Casting never touches the flag (a tangle never builds a request), so a tangle can never use the bonus up: keep it so.
- Chill and Lost Legends epics have no stories yet: use fakes.

---

## Out of Scope

- Chill Meter & Smoking and Lost Legends epics: raising and lapsing the flags

---

## Files

- src/bite_timing/bite_timing.gd
- tests/integration/bite_timing/bite_timing_flags_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/bite_timing/bite_timing_flags_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/bite-timing/story-007-catch-request-from-published-values.md`, `story-009-ending-a-catch.md`
- Unlocks: None
