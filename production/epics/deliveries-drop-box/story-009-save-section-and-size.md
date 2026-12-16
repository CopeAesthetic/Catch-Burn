# Story 009: Deliveries save section and its 100 KB budget

> **Epic**: Deliveries & Drop Box
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/deliveries-drop-box.md` (Interactions, Save/Load row; Edge Cases)
**Requirement**: `TR-deliveries-drop-box-001`, `TR-deliveries-drop-box-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0008: Save Section Registry and State Ownership
**ADR Decision Summary**: Deliveries registers one `deliveries` world section in its `setup`, with `budget_bytes` 100 KB; size is the UTF-8 length of the canonical form. The owner keeps the budget by shape or by a design rule its GDD adds. A worst-case fixture is supplied to the CI fill test, which fails any section over budget.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: LOW at MVP (nothing touches disk)
**Engine Notes**: Section Callables are bound methods, never lambdas.

**Control Manifest Rules (this layer)**:
- Required: Deliveries registers a 100 KB world section in `setup`; plain values only.
- Forbidden: Never register a lambda; never write another module's section.
- Guardrail: Save sections stay within `budget_bytes`; an overrun is a bug the owner fixes.

---

## Acceptance Criteria

*From GDD `design/gdd/deliveries-drop-box.md`, scoped to this story:*

- [ ] **AC-18:** a box with catches, two order lines, a waiting payout, an arrival and `seq` 7, saved and loaded, is identical, and the next drop gets `seq` 8.
- [ ] *From ADR-0008 point 6:* the worst-case fixture (the largest box the GDD's rules allow over the nights it names) measures within 100 KB through the registry; if it does not, merge waiting payouts per player as the GDD names and record the measured size in the story's evidence.

---

## Implementation Notes

- Section shape: catches (facts, dropper, `seq`), order lines, waiting payouts (lines with day tags), arrivals, `seq` counter; content ids only, never content records.
- Measure first, then decide: the first job is the fixture and the byte count.
- A loaded record naming a missing player slot is the guest-removal case of story 004; log and drop, as there.

---

## Out of Scope

- Economy story 009: the wallet section
- The file encoding (ADR-0012, Accepted 2026-12-16)

---

## Files

- src/deliveries/deliveries.gd
- tests/integration/deliveries/deliveries_save_section_test.gd
- tests/integration/save_registry/deliveries_fill_fixture.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/deliveries/deliveries_save_section_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/deliveries-drop-box/story-001-drop-and-take-back.md`; `production/epics/save-load/story-001-section-registration.md`
- Unlocks: `story-010-conservation-and-overnight-budget.md`
