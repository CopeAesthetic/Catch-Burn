# Review Log — Save/Load (Repack)

## Review — 2026-11-17 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean mode)
Blocking items: 3 | Recommended: 10
Summary: A strong first draft: atomic writes with a backup, a clear host-owns-the-save co-op rule, and a guest's own slots never touched. The blockers are boundary precision, not direction: the wake-up save sits inside the overnight handover that rule 6 says cannot save, the "current pond's shack" contradicts the brief and Day, Night & Sleep (the shack belongs to the area), and Settings & Input's quit path still says the game ends after rule 20 step 5 with Save/Load "not a dependency".
Prior verdict resolved: First review
Findings:
- [BLOCKING] Rules 5/6: the wake-up save fires at DNS rule 8 step 4, inside the overnight (Cutscene / Loading), while rule 6 forbids saves and makes a quit exit unsaved during it; the quit-vs-save boundary is undefined
- [BLOCKING] Rule 7 / AC-6 / interactions / edge case: "the current pond's shack" contradicts the brief (each pond is a level; the shack is in the home pond) and DNS rule 9 (the current area's shack)
- [BLOCKING] Dependencies / Settings & Input: rule 20 says a quit request ends the game after step 5 and lists Save/Load as "not a dependency"; this GDD runs the save after rule 20 and before the exit
- [RECOMMENDED] Rule 7: Turn & Burn then Repack is a free trip home that dodges midnight spoilage (owner to accept or change)
- [RECOMMENDED] Rules 10/11: a backup load leaves the damaged primary to be demoted over the only good backup at the next write
- [RECOMMENDED] Formula 1 / rule 18: one eviction per join never re-enforces a lowered cap; rule 18 omits "not in the current session"
- [RECOMMENDED] States / rule 15: joining from In Play with unsaved solo progress is unspecified; Repack with only Damaged slots unspecified
- [RECOMMENDED] Rule 8: the header's host Steam ID has no consumer or mismatch behaviour
- [RECOMMENDED] Rules 9/11 / AC-15: per-section versions have no upgrade rule or test
- [RECOMMENDED] Formula 2: play time while in the overnight or a scene load is unspecified
- [RECOMMENDED] Acceptance Criteria: no AC for joining a running save, quit during a save, missing folder, removed pond, offline profile, guest rejoin before the next save; "Check" type undeclared; AC-23 cap-2 clause and AC-20 last clause ambiguous
- [RECOMMENDED] Rule 2 / rule 10: after New Sesh replaces a slot, the old game becomes the new game's backup, so a damaged new save loads another game
- [RECOMMENDED] Tuning Knobs: absent (advisory at standard); the Formulas cite a save config resource with no knob table
Reviewed-Content-Hash: design/gdd/save-load.md 73a0a557abe22a528f8ac8bcb25ea6ebd6ecc527
Reviewed-Content-Hash: design/registry/entities.yaml 28ef26aa2f19078a4399bb4a163acd36408b2862
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 7a95b329c588832bc6a825f510da2f4bf2555368
Reviewed-Content-Hash: design/gdd/gear-item-database.md 6a79e0d13d6c0c35587ef5e32c5b7617bb807428
Reviewed-Content-Hash: design/gdd/settings-input.md e2352e4194de39a95a89f34e36e758bc2700a25f
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 3cf03b69015cd1a77a878f22618d49d29c5fd4c7
Reviewed-Content-Hash: design/gdd/game-concept.md 9575fa3b8e721823c815dd1750d82b8b10b89eaf
Reviewed-Content-Hash: design/game-brief.md 50dc6ce5ae4283ef7b7c16414c96c2d32d2db647

## Review — 2026-11-17 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean mode)
Blocking items: 0 | Recommended: 4
Summary: Third review, covering the second review's APPROVED verdict (0 blockers, 8 recommended; its log entry was never written) and the 8 revisions applied afterwards. All 8 are verified applied and consistent with Day, Night & Sleep, whose rule 8, overnight edge case, AC-17 and 4.25 s budget were edited to match. Queue-then-save closes the lost-day windows in a quit during the overnight or a scene load. The one design gap left is the line between a quit with nothing to save and a queued quit.
Prior verdict resolved: Yes (all 3 first-review blockers and all 8 second-review recommended items)
Findings:
- [RECOMMENDED] Rules 5/6: "a slot still Loading" exits at once but "a scene load" queues; Repack's area load and the post-Turn & Burn main-menu load are not placed, so a queued quit could re-save an unchanged game and demote the good backup
- [RECOMMENDED] Tuning Knobs / rule 6: the quit_wait_cap_s clock should stop while a Try again / Quit without saving notice is up
- [RECOMMENDED] Acceptance Criteria: AC-26 does not name the buttoned notice; no AC for a queued quit with a failed wake-up save, or a buttonless wake-up failure then a later quit
- [RECOMMENDED] Registry: the 20 KB player record budget (and possibly quit_wait_cap_s) is a cross-GDD constraint and is not registered
Reviewed-Content-Hash: design/gdd/save-load.md 69740d28765b12de6b2671c221f8344e552cfe2b
Reviewed-Content-Hash: design/registry/entities.yaml 28ef26aa2f19078a4399bb4a163acd36408b2862
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 1bdb7072f604ee558c7dea53e7f79f2abbed2f1e
Reviewed-Content-Hash: design/gdd/gear-item-database.md 6a79e0d13d6c0c35587ef5e32c5b7617bb807428
Reviewed-Content-Hash: design/gdd/settings-input.md f73341f3c98b31abfbabfca698b7a12ec80c9b6f
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 3cf03b69015cd1a77a878f22618d49d29c5fd4c7
Reviewed-Content-Hash: design/gdd/game-concept.md 9575fa3b8e721823c815dd1750d82b8b10b89eaf
Reviewed-Content-Hash: design/game-brief.md 50dc6ce5ae4283ef7b7c16414c96c2d32d2db647

## Review — 2026-12-01 (fourth review) — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 0 | Recommended: 4
Summary: Re-review after `/review-all-gdds` Run 3 (2026-11-30) set this GDD to Needs Revision for C3-01, and the first review since 2026-11-17, so it also covers the Scene Flow & Loading edits of 2026-11-23/24 marked "not re-reviewed" (rules 5, 6, 10 and 11; AC-8, AC-14, AC-33). The C3-01 fix holds: rule 18, Formula 1's note, the Edge Case and AC-34 defer an overnight joiner's record and any eviction until after the wake-up save. That agrees with Deliveries & Drop Box (a removed guest's boxed catches stay and are paid to the host at the next overnight) and Economy's host credit. The quit paths (queued for the overnight and a Travel; exit at once for a Repack, a Start before its first write, and back to the menu; exit unsaved for an aborted overnight or past `quit_wait_cap_s`) agree across rules 5 and 6, the States table, the Edge Cases and AC-8 and AC-33. The registry values match. Run in a session that did not write the fix.
Prior verdict resolved: Yes (C3-01; the 2026-11-17 item on where Repack's and the menu's loads sit is closed by rule 6)
Findings:
- [RECOMMENDED] Rule 18 / Formula 1 / Edge Cases / AC-34: "when the handover ends … before the fade up" did not name the joiner's slot against Day, Night & Sleep step 5's `place`. Fixed after approval (owner), together with Day, Night & Sleep rule 8: after the wake-up save and before step 5's wake, so step 5 places the joiner.
- [RECOMMENDED] Open Question 1: still read "Inventory is 12th" and undecided, though Inventory & Storage rules 1 and 2 make all its containers player state. Fixed after approval: Inventory's part marked answered; unlocked areas and ponds stay open for Pond & Area Travel.
- [RECOMMENDED] Carried from 2026-11-17, still open: whether the `quit_wait_cap_s` clock stops while a buttoned "Couldn't save" notice is up; no AC for a queued quit whose wake-up save fails (Edge Cases, Timing); AC-26 does not name the buttoned notice; the 20 KB record budget is not in the registry.
- [RECOMMENDED] Report Warnings still open: C3-06 (record over budget, no Open Question here), C3-07 (Drop Box section size, the 100 KB stand-in in AC-25), C3-10 (Scene Flow missing from Upstream), C-STALE (:82, :84, the 2026-11-17 bidirectional check). Left as report Warnings. C5-10's "first launch shows only New Sesh" is already fixed in UI Requirements and the Edge Cases.
- [NICE] Player Fantasy is absent (advisory at standard). Deliveries & Drop Box's "never inside the overnight" now means "never before the wake-up save"; the removal still sits inside the handover's black hold.
Reviewed-Content-Hash: design/gdd/save-load.md 2ff00ae938c662dc73ea595b50288839d6755883
Reviewed-Content-Hash: design/registry/entities.yaml 9764e113fa9c7bfe8ff3ec511a1d975cb8fc6ba1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/day-night-sleep.md a00d3b9454de5c2417138684d5a44154ebee125f
Reviewed-Content-Hash: design/gdd/deliveries-drop-box.md 2b45fc83afec66f8ac1a60b512710eba0901411d
Reviewed-Content-Hash: design/gdd/economy.md b7996218d1a00f8bd54ccf8f1a6f61c3fbd1584d
Reviewed-Content-Hash: design/gdd/inventory-storage.md 2004c0f619b2b41ac2a215ce256e31879cc5204f
Reviewed-Content-Hash: design/gdd/game-concept.md 43a33fab9084de9f4f702e1e31fa01815f9777b8
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-11-30.md ff1a2258481e8d63d998249e3a6957e0672e7913

## Review — 2026-12-01 (fifth review) — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 1 | Recommended: 5
Summary: Re-review of the W-1 edits made after the fourth review (rule 14 frozen absent records with a one-time catch-up, the overnight-joiner Edge Case, AC-35). They agree with Inventory & Storage rule 11 / AC-27, Hunger rules 14-15 / AC-32 and Day, Night & Sleep rule 8's note, and AC-35's arithmetic holds (50 - 20 = 30 above the floor of 12; four nights would give 12). But rule 14's "no overnight step touches" an absent record contradicts steps 2 and 3, which credit an absent dropper's Fishing Log (`fish_sold` raises `sold`, which prices a repeat Legendary; `item_received` unlocks Unc's stories). Revised the same day with the owner's decisions; awaiting re-review. Run in a session that did not write the W-1 edits.
Prior verdict resolved: Yes (the fourth review's two fixes stand; its carried items remain out of scope)
Findings:
- [BLOCKING] Rule 14: "no overnight step touches a guest record that is not in the session" contradicts steps 2 and 3 (Fishing Log & Unc rules 4 and 10, Economy rule 8, Deliveries & Drop Box rule 6). Fixed: only step 1's spoilage and step 4's `day_started` effects skip absent records; steps 2 and 3 still credit them (owner decision).
- [RECOMMENDED] Rule 16: a guest's leave during the overnight is not queued; one between step 4's day bump and Hunger's handler would get `left_day` = the new day with no charge. Fixed: they stay in the session for the handover and are copied after step 4, before the wake-up save; Edge Case and AC-36 added (owner decision).
- [RECOMMENDED] Rule 9: registration had no catch-up step, so rule 14 called Inventory and Hunger by name. Fixed: an optional catch-up step, run in overnight order (step 1's, then step 4's).
- [RECOMMENDED] AC-35: no case for a returning guest joining during steps 1-4 (double-charge risk). Fixed: added (`hunger` 30, not 12), plus the steps 2-3 credit case.
- [RECOMMENDED] Rules 8 and 11: the record's own fields were unlisted, and a missing or too-high `left_day` had no load rule. Fixed: rule 8 lists them; rule 11 sets either to `day_number` (no catch-up), with a warning for too-high; AC-36.
- [RECOMMENDED] Interactions: the Inventory, Hunger, Fishing Log and Day, Night & Sleep rows did not name the catch-up or the steps-2-3 credit. Fixed.
- [NICE] Applied: the catch-up sets `left_day` itself; a new record's `left_day` is its creation day.
- [OWED, other GDDs] Fishing Log & Unc: say whether `story_unlocked` for an absent guest raises anything player-facing (HUD); Day, Night & Sleep rule 8's note could cite rule 16's leave-during-the-overnight copy; Inventory rule 11 / Hunger rule 14 could name their catch-up step as registered with Save/Load rule 9.
Note: the save-load.md hash below is of the revised text, not the text that failed; the revisions are not yet reviewed, so a re-review is due even though this hash will match.
Reviewed-Content-Hash: design/gdd/save-load.md 79bf9c07e75a1f2ef0c8bd814ee04335beded37b
Reviewed-Content-Hash: design/registry/entities.yaml 9764e113fa9c7bfe8ff3ec511a1d975cb8fc6ba1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/inventory-storage.md 9570291dff36986b735f2135e18774b3b7f663d8
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md 4096f83a04065ec0d958a71539d77d1dad67b631
Reviewed-Content-Hash: design/gdd/day-night-sleep.md f7f967424209b4f997959f041ed4c5d9df568ad6
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 7e52126e5ed4d61e4a4528f60de17d15f03a410d
Reviewed-Content-Hash: design/gdd/economy.md b7996218d1a00f8bd54ccf8f1a6f61c3fbd1584d
Reviewed-Content-Hash: design/gdd/deliveries-drop-box.md 2b45fc83afec66f8ac1a60b512710eba0901411d
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md 87c197f08479e0eb7912b950a17662687ed6775b
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-12-01.md ba10142f00ebc10aa66be06ada16e36ff2255b64

## Review — 2026-12-02 (sixth review) — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 0 | Recommended: 2
Summary: Full re-review of the fifth review's revisions (the freshness check read UNCHANGED because the fifth entry stamped the revised text; ignored on purpose). Rule 14 (steps 1 and 4 freeze an absent record, steps 2 and 3 credit it), rule 9's catch-up steps in overnight order, rules 8 and 11, rule 16's after-step-4 copy, the new Edge Case, AC-35 and AC-36 agree with Inventory rule 11 / AC-27, Hunger rules 14-15 / Formula 4 / AC-32, Day, Night & Sleep rule 8 steps 1-5 and its note, Fishing Log rules 4 and 10, Economy rule 8 and its absent-guest Edge Cases, and Deliveries rules 5, 6 and 16. AC arithmetic holds (50 - 20 = 30; a double charge gives 10, floored to 12; Hunger AC-32 40 + 12 = 52, not 76). Registry values match. New: Day, Night & Sleep's leave-during-the-overnight Edge Case still describes the pre-revision rule 16. Run in a session that did not write the revisions.
Prior verdict resolved: Yes (the fifth review's blocker and all 5 recommended items verified applied)
Findings:
- [RECOMMENDED] Rules 16 and 18: a guest who joins during the overnight and leaves before their record is restored fell under rule 16's overnight clause as written, which would set `left_day` to the new day on a record steps 1 and 4 never touched and skip its catch-up. Fixed after approval (owner): the clause covers only a guest in the session when the handover began; such a leaver leaves the record untouched; a leave-and-rejoin within one overnight restores from the after-step-4 copy. Edge Cases and AC-36 extended.
- [RECOMMENDED] AC-35: the Drop Box case read as part of the first case ("also"), whose THEN says the record is unchanged though `sold` rises. Fixed after approval (owner): a separate GIVEN; Economy, Deliveries and Fishing Log added to "waits on".
- [NICE] Open: rule 8 could say `last_seen_s` and `left_day` are guest-only; rule 16 could say "before the wake-up save begins"; Cross-References and the Downstream row do not name Inventory, Hunger, Fishing Log, Economy and Deliveries for rule 14's catch-up and credit.
- [OWED, other GDDs] MUST FIX before the overnight is implemented: Day, Night & Sleep Edge Case "If a guest leaves during the overnight" (day-night-sleep.md:226) says the guest stops counting at once, is copied with that moment's `left_day`, and takes the missed step-4 charge in a catch-up; Save/Load rule 16 (owner decision 2026-12-01) keeps them in the session for the handover and copies them after step 4 with `left_day` the new day. Rewrite it to rule 16, and cite rule 16 in rule 8's note.
- [OWED, other GDDs] Carried from the fifth review: Fishing Log & Unc, whether `story_unlocked` for an absent guest raises anything player-facing; Inventory rule 11 / Hunger rule 14 could name their catch-up step as registered under Save/Load rule 9.
- [CARRIED, out of scope] C3-06, C3-07, C3-10, C-STALE (incl. the Fishing Log row's "daily reset at the new-day step", which now also reads as owing a catch-up step), the `quit_wait_cap_s` and AC-26 items.
Note: the save-load.md hash below is of the text after the two post-approval fixes (owner approved, not re-reviewed).
Reviewed-Content-Hash: design/gdd/save-load.md e92643189c39c13d7a4c3f8f0415ad332f08136a
Reviewed-Content-Hash: design/registry/entities.yaml 9764e113fa9c7bfe8ff3ec511a1d975cb8fc6ba1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/day-night-sleep.md f7f967424209b4f997959f041ed4c5d9df568ad6
Reviewed-Content-Hash: design/gdd/inventory-storage.md 9570291dff36986b735f2135e18774b3b7f663d8
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md 4096f83a04065ec0d958a71539d77d1dad67b631
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 7e52126e5ed4d61e4a4528f60de17d15f03a410d
Reviewed-Content-Hash: design/gdd/economy.md b7996218d1a00f8bd54ccf8f1a6f61c3fbd1584d
Reviewed-Content-Hash: design/gdd/deliveries-drop-box.md 2b45fc83afec66f8ac1a60b512710eba0901411d
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md 87c197f08479e0eb7912b950a17662687ed6775b
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-12-01.md ba10142f00ebc10aa66be06ada16e36ff2255b64
