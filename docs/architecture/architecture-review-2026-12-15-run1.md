## Architecture Review Report
Date: 2026-12-15
Mode: scoped — ADR-0002 to ADR-0005 (traceability, cross-ADR conflicts, engine, document coverage)
Workflow: standard
Engine: Godot 4.7.2 (GDScript, Forward+, Jolt)
GDDs Reviewed: 0 re-extracted (requirements taken from the architecture.md baseline; 5 GDDs read for owed edits: audio, inventory-storage, fishing-log-unc, economy, settings-input)
ADRs Reviewed: 4 (ADR-0002, 0003, 0004, 0005; ADR-0001 read for the dependency order only)

Reviewed-Content-Hash: docs/architecture/adr-0001-rendering-pipeline.md 702083abf758362289a6b97e98442d2c7748d2ca
Reviewed-Content-Hash: docs/architecture/adr-0002-game-composition-session-and-game-time.md 111518fc078a2cbaa751218740017577cebf9b1f
Reviewed-Content-Hash: docs/architecture/adr-0003-event-hub-and-interface-contracts.md 386aac9f4a3f5bfd54703b53878fe7f73b9be8a5
Reviewed-Content-Hash: docs/architecture/adr-0004-content-data-format.md 17d5529e9bd7a5375c4b1ae0be42f696601b6007
Reviewed-Content-Hash: docs/architecture/adr-0005-input-actions-contexts-and-settings-file.md 5cd78d4d679c2b4242fd1fbe3a28eaae0be29211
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
Reviewed-Content-Hash: docs/architecture/tr-registry.yaml 3168f6d76f7a9e611a34900b6f4902cbe220200f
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

- First review on file: no earlier `architecture-review-*.md`, so no freshness comparison ran.
- Requirement source: the 129-row baseline in `architecture.md` (Appendix). 73 rows are routed to ADR-0002 to ADR-0005; this review traces those 73 and registers them in `tr-registry.yaml` (this run). The other 56 stay provisional.
- Not a full review: the GDDs were not re-extracted, so a requirement missing from the baseline would not show here. Run a full `/architecture-review` once every Foundation and Core ADR exists.

### Traceability Summary
Total requirements: 73 (routed to ADR-0002 to ADR-0005)
🟡 Covered by a Proposed ADR: 52
⚠️ Partial: 16
❌ Gaps: 5
✅ Covered by an Accepted ADR: 0 (all four ADRs are Proposed)

| ADR | Routed | 🟡 | ⚠️ | ❌ |
|---|---|---|---|---|
| ADR-0002 | 16 | 13 | 3 | 0 |
| ADR-0003 | 35 | 22 | 8 | 5 |
| ADR-0004 | 11 | 8 | 3 | 0 |
| ADR-0005 | 11 | 9 | 2 | 0 |

(TR-settings-input-004 is also routed to ADR-0011 and TR-chill-meter-smoking-004 to ADR-0001; each is counted once, under the ADR in this scope.)

#### ⚠️ Partial coverage

| TR-ID | ADR | What the ADR leaves open |
|---|---|---|
| TR-day-night-sleep-007 | 0002 | Host clock and commands are covered; "overnight when all are in bed" and per-player steps only for players present are not stated |
| TR-reel-in-needle-001 | 0002 | Game-time gauge covered; the YAK LOCKED 1.25× factor and gear resolve are not tied to any ADR |
| TR-chill-meter-smoking-006 | 0002 | Tick order covered; the ≤ 0.05 ms budget for four meters is not stated or tested |
| TR-player-controller-002 | 0003 | `aim_ray` is not named; only the general call-earlier-modules rule applies |
| TR-shade-sweet-spots-001 | 0003 | `in_shade`/`is_water` are routed; the pure-function contract (casters, `pond_north_deg`, clock) is not stated |
| TR-shade-sweet-spots-002 | 0003 | "No sweet spots at night" is not stated |
| TR-inventory-storage-002 | 0003 | Event routing covered; keep-best-fish-when-full and capped Cooler stacks are not stated |
| TR-fishing-log-unc-003 | 0003 | The logged set is named as a call, but its shape is not defined |
| TR-casting-tangle-002 | 0003 | `is_water` is routed; once-per-cast and the deterministic outcome are not stated |
| TR-bite-timing-004 | 0003 | No bite while the clock is held at 24:00: not stated |
| TR-bite-timing-005 | 0003 | The bonus call is routed; "spent only when the fish is landed" is not stated as a rule |
| TR-fish-database-spawn-tables-005 | 0004 | The 10,000-requests budget (AC-49) is not stated or tested |
| TR-inventory-storage-004 | 0004 | `resolve` is defined; who supplies `loadout(player)`, and when, is not |
| TR-economy-002 | 0004 | Price data covered; Quick Sell and the repeat-Legendary factor are not |
| TR-settings-input-009 | 0005 | Same-frame input covered; the ≤ 0.1 ms per-frame budget is not |
| TR-casting-tangle-004 | 0005 | Assist modes covered; the tangle mash itself is not |

### Coverage Gaps (no ADR answers them)

  ❌ TR-interaction-001: interaction.md → Interaction → one focused object along `aim_ray`; glyph, verb, name; tint through `RetroTint`
     Suggested ADR: move to the player/interaction ADR (with ADR-0006) rather than ADR-0003
     Domain: Physics / Rendering. Engine Risk: MEDIUM (ray queries under Jolt)
  ❌ TR-interaction-003: interaction.md → Interaction → ≤ 0.1 ms per physics step (AC-24)
     Suggested ADR: a performance-budget section in the owning system's ADR
     Domain: Performance. Engine Risk: LOW
  ❌ TR-shade-sweet-spots-005: shade-sweet-spots.md → Shade → ≤ 0.2 ms with 128 casters and 100 tests a frame (AC-14)
     Suggested ADR: as above. Domain: Performance. Engine Risk: LOW
  ❌ TR-casting-tangle-005: casting-tangle.md → Casting → ≤ 0.05 ms with four lines (AC-30)
     Suggested ADR: as above. Domain: Performance. Engine Risk: LOW
  ❌ TR-strains-unlock-chain-003: strains-unlock-chain.md → Strains → `catalogue` < 1 ms, `tier_for` < 0.01 ms (AC-18)
     Suggested ADR: as above. Domain: Performance. Engine Risk: LOW

These were routed to ADR-0003 by `architecture.md`, but they are budgets and a physics query, not event-hub concerns.

### Cross-ADR Conflicts

🔴 C1 — ADR-0002 vs ADR-0003 (dependency direction)
`Session` (build step 1) owns the saved `rng` section, so it must register it with `SaveRegistry` (step 5). ADR-0003 allows a module to call only modules built before it.
Fix: `Main` registers Session's section after building SaveRegistry. Record it in ADR-0002 Decision 5 and in ADR-0008.

🔴 C2 — ADR-0002 vs ADR-0003 (authority pattern)
ADR-0002 makes every Economy transaction a `GameCommand` through `Session.request`. ADR-0003 lists `add_cash` as a direct call, and its payout route calls `price_box` and `add_cash` directly. In co-op a guest's direct call would skip the host.
Fix: ADR-0003 states that calls changing shared state go through `request`, with the direct call made only inside the host's handler; mark which example calls change shared state.

🔴 C3 — ADR-0004 vs ADR-0005 (integration)
ADR-0004: only `DataReader` reads files, only at build step 3, and the scan forbids `FileAccess`/`JSON` outside DataReader and Save/Load. ADR-0005 reads `user://settings.json` at step 4 and writes it at runtime. ADR-0004 has no clamp policy (only REFUSE/FALLBACK); `DataReader.read` returns `{}` for both a missing and a broken file, so ADR-0005 cannot choose its `.tmp` fallback; ADR-0004 refuses an unknown `format`, while ADR-0005 must never refuse to start.
Fix: limit ADR-0004's rules to `res://data/` and allow Settings & Input in the scan; have the reader report "missing" separately; ADR-0005 states what an unknown version does (defaults plus notice).

🔴 C4 — ADR-0003 vs ADR-0005 (signal contract)
ADR-0005 declares `input_context_changed` and `active_device_changed` in its `SettingsInput` block; ADR-0003's table lists them only as reserved, with no parameters. Neither carries `player`, and no ADR says they are machine-local. There is no `setting_changed` event, so "applied at once" makes Audio, FOV and UI scale poll.
Fix: add both signals and a `setting_changed` signal to ADR-0003's table, marked machine-local and never replicated.

#### Other issues

| # | ADR | Issue | Suggested fix |
|---|---|---|---|
| I1 | 0005 | Requirement IDs do not match the baseline: 004 is Rebinding (cited for Formula 4), 005 is the settings file, 007 is forced exits (not cited), 008 is the Dock Menu context (cited for rule 17, which is 006 and routed to ADR-0002), 009 is the performance budget plus same-frame input (cited for graphics). The Dock Menu row should also cite TR-inventory-storage-006 | Re-cite against the registry entries written by this review |
| I2 | 0005 | `overnight_started` fires in the Day, Night & Sleep tick (step 6) and switches context mid-frame; Casting and Bite Timing tick later that frame. Unless `pressed()` checks the live context at query time, a `fish` press can start a cast after lines were cancelled | State that `pressed()` checks liveness at query time, and test it |
| I3 | 0002 | No per-module teardown contract; ADR-0005's save-on-quit with Settings open needs one | Add a teardown step to the composition root |
| I4 | 0005 | `_input` "consumes the raw event" without scope; if it means every key, text fields and IME get nothing (latent: no GDD has text entry yet) | Scope consumption to navigation events |
| I5 | 0005 | Claim that a pulse injected from `_input` reaches the GUI the same frame is not covered by verification item 2 (which verified `_process`) | Extend item 2 to `_input` |
| I6 | 0004 | A getter-only property likely still accepts assignment silently (default setter); not checked against the engine reference | Add a setter that errors; test it in the first content story |
| I7 | 0004 | The file layout omits `data/input/actions.json`, and no step-3 checker is named for it | Add it to the layout and name its checker |
| I8 | 0003 | Decision 8 ends a waiting line with `catch_finished(&"line_lost")`; the validation expects that only for the two lines with a bite | Make the decision and the test agree |
| I9 | 0002, 0003 | ADR-0002's "Depends On" row names ADR-0001 right after "None", so `adr-dep-graph.sh` records a false edge; "Enables" rows miss ADR-0004/0005 (in 0002) and ADR-0004 (in 0003) | Reword the row; complete the Enables rows |

### ADR Dependency Order

0001 → 0002 → 0003 → 0004 → 0005. No cycles (`adr-dep-graph.sh`). The 0002 → 0001 edge is false (I9).
All five ADRs are Proposed, so 0003, 0004 and 0005 each depend on Proposed ADRs. Accept them in this order.

### GDD Revision Flags

None — all GDD assumptions consistent with verified engine behaviour.

Owed GDD edits from the ADRs: landed, except `inventory-storage.md` owed edit 1 (line 303), which is still open although its OQ2 was closed by ADR-0005. `audio.md` still uses `fish_on`, but as a cue id, not a signal, so no change is needed.

### Engine Compatibility Issues

None blocking.
- All four ADRs have an Engine Compatibility section pinned to 4.7.2.
- No API from `deprecated-apis.md` is used; ADR-0005 avoids the deprecated `device == 0` check.
- ADR-0005's post-cutoff claims (4.7 `DEVICE_ID_MOUSE`/`DEVICE_ID_KEYBOARD`, 4.6 dual focus, 4.5 SDL3) match `modules/input.md` and `modules/ui.md`.
- The 4.7 typed-return rule for overrides is applied correctly to the test fakes.
- Open engine point: I6 (getter-only properties), unverified.

### Architecture Document Coverage

`architecture.md` is stale against these ADRs:
- Data Flow §2 still shows `catch_ended` and `yak_bonus_spent` as emits; ADR-0003 made them calls, and its migration plan promised this update.
- Data Flow §1 says Settings & Input reads input in `_physics_process`; ADR-0005 reads it in `_input`.
- The ADR Audit table, Document Status and the coverage counts mention only ADR-0001.
- Required ADRs, row 3 still says tuning lives in "config resources"; ADR-0004 chose JSON.

No missing systems or orphaned architecture were looked for beyond these ADRs (scoped run).

### Pre-gate checklist (for /gate-check pre-production)

- ❌ `tests/unit/`, ❌ `tests/integration/`, ❌ `.github/workflows/tests.yml` — run `/test-setup`
- ❌ `design/accessibility-requirements.md`, ❌ `design/ux/interaction-patterns.md` — run `/ux-design`
- ✅ `production/session-state/active.md`

---

### Verdict: CONCERNS

All 73 traced requirements rest on Proposed ADRs; 16 are partial and 5 are gaps (budgets and one physics query misrouted to ADR-0003). The four conflicts are resolvable by rewording and none leaves a Foundation requirement uncovered, so none is blocking. The verdict is advisory.

### Blocking Issues

None (CONCERNS, not FAIL).

### Required ADRs

No new ADR is needed for this scope. Before accepting ADRs 0002–0005:
1. Fix C1 (ADR-0002 Decision 5) and C2 (ADR-0003 command examples).
2. Fix C3 (ADR-0004 scope, reader result, version handling in ADR-0005).
3. Fix C4 and I1 (ADR-0003 signal table, ADR-0005 signals and requirement IDs).
4. Re-route the five ❌ rows in `architecture.md` and refresh its stale passages.
Then continue with ADR-0006 (kayak physics), 0007 (scene structure), 0008 (save sections).

---

### Addressed after the review (2026-12-15, same branch)

The receipt above stamps the ADRs as reviewed; these edits came after it, so the next run reads ADR-0002 to ADR-0005 as CHANGED.

- **C1** — ADR-0002 Decision 5, diagram step 5 and Key Interfaces: `Main` registers Session's `rng` section with SaveRegistry at step 5 (`rng_section()`, `restore_rng()`); Session never calls SaveRegistry.
- **C2** — ADR-0003 Decision 2, Decision 10 and Implementation Guidelines: shared-state changes go through `Session.request`; `add_cash` and `order_strain` are called only inside host-side handlers; the payout collect is a command Deliveries handles. `take_mg`, `wake_in_bed`, `catch_resolved` stay direct (per-player).
- **C3** — ADR-0004 gains a Scope paragraph (`res://data/` only), `DataReader.exists`, a `CLAMP` knob policy for the settings file, and a scan that allows Settings & Input's settings writer. ADR-0005 point 9: read at step 4, unknown `format` or unparsable file gives defaults plus the notice, missing vs broken told apart.
- **C4** — ADR-0003's signal table declares `input_context_changed`, `active_device_changed` and a new `setting_changed`, marked machine-local and never replicated (Decision 6 and guidelines updated). ADR-0005 announces them through the hub and has owners re-read `value()` on `setting_changed`. `docs/registry/architecture.yaml` `input_signals` revised to match.
- **I1** — ADR-0005's requirement table re-cited against `tr-registry.yaml`: Formula 4 → 002, forced exits → 007, rebinding → 004, settings file → 005, rule 17 → 006, AC-41 → 009 (with a ≤ 0.1 ms budget in Performance Implications), Dock Menu → 008 and TR-inventory-storage-006, plus a Casting row (TR-casting-tangle-001/004). Graphics (rule 8) has no baseline TR yet.
- Partly: **I7** (ADR-0004's layout now lists `data/input/actions.json`; its checker is still not named) and **I9** (ADR-0003's Enables row now names ADR-0004; ADR-0002's Depends On wording and Enables row are unchanged).

Still open: I2–I6, I8, the rest of I7 and I9, the five ❌ rows, and the stale passages in `architecture.md`. All four ADRs remain Proposed.
