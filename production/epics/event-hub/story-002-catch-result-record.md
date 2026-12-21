# Story 002: CatchResult plain-value record and dict round trip

> **Epic**: Event Hub
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: none (architecture module; ADR-0003 is the design record)
**Requirement**: `TR-event-hub-???` — no TR exists: this module has no GDD. Traces to ADR-0003 Decision 3 (plain payloads; `CatchResult`).
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — nothing is registered for this system)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: `CatchResult` is a `RefCounted` of plain values produced by Fish DB's `roll`. It crosses the network and the save only through `to_dict()` / `from_dict()`, never as an Object. It carries content ids, never records. ADR-0004 may add fields, never remove one.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used (`RefCounted`, `Dictionary`) are LOW
**Engine Notes**: Every JSON number parses as `float` (ADR-0004/0008), and `StringName` values come back as `String`; `from_dict` must convert both. Godot RPCs do not encode Objects by default and the opt-in is unsafe, hence the dict form.

**Control Manifest Rules (this layer)**:
- Required: `CatchResult` crosses the network via `to_dict()`/`from_dict()`. Saves, events and `CatchResult` carry ids, never records.
- Forbidden: Never send `CatchResult` over the network as an Object; never modify a `CatchResult` in a listener.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From ADR-0003 Decision 3, Key Interfaces and Validation Criteria, scoped to this story:*

- [ ] `CatchResult` has exactly the fields in ADR-0003's Key Interfaces (`is_junk`, `entry`, `rarity`, `rarity_index`, `pond`, `weight_lb`, `weight_fraction`, `is_trophy`, `is_lost_legend`, `flag_spent`), typed as listed, with `entry`, `rarity`, `pond` and `flag_spent` as `StringName` ids. *(`rarity_index` and `pond` added 2026-12-16 with the ADR-0003 amendment, owner decision.)*
- [ ] `to_dict()` returns only plain values (`StringName` written as `String`), and `CatchResult.from_dict(to_dict())` gives an equal result for every field, including after `JSON.stringify` (full precision) and `JSON.new().parse()`.
- [ ] `from_dict` converts `String` ids back to `StringName` and accepts an integral `float` where JSON returns one; `flag_spent` holds only `&"none"`, `&"yak_bonus"` or `&"lost_legend"`.

---

## Implementation Notes

*Derived from ADR-0003 Decision 3 and its Implementation Guidelines:*

- `class_name CatchResult extends RefCounted`; `func to_dict() -> Dictionary`; `static func from_dict(d: Dictionary) -> CatchResult`.
- Read-only once rolled is a convention, not enforced: do not add setters that error (that is ADR-0004's pattern for content records, not for `CatchResult`).
- Fish DB's `roll` will construct it; that is the Fish Database epic's story. This story only ships the type, so the hub's signals (story 003) can name it.
- ADR-0003 is silent on what `from_dict` does with a missing or unknown key. Proposed: a missing field is an error (`push_error`, return `null`), an unknown extra key is ignored so a newer peer's added field does not break an older one. Record the choice in the doc comment.

---

## Out of Scope

*Handled by neighbouring stories — do not implement here:*

- Fish Database & Spawn Tables epic: `roll()` producing a `CatchResult`
- Story 004: the hub's non-null assert on a `CatchResult` argument

---

## Files

*The code and test files this story creates or changes. `/dev-story` replaces the list with the files it changed; `/story-done` checks scope against it.*

- src/event_hub/catch_result.gd (doc comments, `FIELDS`/`FLAGS`; strict `from_dict`: missing, wrongly typed, non-integral or unknown-flag input is `push_error` + null, extra keys ignored)
- tests/unit/event_hub/catch_result_round_trip_test.gd (new, 10 tests)
- docs/architecture/adr-0003-event-hub-and-interface-contracts.md (Key Interfaces: `rarity_index`, `pond`, `from_dict` policy; amendment line)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

*Governed by `qa.level` (standard).*

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/event_hub/catch_result_round_trip_test.gd` — must exist and pass

**Status**: [x] Created 2026-12-16; 10/10 pass (full suite 79/79, `commands.test`); headless boot clean

---

## Dependencies

- Depends on: None (needs the test framework from `/test-setup`)
- Unlocks: `production/epics/event-hub/story-003-event-hub-signals-and-wrappers.md`
