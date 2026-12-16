## Architecture Review Report
Date: 2026-12-16
Mode: scoped — ADR-0009 to ADR-0015 (traceability, cross-ADR conflicts, engine, document coverage); plus registration of ADR-0001's nine baseline TR-IDs
Workflow: standard
Engine: Godot 4.7 (installed 4.7.2.stable)
GDDs Reviewed: 0 read in full. Requirement text comes from the TR registry and the architecture.md baseline; each ADR's GDD table was checked against them
ADRs Reviewed: 7 (ADR-0009 to ADR-0015), with the amendment notes they added to ADR-0002, ADR-0003, ADR-0007 and ADR-0012

Reviewed-Content-Hash: docs/architecture/adr-0001-rendering-pipeline.md 13de58b33cdddf5b656022665e69d4f2d3de23e9
Reviewed-Content-Hash: docs/architecture/adr-0002-game-composition-session-and-game-time.md 20a3a6a7ca009dfedf328dd102bf44350e49d89d
Reviewed-Content-Hash: docs/architecture/adr-0003-event-hub-and-interface-contracts.md 171891f2aaaa9c7faab6d7cd4bae27304334f5e5
Reviewed-Content-Hash: docs/architecture/adr-0004-content-data-format.md 8556c975b727eed8d21d1ab7e0f658f1ca9afaa2
Reviewed-Content-Hash: docs/architecture/adr-0005-input-actions-contexts-and-settings-file.md 74741239396d3f1bda6485a92ca7b967e0bed85a
Reviewed-Content-Hash: docs/architecture/adr-0006-kayak-body-and-player-physics.md 77134a2361774139a3326c48f634781c60c2912c
Reviewed-Content-Hash: docs/architecture/adr-0007-scene-structure-and-transitions.md 46a1b72bdeb98f2943f4e54a79e30b1e32532c08
Reviewed-Content-Hash: docs/architecture/adr-0008-save-section-registry-and-state-ownership.md 9b22e2c49254c0010ec1aa519c476cc05299a6cb
Reviewed-Content-Hash: docs/architecture/adr-0009-per-vertex-local-lights.md 0ef18af2c2d766a520cbe590da3a3d5a0374b3c8
Reviewed-Content-Hash: docs/architecture/adr-0010-interior-light-profile-switch.md f75f49619df5bb753b46c2b5aa6218e34f6d96a0
Reviewed-Content-Hash: docs/architecture/adr-0011-hud-and-ui-layer.md 3f3a1653776b1fc0608aa6dd0b54a8afa012a052
Reviewed-Content-Hash: docs/architecture/adr-0012-save-file-format-atomic-write-and-threading.md be803859f862a9ad8e336c9704143968cd6b2975
Reviewed-Content-Hash: docs/architecture/adr-0013-background-loading.md a54b86b5c5d3b7b3db91cb665da0674dbcac6cdb
Reviewed-Content-Hash: docs/architecture/adr-0014-audio-buses-and-cue-routing.md 3ee0ffe14fc8c2885e072f5e1442f8af18673d7c
Reviewed-Content-Hash: docs/architecture/adr-0015-net-transport-and-replication.md 10a7c9f4ec52014eaac524cbfcb8f2c8043399c2
Reviewed-Content-Hash: design/gdd/audio.md 9bb4a49983583d236f920dc9bee03c79e9182e68
Reviewed-Content-Hash: design/gdd/bite-timing.md 2f9dcb608b90c2d01b3941a4c57a0532cc06605d
Reviewed-Content-Hash: design/gdd/casting-tangle.md 6b03b291355469d7e4ccf869f211d2c58f0a1c92
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md c2c1c4d875edb7f03a8743e10b8b20d9e1a102ef
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 285d735d74b7e794499ba7ba95fed356706b70a9
Reviewed-Content-Hash: design/gdd/deliveries-drop-box.md a224d7d9a93b0f517947e4c1b9023b4b76e1ed16
Reviewed-Content-Hash: design/gdd/economy.md 620539341328f06922af5dbe34ae3a2026190c35
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 5f12a4bac2676c4cdb3d19bb8b75f172f141d239
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 078e3d303c5d16854a1d1053f6da73e742496ee4
Reviewed-Content-Hash: design/gdd/game-concept.md c2414760c0fc3e1571dd87e24b62dd6d49ab93ea
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-11-17.md d1192ce59076874af13d5f0964980e877f570f6b
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-11-30.md ff1a2258481e8d63d998249e3a6957e0672e7913
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-12-01.md ba10142f00ebc10aa66be06ada16e36ff2255b64
Reviewed-Content-Hash: design/gdd/gear-item-database.md acb3cf4f36edb607264e83e57c14a97d2e123def
Reviewed-Content-Hash: design/gdd/hud-catch-banner.md 6b17c73c0d7282f17ae8bb5ba0d38ba4fcb21843
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md a9cf4c9e9e5f108fe78098f91be2ff0b5e8a8764
Reviewed-Content-Hash: design/gdd/interaction.md 2064aa698337be41de905471110d5a99cb9341a3
Reviewed-Content-Hash: design/gdd/inventory-storage.md 940fcfa8e98285f1159ea44328fa27e5352f4765
Reviewed-Content-Hash: design/gdd/main-menu-intro.md 2ccceb3152743f5a3fde0ae17167661d5374de35
Reviewed-Content-Hash: design/gdd/player-controller.md 0823e7b9657dd67c97f40bfdf5f5b6b9b86c71dd
Reviewed-Content-Hash: design/gdd/reel-in-needle.md 5c0316bca78f7ac33e4ace35b224d1d7a0b76a45
Reviewed-Content-Hash: design/gdd/retro-rendering.md c5963e5c8543b45c1d311ebf607d9841762cdb32
Reviewed-Content-Hash: design/gdd/save-load.md d5fa90a02b241000e05fdc6b36e5fb192fd01674
Reviewed-Content-Hash: design/gdd/scene-flow-loading.md 4f62d2de4dc28388290660abb20c0cbe11fd5659
Reviewed-Content-Hash: design/gdd/settings-input.md e16b7bf9704447233ede40e3184c23eb0a17685a
Reviewed-Content-Hash: design/gdd/shade-sweet-spots.md a8d2cff17b5fbc191f407b138360d239b7d79642
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md ddee1f07e773ff0dc13ef084b9fbe426b9d87cc6
Reviewed-Content-Hash: design/gdd/systems-index.md 3283bbd0ae24add432a494aa1a5ca0fd05465360
Reviewed-Content-Hash: docs/architecture/tr-registry.yaml 31fad8c7640b0c8002ab003c7941bda97323cf21
Reviewed-Content-Hash: docs/architecture/architecture.md b1f2e7f4d35fc6db4de6e10a13c7cc6a160eeebc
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
Reviewed-Content-Hash: docs/consistency-failures.md d51121ace64e816484f81222accdcdd3c0ab0d7c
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

Scoped run: only these seven ADRs and the passages they touch were checked. No system-wide search was made for missing or orphaned architecture. The freshness check found the last report (`architecture-review-2026-12-16.md`, scoped to ADR-0006–0008) does not cover this run, and all seven ADRs are NEW since it.

---

### Traceability Summary
Total requirements: 25 rows routed to ADR-0009–0015 (21 registered IDs, plus 4 that other ADRs share)
✅ Covered: 20
⚠️ Partial: 5
❌ Gaps: 0
🟡 Covered (Proposed): 0 — all seven ADRs are Accepted

| Requirement ID | GDD | Requirement (short) | ADR | Status |
|---|---|---|---|---|
| TR-retro-rendering-009 | retro-rendering.md | Interior profile switched at the zone boundary (rule 13) | 0010 | ✅ |
| TR-retro-rendering-010 | retro-rendering.md | Local lights capped by `max_local_lights`, fallback 4 → 2 | 0009 | ✅ |
| TR-settings-input-004 | settings-input.md | Rebinding screens (the screens half) | 0005, 0011 | ✅ |
| TR-save-load-002 | save-load.md | Envelope: header, sections, player records | 0012 | ✅ |
| TR-save-load-003 | save-load.md | Save moments; quit queue | 0012 | ✅ |
| TR-save-load-004 | save-load.md | Never half-written; backup; checksum; ≤ 2 MB, ≤ 1 s, no frame > 16.67 ms | 0012 | ✅ (budget measured in story 013) |
| TR-save-load-005 | save-load.md | Co-op half: guest records by Steam ID; frozen records | 0008, 0015 | ⚠️ Multiplayer GDD unwritten; session design deferred to it |
| TR-save-load-006 | save-load.md | Guest record cap and eviction (Formula 1) | 0012 | ✅ |
| TR-save-load-007 | save-load.md | Play time, 1 s per-frame cap, not when paused | 0012 | ✅ |
| TR-scene-flow-loading-006 | scene-flow-loading.md | Background load; card ≥ `load_min_s`; `hold_cap_s`; two scenes | 0013 | ✅ (engine risk HIGH, see E2) |
| TR-scene-flow-loading-008 | scene-flow-loading.md | `load_started` / `load_finished` (the load half) | 0007, 0013 | ✅ |
| TR-bite-timing-006 | bite-timing.md | Host authority; guest hook-set timing | 0015 | ⚠️ `hookset_allowance_s` waits on spike item 7 and the Multiplayer GDD |
| TR-player-controller-005 | player-controller.md | Remote pushes (`apply_push` from Multiplayer) | 0006, 0015 | ⚠️ Multiplayer GDD unwritten |
| TR-interaction-001 | interaction.md | The prompt half | 0006, 0011 | ✅ |
| TR-interaction-002 | interaction.md | Round trip for shared objects | 0003, 0015 | ⚠️ Multiplayer GDD unwritten |
| TR-deliveries-drop-box-003 | deliveries-drop-box.md | MVP dock stand-in screen | 0011 | ✅ |
| TR-hud-catch-banner-001 | hud-catch-banner.md | Meters, cash, cues, banners; owns no gameplay value | 0011 | ✅ |
| TR-hud-catch-banner-003 | hud-catch-banner.md | Native UI layer; UI scale; `world_to_window` | 0011 | ✅ |
| TR-hud-catch-banner-004 | hud-catch-banner.md | ≤ 0.5 ms CPU (AC-20) | 0011 | ⚠️ budget is a first-story criterion (same treatment as the 2026-12-16 run) |
| TR-main-menu-intro-001 | main-menu-intro.md | Title at pinned dusk; slot screens | 0011, 0010 | ✅ |
| TR-main-menu-intro-002 | main-menu-intro.md | Start and Repack through Scene Flow; intro as Start's cover | 0013 | ✅ |
| TR-main-menu-intro-003 | main-menu-intro.md | Slot summaries; Damaged and newer-version states | 0012 | ✅ |
| TR-audio-001 | audio.md | Six buses; mute when unfocused | 0014 | ✅ |
| TR-audio-003 | audio.md | Ambience, music, announcer, ducks, muffle | 0014 | ✅ |
| TR-audio-004 | audio.md | Cover audio from Scene Flow's transitions | 0014 | ✅ (contract wording, see C2) |

**Registered this run: ADR-0001's nine baseline IDs** (`architecture.md` Appendix). Their provisional IDs were free in the registry, so they are kept:
TR-retro-rendering-001 to 008 and TR-shade-sweet-spots-003. Coverage is as `architecture.md` records it (✅ ADR-0001; TR-retro-rendering-008's acceptance run owed). This run did not re-assess them.

### Coverage Gaps (no ADR exists)
None.

### Cross-ADR Conflicts

**🔴 C1 — Dependency cycle: ADR-0012 ↔ ADR-0013 ↔ ADR-0015** (`adr-dep-graph.sh`)
Type: Dependency
- `CYCLE: adr-0013 -> adr-0012` and `CYCLE: adr-0012 -> adr-0013 -> adr-0015`. ADR-0014 is `BLOCKED_BY_CYCLE` (it is on no cycle).
- ADR-0012 lists ADR-0013 (Repack's read-then-load order, the Holds) and ADR-0015 (Steam IDs, profile folder) under Depends On. ADR-0013 lists ADR-0012 (Repack's read), and ADR-0015 lists both.
- Impact: there is no valid order for implementing these ADRs. The decisions themselves agree: each describes the same Repack and join flow from its own side. The fault is in the declarations, not in the design.
- Resolution options:
  1. **(Recommended)** Make ADR-0012 the base: move ADR-0013 and ADR-0015 from its Depends On to Related. Its Repack row and its Alpha profile-folder amendment are what those ADRs build on, not prerequisites. The order becomes 0012 → 0013 → 0015 → 0014. This is the same fix the 2026-12-15 run applied to ADR-0002 → ADR-0001.
  2. Make ADR-0013 the base instead: drop ADR-0012 from its Depends On, keep 0012 → 0013, and move 0015 to Related in 0012.
- Sprint 1 impact: none (no Save/Load, Scene Flow load or Audio story is in the sprint). It must be fixed before Save/Load stories 008–014 and Scene Flow story 014.

**🟠 C2 — The amendments exist only as notes; the Key Interfaces were never updated** (ADR-0002, ADR-0003, ADR-0007 vs ADR-0010, ADR-0012, ADR-0013, ADR-0014)
Type: Integration contract
- ADR-0003's header note says the Scene Flow block "gains `transition_phase_changed`" and the registration list "gains `register_quip_player`" (ADR-0014). Its Key Interfaces signal block (lines 141–212) has neither.
- ADR-0002's header note adds `Session.has_stop`, `Main.exit_game` and a new close-request route (Settings forced exit → `SaveLoad.on_quit_requested()` → `exit_game` → `shutdown()`; ADR-0012) and `frame.set_view_origin` in `Main._process` (ADR-0010). Its Key Interfaces still say `shutdown()` runs directly on `NOTIFICATION_WM_CLOSE_REQUEST` (line 108) and list neither `has_stop` nor `exit_game`.
- ADR-0007's note adds `set_target`, `failure_notice`, `target_area`, `load_menu_stage`, `teardown` and `on_area_ready` (ADR-0013). None of them is in its body.
- **Sprint 1 impact (direct):** EH-003's acceptance test compares `get_signal_list()` with ADR-0003's Key Interfaces table, and that table is missing a signal the hub must carry. SC-007 implements the direct close-request path that ADR-0012 replaces at the Vertical Slice. SC-003 builds time stops without `has_stop`.
- Resolution options:
  1. **(Recommended)** Fold each note into its ADR's Key Interfaces. This adds text only and reverses no decision. ADR-0002's close-request line is marked "MVP; from the Vertical Slice through `SaveLoad.on_quit_requested` (ADR-0012)". Do this before EH-003, SC-003 and SC-007 start.
  2. Leave the ADRs as they are and record the decision in the stories: EH-003's table test includes `transition_phase_changed`, SC-003 adds `has_stop`, and SC-007 stays on the MVP path with a note.

**🟡 N1 — ADR-0015's fixed node path vs ADR-0002's ban on `/root` lookups** (Pattern)
- ADR-0015 places `NetSession` at `/root/Main/NetSession` on every peer, because RPCs need matching paths. ADR-0002 bans reaching any module through `/root`. The two agree as long as the path is only where the node sits and nothing looks it up. Add a sentence to ADR-0015 saying modules still receive `NetSession` through `setup`. SC-005's scan already catches any `get_node("/root`.

**Budgets:** within scope, the per-frame CPU these ADRs add is HUD ≤ 0.5 ms, Audio ≤ 0.2 ms, `NetSession` ≤ 0.3 ms (host) and `LocalLights` negligible, plus the save's ≤ 4 ms main-thread snapshot, which runs only at save moments while game time is stopped. No budget conflict was found.
**Build order:** consistent. `NetSession` is built inside step 1 (Alpha), `SaveLoad` at step 5, HUD and then Audio at step 12, and the menu stage after step 12 (VS).

### ADR Dependency Order
From `adr-dep-graph.sh`. ADR-0012, 0013 and 0015 sit on cycles and ADR-0014 waits for them, so none of the four appears in ORDER:
1. ADR-0001 → 0002 → 0003 → 0004 → 0005 → 0006 → 0007 → 0008 (Foundation and Core, all Accepted)
2. ADR-0009 (requires 0001, 0004, 0007) → ADR-0011 (0001–0003, 0005–0007) → ADR-0010 (0001, 0002, 0006, 0007, 0009)
3. After C1 option 1: ADR-0012 → ADR-0013 → ADR-0015 → ADR-0014

Every edge points at an Accepted ADR. No ADR is `NO_DEPS_SECTION` or `UNFILLED_DEPS`.

### GDD Revision Flags
None. None of the GDD assumptions conflicts with verified engine behaviour; all the new engine claims are still unverified (see below).

### Engine Compatibility Issues
Engine: Godot 4.7 (4.7.2 installed)
ADRs with an Engine Compatibility section: 7 / 7
Deprecated API references: none. The scan against `deprecated-apis.md` found only the replacement names (`AccessibilityServer.AccessibilityLiveMode`, `instantiate`, `Time.get_ticks_msec`) or names the ADRs say they avoid (`tap_back_pos`).
Stale version references: none. All seven name 4.7.2.
Post-cutoff API conflicts: none. ADR-0011's 4.6 dual focus and 4.7 `accessibility_live` match `modules/ui.md`.

### Engine Specialist Findings
- **E1 — None of these seven had an engine-specialist check before acceptance.** Each status says "Engine-specialist validation was not run (lean review mode)", and ADR-0009 says that check "is owed before acceptance". This review's look is the only engine pass so far. Between them, the seven ADRs carry 51 NOT SOURCEABLE verification items (6 + 5 + 6 + 9 + 10 + 7 + 8), and each item rests on its ADR's first story. Source: each ADR's Status.
- **E2 — ADR-0013 was accepted without the reference it asked for.** The ADR says to add `modules/core.md` (threaded `ResourceLoader`, `instantiate` cost, `disable_mode` under Jolt) "before acceptance". That file does not exist, and the ADR rests entirely on 10 unverified items. Add `core.md` before Scene Flow story 014 starts, or treat that story as the ADR's acceptance test. Source: `docs/engine-reference/godot/modules/` (no core.md).
- **E3 — ADR-0015 depends on GodotSteam with no reference for it.** This is the known HIGH risk, and the alpha milestone already schedules the transport spike for it. The ENet fallback is sourced (`networking.md`). Source: ADR-0015 Status; `networking.md`.
- **E4 — ADR-0012's `Dictionary.duplicate(true)`.** `deprecated-apis.md` lists `duplicate()` → `duplicate_deep()` (4.5) for nested resources. The snapshot holds only plain values, so this ADR is not affected. Whether 4.5 changed `duplicate(true)` for nested `Dictionary`/`Array` values is unverified: add it to verification item 6. Source: `deprecated-apis.md` line 33.
- **E5 — ADR-0009 depends on several omni lights reaching each vertex under Forward+ `vertex_lighting`.** The prototype proved only one light, and `rendering.md` is silent on the limit. If verification item 1 fails, ADR-0001's per-vertex light choice is reopened along with this ADR, not just ADR-0009. Source: `modules/rendering.md`; ADR-0001 §4.
- **E6 — ADR-0014's `audio_listener_enable_3d` on the world SubViewport** is not in the local reference (unverified). It is already verification item 3. Without it, every positional cue is silent, so check it in the first Audio story before building on it.
- **E7 — No wrong-node-type anti-patterns found.** `LocalLights` and `UiFrame` are components, `SaveJob`/`Services` are `RefCounted`, and players are pooled: one fixed voice pool and one `NetSession` RPC node. This matches `current-best-practices.md`.

### Architecture Document Coverage (scoped)
- **ADR Audit table** (`architecture.md` §ADR Audit) stops at ADR-0008. It has no rows for ADR-0009–0015.
- **§6 Initialisation order** is stale for the Vertical Slice and Alpha. Step 1 doesn't mention `NetSession` (Alpha). Step 13 still has `new_game()` (MVP) or `restore()` (VS) after the area is bound, but ADR-0012 and ADR-0013 move them into Start's and Repack's Holds and load the menu stage at boot.
- **§2 Event path / API Boundaries** don't include `transition_phase_changed` (same issue as C2).
- **Stale wording in all seven ADRs:** each says its TR-IDs are "provisional (not yet in `tr-registry.yaml`)". All 21 are registered. ADR-0012–0015's Decision Makers still say "No owner choice has been taken", above the line recording acceptance. ADR-0009's Status has a garbled sentence ("they were to be taken both of these are recorded").

---

### Verdict: CONCERNS

No coverage gaps, and every routed requirement rests on an Accepted ADR. The verdict is CONCERNS rather than PASS because of:
- one declared dependency cycle (C1), which is a declaration fix, not a design conflict
- amendments that never reached the Key Interfaces (C2), which affects three Sprint 1 stories
- five partial rows: four wait on the unwritten Multiplayer GDD and one is a first-story budget
- 51 unverified engine items, which have never had a specialist pass

Nothing blocks Sprint 1 once C2 is settled.

### Required ADRs
None new. The owed work is amendments:
1. C2: fold the notes into the Key Interfaces of ADR-0002, 0003 and 0007 (before EH-003, SC-003, SC-007)
2. C1: fix Depends On in ADR-0012 (before the Save/Load and Scene Flow load stories)
3. `modules/core.md` engine reference (before Scene Flow story 014) and a GodotSteam reference (the spike)
4. architecture.md: ADR Audit rows 0009–0015, §6 init order, §2 events; the stale "provisional" wording in the seven ADRs

---

### Addressed after the review (2026-12-16)
- **C2 resolved (option 1, owner approved the changeset):** the amendment notes are now in the Key Interfaces, each line tagged with its source ADR. Only text was added; no decision was reversed.
  - **ADR-0002:** `Main._ready` (VS: no `new_game` at boot), `Main._process` (`set_view_origin` after Player Controller's tick; `SaveLoad.tick` on real delta), `Main.shutdown` (MVP direct; VS through the forced exit and `SaveLoad.on_quit_requested`), the new `Main.exit_game` and `Session.has_stop`.
  - **ADR-0003:** `transition_phase_changed` in the Scene Flow block; HUD's `register_quip_player`.
  - **ADR-0007:** `load_menu_stage`, `set_target`, `failure_notice`, `target_area`, `teardown`, `release(…, owner_notice)`, `TransitionRequest.on_area_ready`, the provisional `&"join"` kind, and `AreaRoot`'s `outdoor_lights`, `region_id`, `interior_zones`, `area_profile_id`.
  - Open: ADR-0012 does not say whether `has_stop` counts a stop placed for one player. Its only callers query `&"settings"`, the solo pause, so SC-003 can implement it as "any stop with this reason" and flag it if co-op needs it narrowed.
- Still open: C1 (Depends On cycle), N1, E2 (`modules/core.md`), and the architecture.md and stale-wording items.
- The receipt above predates these edits, so the next run will read ADR-0002, ADR-0003 and ADR-0007 as CHANGED.
