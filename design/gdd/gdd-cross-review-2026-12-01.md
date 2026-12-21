# Cross-GDD Review Report

**Date**: 2026-12-01
**Focus**: `since-last-review` (consistency and design theory, limited to what changed since `gdd-cross-review-2026-11-30.md`)
**GDDs Reviewed**: 12 of 23 present: the 5 changed since Run 3 and their 7 declared dependents. Deliveries & Drop Box and Economy were also read, but only the sections that touch guest-record eviction.
**Not read**: none in scope. The other 11 GDDs are outside this run's focus and were last covered by Run 3 (2026-11-30).
**Changed**: `day-night-sleep.md`, `gear-item-database.md`, `inventory-storage.md`, `save-load.md`, `settings-input.md` (each re-approved at `/design-review` 2026-12-01, lean)
**Dependents read**: `fishing-log-unc.md`, `main-menu-intro.md`, `player-controller.md`, `chill-meter-smoking.md`, `hunger-munchies-drunk.md`, `hud-catch-banner.md`, `scene-flow-loading.md`
**Method note**: Phases 2 and 3 ran in the parent session, not as parallel `game-designer` subagents. The changes were wording-level, and that session had read all five changed GDDs in full earlier the same day. A fresh-context pass was not run.
**Registry**: loaded (`design/registry/entities.yaml`). Searched for every value the changed GDDs carry; no conflict.

---

## Consistency Issues

### Blocking

None.

**What was checked across documents:**
- Run 3's six fixes (C1-01, C2-01, C3-01, C3-04, C4-01; C4-02 in the six consumers).
- The design-review wording fixes of 2026-12-01.

Each one was searched for in every GDD:
- No "13 actions" or "13 rows" is left.
- No "Five keys" is left.
- No "the Cooler's other contents" is left.
- No "when the handover ends" is left.
- No fish-in-Cooler text is left.

The new joiner timing reads the same in Day, Night & Sleep rule 8 and its co-op edge case, and in Save/Load rule 18, Formula 1, its Edge Case and AC-34: after the wake-up save and before step 5's wake.

It is compatible with the other documents:
- **Player Controller rule 17**: one wake point per player slot.
- **Hunger rule 16**: a new record gets the top-up when it is created.
- **Inventory rule 10**: a new record's Cooler and fridge contents.
- **Deliveries & Drop Box**: a removed guest's boxed catches are paid to the host at the next overnight.
- **Economy's host credit.**

### Warnings

⚠️ **W-1 (new) No GDD says whether overnight steps run on guest records that are not in the session.**
- Each step is worded per player, and none says whether that means connected players or every record in the save:
  - Inventory & Storage rule 11: "every fish on each player's stringer".
  - Hunger, Munchies & Drunk rule 14: "each player's meters are charged for the night".
  - Chill Meter & Smoking rule 13: the reset on `day_started`.
  - Day, Night & Sleep rule 8 step 1: "Every fish the player holds".
- C3-01 makes this visible. A **returning** guest who joins mid-overnight now has their record restored after the wake-up save (Save/Load rule 18). Whether that record took this night's spoilage and Hunger charge depends on this unstated scope.
- The **new**-guest case is settled (Save/Load Edge Cases: no overnight step, Run 3's S-16).
- → **Save/Load** (it owns where guest records live) with **Multiplayer**: state whether absent guest records are untouched by the overnight (frozen as they left) or processed with everyone. Then align Inventory rule 11, Hunger rule 14 and Chill rule 13. Provisional until Multiplayer (Alpha).

⚠️ **W-2 (new) A stale "owed" edit in Casting & Tangle.**
- `casting-tangle.md:299` still listed recording the `cast_distance` per-key band in Gear as owed. It was made on 2026-11-30 (C1-01).
- **Fixed in this session (owner approved).** The line is marked made.
- Its other half is still open: Gear's Cross-References row does not name `cast_base_max_m` 23 m or `tangle_escape_base` 1.0.

**Carried from Run 3 (2026-11-30), not re-verified in full by this run.** The design reviews of 2026-12-01 re-read these and left them open:
- C1-02, C1-10 (Gear wording against its per-key bands)
- C1-03 (no negative `hookset_window` flat check)
- C2-03 (Chill not told of a blackout wake)
- C3-06 (player record over budget)
- C3-07 (Drop Box section size)
- C3-08 (payout route)
- C3-10 (Scene Flow missing from Save/Load's Upstream table)
- C4-03 (no dock-menu context for Inventory)
- C4-09 (no Hunger row for `eat` in Settings & Input)
- C5-01 (no warning or wake signal)
- S-10 (when the drift-off ends a line)
- C-STALE

**Changed since Run 3:**
- C5-10's Save/Load half ("first launch shows only New Sesh") is already fixed in its UI Requirements and Edge Cases.
- The Inventory lines of C-STALE are fixed.

The rest of Run 3's Warnings, in GDDs outside this scope, stand as written there.

---

## Game Design Issues

### Blocking

None.

### Warnings

None new.
- No change since Run 3 touches progression, rewards, the economy, difficulty or a Player Fantasy. The changes are wording, counts, closed Open Questions, and the timing of an overnight joiner's record.
- That timing serves Pillar 5: a joining friend wakes with everyone and changes no overnight outcome.
- No anti-pillar is touched.
- Run 3's design-theory findings stand (one dominant loop; D-30 to D-35 open).

---

## Cross-System Scenario Issues

Scenarios walked: 3
1. A new guest joins between overnight steps 1 and 4, with `guest_record_cap` full.
2. A returning guest joins during the overnight.
3. A quit request arrives during an overnight with a joiner waiting.

### Blockers

None.

### Warnings

⚠️ **Scenario 2: Day, Night & Sleep, Save/Load, Inventory, Hunger, Chill.** This is W-1 seen from play. A returning guest's record is restored after the wake-up save. If absent records are processed overnight, they wake with spoiled fish and a night's Hunger charge. If absent records are frozen, they wake as they left, possibly with fresh fish from days ago. Either is defensible, but neither is written down.

### Info

ℹ️ **Scenario 1: Save/Load, Deliveries, Economy, Player Controller.**
- Steps 1 to 4 run.
- The about-to-be-removed absent guest's boxed catches are paid at step 2 into their waiting payout. That payout is then discarded with the record after the wake-up save (Deliveries' edge case: waiting payouts go with the record). This is consistent with "their wallet went with the record", but those boxed catches never reach the host. The host credit in Economy applies only to catches still in the box at a later overnight.
- Then the new record is created, step 5 places everyone, and the fade up follows.

ℹ️ **Scenario 1: Day, Night & Sleep Game Feel.** The 1.5 s black-hold budget does not count the joiner's record creation or eviction (co-op only, after the wake-up save).

ℹ️ **Scenario 3: Day, Night & Sleep, Save/Load.** The queued quit exits after the wake-up save without waking anyone (Save/Load rule 6), so the joiner's record is never made. On the next session the guest joins again as a first join, and any eviction runs then. This is consistent and loses nothing.

ℹ️ **Registry.** `guest_record_cap`'s note does not mention the overnight deferral (Save/Load rule 18). This is optional.

---

## GDDs Flagged for Revision

| GDD | Reason | Type | Priority |
|-----|--------|------|----------|
| save-load.md (with Multiplayer) | W-1: overnight scope for absent guest records (**resolved** in this session, see the addendum) | Consistency / Scenario | Warning |
| casting-tangle.md | W-2: stale owed edit (fixed this session; base-values half open) | Consistency | Warning |

**Systems index:** not changed. The owner chose to keep all 23 GDDs Approved, since there are no blockers.

---

## Verdict: CONCERNS

There are no blockers. Every Run 3 blocker stays fixed across documents, and the five GDDs re-approved on 2026-12-01 are consistent with their dependents.

The Warnings are:
- W-1 (new, Multiplayer-facing);
- W-2 (new, fixed in this session apart from its base-values half);
- the carried Run 3 Warnings.

Before the interface and signal-contract ADRs, Run 3's list still applies: C4-03, C5-01, S-10, C3-06 and C3-08. W-1 belongs with them for the save-format ADR.

**Scope caveat:** this was a since-last-review run over 12 of 23 GDDs, run in one session. A full fresh-context `/review-all-gdds` would also re-check the other 11 GDDs. Run 3 last covered them, and the C4-02 edits in six of them were verified only by targeted search.

---

## Resolution addendum — 2026-12-01 (same session, owner approved)

| ID | Decision and fix | Where |
|---|---|---|
| W-1 | **Owner decision: frozen, catch up once.** No overnight step touches a guest record that is not in the session. Each guest record keeps `left_day`. When the record is restored after a day has passed, it catches up once, however many days passed: stringer fish spoil, and Hunger applies one night (the charge, `drunk` to 0, the top-up). Chill saves nothing, and boxed catches are world state, paid every overnight. A new record never catches up. | Save/Load rule 14, its Edge Case and AC-35; Inventory & Storage rule 11 and AC-27; Hunger, Munchies & Drunk rule 14 and AC-32; Day, Night & Sleep rule 8 (a note after step 5) |
| W-2 | Casting & Tangle's owed Gear edit is marked made. The base-values half is still open. | `casting-tangle.md:299` |

The four GDD edits came after approval and have not been re-reviewed. Each Last Updated line says so. The new ACs check out: one night of Hunger takes 50 to 30 (not four nights), and one night of Munchies takes 40 to 52 (not 76). The registry was not changed: `left_day` is a saved field, not a tuning value.

**Status after the addendum:** W-1 and W-2's Gear half are resolved. The carried Run 3 Warnings remain, as does Scenario 2's Warning, which W-1 settles. The verdict for this run stays CONCERNS because of the carried Warnings.
