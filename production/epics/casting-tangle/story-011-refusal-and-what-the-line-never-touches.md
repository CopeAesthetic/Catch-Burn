# Story 011: `can_fish` refusal and what the line never touches

> **Epic**: Casting & Tangle
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/casting-tangle.md` (rules 11, 14, 15)
**Requirement**: `TR-casting-tangle-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Event Hub and Interface Contracts
**ADR Decision Summary**: `can_fish(player)` is a side-effect-free query on Hunger, Munchies & Drunk, a module built before Casting; `cast_refused(player, reason)` goes through the hub with a reason from Casting's closed list. The YAK LOCK bonus is spent only through Bite Timing's catch request, never by this module.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: HIGH for the engine version; the APIs used are LOW
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: `cast_refused` reason is a `StringName` from the closed list, asserted in debug builds.
- Forbidden: Never read or change a bonus flag; never carry a rarity, fish or odds value in any signal or call (Pillar 1).
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From GDD `design/gdd/casting-tangle.md`, scoped to this story:*

- [ ] **AC-22:** with `can_fish` false, `fish` pressed leaves the line Idle, raises one `cast_refused` and puts no hold up; holding the key raises no more and a new press raises one; `can_fish` turning false during Charging, Flying, Tangled, Waiting or Busy changes nothing.
- [ ] **AC-25:** with a fake Chill Meter holding the YAK LOCK bonus, a cast tangling leaves the bonus held; the next cast landing on water and a fake Bite Timing building its catch request uses the bonus there, and this system never read or changed it.
- [ ] **AC-26:** with any loadout, `line_landed` carries only the player and the point, and no signal or call from this system carries a rarity, a fish or an odds value.

---

## Implementation Notes

- A line already out is never taken away when Munchies fills mid-catch (Pillar 2): `can_fish` gates only the start of a charge.
- Gear changes how far the line goes and how fast a tangle frees, nothing else.
- Hunger's built before Casting (`can_fish` is a query on an earlier module); until its stories land use a fake.

---

## Out of Scope

- Hunger and Chill Meter epics
- HUD & Catch Banner: the `cast_refused` line wording

---

## Files

- src/casting_tangle/casting_tangle.gd
- tests/integration/casting_tangle/casting_tangle_refusal_test.gd

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/casting_tangle/casting_tangle_refusal_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/casting-tangle/story-001-line-state-and-charge-start.md`, `story-004-flight-and-water-test.md`
- Unlocks: None
