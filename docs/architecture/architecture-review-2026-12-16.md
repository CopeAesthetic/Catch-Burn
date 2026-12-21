## Architecture Review Report
Date: 2026-12-16
Mode: scoped — ADR-0006 to ADR-0008 (traceability, cross-ADR conflicts, engine, document coverage)
Workflow: standard
Engine: Godot 4.7.2 (GDScript, Forward+, Jolt)
GDDs Reviewed: 0 re-extracted in full; requirements from the architecture.md baseline rows routed to ADR-0006 to ADR-0008, checked against the current wording of player-controller, interaction, day-night-sleep, scene-flow-loading, save-load, inventory-storage, fishing-log-unc, deliveries-drop-box (diffs since the 2026-12-15 report read)
ADRs Reviewed: 3 (ADR-0006, 0007, 0008, read whole); ADR-0001 to 0005 read at the passages these three touch

Reviewed-Content-Hash: docs/architecture/adr-0001-rendering-pipeline.md 4520e9634d4f503bd4ebee160a214ab7b81f6ac9
Reviewed-Content-Hash: docs/architecture/adr-0002-game-composition-session-and-game-time.md 022cfca4806f891a9d635af14772edb41fe63509
Reviewed-Content-Hash: docs/architecture/adr-0003-event-hub-and-interface-contracts.md c062aa449602e2b6748fb45b65000cc72a612bcb
Reviewed-Content-Hash: docs/architecture/adr-0004-content-data-format.md 8556c975b727eed8d21d1ab7e0f658f1ca9afaa2
Reviewed-Content-Hash: docs/architecture/adr-0005-input-actions-contexts-and-settings-file.md ddcef1d8b929437721f4ff6fb85e6bf5dc6bf366
Reviewed-Content-Hash: docs/architecture/adr-0006-kayak-body-and-player-physics.md 10275e614f6722daca5757c948c3a24618596a8c
Reviewed-Content-Hash: docs/architecture/adr-0007-scene-structure-and-transitions.md 90ac389d1e21941a5926700825b88ed818df09db
Reviewed-Content-Hash: docs/architecture/adr-0008-save-section-registry-and-state-ownership.md 34a13aee2e9e2c722552389a87b792ff679e44db
Reviewed-Content-Hash: design/gdd/audio.md 77ddfe3a9e4e586469e2ff32d75f6e9d6f8c8098
Reviewed-Content-Hash: design/gdd/bite-timing.md f499c9aa15201ca03ff3d96bb119715ce35d3976
Reviewed-Content-Hash: design/gdd/casting-tangle.md 6b03b291355469d7e4ccf869f211d2c58f0a1c92
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md c2c1c4d875edb7f03a8743e10b8b20d9e1a102ef
Reviewed-Content-Hash: design/gdd/day-night-sleep.md bb4ed51cd9d6a67d63eab9eebebaa4828be93edd
Reviewed-Content-Hash: design/gdd/deliveries-drop-box.md 933f49a9ab4b957f20bc9df3a5fc3e388a978a95
Reviewed-Content-Hash: design/gdd/economy.md 620539341328f06922af5dbe34ae3a2026190c35
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 5f12a4bac2676c4cdb3d19bb8b75f172f141d239
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 0edbcac4180c0252430d6716045dc9e140fc8a5f
Reviewed-Content-Hash: design/gdd/game-concept.md c2414760c0fc3e1571dd87e24b62dd6d49ab93ea
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-11-17.md d1192ce59076874af13d5f0964980e877f570f6b
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-11-30.md ff1a2258481e8d63d998249e3a6957e0672e7913
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-12-01.md ba10142f00ebc10aa66be06ada16e36ff2255b64
Reviewed-Content-Hash: design/gdd/gear-item-database.md acb3cf4f36edb607264e83e57c14a97d2e123def
Reviewed-Content-Hash: design/gdd/hud-catch-banner.md 6b17c73c0d7282f17ae8bb5ba0d38ba4fcb21843
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md a9cf4c9e9e5f108fe78098f91be2ff0b5e8a8764
Reviewed-Content-Hash: design/gdd/interaction.md a716ab4ad9bf8c25030d8b0b0be5f1d681a9d75c
Reviewed-Content-Hash: design/gdd/inventory-storage.md 940fcfa8e98285f1159ea44328fa27e5352f4765
Reviewed-Content-Hash: design/gdd/main-menu-intro.md 9660950549348c9a46fdfab878a640ef80fd0945
Reviewed-Content-Hash: design/gdd/player-controller.md 88378967178b630658ca3fb414970fead7740a6a
Reviewed-Content-Hash: design/gdd/reel-in-needle.md 5c0316bca78f7ac33e4ace35b224d1d7a0b76a45
Reviewed-Content-Hash: design/gdd/retro-rendering.md c5963e5c8543b45c1d311ebf607d9841762cdb32
Reviewed-Content-Hash: design/gdd/save-load.md 494dc9671ddcd10ab5c4ec64d108114c44574db2
Reviewed-Content-Hash: design/gdd/scene-flow-loading.md 83b87ca561a2425c5b67704f9ffcaf05bd5ea9de
Reviewed-Content-Hash: design/gdd/settings-input.md e16b7bf9704447233ede40e3184c23eb0a17685a
Reviewed-Content-Hash: design/gdd/shade-sweet-spots.md a8d2cff17b5fbc191f407b138360d239b7d79642
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md ddee1f07e773ff0dc13ef084b9fbe426b9d87cc6
Reviewed-Content-Hash: design/gdd/systems-index.md 3283bbd0ae24add432a494aa1a5ca0fd05465360
Reviewed-Content-Hash: docs/architecture/tr-registry.yaml d9d6205e12764f2f74f69687306b9f5eb0e07f8d
Reviewed-Content-Hash: docs/architecture/architecture.md 6f9139524e29469f1d6b91fd4c2ea162f209841d
Reviewed-Content-Hash: docs/engine-reference/godot/VERSION.md 092efd0c74fbf6f2fec23efae5377ac758f098e6
Reviewed-Content-Hash: docs/engine-reference/godot/breaking-changes.md c01fad937ab444eeb872a94549355eeb4f4ee216
Reviewed-Content-Hash: docs/engine-reference/godot/current-best-practices.md f8813a42751708fc57825b3c48db1af3c215ec8f
Reviewed-Content-Hash: docs/engine-reference/godot/deprecated-apis.md 6a1353983e1db0d7bc0cc41a568b039495b5413c
Reviewed-Content-Hash: docs/engine-reference/godot/modules/animation.md ee51f50a46f8c63b771f62fe438947d4d84c59e3
Reviewed-Content-Hash: docs/engine-reference/godot/modules/audio.md c72af247505908a04f84a1dd3e765939efe700bd
Reviewed-Content-Hash: docs/engine-reference/godot/modules/input.md 3406b1b813858898696e510ea0accfcc7df98af8
Reviewed-Content-Hash: docs/engine-reference/godot/modules/navigation.md 7ae18ffbd2c3230cb19d610373225bfba187a472
Reviewed-Content-Hash: docs/engine-reference/godot/modules/networking.md 6606880462a2241014f77feb9610c5611e659ec6
Reviewed-Content-Hash: docs/engine-reference/godot/modules/physics.md 3b6ac8947f3f3e8c9ac9e6e0ff6cac06fdb8d805
Reviewed-Content-Hash: docs/engine-reference/godot/modules/rendering.md 019327be68d813ed55d58b7c07ebf098cb1dd0f7
Reviewed-Content-Hash: docs/engine-reference/godot/modules/ui.md 30ad166ab8c4e92c15aa37ed3464483b92b7845b
Reviewed-Content-Hash: project.yaml a9436356862032a1b20f065a18d93a9fb962d509
Reviewed-Content-Hash: .claude/docs/technical-preferences.md b841105e2665ebf4670073f6d5db06c966c76a0a
Reviewed-Content-Hash: docs/consistency-failures.md 002c332450fc09c013c88658908bb40308b4a212
Reviewed-Content-Hash: .claude/skills/architecture-review/SKILL.md 8c1dd9d6f27f396e3b769b939de27d780d7c486a
Reviewed-Content-Hash: .claude/skills/architecture-review/references/1-load.md 9a65759ebdbb2cb1f9744775bfed18cb25e76347
Reviewed-Content-Hash: .claude/skills/architecture-review/references/2-extract-requirements.md d08ea0b0e9ab9760b0d8bfe0cd9115f0bc40f8e2
Reviewed-Content-Hash: .claude/skills/architecture-review/references/3-traceability.md bb7b6b65c5e5e5b8869fa692413aa831615dede7
Reviewed-Content-Hash: .claude/skills/architecture-review/references/4-conflicts.md 0d30f8173b23248a32523a365b606dd1ce9642ab
Reviewed-Content-Hash: .claude/skills/architecture-review/references/5-engine.md 9a0de3ccca214e473e9433450462e0c6e57f9de2
Reviewed-Content-Hash: .claude/skills/architecture-review/references/6-document-coverage.md dcce78482ec2ce60048989b6f9d1f797dd0a9a0e
Reviewed-Content-Hash: .claude/skills/architecture-review/references/7-report.md a43e17378df952791974dab5f10d7a98c16156fe
Reviewed-Content-Hash: .claude/skills/architecture-review/references/8-write.md bf6d8946fc7b9e19eda7f65503a5c8f593a0d2b1
Reviewed-Content-Hash: .claude/skills/architecture-review/references/9-handoff.md ade419da14b200ae3bc8d00ed3f2c04707a6275b
Reviewed-Content-Hash: .claude/skills/architecture-review/references/lens-engine.md d7770f2737d185cf51a338aaf550fa01b773fb07

---

### Scope

- Fresh scoped review after ADR-0006, 0007 and 0008 were written and Accepted (2026-12-15/16). The latest prior report (`architecture-review-2026-12-15.md`) is a scoped review of ADR-0002 to 0005, so it does not cover this run. Freshness check against its receipt: ADR-0001 to 0005 CHANGED, ADR-0006 to 0008 NEW, seven GDDs and `architecture.md` CHANGED (the wording sync of these three ADRs' changesets); engine reference, `project.yaml`, `tr-registry.yaml` and this skill UNCHANGED.
- Requirement source: the 31 baseline rows `architecture.md` (Appendix) routes to ADR-0006, 0007 or 0008. Three were already registered (TR-player-controller-002, TR-interaction-001, TR-interaction-003, routed to ADR-0003 until the 2026-12-15 follow-up); 28 are registered by this review.
- All three ADRs are **Accepted**, so ✅ is the full grade here.

### Traceability Summary
Total requirements: 31
✅ Covered by an Accepted ADR: 25
⚠️ Partial: 6
❌ Gaps: 0

| ADR | Routed | ✅ | ⚠️ | ❌ |
|---|---|---|---|---|
| ADR-0006 | 7 | 6 | 1 | 0 |
| ADR-0007 | 12 | 9 | 3 | 0 |
| ADR-0008 | 12 | 10 | 2 | 0 |

| TR-ID | Requirement (current GDD wording) | ADR | Status |
|---|---|---|---|
| TR-player-controller-001 | Walking and paddling from `move`/`look`, bank slide, no fall or stuck state; smooth camera above 60 Hz (AC-36) | 0006 points 1–4 | ✅ |
| TR-player-controller-002 | `aim_ray` for every other system | 0006 point 6 (`aim_origin`, `aim_direction`) | ✅ (⚠️ under ADR-0003 in the 2026-12-15 report) |
| TR-player-controller-003 | Published states | 0006 `state()`; ADR-0003 `player_state_changed` | ✅ |
| TR-player-controller-005 | `apply_push`; soft capsize | 0006 point 6 (host only; remote pushes ADR-0015) | ✅ |
| TR-player-controller-007 | ≤ 0.2 ms per physics step, four controllers, min-spec (AC-34) | 0006 Performance Implications; measured in the first story | ✅ |
| TR-interaction-001 | One focused object along `aim_ray`; glyph, verb, name; tint | 0006 point 8 | ⚠️ the cast is decided; the prompt waits for ADR-0011; the kayak target has no route (N1) |
| TR-interaction-003 | ≤ 0.1 ms per physics step (AC-24) | 0006 point 8, Performance Implications | ✅ |
| TR-day-night-sleep-005 | Overnight handover: context first, steps 1–4, wake-up save, step 5 | 0007 points 7, 9 | ✅ |
| TR-day-night-sleep-008 | ≤ 0.05 ms per frame (AC-20); overnight ≤ 3.3 s, black hold ≤ 1.5 s (AC-22) | (0007) | ⚠️ ADR-0007 fixes the fade (`cover_fade_s`) and the watchdog; no ADR states either budget |
| TR-scene-flow-loading-001 | One per-player contract; Cover, Hold, Reveal; `release()` | 0007 points 6–7 | ✅ |
| TR-scene-flow-loading-002 | The kinds | 0007 point 6 | ✅ |
| TR-scene-flow-loading-003 | Placement only in Hold, owner's last act | 0007 point 6, guidelines | ✅ (see C1) |
| TR-scene-flow-loading-004 | Context before input is read; game time stops in solo | 0007 point 7 | ✅ |
| TR-scene-flow-loading-005 | Skip by holding `interact` | 0007 point 8 (specified; built at the Vertical Slice) | ✅ |
| TR-scene-flow-loading-007 | Every cover above HUD and phone | 0007 point 8 (`CanvasLayer` 100, CRT 110) | ✅ |
| TR-scene-flow-loading-008 | `load_started`, `load_finished`, `transition_finished` | 0007 point 7; load events with the load kinds (ADR-0013) | ✅ |
| TR-player-controller-004 | `place` is the only placement; `lie_down`, `get_up` | 0006 points 6–7, 0007 point 6 | ⚠️ the `placeholder_fade_s` fade of `lie_down`, `get_up` and the stuck placement has no home (C1) |
| TR-player-controller-006 | One wake point per slot | 0007 point 2 (`wake_point`) | ✅ |
| TR-deliveries-drop-box-004 | ≤ 250 ms of the overnight (AC-20) | (0007) | ⚠️ not stated by any ADR |
| TR-day-night-sleep-009 | `day_number`, `time_of_day` saved, clamped on load | 0008 points 2, 8 | ✅ |
| TR-save-load-001 | Section registry | 0008 points 2–3 | ✅ |
| TR-save-load-005 | Guest records, absent frozen, catch up once | 0008 points 4, 5, 7 | ⚠️ catch-up decided; co-op half is ADR-0015's (expected) |
| TR-save-load-008 | Player record within 20 KB, per-section split | 0008 point 6 | ✅ |
| TR-save-load-009 | Load: upgrades in order, unknown kept, missing created | 0008 point 7 | ✅ |
| TR-inventory-storage-003 | Spoilage, blackout loss, catch-up step | 0008 points 7–8; overnight slot ADR-0003 | ✅ |
| TR-inventory-storage-005 | Player section within 8 KB | 0008 points 6, 8 | ✅ |
| TR-fishing-log-unc-004 | ≤ 0.5 ms per landing; section within 10 KB, compact | 0008 points 3, 6 | ⚠️ size covered; the per-landing time is in no ADR |
| TR-fishing-log-unc-005 | Session-only at MVP | 0008 (D1) | ✅ |
| TR-chill-meter-smoking-005 | Saves nothing; resets on `day_started` | 0008 point 8 | ✅ |
| TR-hunger-munchies-drunk-004 | Overnight charge, top-up, catch-up step, plain section | 0008 points 3, 7, 8 | ✅ |
| TR-deliveries-drop-box-005 | World section within 100 KB, owner fixes overrun | 0008 point 6 | ✅ |

Rows outside this scope that these ADRs touch (status unchanged):
- TR-shade-sweet-spots-001 (⚠️, ADR-0003): ADR-0007 now supplies its inputs (`AreaRoot.casters`, `pond_north_deg`, read on `area_ready`); the pure-function contract is still unstated.
- TR-inventory-storage-004 (⚠️, ADR-0004): ADR-0006's `set_kayak` answers the kayak part of who supplies the loadout.

New TR-IDs registered: 28 (the baseline IDs kept). Five take the current GDD wording rather than the baseline's: TR-day-night-sleep-008 (overnight 3.3 s, was 4.25 s), TR-save-load-008 (per-section split), TR-inventory-storage-005 (8 KB budget), TR-fishing-log-unc-004 (10 KB compact), TR-deliveries-drop-box-005 (100 KB budget, was "unbounded").

### Coverage Gaps (no ADR answers them)

None. The three budget partials (TR-day-night-sleep-008's 0.05 ms and 3.3 s, TR-deliveries-drop-box-004, TR-fishing-log-unc-004's 0.5 ms) have no architectural content beyond a number: move them to "Can defer to implementation" in `architecture.md` as first-story acceptance criteria, as the 2026-12-15 follow-up did for the shade, casting and strains budgets.

### Cross-ADR Conflicts

No 🔴 conflict between ADRs. One conflict with an Approved GDD and six integration gaps.

**C1 — ADR-0007 vs player-controller.md (rule 22, the wedged edge case, `placeholder_fade_s`); ADR-0006 silent**
Type: Integration / Pattern
- player-controller.md keeps its own `placeholder_fade_s` fade for `lie_down`, `get_up` and the stuck placement, and the stuck placement calls `place` with no transition.
- ADR-0007 says Player Controller's stand-in fades retire at MVP ("every move uses one contract"), its guidelines say an owner "must never place outside Hold", and `architecture.md` API Boundaries guarantees "`place` happens only in a transition's Hold". No ADR says where Player Controller's own fade is drawn (a `CanvasLayer` below the cover, under or over the HUD?).
- Impact: the first Player Controller story either breaks an ADR-0007 guideline or cannot build rule 22 and the stuck placement.
- Resolution options: (a) recommended: a non-load Scene Flow kind (for example `&"reset"`) that Player Controller requests directly for the stuck placement, `lie_down` and `get_up`; `placeholder_fade_s` retires (wording in player-controller.md rule 22, Edge Cases, Tuning, AC-40). (b) Keep the fade: ADR-0007 names Player Controller's own fade as the one exception to "place only in Hold", and ADR-0011 gives it a layer below 100.

| # | ADRs | Issue | Suggested fix |
|---|---|---|---|
| N1 | 0006 ↔ 0007 | ADR-0006 point 5 makes the berthed kayak a "Get in" interactable and point 8 says use colliders are `StaticBody3D`s. ADR-0007 point 5 defines an interactable as `Interactable extends StaticBody3D`, registered by the area's `bind`. The kayak is a `CharacterBody3D` under `Players`, which no area node may reference. Interaction has no route from a cast hit on a kayak body to its owner | ADR-0007 point 5: a hit whose RID is in `PlayerController.body_rids(slot)` and is that slot's berthed kayak is the kayak target, answered by the Player Controller handlers Interaction registers in its own `setup` |
| N2 | 0006 ↔ 0007 | `PlayerController.setup()` (ADR-0006 Key Interfaces) takes no `SceneFlow`, but Player Controller needs `current_area()` (water height, berths, launch and disembark points, lie and bedside points) and calls `transition` directly for the push-off and climb-out (ADR-0007 point 9) | Add `scene_flow: SceneFlow` to the signature; area facts are read on `area_ready` |
| N3 | 0007 ↔ 0008 | ADR-0007 point 4 and `architecture.md` §6 step 9 say "then saves are registered" after the area is bound. ADR-0008 registers sections in each module's `setup` (Scene Flow's `area` at step 8) and calls `close_registration()` after the bind | Reword both to "then `close_registration()`" |
| N4 | 0007 ↔ 0008 | ADR-0008 gives Scene Flow an `area` world section (256 B) and says ADR-0007 registers it; ADR-0007 never mentions it (what it holds, its `new_game`, what `from_plain` does when the area is loaded before `restore`) | One line in ADR-0007 point 4. ADR-0012 input: Repack must read the saved area before it loads |
| N5 | 0007 ↔ 0002/0005 | ADR-0007 calls Scene Flow's real-time tick "the one documented exception" to the game-time rule and says "nothing else may use that exception". Settings & Input's display-confirmation countdown runs on real time (settings-input.md rule 8; ADR-0005 point 9), and ADR-0002 Decision 6 already lets menus, HUD and fades run while game time is stopped | Narrow the guideline to game-time modules |
| N6 | 0006/0007/0008 | Nobody is named to place slot 0 at boot. ADR-0007 point 4 says `new_game()` or `restore()` "places every player", but `SaveRegistry.new_game()` calls only section Callables and Player Controller registers no section (ADR-0008 point 8) | Name the caller (for example `Main` calls `place(0, current_area().wake_point(0))` after `new_game()`, before `reveal_boot()`) and whether `woke_in_bed` is raised |

Known conflict-prone areas (`docs/consistency-failures.md`): none matching these ADRs' domains beyond the C3-06/C3-07 budget items, which ADR-0008 closes.

### ADR Dependency Order

`adr-dep-graph.sh`: 0001 → 0002 → 0003 → 0004 → 0005 → 0006 → 0007 → 0008. No cycles, no `NO_DEPS_SECTION`, no `UNFILLED_DEPS`. Every edge points at an Accepted ADR.

### GDD Revision Flags

None — all GDD assumptions consistent with verified engine behaviour. ADR-0006's engine findings (no step climbing on `CharacterBody3D`; floating `move_and_slide` keeps `velocity`) were already synced into player-controller.md rule 9 and its edge case.

Stale GDD wording left by the ADR-0007 changeset (not a revision flag; wording only):
- deliveries-drop-box.md line 274 and AC-20: "the overnight's 4.25 s budget" is now 3.3 s (day-night-sleep.md AC-22).
- In-scope performance ACs still named for the Steam Deck after the 2026-12-14 platform decision: day-night-sleep.md AC-20, fishing-log-unc.md AC-25. (Out of scope, same pattern: casting-tangle AC-30, chill-meter-smoking AC-31, shade-sweet-spots AC-14, strains-unlock-chain AC-18.)

### Engine Compatibility Issues

All three ADRs carry an Engine Compatibility section and pin 4.7.2. No deprecated API: ADR-0007 uses `Time.get_ticks_msec` (not `OS.get_ticks_msec`) and `find_world_3d` / `get_world_3d` (not `get_world()`). ADR-0006's post-cutoff claims (Jolt default since 4.6, 3D physics interpolation moved to `SceneTree` in 4.5) match `modules/physics.md`.
- E1 (ADR-0008, LOW): `upgrades: Dictionary[int, Callable]` uses typed dictionaries (4.4), which the local reference does not cover; the ADR lists no post-cutoff API. List it, or confirm in the first SaveRegistry story.
- E2 (ADR-0006, LOW): the reference says nothing about Jolt with `CylinderShape3D`, and the probe record does not say which shape the kayak test used. Add the cylinder to Verification item 1.

### Engine Specialist Findings

Applied from `references/lens-engine.md` (Godot):
- Right node types: `CharacterBody3D` for kinematic bodies, no `RigidBody3D` moved by position; one direct-space sphere cast instead of `RayCast3D`/`ShapeCast3D` nodes; `SaveRegistry` and `TransitionRequest` are `RefCounted`, not `Node` (ADR-0006, 0007, 0008).
- No autoload, no `change_scene_*`, no lookup by name or group: areas expose typed exports and areas are named by `uid://` paths that survive a rename (ADR-0007).
- Physics work stays in `physics_tick`; look and camera in `tick` (ADR-0006). Correct split.
- Moving interactables: `Interactable extends StaticBody3D` suits fixed objects; anything that must move (the kayak, N1) is not one, which is the gap N1 names.
- Section data is JSON-safe plain values, not `Resource`s, so loading a save runs no script (ADR-0008).

### Architecture Document Coverage

Scoped run: only the passages these ADRs touch were checked; no system-wide missing or orphaned architecture was looked for.
- §4 The overnight handover: "at most 4.25 s" is now 3.3 s; and the diagram puts the context change after Cover, while ADR-0007 sets it on acceptance (before Cover).
- §6 step 9 and step 13: "before saves are registered" (N3).
- API Boundaries guarantee "`place` happens only in a transition's Hold" (C1).
- Appendix row TR-day-night-sleep-008: 4.25 s (the registry now holds 3.3 s); the header's counts ("73 registered, 56 provisional") are now 101 baseline rows registered, 28 provisional.
- Traceability coverage paragraph: add ADR-0006 to 0008 (31 routed: 25 covered, 6 partial).

---

### Verdict: CONCERNS

All three ADRs are Accepted, every routed requirement has an ADR, and there is no blocking cross-ADR conflict. The verdict stays CONCERNS for 6 partial rows, C1 (Player Controller's own fade against ADR-0007) and the integration gaps N1–N6. Settle C1, N1, N2 and N6 before the first Player Controller, Interaction and Scene Flow stories. The verdict is advisory.

### Blocking Issues

None (CONCERNS, not FAIL).

### Required ADRs

No new ADR for this scope. Before `/create-control-manifest` and `/create-epics`:
1. C1: choose (a) or (b); then the wording in player-controller.md or ADR-0007.
2. ADR-0006/0007 amendments: N1 (kayak target), N2 (`scene_flow` in `setup`), N5 (real-time rule), N6 (boot placement), E2 (cylinder).
3. ADR-0007/0008 and `architecture.md`: N3 (registration wording), N4 (`area` section), E1 (typed dictionary).
4. `architecture.md`: the three budget partials to "Can defer to implementation", §4 overnight budget, Appendix counts and TR-day-night-sleep-008; deliveries-drop-box.md and the Deck-named ACs (wording).
Next ADRs, when their systems come up: ADR-0009 to 0015 (architecture.md Required ADRs rows 8–14).

### Pre-gate checklist (for /gate-check pre-production)

- ❌ `tests/unit/`, ❌ `tests/integration/`, ❌ `.github/workflows/tests.yml`: run `/test-setup`
- ❌ `design/accessibility-requirements.md`, ❌ `design/ux/interaction-patterns.md`: run `/ux-design`

### Addressed after the review (2026-12-16, owner approved the changeset)

Wording and additions only; ADR-0006, 0007 and 0008 stay Accepted, each with an amendment note under Decision Makers. The receipt above predates these edits, so the next run will read these files as CHANGED.
- **C1 (option b, owner choice):** Player Controller keeps its own `placeholder_fade_s` fade for `lie_down`, `get_up` and the stuck placement, as Scene Flow rule 4 and player-controller.md already say. ADR-0006 point 10 builds it (`UILayers.PLAYER_FADE`, below the cover and above the HUD and phone; on the slot's `game_dt`; cancelled by a transition owner's `place`). ADR-0007's Consequences and guidelines name it and `Main`'s boot placement as the only placements outside a Hold; `architecture.md`'s `place` guarantee says the same. No GDD design change.
- **N1:** ADR-0006 points 5 and 8, ADR-0007 point 5: a berthed kayak is recognised by the new `PlayerController.kayak_slot(collider_id)` and answered by Player Controller's handlers.
- **N2:** `PlayerController.setup()` takes `scene: SceneFlow`; ADR-0006 point 7 says what it calls and reads.
- **N3:** ADR-0007 point 4, Ordering Note and diagram, `architecture.md` §6 steps 9 and 13: `close_registration()` after the area is bound.
- **N4:** ADR-0007 point 4 defines the `area` section (`{"area_id"}`; MVP keeps the loaded area; Repack reads the saved area first, an ADR-0012/0013 input).
- **N5:** ADR-0007 point 7 and its guideline restrict the real-time rule to game-time modules; UI timers stay on real time under ADR-0002 Decision 6.
- **N6:** ADR-0007 point 4: `Main` places slot 0 at `wake_point(0)` after `new_game()`, raising no `woke_in_bed`.
- **E1:** ADR-0008 lists typed `Dictionary[K, V]` and adds it to the first SaveRegistry story's checks. **E2:** ADR-0006 Verification item 1 adds the Jolt `CylinderShape3D`.
- **Budget partials:** TR-day-night-sleep-008, TR-deliveries-drop-box-004 and the 0.5 ms of TR-fishing-log-unc-004 are first-story criteria (`architecture.md` Can defer to implementation; Appendix rows re-routed).
- **N7 wording:** `architecture.md` §4 (context on acceptance, 3.3 s), Appendix counts and coverage paragraph; deliveries-drop-box.md (3.3 s, two places); day-night-sleep.md AC-20 and fishing-log-unc.md AC-25 (min-spec); player-controller.md AC-20 and the States paragraph. All GDDs stay Approved.
- `docs/registry/architecture.yaml`: `interactable_registration` and `ui_layer_order` revised (old values kept as comments); `registry.sh validate` exit 0.
- Not changed: save-load.md line 198 still says "now 4.25 s" inside a dated 2026-11-17 change-log entry, which records history. Out-of-scope Deck-named ACs (casting AC-30, chill AC-31, shade AC-14, strains AC-18) are left for a `/consistency-check`.

With these in, the six partial rows stand as: TR-interaction-001 (prompt waits for ADR-0011), TR-save-load-005 (co-op half, ADR-0015), TR-player-controller-004 now ✅ (C1 settled), and the three budget rows moved to first stories.
