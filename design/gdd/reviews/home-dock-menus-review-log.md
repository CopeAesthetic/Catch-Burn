# Review Log — Home & Dock Menus (`design/gdd/home-dock-menus.md`)

## Review — 2026-12-18 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L (1 formula; 5 hard and ~10 soft or provisional dependencies across six screens; no new ADR, but ADR-0005 and ADR-0011 amendments through `/propagate-design-change`)
Specialists: none (lean mode)
Blocking items: 2 | Recommended: 10
Summary: A thorough, well-cited GDD. Every registry value it restates matches, Formula 1's two worked examples compute correctly, and its 26 ACs cover nearly every rule. Two contracts with Approved GDDs do not hold as written. Drinking from the fridge screen (the game's only way to drink) is refused by Hunger rule 12's Gameplay-only gate, and the blackout's wake is not a forced exit in Settings & Input rule 20. The Drop tab's "price it will fetch tonight" contradicts the GDD's own edge case and Economy's Appraise design (rules 9 and 10). Neither appears in the owed-edits list.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Detailed Design rules 3, 18, 19: drink from the fridge screen (Dock Menu context) conflicts with Hunger, Munchies & Drunk rule 12 ("accepted only while the Gameplay context is live"), and the blackout's wake is not in Settings & Input rule 20's forced-exit list; neither edit is owed
- [BLOCKING] Detailed Design rule 16 / Edge Cases: "the price it will fetch tonight" contradicts the edge case's "rarity's flat price" for an unappraised fish and Economy rules 9 and 10 (Appraise is the paid way to see the full price); Economy defines no such read
- [RECOMMENDED] Detailed Design rule 13 / Formula 1: the usual is overwritten at every push-off, so a mid-day return shrinks it; a Map Go trip (Alpha) never records it
- [RECOMMENDED] Formula 1 Output Range / rule 12: Pack's report is undefined for room-limited kinds, a full Cooler and mixed all-zero outcomes
- [RECOMMENDED] Formula 1 / owed edit 1: Pack asks for amounts that are not multiples of `gram_step_mg`, outside Inventory & Storage Formula 4's `asked` range
- [RECOMMENDED] Detailed Design rule 2 / AC-2: Day, Night & Sleep rule 2 runs the clock only in Gameplay and Phone (pre-existing conflict with Settings & Input's Dock Menu row); not in the owed edits
- [RECOMMENDED] Overview / rule 4: "nothing here can lose the player anything" and the one-way list leave out the last beer's blackout and the Map's Buy
- [RECOMMENDED] Detailed Design rule 24: Give's range and visibility rules differ from Multiplayer rule 19 and its edge case
- [RECOMMENDED] Detailed Design rule 18: Hunger, Munchies & Drunk's UI Requirements ask for an after-eating bar preview, which the fridge screen does not have
- [RECOMMENDED] Acceptance Criteria: no AC for rule 7 (header), first focus on four screens, the partial take-back, or AC-18's timing
- [RECOMMENDED] Dependencies (owed edits): the systems index row 28 and Hunger's "one more beer blacks out" read are missing
- [ADVISORY] Player Fantasy and Tuning Knobs: absent (advisory at `standard`)
- [NICE-TO-HAVE] Rule 1's Interaction rule 2 citation; the VS Map's Locked condition line; the ADR-0011 point 5 citation; what "freezes" in a solo pause
Recommended status (not applied; this review session may not edit the GDD or the index): GDD Status line "Needs Revision — `/design-review` 2026-12-18 (lean, fresh session): NEEDS REVISION, 2 blocking, 10 recommended"; systems index row 28 "Needs Revision".
Reviewed-Content-Hash: design/gdd/home-dock-menus.md 36dc367e52218b3c0c4a905372cb4e5b260d62bf
Reviewed-Content-Hash: design/registry/entities.yaml 9764e113fa9c7bfe8ff3ec511a1d975cb8fc6ba1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/inventory-storage.md 940fcfa8e98285f1159ea44328fa27e5352f4765
Reviewed-Content-Hash: design/gdd/deliveries-drop-box.md a224d7d9a93b0f517947e4c1b9023b4b76e1ed16
Reviewed-Content-Hash: design/gdd/interaction.md 2064aa698337be41de905471110d5a99cb9341a3
Reviewed-Content-Hash: design/gdd/settings-input.md e16b7bf9704447233ede40e3184c23eb0a17685a
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md a9cf4c9e9e5f108fe78098f91be2ff0b5e8a8764
Reviewed-Content-Hash: design/gdd/economy.md 620539341328f06922af5dbe34ae3a2026190c35
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 285d735d74b7e794499ba7ba95fed356706b70a9
Reviewed-Content-Hash: design/gdd/pond-area-travel.md 47da8bbd48b10596742e2c83b59f62310d31c0c8
Reviewed-Content-Hash: design/gdd/multiplayer.md d4d2b17439c325d0b4c93e939dd1917c95a36e1f
Reviewed-Content-Hash: design/gdd/cosmetics.md 16f1f9e0d19b2b16a684820cc37a80301a4ed67d
Reviewed-Content-Hash: design/gdd/flip-phone-fishmail.md f0818576f636bc61326121bea448e2011f7794d1
Reviewed-Content-Hash: design/gdd/hud-catch-banner.md 6b17c73c0d7282f17ae8bb5ba0d38ba4fcb21843
Reviewed-Content-Hash: design/gdd/systems-index.md 3283bbd0ae24add432a494aa1a5ca0fd05465360
Reviewed-Content-Hash: design/gdd/game-concept.md c2414760c0fc3e1571dd87e24b62dd6d49ab93ea
Reviewed-Content-Hash: docs/architecture/adr-0011-hud-and-ui-layer.md 3f3a1653776b1fc0608aa6dd0b54a8afa012a052

---

## Full report — Design Review: Home & Dock Menus

Specialists consulted: none (lean mode: single-session analysis, no specialist agents)
Re-review: No (first review). Run in a fresh session, apart from the authoring conversation.
Sibling drafts (Pond & Area Travel, Cosmetics, Multiplayer, Flip Phone & FishMail) were read as provisional interfaces, as the GDD marks them.

### Completeness: 6/6 sections required at `standard` present

Required at `standard` (all present): Overview, Detailed Rules (`## Detailed Design`), Formulas (required here because Pack, Formula 1, is a numeric rule), Edge Cases, Dependencies, Acceptance Criteria.

Advisory at `standard`, absent: **Player Fantasy** (Overview and Game Feel carry the intent: "each visit should take seconds"); **Tuning Knobs** (the system owns almost no knob, but see Recommended 10).

### Dependency Graph

Every system in Dependencies has a GDD on disk:
- ✓ inventory-storage.md · deliveries-drop-box.md · interaction.md · settings-input.md · hunger-munchies-drunk.md (hard)
- ✓ economy.md · gear-item-database.md · strains-unlock-chain.md · fish-database-spawn-tables.md · player-controller.md · hud-catch-banner.md · audio.md · day-night-sleep.md · scene-flow-loading.md (soft)
- ✓ pond-area-travel.md (In Review) · cosmetics.md (Needs Revision) · multiplayer.md (In Design) (provisional)
- ✓ flip-phone-fishmail.md (named under "Not dependencies")

Bidirectionality: Inventory & Storage, Deliveries & Drop Box, Interaction, Hunger, Economy, Strains, Pond & Area Travel, Cosmetics and Multiplayer already name this system (several as "not designed", which owed edits 1 to 8 and 10 fix). Settings & Input, Gear, Player Controller, HUD & Catch Banner and Audio don't mention it yet. Owed edits 4, 5, 8 and 11 cover them. Day, Night & Sleep doesn't need a row, but see Recommended 4.

### Registry Values

The search covered every registry key the GDD uses or restates: `flower_cap_mg`, `conc_cap_mg`, `food_cap`, `gram_step_mg`, `eat_gap_s`, `blackout_at`, `day_length_s`, `ui_max_panel_width` / `_height`, `midnight_grace_s`, `fridge_topup_each`, `quick_sell_pct`, `beer_price`, plus the literal values 7,000 / 2,000 / 853 / 480. It printed 27 lines. **No conflicts.** The stack caps (7,000 mg, 2,000 mg, 5), `gram_step_mg` 500 (AC-10), the 853 × 480 panel limit and AC-2's 60 s real = 60 in-game minutes (`day_length_s` 1080, one real second per in-game minute) all match. Multiplayer's draft owns `give_range_m` and `give_weed_mg`, which aren't registered yet. The GDD only names them and gives no values.

Formula 1 arithmetic was checked by hand. Usual example: room 19,750, then 14 after Reggie fills its existing stack, so the moves are 5,750 / 0 / 3, which is correct. Fallback example: Home Grown is ahead of Reggie by tier (AC-20 confirms the order), it alternates with food, and the third food finds no slot, which is correct. AC-10 (28,000 of 30,000 moves into an empty Lunchbox) is correct.

### Required Before Implementation

1. **Drinking from the fridge screen is refused by Hunger as written, and the blackout's wake is not a forced exit** (Detailed Design rules 3, 18 and 19; Edge Cases "If the overnight, a scene load or a blackout's wake…"; AC-18, AC-19).
   - Rule 18 calls `drink(player)` from the fridge screen. Rule 2 puts that screen in the **Dock Menu** context. Hunger, Munchies & Drunk rule 12, which is Approved, says *"A `drink` is accepted only while the Gameplay context is live and no overnight handover has begun."* An implementation of rule 12 as written drops every drink. The fridge is the only place to drink, so beer, Drunk and the 10-beer blackout could never happen.
   - Rule 3 and the first edge case cite Settings & Input rule 20 for the blackout's wake as a forced exit. Rule 20 names only the overnight, a scene load, Turn & Burn and a quit. The blackout's wake (Day, Night & Sleep rule 9, `wake_in_bed(player, blackout)`) is not a scene load. Its context table has no Dock Menu → Cutscene / Loading row for it either.
   - Owed edit 6 (Hunger) covers only row status and one edge case. Owed edit 4 (Settings) covers only the Gameplay → Dock Menu row.
   - **Fix:** add owed edits. Hunger rule 12's gate becomes "the Gameplay or Dock Menu context is live and no overnight handover has begun". The same-frame drop in Day, Night & Sleep rule 8 still holds, because the context changes before input is read. Settings & Input rule 20 lists the blackout's wake among the forced exits. Rule 3 then cites both.

2. **The Drop tab's price is contradictory and would give away Appraise** (Detailed Design rule 16; Edge Cases "If two similar fish show different prices"; AC-16; owed edit 7).
   - Rule 16 shows each catch's "price it will fetch tonight" (Economy's box price), so the player can choose between dropping and Quick Selling. The edge case says instead that an unappraised fish shows "its rarity's flat price", an appraised one its real price, and a spoiled one the quick price.
   - These disagree. The "rarity's flat price" is not what an unappraised fish fetches tonight, because weight and trophy raise it (Economy Formula 1), and Economy defines no such price.
   - Taken literally, rule 16 hands every player each fish's full price for free. That breaks Economy rule 10: Appraise, for a fee, is how the full price is revealed. It also breaks the Flip Phone's Jimmy (its rule 9), which shows the quick price plus "Drop Box: $X" only for appraised fish.
   - Even an appraised Legendary's price can change before the payout, because `price_box` orders by `seq` and Legendary repeats (Economy rules 6 and 8).
   - **Fix:** the owner decides what Drop shows for each mark (Question 1 below). Write one rule that rule 16, the edge case and AC-16 all use, and name the exact Economy read in owed edit 7.

### Recommended Revisions

1. **The usual can shrink, and a Map trip never records it** (rule 13; Formula 1 "The usual"; AC-14).
   - The usual is overwritten at every push-off whose Cooler isn't empty. A player who comes back mid-day to drop fish and pushes off again with 1.25 g left makes the next morning's Pack bring only 1.25 g. The Formula notes the "thin usual" can be seen, but this one comes from normal play, not an edge.
   - From Alpha, a Map **Go** trip (Pond & Area Travel rule 8: push-off cutscene, placed in the kayak at the put-in) isn't "entering Boarding at the berth", so the usual is never recorded on it.
   - Options include: record only the first push-off of the day; record only when a Stash move or Pack ran since the last push-off; keep the per-kind maximum for the day; also record on a Travel departure. See Question 2.
2. **Pack's report is incomplete** (rule 12; Formula 1 Output Range; AC-12).
   - Defined lines: "Packed …", "Already packed", "Nothing at home to pack", "No [kind] at home".
   - Undefined:
     - a kind limited by `room(k)` (partial or 0, for example a Cooler slot held by a kind that isn't in the usual);
     - a full Cooler, where every `room` is 0 and the current text would say "Nothing at home to pack", which is wrong;
     - mixed all-zero outcomes (one kind already met, another with none at home), where it's unclear which of the two messages wins.
   - Say which wins, add a "No room for …" line, and add those cases to AC-12.
3. **Pack's amounts fall outside Inventory & Storage Formula 4's `asked`** (Formula 1; owed edit 1). Formula 4 defines `asked` as "a multiple of `gram_step_mg`, a count, or 'All'". Pack asks for 5,750 mg, which isn't a multiple of 500. Inventory rule 6 allows any whole milligram in a stack, so this is a one-line widening. Add it to owed edit 1.
4. **Day, Night & Sleep rule 2 doesn't run the clock in the Dock Menu** (rule 2; AC-2). Rule 2 says the clock "advances only in the Gameplay and Phone contexts". Settings & Input's Dock Menu row says game time "Runs", and Inventory rule 15 agrees. The conflict predates this GDD (the Dock Menu was added 2026-12-14), but rule 2 and AC-2 here depend on it. Add an owed edit to Day, Night & Sleep rule 2 and its states table, or route it to `/consistency-check`.
5. **"Nothing here can lose the player anything" is too strong** (Overview, last paragraph; rule 4).
   - The last beer, drunk from the fridge with no confirm (rule 19), empties the stringer and the Cooler (Hunger rule 13, Inventory rule 12). That's Pillar 2's chosen comic setback, but it's a loss.
   - Rule 4's list of one-way actions (eat, drink, Collect all, Give) leaves out the Map's **Buy**, which spends cash.
   - Reword the Overview to "nothing here loses anything without a deliberate press". Add Buy to rule 4's one-way list.
6. **Give doesn't match Multiplayer rule 19** (rule 24; AC-24).
   - This GDD offers Give only to friends "standing on the dock" in `give_range_m`, and hides it when none is.
   - Multiplayer rule 19 asks only for `give_range_m`. Its edge case refuses a press with "[name]'s too far" when the friend walks off while the screen is open, which a hidden button never shows.
   - Pick one model, ideally Give shown live by range and also checked on each press with the "too far" refusal, and mirror it in both GDDs. See Question 3 on "on the dock".
7. **The fridge screen's content doesn't match Hunger's UI Requirements** (rule 18). Hunger's UI Requirements describe the fridge screen with "a preview of the bar after eating, and the beer with the pip count". Rule 18 shows the meters "as on the HUD", with no preview. Either add the preview or put the removal in owed edit 6.
8. **Acceptance Criteria gaps** (Acceptance Criteria).
   - No AC covers rule 7 (each header shows cash, and three screens show the stringer count "4/5").
   - Only The Drop Box's first focus is tested (AC-15). Add one AC for the others in the UI Requirements table: Stash → Pack, Smoke & Tackle → rod slot, Fridge → first food, Map → Here, Dresser → Close.
   - The take-back edge case (a selection larger than the free slots returns in `seq` order and says how many) has no AC.
   - AC-18's "no gap enforced" should give a time, as Hunger AC-13 does ("two eats 0.1 s apart both succeed").
9. **The owed-edits list is missing two items** (Dependencies, "Edits owed…").
   - The **systems index** row 28 needs its status, its path, and Depends On made to match this GDD's hard dependencies. It lists Pond & Area Travel as a dependency and leaves out Settings & Input and Hunger, Munchies & Drunk.
   - Owed edit 6 (Hunger) should name the read rule 19 needs: whether one more beer blacks out, or `drunk` and the beer's amount. Hunger's interface lists only `eat` and `drink`, and rule 5 says the screen keeps no copy of its owners' rules.
10. **Advisory sections** (Player Fantasy, Tuning Knobs; advisory at `standard`). A short Tuning Knobs section would help: it can say the system owns no balance values, and name the 0.15 s open/close cap from Game Feel and the fallback's ordering rules as the only things a playtest might move. The owner may decline Player Fantasy, as with Pond & Area Travel; Game Feel carries the intent.

### Specialist Disagreements

None. This was a lean review with no specialists.

### Nice-to-Have

- Rule 1 says "Interaction already limits every object to the Gameplay context and the On foot state (its rule 2)". Interaction rule 2 allows On foot, Kayak and In Bed. The limit to on-foot objects actually comes from its rules 3 and 5, so cite those.
- Rule 21 and AC-21 (VS Map): say whether a Locked pond shows Travel's condition line ("Log all 9 at [previous pond]") in the slice, where no Travel system exists to supply it, or only its name.
- Visual/Audio "Nothing animates a container's size (ADR-0011 point 5)": point 5 is HUD timing and cost. Check the citation.
- Edge case "If the solo game pauses with a screen open … freezes with game time": ADR-0011 point 5 runs screens on real time. Say what freezes (the meters and clock), and whether the screen's own motion stops.

### Senior Verdict

There's no creative-director in lean mode. Main-review synthesis: the design fits the pillars well. It's one press per action and nearly everything can be undone (Pillar 2), it uses one chunky plate with a motif per screen and no gold (Pillar 4), and every screen is per player (Pillar 5). Its Formula 1 and ACs are precise. Both blocking items are cross-document contracts, not design flaws. Item 1 needs owed edits to Hunger and Settings & Input that the GDD didn't list. Item 2 needs one owner decision about what Drop shows. The recommended items are small: the usual's recording rule, Pack's wording and the AC gaps.

### Scope Signal

Rough scope signal: **L** (producer should verify before sprint planning). There are six screens over five hard and about ten soft or provisional owners and one formula. No new ADR is needed, but ADR-0005 and ADR-0011 need amendments through `/propagate-design-change`.

### Verdict: NEEDS REVISION

### Questions for the owner (not answerable from the files)

1. **The Drop tab's price** (Blocking 2): for each catch, should Drop show the quick price for every unappraised fish, plus "Drop Box: $X" for appraised ones (matching Jimmy)? Or a rarity price labelled as an estimate? Or no price at all? Should showing the full box price for free, which makes Appraise pointless, be ruled out?
2. **When the usual is recorded** (Recommended 1): at the first push-off of the day only? Only when Pack or a Stash move ran since the last push-off? The per-kind maximum of the day? Should a Map Go departure also record it?
3. **Give's reach** (Recommended 6): only friends standing on the dock (this GDD), or any friend within `give_range_m`, including one in a kayak at the berth (Multiplayer rule 19)?

### Status to set (not applied by this review)

- `design/gdd/home-dock-menus.md` Status line: `Needs Revision — /design-review 2026-12-18 (lean, fresh session): NEEDS REVISION, 2 blocking, 10 recommended (design/gdd/reviews/home-dock-menus-review-log.md)`
- `design/gdd/systems-index.md` row 28: Status **Needs Revision**, path `design/gdd/home-dock-menus.md`.

Not written by this session: the GDD, the systems index, the registry, other GDDs, ADRs, `active.md`. The review ran under a rule to write only this file.

---

## Review — 2026-12-19 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L (1 formula; 5 hard and ~10 soft or provisional dependencies across six screens; no new ADR, but ADR-0005 and ADR-0011 amendments through `/propagate-design-change`)
Specialists: none (lean mode)
Blocking items: 0 | Recommended: 4
Summary: A re-review of the 2026-12-19 revision. All 16 earlier findings are resolved: 2 blocking, 10 recommended and 4 nice-to-have. Only Player Fantasy stays absent, which is advisory at `standard`. Every owed edit the revision added is listed correctly against the current text of its target. No new blocking issue was found. Four recommended clarifications remain. Does a blackout's wake reset "the day's first push-off"? Hunger rule 3 names the meters' contexts itself, so it needs its own owed edit. Which machine runs a co-op fridge eat or drink? Does a host's Map Go record the usual for each player it moves?
Prior verdict resolved: Yes (NEEDS REVISION 2026-12-18: 2 blocking, 10 recommended, 4 nice-to-have, all resolved)
Findings:
- [RECOMMENDED] Detailed Design rule 13 / AC-14: "since the player last woke" does not say whether a blackout's wake (`wake_in_bed(player, blackout)`) counts, so a mid-day blackout may or may not reset the day's first push-off
- [RECOMMENDED] Dependencies, owed edit 6: Hunger, Munchies & Drunk rule 3 itself names only the Gameplay and Phone contexts for the meters; owed edit 13 fixes Day, Night & Sleep rule 2 but not this restatement
- [RECOMMENDED] Detailed Design rule 23 / rule 18: "the fridge … answered on the player's own machine", but `take_food` runs on the host (Multiplayer rule 16, draft) and Interaction rule 15 lists only the Tackle Box and Cooler as personal; say where a guest's eat and drink run
- [RECOMMENDED] Detailed Design rule 13 / AC-14: in co-op only the host presses Go and each trip moves every player (Pond & Area Travel rule 16, draft); say that the trip records the usual for each player it moves
- [ADVISORY] Player Fantasy: absent (advisory at `standard`; the owner may decline it)
- [NICE-TO-HAVE] Unknown-item stacks in the usual vs the Pack report; junk's single price on Drop; a quit request among rule 3's forced exits; the berth reach claim in rule 24; registering `menu_anim_max_s`
Recommended status (not applied; this review session may not edit the GDD or the index): GDD Status line "Approved — `/design-review` 2026-12-19 re-review (lean, fresh session): APPROVED, 0 blocking, 4 recommended; interfaces to Pond & Area Travel, Cosmetics and Multiplayer provisional"; systems index row 28 "Approved", with owed edit 14's path and Depends On.
Reviewed-Content-Hash: design/gdd/home-dock-menus.md cdf0c2215b35c4efa35910b843dcf1762f5f74b4
Reviewed-Content-Hash: design/registry/entities.yaml 9764e113fa9c7bfe8ff3ec511a1d975cb8fc6ba1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/inventory-storage.md 940fcfa8e98285f1159ea44328fa27e5352f4765
Reviewed-Content-Hash: design/gdd/deliveries-drop-box.md a224d7d9a93b0f517947e4c1b9023b4b76e1ed16
Reviewed-Content-Hash: design/gdd/interaction.md 2064aa698337be41de905471110d5a99cb9341a3
Reviewed-Content-Hash: design/gdd/settings-input.md e16b7bf9704447233ede40e3184c23eb0a17685a
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md a9cf4c9e9e5f108fe78098f91be2ff0b5e8a8764
Reviewed-Content-Hash: design/gdd/economy.md 620539341328f06922af5dbe34ae3a2026190c35
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 285d735d74b7e794499ba7ba95fed356706b70a9
Reviewed-Content-Hash: design/gdd/pond-area-travel.md 47da8bbd48b10596742e2c83b59f62310d31c0c8
Reviewed-Content-Hash: design/gdd/multiplayer.md 967581c9f9bdbfcf495e882505988f1c32b85c3f
Reviewed-Content-Hash: design/gdd/cosmetics.md 16f1f9e0d19b2b16a684820cc37a80301a4ed67d
Reviewed-Content-Hash: design/gdd/flip-phone-fishmail.md e96641423e2f635bf940d48a6b5f2fbb18427229
Reviewed-Content-Hash: design/gdd/hud-catch-banner.md 6b17c73c0d7282f17ae8bb5ba0d38ba4fcb21843
Reviewed-Content-Hash: design/gdd/systems-index.md 3283bbd0ae24add432a494aa1a5ca0fd05465360
Reviewed-Content-Hash: design/gdd/game-concept.md c2414760c0fc3e1571dd87e24b62dd6d49ab93ea
Reviewed-Content-Hash: docs/architecture/adr-0011-hud-and-ui-layer.md 3f3a1653776b1fc0608aa6dd0b54a8afa012a052
Reviewed-Content-Hash: design/gdd/player-controller.md 0823e7b9657dd67c97f40bfdf5f5b6b9b86c71dd
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md c2c1c4d875edb7f03a8743e10b8b20d9e1a102ef

---

## Full report — Design Review (re-review): Home & Dock Menus

Specialists consulted: none (lean mode: single-session analysis, no specialist agents)
Re-review: Yes. The prior verdict was NEEDS REVISION on 2026-12-18. This run was in a fresh session, apart from the authoring and revising conversations.
Freshness check: the GDD had CHANGED; `multiplayer.md` and `flip-phone-fishmail.md` had CHANGED since the first review; every other stamped file was UNCHANGED. A full review was run. Sibling drafts (Pond & Area Travel, Cosmetics, Multiplayer, Flip Phone & FishMail, Shop (Jane)) were read as provisional interfaces. Cosmetics, HUD & Catch Banner, the game concept and ADR-0011 are byte-identical to the first review, and their checks from that review stand. They are stamped again so the next freshness check still compares them.

### Completeness: 6/6 sections required at `standard` present

Present and required: Overview, Detailed Rules (`## Detailed Design`), Formulas (required, since Pack is a numeric rule), Edge Cases, Dependencies, Acceptance Criteria. Tuning Knobs is now present; it is advisory. **Player Fantasy** is absent, which is advisory at `standard`. Game Feel and the Overview carry the intent.

### Resolution of the first review's findings

| # | Finding (2026-12-18) | Resolved? | Where |
|---|---|---|---|
| B1 | A fridge drink is refused by Hunger rule 12's Gameplay-only gate, and the blackout's wake is not a forced exit | **Resolved** | Rule 18 states the widened gate. Owed edit 6 quotes the new gate text, and it holds against Hunger rule 12 as it stands: Day, Night & Sleep rule 8's same-frame drop still works. Owed edit 4 adds the blackout's wake to Settings & Input rule 20, with a Dock Menu → Cutscene / Loading row. Rule 3, rule 19, the first edge case, AC-18 and AC-19 all match |
| B2 | The Drop tab's "price it will fetch tonight" contradicts the edge case and gives away Appraise | **Resolved** | Rule 16, the "two similar fish" edge case, AC-16, owed edit 7, the Economy Interactions row, the pre-alpha table and playtest question 2 now all say one thing. Every catch shows its quick price. A fresh appraised fish also shows "Drop Box: $X". This matches Economy rules 9 and 10, its spoiled-appraised edge case, and Flip Phone rule 9 (Jimmy) as revised. The repeat-Legendary caveat (Economy rules 8 and 10) is noted |
| R1 | The usual shrinks mid-day, and a Map Go trip never records it | **Resolved** | Rule 13 records the usual at the day's first push-off and counts a Map Go departure (Pond & Area Travel rule 8: "The kayak takes whatever the Cooler… holds, just as a home push-off does"). Formula 1, the edge cases and AC-14 match. Two follow-ups are new findings below (Recommended 1 and 4) |
| R2 | Pack's report is undefined for room-limited kinds, a full Cooler and mixed zero outcomes | **Resolved** | Formula 1 gains a "Pack report" with a first-match order and room-short and home-short lines. Hand-checked: AC-12's mixed case (A met, B none at home, A still at home) falls to step 4, "No B at home."; the full-Cooler case falls to step 3; 3,000 of 5,750 with room 3,000 is room-short; 2,000 of 5,750 with ample room is "Not enough …" |
| R3 | Pack asks for amounts outside Inventory Formula 4's `asked` | **Resolved** | The Output Range says so, and owed edit 1 widens `asked` (Inventory & Storage line 205 still reads "a multiple of `gram_step_mg`…", as expected for an owed edit) |
| R4 | Day, Night & Sleep rule 2 runs the clock only in Gameplay and Phone | **Resolved** | Owed edit 13. Chill Meter rule 8 runs on "the same game time the day clock runs on", so edit 13 fixes it too. Hunger rule 3 is not covered: see Recommended 2 |
| R5 | "Nothing here can lose the player anything"; Buy missing from the one-way list | **Resolved** | The Overview reads "nothing here loses the player anything without a deliberate press" and names the exceptions. Rule 4 adds Give and Buy. Rule 22 says Buy has one confirm, matching Pond & Area Travel rule 6 and its Game Feel |
| R6 | Give differs from Multiplayer rule 19 | **Resolved** | Rule 24 shows Give to any friend in the session and leaves the `give_range_m` check and the "[name]'s too far" refusal to Multiplayer on every press. This matches Multiplayer rule 19 and its edge case as revised ("Range is checked on every press"). AC-24 and owed edit 10 match |
| R7 | The fridge screen lacks Hunger's after-eating preview | **Resolved** | Rule 18 adds each food's amounts, the focused food's preview and Drunk's pips (Hunger UI Requirements line 442). Owed edit 6 names the reads. AC-18 and the UI table match |
| R8 | AC gaps: header, first focus, the partial take-back, AC-18 timing | **Resolved** | AC-27 (header, `$1,234.56`, "4/5"), AC-28 (first focus on the five other screens), AC-29 (take-back by `seq`, matching Deliveries & Drop Box AC-3), and AC-18 ("two eats 0.1 s apart") |
| R9 | Owed edits lack the systems index row and Hunger's last-beer read | **Resolved** | Owed edit 14 (row 28: status, path, Depends On; the index still shows "Not Started" with Pond & Area Travel as a hard dependency, which is what the edit fixes) and owed edit 6 ("whether one more beer blacks the player out") |
| R10 | Player Fantasy and Tuning Knobs absent | **Resolved (Tuning Knobs); Player Fantasy still absent, advisory** | Tuning Knobs gives `menu_anim_max_s` (0.15 s, safe range 0 to 0.3 s), says the system owns no balance value, and says the fallback order is a design rule, not a knob |
| N1 | Rule 1 cites Interaction rule 2 | **Resolved** | Now cites rules 3 and 5 |
| N2 | The VS Map's Locked condition line | **Resolved** | Rule 21 and AC-21: names only, no condition line in the slice |
| N3 | The ADR-0011 point 5 citation | **Resolved** | Removed; the no-reflow rule now stands alone and caps motion at `menu_anim_max_s` |
| N4 | What freezes in a solo pause | **Resolved** | Edge case: the clock and the meters freeze, the screen's own motion keeps running |

### Dependency Graph

Every system in Dependencies has a GDD on disk, as at the first review: inventory-storage, deliveries-drop-box, interaction, settings-input and hunger-munchies-drunk (hard); economy, gear-item-database, strains-unlock-chain, fish-database-spawn-tables, player-controller, hud-catch-banner, audio, day-night-sleep and scene-flow-loading (soft); pond-area-travel, cosmetics and multiplayer (provisional); flip-phone-fishmail (not a dependency). Multiplayer now names this system both ways (its interface row, the Dependencies row and owed item 17). Pond & Area Travel's Open Question 3 and its UI Requirements name this system as the one that draws the Map screen.

### Owed edits checked against their targets' current text

- **Edit 4** (Settings & Input): rule 20 names the overnight, a scene load, Turn & Burn and a quit. The edit adds the blackout's wake, and the context table needs the Dock Menu → Cutscene / Loading row's trigger widened. Listed correctly.
- **Edit 6** (Hunger): rule 12's quoted gate ("only while the Gameplay context is live and no overnight handover has begun") matches. The new gate text and the reads are listed correctly. Rule 3 is missing: see Recommended 2.
- **Edit 7** (Economy): names the display table for rules 9 and 10 (Economy line 61 and the UI table line 379). Correct.
- **Edit 10** (Multiplayer): rule 19's "From their Cooler screen" and its range edge case now agree with rule 24, so the edit only states that Give happens on the dock. Correct.
- **Edit 13** (Day, Night & Sleep): rule 2's text is quoted exactly. Correct.
- **Edit 14** (systems index): row 28 as it stands (Not Started; Inventory, Deliveries, Pond & Area Travel, Interaction) needs exactly the changes listed. Correct.

### Registry Values

Searched for `flower_cap_mg`, `conc_cap_mg`, `food_cap`, `gram_step_mg`, `eat_gap_s`, `blackout_at`, `day_length_s`, `ui_max_panel_*`, `midnight_grace_s`, `fridge_topup_each`, `quick_sell_pct`, `beer_price`, `give_range_m`, `give_weed_mg`, plus the literals 7,000 / 2,000 / 853 / 480 / 0.15. The search printed 22 lines and found **no conflicts**: 7,000, 2,000, 5, 500, 0.5, 853 × 480 and 1080 all match the registry. `give_range_m` (Multiplayer draft: 4.0) and `give_weed_mg` (1,000) are not registered yet, and the GDD gives no values for them. `menu_anim_max_s` is new in this revision and is not registered (Nice-to-have).

### Required Before Implementation

None.

### Recommended Revisions

1. **Does a blackout's wake start a new "day" for the usual?** (rule 13; AC-14)
   - Rule 13 defines the day's first push-off as "the first push-off with a non-empty Cooler since the player last woke or the game was loaded".
   - A blackout ends in a wake: Day, Night & Sleep rule 9 calls `wake_in_bed(player, blackout)`, and it does not change the day. Read literally, the next push-off after a mid-day blackout records a new usual.
   - The edge case "If a blackout empties the Cooler: the usual survives" holds only until then.
   - Say which wake counts. The likely intent is the overnight wake only (`day_started`, or `woke_in_bed` with reason `overnight`), plus a load. Add the blackout case to AC-14.
2. **Hunger rule 3 needs its own owed edit** (Dependencies, owed edit 6; rule 2).
   - Rule 2 says "every meter" keeps running in the Dock Menu.
   - Hunger, Munchies & Drunk rule 3 gives the meters' contexts as "the Gameplay and Phone contexts with `game_time_paused` false", and in the next sentence says "Dock menus and the phone keep time running". So it repeats Day, Night & Sleep rule 2's list instead of only referring to it.
   - Owed edit 13 fixes Day, Night & Sleep and, by reference, Chill Meter rule 8. It does not fix Hunger's own wording. Add rule 3's context list to owed edit 6.
3. **Which machine runs a co-op fridge eat or drink** (rule 23; rule 18; provisional on Multiplayer).
   - Rule 23 says the fridge and the dresser "are answered on the player's own machine".
   - Interaction rule 15 lists only "the Tackle Box and Cooler loadouts" as personal objects.
   - Multiplayer rule 16 (draft) runs `take_food` and the blackout on the host for every player. A guest's Eat and Drink therefore reach the host.
   - Say that rule 23's "answered" covers opening the screen (`query` / `use`) and that eat and drink go to the host. Or route the question to Multiplayer through owed edit 10.
4. **Co-op Map Go and the usual** (rule 13; AC-14; provisional on Pond & Area Travel rule 16). Only the host presses Go, and "each trip moves every player". Rule 13 counts "the departure of a Map Go trip" as a push-off but does not say whose. Say that the trip records the usual for every player it moves, if it is that player's first push-off of the day. Add a guest case to AC-14's Alpha clause.

### Specialist Disagreements

None. This was a lean review with no specialists.

### Nice-to-Have

- **An unknown item in the usual.** The usual is not saved, so after a load with a retired stack in the Cooler, the next push-off can record an "Unknown item" kind. The edge case says Pack skips it "without reporting it", but the Pack report's step 4 would print "No Unknown item at home." Say that the usual never records an unknown kind, or that the report leaves it out.
- **Junk on Drop.** Deliveries & Drop Box rule 2 lets junk be dropped, and Economy rule 9 shows junk's "only price". Rule 16 and AC-16 cover fish only. One line, "junk shows its value", would close it.
- **Rule 3's forced exits** omit a quit request, which Settings & Input rule 20 lists. The effect is the same, but citing the full list helps.
- **Rule 24's reach claim.** "A friend on the dock or in a kayak at the berth can receive" depends on `give_range_m` (4 m, draft) and on where the berth sits; Interaction rule 5 puts the berth 3 m or more from the dock's objects. Say it holds at the draft value and the level layout, or leave the reach to Multiplayer.
- **Register `menu_anim_max_s`** (0.15 s, safe range 0 to 0.3 s) at the next `/consistency-check`. Game Feel's "0.15 s" could name the knob.

### Senior Verdict

There is no creative-director in lean mode. Main-review synthesis: the revision fixes both blockers at the contract level. Owed edits now name the exact text to change in Hunger, Settings & Input and Economy, and each was checked against that text. The Drop tab now follows the same display rule as Jimmy, so Appraise keeps its purpose (Pillar 1's earn-it economy and Pillar 2's no-surprise UI both hold). Recording the usual only at the day's first push-off removes the mid-day shrink. Pack's report is now fully specified and test-covered. What remains is four clarifications, two of them provisional on draft siblings. None would make a programmer guess at a core rule.

### Scope Signal

Rough scope signal: **L** (producer should verify before sprint planning). Unchanged: six screens, five hard and about ten soft or provisional owners, one formula; no new ADR, but ADR-0005 and ADR-0011 amendments are owed through `/propagate-design-change`.

### Verdict: APPROVED

Approved with 4 recommended clarifications open, which do not block. The interfaces to Pond & Area Travel, Cosmetics, Multiplayer, Flip Phone & FishMail and Shop (Jane) stay provisional until those GDDs are approved. Rules 20, 22 and 24, AC-14's Alpha clause and AC-22 to AC-24 may move with them.

### Questions for the owner (not answerable from the files)

1. **Recommended 1:** should a mid-day blackout's wake reset "the day's first push-off", so the next push-off records a new usual? Or should only the overnight wake (and a load) count?
2. **Recommended 4:** when the host's Map Go moves the whole party, should it record each guest's usual too, or only the host's?

### Status to set (not applied by this review)

- `design/gdd/home-dock-menus.md` Status line: `Approved — /design-review 2026-12-19 re-review (lean, fresh session): APPROVED, 0 blocking, 4 recommended; interfaces to Pond & Area Travel, Cosmetics and Multiplayer provisional (design/gdd/reviews/home-dock-menus-review-log.md)`
- `design/gdd/systems-index.md` row 28: Status **Approved**, path `design/gdd/home-dock-menus.md`, Depends On per owed edit 14.

Not written by this session: the GDD, the systems index, the registry, other GDDs, ADRs, `active.md`. The review ran under a rule to write only this file.

## Review — 2026-12-20 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean mode; independent reviewer agent, fresh context)
Blocking items: 0 | Recommended: 7
Summary: A re-review of a document byte-identical to the one approved on 2026-12-19; only the systems index had changed, and it introduced no conflicting fact. The prior APPROVED verdict stands. The run was asked for because the GDD's Status line was never updated after the 2026-12-19 approval and the 2026-12-20 index sync copied it. Four 2026-12-19 recommendations were still open, and three new ones were found (Pack report step 1 is true for an empty list; owed edit 14 misses the index's design-order line; the stale Status line).
Prior verdict resolved: Yes — APPROVED 2026-12-19 reconfirmed
Findings:
- [RECOMMENDED] Detailed Design, rule 13 / AC-14: whether a blackout's wake resets "the day's first push-off" (applied 2026-12-20, owner decision: no, only `day_started` or a load)
- [RECOMMENDED] Dependencies, owed edit 6: Hunger rule 3's context list (applied 2026-12-20)
- [RECOMMENDED] Detailed Design, rule 23: a guest's fridge Eat and Drink run on the host (Multiplayer rule 16) (applied 2026-12-20)
- [RECOMMENDED] Detailed Design, rule 13 / AC-14: whose usual a co-op Map Go records (applied 2026-12-20, owner decision: every player it moves)
- [RECOMMENDED] Formulas, Pack report step 1: true for an empty list (applied 2026-12-20, AC-12 extended)
- [RECOMMENDED] Dependencies, owed edit 14: also the index's design-order line (applied 2026-12-20)
- [RECOMMENDED] Status line stale (applied 2026-12-20: Approved)
Reviewed-Content-Hash: design/gdd/home-dock-menus.md cdf0c2215b35c4efa35910b843dcf1762f5f74b4
Reviewed-Content-Hash: design/registry/entities.yaml 9764e113fa9c7bfe8ff3ec511a1d975cb8fc6ba1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/systems-index.md 9cbe7806374586a2af234b1b5b79ec4dc3f05f26
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md a9cf4c9e9e5f108fe78098f91be2ff0b5e8a8764
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 285d735d74b7e794499ba7ba95fed356706b70a9
Reviewed-Content-Hash: design/gdd/multiplayer.md 967581c9f9bdbfcf495e882505988f1c32b85c3f
Reviewed-Content-Hash: design/gdd/pond-area-travel.md 47da8bbd48b10596742e2c83b59f62310d31c0c8
Reviewed-Content-Hash: design/gdd/interaction.md 2064aa698337be41de905471110d5a99cb9341a3
Reviewed-Content-Hash: design/gdd/inventory-storage.md 940fcfa8e98285f1159ea44328fa27e5352f4765
Reviewed-Content-Hash: design/gdd/deliveries-drop-box.md a224d7d9a93b0f517947e4c1b9023b4b76e1ed16
Reviewed-Content-Hash: design/gdd/settings-input.md e16b7bf9704447233ede40e3184c23eb0a17685a
Reviewed-Content-Hash: design/gdd/economy.md 620539341328f06922af5dbe34ae3a2026190c35
Reviewed-Content-Hash: design/gdd/cosmetics.md 16f1f9e0d19b2b16a684820cc37a80301a4ed67d
Reviewed-Content-Hash: design/gdd/flip-phone-fishmail.md e96641423e2f635bf940d48a6b5f2fbb18427229
Reviewed-Content-Hash: design/gdd/hud-catch-banner.md 6b17c73c0d7282f17ae8bb5ba0d38ba4fcb21843
Reviewed-Content-Hash: design/gdd/game-concept.md c2414760c0fc3e1571dd87e24b62dd6d49ab93ea
Reviewed-Content-Hash: docs/architecture/adr-0011-hud-and-ui-layer.md 3f3a1653776b1fc0608aa6dd0b54a8afa012a052
Reviewed-Content-Hash: design/gdd/player-controller.md 0823e7b9657dd67c97f40bfdf5f5b6b9b86c71dd
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md c2c1c4d875edb7f03a8743e10b8b20d9e1a102ef

> The hashes are of the document as reviewed. The fixes above were applied after this APPROVED verdict and are not re-reviewed (the project's usual "applied after approval" pattern).
