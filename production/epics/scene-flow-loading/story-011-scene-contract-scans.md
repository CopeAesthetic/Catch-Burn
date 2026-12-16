# Story 011: Scene contract scans

> **Epic**: Scene Flow & Loading
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: *(set by /dev-story when implementation begins)*

## Context

**GDD**: `design/gdd/scene-flow-loading.md` (rule 11)
**Requirement**: `TR-scene-flow-loading-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Scene Structure and Transitions
**ADR Decision Summary**: ADR-0007's Validation Criteria list four scans: no `change_scene_` call; no `find_child`/`get_node` by name on an area; no `CanvasLayer` `layer` ≥ 100 except `UILayers.COVER` and `UILayers.CRT`; every `areas.json` path a `uid://` that resolves. CI also runs `AreaRoot.check()` over every area scene.
**ADR Version**: 2026-12-16

**Engine**: Godot 4.7.2 (GDScript) | **Risk**: MEDIUM
**Engine Notes**: None.

**Control Manifest Rules (this layer)**:
- Required: Every area scene passes `AreaRoot.check()` in CI.
- Forbidden: Never use `SceneTree.change_scene_*`. Never find area facts by `find_child`, node name or group. Never use a `CanvasLayer` with `layer` ≥ 100 except the cover and the CRT.
- Guardrail: none specific to this story.

---

## Acceptance Criteria

*From ADR-0007 Validation Criteria, scoped to this story:*

- [ ] A test scans `src/` and fails, naming the file and line, on any `change_scene_` call, any `find_child` or `get_node` by name on an `AreaRoot`, and any `layer` ≥ 100 not written as `UILayers.COVER` or `UILayers.CRT`.
- [ ] A test loads every `areas.json` entry, fails on a path that isn't `uid://` or doesn't resolve, and runs `AreaRoot.check()` on each scene.
- [ ] Each scan fails on a planted fixture breaking its rule and passes on the clean tree.

---

## Implementation Notes

- Follow the pattern of Event Hub story 005's contract scans (source-text scans in a gdUnit4 test).
- The `find_child`/`get_node` scan is a heuristic: limit it to files under `src/` that reference `AreaRoot`, and allow a marked exemption comment if a false positive turns up.

---

## Out of Scope

- Event Hub story 005: the hub's own scans

---

## Files

- tests/unit/scene_flow/scene_flow_contract_scan_test.gd
- tests/fixtures/scans/scene_flow/

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/scene_flow/scene_flow_contract_scan_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/scene-flow-loading/story-001-cover-layer-and-fade.md`, `story-008-area-catalogue-and-section.md`
- Unlocks: None
