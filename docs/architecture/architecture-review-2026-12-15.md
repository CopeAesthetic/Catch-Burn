## Architecture Review Report
Date: 2026-12-15 (re-run; run 1 of the same day is `architecture-review-2026-12-15-run1.md`)
Mode: scoped — ADR-0002 to ADR-0005 (traceability, cross-ADR conflicts, engine, document coverage)
Workflow: standard
Engine: Godot 4.7.2 (GDScript, Forward+, Jolt)
GDDs Reviewed: 0 re-extracted (no GDD changed since run 1; requirements from the architecture.md baseline and tr-registry.yaml; settings-input.md and inventory-storage.md read for N1, N3 and TR-settings-input-010)
ADRs Reviewed: 4 (ADR-0002, 0003, 0004, 0005; ADR-0001 read for status and the dependency order only)

Reviewed-Content-Hash: docs/architecture/adr-0001-rendering-pipeline.md 45de914c23337033edc777ffeba846205f043736
Reviewed-Content-Hash: docs/architecture/adr-0002-game-composition-session-and-game-time.md 266287f653bf59a663dc7ce25b5c1ca00981d70e
Reviewed-Content-Hash: docs/architecture/adr-0003-event-hub-and-interface-contracts.md 65b0f26f06c9be47d81ff6a497c1fcbe4b25cd40
Reviewed-Content-Hash: docs/architecture/adr-0004-content-data-format.md 194339a8e3da397e763ed2a94f5061d522985071
Reviewed-Content-Hash: docs/architecture/adr-0005-input-actions-contexts-and-settings-file.md 39e656a068ca24312e2512de038af46221c33a24
Reviewed-Content-Hash: design/gdd/audio.md 77ddfe3a9e4e586469e2ff32d75f6e9d6f8c8098
Reviewed-Content-Hash: design/gdd/bite-timing.md f499c9aa15201ca03ff3d96bb119715ce35d3976
Reviewed-Content-Hash: design/gdd/casting-tangle.md 6b03b291355469d7e4ccf869f211d2c58f0a1c92
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md c2c1c4d875edb7f03a8743e10b8b20d9e1a102ef
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 30d635f2747ac0df9765e519c3f0c2b1dc00f72c
Reviewed-Content-Hash: design/gdd/deliveries-drop-box.md 2b45fc83afec66f8ac1a60b512710eba0901411d
Reviewed-Content-Hash: design/gdd/economy.md 620539341328f06922af5dbe34ae3a2026190c35
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 5f12a4bac2676c4cdb3d19bb8b75f172f141d239
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 616f3b357607f3ea65662317790c3d7bbb000e8d
Reviewed-Content-Hash: design/gdd/game-concept.md c2414760c0fc3e1571dd87e24b62dd6d49ab93ea
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-11-17.md d1192ce59076874af13d5f0964980e877f570f6b
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-11-30.md ff1a2258481e8d63d998249e3a6957e0672e7913
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-12-01.md ba10142f00ebc10aa66be06ada16e36ff2255b64
Reviewed-Content-Hash: design/gdd/gear-item-database.md acb3cf4f36edb607264e83e57c14a97d2e123def
Reviewed-Content-Hash: design/gdd/hud-catch-banner.md 6b17c73c0d7282f17ae8bb5ba0d38ba4fcb21843
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md a9cf4c9e9e5f108fe78098f91be2ff0b5e8a8764
Reviewed-Content-Hash: design/gdd/interaction.md 84033701d7e165d77280d8b5e44f737ae71ab1ed
Reviewed-Content-Hash: design/gdd/inventory-storage.md c50fa25f38bc807320a6f6be0863e24049bc7c97
Reviewed-Content-Hash: design/gdd/main-menu-intro.md 9660950549348c9a46fdfab878a640ef80fd0945
Reviewed-Content-Hash: design/gdd/player-controller.md 40399d14a22d10ecacb9dcf1a3704ae40a137dcc
Reviewed-Content-Hash: design/gdd/reel-in-needle.md 5c0316bca78f7ac33e4ace35b224d1d7a0b76a45
Reviewed-Content-Hash: design/gdd/retro-rendering.md c5963e5c8543b45c1d311ebf607d9841762cdb32
Reviewed-Content-Hash: design/gdd/save-load.md 20d980ae8ff37240fd96f31bdf867af348684722
Reviewed-Content-Hash: design/gdd/scene-flow-loading.md 83b87ca561a2425c5b67704f9ffcaf05bd5ea9de
Reviewed-Content-Hash: design/gdd/settings-input.md e16b7bf9704447233ede40e3184c23eb0a17685a
Reviewed-Content-Hash: design/gdd/shade-sweet-spots.md a8d2cff17b5fbc191f407b138360d239b7d79642
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md ddee1f07e773ff0dc13ef084b9fbe426b9d87cc6
Reviewed-Content-Hash: design/gdd/systems-index.md 3283bbd0ae24add432a494aa1a5ca0fd05465360
Reviewed-Content-Hash: docs/architecture/tr-registry.yaml 94d7cf44e9591b581103a3508b0dd574a2877a44
Reviewed-Content-Hash: docs/architecture/architecture.md 3301ac6b7f2650f870c0326f2bb7bc6f6a1ef814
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

- Re-run of the morning's scoped review (kept as `architecture-review-2026-12-15-run1.md`). Freshness check against its receipt: ADR-0001 to ADR-0005 CHANGED; every GDD, `tr-registry.yaml`, `architecture.md`, the engine reference, `project.yaml` and this skill UNCHANGED. So the requirement baseline is the same; this run checks the ADR edits, re-grades the coverage they touch and looks for conflicts the edits introduced.
- ADR edits since run 1: `git diff HEAD` on the five ADRs (run 1's receipt hashes are the committed versions).
- Requirement source: as run 1, the 73 baseline rows routed to ADR-0002 to ADR-0005, plus one new row (TR-settings-input-010, below). GDDs not re-extracted.
- ADR-0001 is now **Accepted** (its acceptance conditions 1a, 3 and 4 are on disk in `production/qa/evidence/adr-0001-acceptance-2026-12-15/`). It is outside this scope; it matters here only for the dependency order.

### Traceability Summary
Total requirements: 74 (73 routed to ADR-0002 to ADR-0005, plus TR-settings-input-010)
🟡 Covered by a Proposed ADR: 55 (run 1: 52)
⚠️ Partial: 14 (run 1: 16)
❌ Gaps: 5 (unchanged)
✅ Covered by an Accepted ADR: 0 (ADR-0002 to ADR-0005 are all still Proposed)

| ADR | Routed | 🟡 | ⚠️ | ❌ |
|---|---|---|---|---|
| ADR-0002 | 16 | 13 | 3 | 0 |
| ADR-0003 | 35 | 22 | 8 | 5 |
| ADR-0004 | 11 | 8 | 3 | 0 |
| ADR-0005 | 12 | 12 | 0 | 0 |

Changes since run 1:
- TR-settings-input-009 ⚠️ → 🟡: ADR-0005 Performance Implications now states the ≤ 0.1 ms budget (AC-41) and when it is measured.
- TR-casting-tangle-004 ⚠️ → 🟡: ADR-0005's requirement table now routes the tangle mash to point 3's per-frame `pressed` edges (one edge per `_process` frame, so a mash cannot outrun the frame rate) and the assist modes to `value()`.
- **New: TR-settings-input-010** — "Graphics settings apply at run time; a display mode or window size change reverts after 10 s unless confirmed and is never written unconfirmed (rule 8)" → ADR-0005 point 9 and verification item 6. 🟡. ADR-0005 already noted "no baseline TR yet"; this registers it.

#### ⚠️ Partial coverage (14, unchanged from run 1)

TR-day-night-sleep-007, TR-reel-in-needle-001, TR-chill-meter-smoking-006 (ADR-0002); TR-player-controller-002, TR-shade-sweet-spots-001, TR-shade-sweet-spots-002, TR-inventory-storage-002, TR-fishing-log-unc-003, TR-casting-tangle-002, TR-bite-timing-004, TR-bite-timing-005 (ADR-0003); TR-fish-database-spawn-tables-005, TR-inventory-storage-004, TR-economy-002 (ADR-0004). What each leaves open is in run 1's table; no ADR edit touched them.

### Coverage Gaps (no ADR answers them)

Unchanged from run 1, and `architecture.md` still routes all five to ADR-0003:
  ❌ TR-interaction-001 — one focused object along `aim_ray`; glyph, verb, name; tint through `RetroTint`. Suggested: the player/interaction ADR (with ADR-0006). Physics / Rendering, Engine Risk MEDIUM
  ❌ TR-interaction-003 — ≤ 0.1 ms per physics step (AC-24). Performance, LOW
  ❌ TR-shade-sweet-spots-005 — ≤ 0.2 ms, 128 casters, 100 tests a frame (AC-14). Performance, LOW
  ❌ TR-casting-tangle-005 — ≤ 0.05 ms with four lines (AC-30). Performance, LOW
  ❌ TR-strains-unlock-chain-003 — `catalogue` < 1 ms, `tier_for` < 0.01 ms (AC-18). Performance, LOW

### Cross-ADR Conflicts

**Run 1's four 🔴 conflicts are resolved.** Each fix was checked against the current text:
- ✅ C1 (0002 vs 0003, dependency direction): ADR-0002 Decision 5, diagram step 5 and Key Interfaces (`rng_section()`, `restore_rng()`): `Main` registers the section; Session never calls SaveRegistry.
- ✅ C2 (0002 vs 0003, authority): ADR-0003 Decision 2 and 10 and a new guideline: shared-state changes go through `Session.request`; `add_cash` and `order_strain` only inside host-side handlers; the payout collect is a command.
- ✅ C3 (0004 vs 0005, integration): ADR-0004 Scope paragraph (`res://data/` only), `DataReader.exists`, `CLAMP` policy, the scan allows the settings-file writer; ADR-0005 point 9 handles unparsable and unknown-`format` files as defaults plus notice.
- ✅ C4 (0003 vs 0005, signals): all three Settings & Input signals in ADR-0003's table, machine-local, never replicated; ADR-0005 announces through the hub; `docs/registry/architecture.yaml` matches.

**No new 🔴 conflict.** The edits introduced two minor integration gaps:

| # | ADRs | Issue | Suggested fix |
|---|---|---|---|
| N1 | 0004 ↔ 0005 | `KnobSchema` declares only `float_knob` and `int_knob`, but the settings file ADR-0005 point 9 checks with a `CLAMP` schema also holds on/off values (VSync, Vertex wobble, Mute on focus loss) and choices (Display mode, Frame cap, Cast charge Hold/Toggle). The schema cannot declare them, so "a mistyped one takes its start value" has nothing to check against | Add `bool_knob(name)` and `enum_knob(name, values)` to `KnobSchema` (under `CLAMP`, an unknown choice takes the start value), or have ADR-0005 state that its own code checks non-numeric settings |
| N2 | 0003 ↔ 0005 | `setting_changed` is the only way owners learn a value. At Settings & Input's setup (step 4) an event reaches only modules built earlier (ADR-0003 Decision 5), and every owner (Audio, Retro Frame, Player Controller, HUD) is built later, so the loaded values reach none of them. ADR-0005 says owners re-read on `setting_changed`, "never by polling", and does not say they read once at their own setup | One sentence in ADR-0005 point 9 and a guideline: each owner reads `value(setting)` in its `setup()`, then on `setting_changed` |

Note (not a conflict, Alpha): ADR-0003 classes `take_mg` as a per-player command that stays a direct call. Inventory & Storage Open Question 12 (Proposed, for when Multiplayer is designed) has the host apply `take_mg` / `take_food` to every player's containers. If that is adopted, `take_mg` becomes a `GameCommand`, the same change C2 made for `add_cash`. Record it as an ADR-0015 input.

#### Issues still open from run 1

| # | ADR | Status | What is left |
|---|---|---|---|
| I2 | 0005 | Open | Point 3 drops input for a non-live action when the event arrives, but does not say `pressed()` checks the live context when queried. `overnight_started` switches context mid-frame (Day, Night & Sleep ticks at step 6); Casting ticks later the same frame and can still see this frame's `fish` press |
| I3 | 0002 | Open | `Main.shutdown()` tears down in reverse order, but no per-module teardown method is named, and nothing says how Settings & Input saves on a quit request with Settings open (ADR-0005 point 9) before it is torn down |
| I4 | 0005 | Open | Point 5: "consumes the raw event" still has no scope (navigation events only, so text fields and IME keep theirs) |
| I5 | 0005 | Open | Point 5 claims a pulse injected from `_input` reaches the GUI the same frame; verification item 2 still covers only injection from `_process` |
| I6 | 0004 | Open, unverified | A getter-only property with no setter may still accept assignment silently; not in the engine reference. Add a setter that errors and test it in the first content story |
| I7 | 0004/0005 | Partly fixed | `data/input/actions.json` is in the layout; no ADR names the step-3 checker for it (a `SettingsInput.action_schema()` like `knob_schema()`) |
| I8 | 0003 | Open | Decision 8 says a thrown line ends "the wait or catch" with `catch_finished(player, &"line_lost")`; the validation test expects `catch_finished` only for the two lines with a bite. Pick one |
| I9 | 0002 | Partly fixed | ADR-0002's Depends On row still names ADR-0001 right after "None" (so `adr-dep-graph.sh` still records a false 0002 → 0001 edge) and calls ADR-0001 Proposed; its Enables row still omits ADR-0004 and ADR-0005 |
| N4 | 0005 | New, nit | The requirement table cites rule 20 twice: in the "Rules 6–7, 20" row (TR-settings-input-003, which is rules 6–7 only) and in the new rule 20 row (007). Drop "20" from the first |

### ADR Dependency Order

`adr-dep-graph.sh`: 0001 → 0002 → 0003 → 0004 → 0005. No cycles, no missing sections.
- ADR-0001 is Accepted. The 0002 → 0001 edge is still false (I9).
- ⚠️ ADR-0003 depends on ADR-0002, which is still Proposed.
- ⚠️ ADR-0004 depends on ADR-0002 and ADR-0003, both still Proposed.
- ⚠️ ADR-0005 depends on ADR-0002, ADR-0003 and ADR-0004, all still Proposed.
Accept them in that order: `/architecture-decision accept ADR-0002`, then 0003, 0004, 0005.

### GDD Revision Flags

None — all GDD assumptions consistent with verified engine behaviour. No GDD changed since run 1; Inventory & Storage owed edit 1 (line 303) is still open.

### Engine Compatibility Issues

None blocking. All four ADRs pin 4.7.2; no deprecated API; ADR-0005's 4.7 device-id and 4.6 dual-focus claims still match `modules/input.md` and `modules/ui.md`.
- New in the edits: `DataReader.exists` uses `FileAccess.file_exists`, and the settings writer renames a tmp file. Neither is in the local engine reference (unverified, long-standing APIs, LOW). Whether Windows renames over an existing file atomically is already marked NOT SOURCEABLE in ADR-0005.
- Still open: I6 (getter-only properties), unverified.

### Engine Specialist Findings

Applied from `references/lens-engine.md` (Godot) to the edited passages:
- The `CLAMP` policy keeps ranges in code and values in data, as point 5 requires; N1 is the only gap.
- `setting_changed` replaces polling (the "work every frame where events would do" anti-pattern), which is right; N2 is its one missing step.
- No new autoload, `get_node` path or per-frame work was introduced.

### Architecture Document Coverage

`architecture.md` has not changed since run 1, so its four stale passages remain (Data Flow §2 still shows `catch_ended`/`yak_bonus_spent` as emits; Data Flow §1 says input is read in `_physics_process`; the ADR Audit table, Document Status and coverage counts mention only ADR-0001; Required ADRs row 3 says "config resources"). New since run 1:
- ADR-0001 is Accepted, but `architecture.md` still calls it Proposed (line 10, ADR Audit line 335, coverage note line 412) and keeps "Accept ADR-0001" (line 351) and QQ-10 (line 403) open.
- The five ❌ rows are still routed to ADR-0003.

No missing systems or orphaned architecture were looked for beyond these ADRs (scoped run).

### Pre-gate checklist (for /gate-check pre-production)

- ❌ `tests/unit/`, ❌ `tests/integration/`, ❌ `.github/workflows/tests.yml`: run `/test-setup`
- ❌ `design/accessibility-requirements.md`, ❌ `design/ux/interaction-patterns.md`: run `/ux-design`

---

### Verdict: CONCERNS

Run 1's four conflicts are fixed and no new blocking conflict appeared. The verdict stays CONCERNS because all 74 traced requirements still rest on Proposed ADRs, 14 are partial and 5 are gaps. The verdict is advisory.

### Blocking Issues

None (CONCERNS, not FAIL).

### Required ADRs

No new ADR is needed for this scope. Before accepting ADRs 0002–0005:
1. ADR-0005: N1 (or ADR-0004's `KnobSchema`), N2, I2, I4, I5, N4.
2. ADR-0002: I3 and I9 (Depends On row, Enables row).
3. ADR-0003: I8. ADR-0004: I6 and the rest of I7.
4. `architecture.md`: re-route the five ❌ rows, mark ADR-0001 Accepted, refresh the stale passages.
Then accept 0002 → 0003 → 0004 → 0005, and continue with ADR-0006 (kayak physics), 0007 (scene structure), 0008 (save sections).
