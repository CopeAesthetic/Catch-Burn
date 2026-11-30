# Review Log: Scene Flow & Loading

## Review — 2026-11-23 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean mode; no senior verdict)
Blocking items: 5 | Recommended: 7
Summary: Structure is complete (5/5 required sections) and every registry value and the Formula 1 arithmetic check out. The Start kind contradicts itself (what the screen shows in its Hold, whether it has a loading screen, where the intro skip lives), its intro has no length limit against hold_cap_s, and AC-9 contradicts the queued-quit rule. The overnight's place timing conflicts with Day, Night & Sleep rule 9, and the failure and watchdog paths are inconsistent between the state table and rule 14.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Detailed Design rules 4, 8, 10 / Edge Cases / Game Feel / AC-14, AC-15: Start's Hold shows black per rule 10 yet plays the intro; Start is a load kind with no loading screen; post-intro wait is black up to 60 s; intro skip via interact in Hold contradicts rule 8 (Cover only) and Open Question 7
- [BLOCKING] Formula 1 / rule 14: Start's Hold includes the intro, which has no length limit, so an intro of 60 s or more fails Start at hold_cap_s
- [BLOCKING] AC-9 vs rule 13 / Save/Load rule 6 / AC-23: a quit during Start's intro is queued, so the first save replaces the old slot unless the 10 s cap passes; AC-9 says the slot is untouched
- [BLOCKING] Rules 2 and 5 vs Day, Night & Sleep rule 9 / AC-11: place is in Hold before Reveal here, but at the start of the fade up in Day, Night & Sleep and AC-11, after its release
- [BLOCKING] States and Transitions vs rule 14: watchdog sends every kind to Failed with a load message, but rule 14 reveals non-load kinds anyway; a failed menu load after the area is freed has nowhere to reveal; Failed has no fade timing
- [RECOMMENDED] Edge Cases / rule 15 / AC-22: midnight cannot arrive mid-cutscene in solo because time stops in Cover; the forced-cancel trigger is co-op or a same-frame race only
- [RECOMMENDED] Acceptance Criteria: no criteria for the intro skip, Save/Load's Damaged-notice precedence, a missing entry-point id, a display-mode change in a cover, or a failed menu load
- [RECOMMENDED] AC-16, AC-3: state a 1-frame tolerance on all timing criteria; AC-3's before-input-is-read check is Integration, not Logic
- [RECOMMENDED] Formula 1 variables: skip_hold_s range 0.3-1.2 exceeds the load check's effective cap of 1.0 at pushoff_s or climbout_s 2.0
- [RECOMMENDED] Dependencies / Day, Night & Sleep rule 2: clock stops in every transition conflicts with Open Question 4 (co-op); scope the edit to solo
- [RECOMMENDED] Tuning Knobs (advisory): no consolidated table of the 6 registered values
- [RECOMMENDED] Open Question 2: the loading ADR must precede stories; rule 14 needs two scenes to coexist
Reviewed-Content-Hash: design/gdd/scene-flow-loading.md e037dcf0dd9cfaf5feb2d18d0a4d46f097b7c799
Reviewed-Content-Hash: design/registry/entities.yaml 78c41d4cc9324b88ea58b9b8d91c93303d0dcc15
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/save-load.md 608406a3df110a873bc4f639e19119a5253aefa2
Reviewed-Content-Hash: design/gdd/settings-input.md 454ac3bdc901b8a2c640448c4a39f9da6aa50856
Reviewed-Content-Hash: design/gdd/player-controller.md ca401bfbf96fdb7811f051566364185f8f1a86df
Reviewed-Content-Hash: design/gdd/day-night-sleep.md d394f4eecf6e260543ca5601a7ce802a6005116e
Reviewed-Content-Hash: design/gdd/retro-rendering.md 8c514e2553667eaf29a691e54db937f86a1de140
Reviewed-Content-Hash: design/gdd/hud-catch-banner.md f62696963066573adf6e4886cb10c4bd162dafab
Reviewed-Content-Hash: design/gdd/interaction.md 2415e044ed38dc23e8868f61bcaa9e72b078ede1
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md 2c9f835361452d1da5c70e60bce0375fffbf47fd

## Review — 2026-11-24 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean mode; no senior verdict)
Blocking items: 3 | Recommended: 11
Summary: The five blockers of the first review are fixed and every registry value and the Formula 1 arithmetic check out. Three internal contradictions remained: a Start load that fails while the intro plays has no state, the menu kind is a load kind in rule 14 and AC-30 but not in the rule 4 note, rule 13 or the state table, and rule 9 says every quit is queued where the Edge Cases, AC-23 and Save/Load rule 6 say it is not. All three were revised the same session after three owner decisions; the revised text has not been re-reviewed.
Prior verdict resolved: Yes for the five blocking items of the first review (the menu kind's watchdog was the residue, now blocking item 2 here)
Owner decisions 2026-11-24: a load failure reported before Hold is held until Hold begins (the intro is never cut); back to the menu is a load kind with no loading card and no minimum; a quit during back to the menu exits at once with nothing more written (owed edit 11, made to Save/Load rule 6). Proposed, extends the decision: a quit during the fade up of a failed Repack or Start exits at once, and during a failed Travel or an Aborted transition it follows the normal rules.
Findings:
- [BLOCKING] States and Transitions / rule 14 / Edge Cases: Start's level can fail during the intro (Cover) and the only failure row is Hold to Failed; resolved by holding the failure until Hold begins, plus an edge case and AC-31
- [BLOCKING] Rule 4 note / rule 10 / rule 13 / rule 14 / State table / Formula 1 / Edge Cases: the menu kind was a load kind in rule 14 and AC-30 but not elsewhere, so its watchdog result and Hold screen were undefined; resolved by classing it as a load kind with a black Hold and no minimum, Failed on report or at hold_cap_s, no load_started or load_finished; the Edge Case giving Start a load_min_s was also corrected
- [BLOCKING] Rule 9 vs Edge Cases / AC-23 / Save/Load rule 6: rule 9 queued every quit and the menu kind's quit was undefined; resolved by a per-kind rule 9, two Edge Cases, AC-32, and owed edit 11 to Save/Load rule 6
- [RECOMMENDED] Rules 5 and 12: place is "the last act" before release (rule 5) but Start saves after place (rule 12), which the text calls "exactly" the wake-up order (DNS rule 8 and AC-11 order it save, place, release)
- [RECOMMENDED] Edge Cases / AC-29: "Hold is one frame" for a Start whose level is already loaded ignores the first save written in that Hold
- [RECOMMENDED] Rules 1, 4, 13 and the AC fixtures: who performs the scene load (Scene Flow with a fake scene loader, or the owner who "reports" it) is unstated
- [RECOMMENDED] Rule 15 / Edge Cases / AC-22: the forced cancel cannot arrive mid-cutscene in solo because time stops (rule 7), so it is co-op or a same-frame race; the overnight falling due in a push-off's Hold or Reveal is undefined
- [RECOMMENDED] Settings & Input context table has no Cutscene / Loading to Main Menu row for the menu kind and for a failed Repack or Start
- [RECOMMENDED] AC-16, AC-2, AC-8 state no 1-frame tolerance; AC-3's before-input-is-read check is Integration, not Logic
- [RECOMMENDED] No AC for Save/Load's Damaged-notice precedence, a missing entry-point id, or a display-mode change during a cover
- [RECOMMENDED] Formula 1 / registry: skip_hold_s range 0.3-1.2 exceeds the load check's effective cap of 1.0 at a 2.0 s cutscene
- [RECOMMENDED] Dependencies / Day, Night & Sleep rule 2: the clock stops in every transition conflicts with its Open Question 8 (co-op); scope the edit to solo
- [RECOMMENDED] Tuning Knobs (advisory): no consolidated table of the 6 registered values
- [RECOMMENDED] Open Question 2: the loading ADR and a Core engine reference must precede stories; rule 14 needs two scenes to coexist
Reviewed-Content-Hash: design/gdd/scene-flow-loading.md not stamped (revised after this review; the next run must read it as CHANGED and review it in full)
Reviewed-Content-Hash: design/registry/entities.yaml 78c41d4cc9324b88ea58b9b8d91c93303d0dcc15
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/save-load.md ee5fc8a05ae0f00c6e3716fb21d675de353bf0dc
Reviewed-Content-Hash: design/gdd/settings-input.md 454ac3bdc901b8a2c640448c4a39f9da6aa50856
Reviewed-Content-Hash: design/gdd/player-controller.md ca401bfbf96fdb7811f051566364185f8f1a86df
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 7dc5464f95523eff91a36154f15d817136cfb92b
Reviewed-Content-Hash: design/gdd/retro-rendering.md 8c514e2553667eaf29a691e54db937f86a1de140
Reviewed-Content-Hash: design/gdd/hud-catch-banner.md f62696963066573adf6e4886cb10c4bd162dafab
Reviewed-Content-Hash: design/gdd/interaction.md 2415e044ed38dc23e8868f61bcaa9e72b078ede1
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md 2c9f835361452d1da5c70e60bce0375fffbf47fd

## Review — 2026-11-24 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean mode; no senior verdict)
Blocking items: 1 | Recommended: 15
Summary: The three blockers of the second review are resolved, and every registry value and the Formula 1 arithmetic check out. No new contradiction was found inside the GDD. One conflict with Save/Load remains: this GDD queues a quit during Repack's load (rules 9 and 13, AC-23, as Save/Load rule 6 does), while Save/Load rule 5 says a quit with no save in memory ("a slot still Loading") exits at once. It needs an owner decision.
Prior verdict resolved: Yes (all 3 blocking items of the second review)
Owner decisions 2026-11-24: a quit during Repack exits at once with nothing written; a failed first save of Start is treated as a failed wake-up save (notice after the fade up, play continues); a quit that lands while the first save is being written lets the write finish, then exits. All 16 findings were revised the same session; the revised text has not been re-reviewed. Proposed, not asked: Scene Flow performs the scene load and raises load_started at acceptance for Start and Travel and at Hold's first frame for Repack; the cancelled kind raises no transition_finished; skip_hold_s range 0.3-1.0; Interaction and Hunger are listed as not dependencies instead of editing their GDDs.
Findings:
- [BLOCKING] Rules 9 and 13 / AC-23 vs Save/Load rules 5 and 6: a quit during Repack's load is queued here and in Save/Load rule 6, but exits at once under rule 5's "a slot still Loading"; the queued quit would also re-save the loaded game and replace its backup with an identical copy
- [RECOMMENDED] Rule 12 / AC-9 vs Save/Load Edge Cases: a quit arriving while Start's first save is being written exits "with nothing written" here but finishes the running save in Save/Load; a failed first write has no rule and would hit the 60 s watchdog
- [RECOMMENDED] Rules 2, 13, 14: who performs the scene load and when load_started fires for Repack and Travel is unstated, so a quit during Travel's cutscene or Repack's fade is undefined
- [RECOMMENDED] Rules 6 and 14 / UI Requirements: a Failed outcome that returns to Gameplay (Travel, failed menu load) has no order for the context change and the HUD message, and the menu-kind message has no UI entry
- [RECOMMENDED] Rules 5 and 12: place is "the last act" before release, but Start's first save follows it, and "exactly as the wake-up order" is wrong (save, then place)
- [RECOMMENDED] Edge Cases / AC-29: "Hold is one frame" ignores the first save written in Hold
- [RECOMMENDED] Rule 15 / Edge Cases / AC-22: midnight cannot arrive mid-cutscene in solo because time stops; the cancelled push-off's owner and transition_finished are unspecified
- [RECOMMENDED] Acceptance Criteria / Edge Cases: no AC for the Start intro skip, Damaged-notice precedence, a missing entry-point id, a display-mode change in a cover or a Travel failure; "Loaded the backup" is a success filed under failure
- [RECOMMENDED] AC-2, AC-8, AC-16 state no 1-frame tolerance; AC-3 mixes Logic and Integration
- [RECOMMENDED] Formula 1 / registry: skip_hold_s range 0.3-1.2 exceeds the load check's effective cap of 1.0 at a 2.0 s cutscene
- [RECOMMENDED] Settings & Input: no explicit Cutscene / Loading to Main Menu row
- [RECOMMENDED] Day, Night & Sleep rule 2: the clock stops in every transition, unscoped to solo, against its Open Question 8
- [RECOMMENDED] Dependencies: Interaction and Hunger, Munchies & Drunk never name Scene Flow; "a quit that is not an exit" in rule 4 is unclear
- [RECOMMENDED] Tuning Knobs (advisory): no consolidated table of the 6 registered values
- [RECOMMENDED] Open Question 2: the loading ADR and a Core engine reference must precede stories
Reviewed-Content-Hash: design/gdd/scene-flow-loading.md 40a37a56c92d3aa8eff0eb8d740443ceee3b3333
Reviewed-Content-Hash: design/registry/entities.yaml 78c41d4cc9324b88ea58b9b8d91c93303d0dcc15
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/save-load.md 7f2bd68478a841ec0d9959f671b0f825fde06f7f
Reviewed-Content-Hash: design/gdd/settings-input.md 454ac3bdc901b8a2c640448c4a39f9da6aa50856
Reviewed-Content-Hash: design/gdd/player-controller.md ca401bfbf96fdb7811f051566364185f8f1a86df
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 7dc5464f95523eff91a36154f15d817136cfb92b
Reviewed-Content-Hash: design/gdd/retro-rendering.md 8c514e2553667eaf29a691e54db937f86a1de140
Reviewed-Content-Hash: design/gdd/hud-catch-banner.md f62696963066573adf6e4886cb10c4bd162dafab
Reviewed-Content-Hash: design/gdd/interaction.md 2415e044ed38dc23e8868f61bcaa9e72b078ede1
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md 2c9f835361452d1da5c70e60bce0375fffbf47fd
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md daab540bbf6afac6d77f119a7294b40a27301295
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md 05c1d26b8f7f7b6359860b69d84a0661bf2de2ff

## Review — 2026-11-24 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean mode; no senior verdict)
Blocking items: 2 | Recommended: 12
Summary: The one blocker of the third review is resolved, no contradiction remains inside the GDD, and every registry value and the Formula 1 arithmetic check out. Two blockers remained: AC-18's example (`skip_hold_s` 0.9 against a "half" of 1.25) would pass its own check, and the check can never fire inside the registered ranges; Save/Load rule 5 still queued a quit during back to the menu, against this GDD's rule 9 and Save/Load rule 6. Both were revised the same session with the 12 recommended items, after four owner decisions; the revised text has not been re-reviewed.
Prior verdict resolved: Yes (the 1 blocking item of the third review)
Owner decisions 2026-11-24: drop the `skip_hold_s` pair check, since the ranges already keep it under half the shortest cutscene (AC-18 rewritten); a backup promotion in a Repack is a copy, not a save, and a quit during it lets it finish; Start fades from the menu to black before the intro (no hard cut; adds one `cover_fade_s` to Start); a Travel's queued quit runs when the transition returns to Idle, saving the arrived area. Proposed, not asked: Main Menu & Intro releases Start's Hold and Save/Load releases Repack's; `load_min_s` range 0-5.0; the aborted overnight is not rolled back by this system; rule 7 scoped to solo; the `transition_time` output range 0.8-64.8.
Findings:
- [BLOCKING] AC-18 / Formula 1 load checks / Tuning Knobs: `skip_hold_s` 0.9 is below half of 2.5 (1.25) so the example passes; with ranges enforced the pair check cannot fail; resolved by dropping the check and rewriting AC-18
- [BLOCKING] Rule 9 vs Save/Load rule 5: rule 5 queued a quit in "a scene load that is not a Repack or a Start", which includes back to the menu; resolved by owed edit 16 to Save/Load rule 5
- [RECOMMENDED] Rule 9, Edge Cases, AC-8, AC-32 vs Save/Load rule 11: backup promotion is a write inside a Repack's Hold, against "nothing written"; resolved: not a save, a running copy finishes before an at-once exit, AC-32 extended
- [RECOMMENDED] Rules 1, 3, 12 / Formula 1 `owner_s`: Start and Repack have several contributors and one owner; resolved in rule 3 (who releases)
- [RECOMMENDED] Rule 4 / Overview / Game Feel: Start's intro began on the accepted frame, a hard cut from the menu; resolved with a fade first, AC-40
- [RECOMMENDED] Rules 9 and 13 / Save/Load rule 6: a Travel's quit queued until `load_finished` saves a player not yet placed; resolved: runs on return to Idle, after the placement
- [RECOMMENDED] Formula 1 output range / registry: 60.8 s at the cap ignored `lead_s` (Travel 64.8 s); resolved
- [RECOMMENDED] Rule 14: an aborted overnight had no statement on steps already applied; resolved: not rolled back, Day, Night & Sleep owns re-runs
- [RECOMMENDED] Interactions row, Last Verified, Summary: stale "(owed edit)", date and "costs no save"; resolved
- [RECOMMENDED] Game Feel: no AC for the 1-frame acknowledgment or the ring on the first frame; resolved with AC-40
- [RECOMMENDED] Tuning Knobs: `load_min_s` had no lower bound; resolved, 0-5.0
- [RECOMMENDED] Rule 7: time stops stated for co-op against Day, Night & Sleep Open Question 8; scoped to solo (Chill Meter's wording is left as is)
- [RECOMMENDED] Player Fantasy (advisory at standard): section absent; not added
- [RECOMMENDED] Open Question 2: the loading ADR and a Core engine reference must precede stories; unchanged
Reviewed-Content-Hash: design/gdd/scene-flow-loading.md not stamped (revised after this review; the next run must read it as CHANGED and review it in full)
Reviewed-Content-Hash: design/registry/entities.yaml not stamped (revised after this review)
Reviewed-Content-Hash: design/gdd/save-load.md not stamped (revised after this review)
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/settings-input.md 511eb9c7e373c3b762cfda55b5f34270f883917e
Reviewed-Content-Hash: design/gdd/player-controller.md ca401bfbf96fdb7811f051566364185f8f1a86df
Reviewed-Content-Hash: design/gdd/day-night-sleep.md ed7db8489371dd93f711098441de416e74d0cf59
Reviewed-Content-Hash: design/gdd/retro-rendering.md 8c514e2553667eaf29a691e54db937f86a1de140
Reviewed-Content-Hash: design/gdd/hud-catch-banner.md f62696963066573adf6e4886cb10c4bd162dafab
Reviewed-Content-Hash: design/gdd/interaction.md 2415e044ed38dc23e8868f61bcaa9e72b078ede1
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md 2c9f835361452d1da5c70e60bce0375fffbf47fd
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md daab540bbf6afac6d77f119a7294b40a27301295
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md 05c1d26b8f7f7b6359860b69d84a0661bf2de2ff

## Review — 2026-11-24 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean mode; no senior verdict)
Blocking items: 2 | Recommended: 8
Summary: The fourth review's revisions hold together inside the GDD, and every registry value and the Formula 1 arithmetic check out. Two blockers remained: the `load_min_s < hold_cap_s` pair check could never fire once `load_min_s` got its 0-5.0 range (the same defect as the fourth review's AC-18 blocker), and Save/Load's quit Edge Case, AC-8 and Dependencies row still ran a Travel's queued quit when the load finished, against its own rule 6 and this GDD's rule 9 and AC-23. Both blockers, 6 recommended items and both nice-to-haves were revised the same session after three owner decisions; the revised text has not been re-reviewed.
Prior verdict resolved: Yes (both blocking items of the fourth review)
Owner decisions 2026-11-24: the backup promotion runs when a Repack returns to Idle (`transition_finished`), never inside its Hold, so a Repack writes nothing; this system owns back to the menu's Hold and releases once the menu scene has loaded; a Travel's quit against the 10 s `quit_wait_cap_s` is recorded as Open Question 12 (Pond & Area Travel), with no rule change. Not revised: Player Fantasy (advisory) and Open Question 2 (the loading ADR).
Findings:
- [BLOCKING] AC-18 / Formula 1 load checks / Tuning Knobs / registry: the `load_min_s < hold_cap_s` pair check cannot fire inside the ranges (0-5.0 vs 20-120), and AC-18's first clause cannot be set up in range; resolved by dropping the check and rewriting AC-18
- [BLOCKING] Save/Load Edge Cases, AC-8, Dependencies row vs Save/Load rule 6 and rule 9 / AC-23 here: a Travel's queued quit ran when the load finished, before placement; resolved, it runs on `transition_finished` (owed edit 18)
- [RECOMMENDED] Save/Load rule 5 and States note: back to the menu missing from the exit-at-once list; "a quit during either waits" was stale; resolved (owed edit 18)
- [RECOMMENDED] Save/Load Acceptance Criteria: two ACs numbered AC-32; the added one renumbered AC-33 (owed edit 18)
- [RECOMMENDED] Rule 14 / Edge Cases / AC-19: a backup promoted in Hold made "Your save is untouched" false if the scene then failed; resolved by moving the promotion after the fade up (owed edit 19; AC-32 and AC-35 updated)
- [RECOMMENDED] Rule 3 / rule 4 table: back to the menu had no owner to call `release()`; resolved, this system owns it
- [RECOMMENDED] Rule 9 / Save/Load rule 6: a Travel's quit waiting for `transition_finished` can outlast the 10 s `quit_wait_cap_s` and exit unsaved; recorded as Open Question 12
- [RECOMMENDED] Rule 2 / States table / AC-9: Start's Cover (fade, intro, fade) and the menu fade missing; resolved
- [RECOMMENDED] Player Fantasy (advisory at standard): section absent; not added
- [RECOMMENDED] Open Question 2: the loading ADR and a Core engine reference must precede stories; unchanged
Reviewed-Content-Hash: design/gdd/scene-flow-loading.md not stamped (revised after this review; the next run must read it as CHANGED and review it in full)
Reviewed-Content-Hash: design/registry/entities.yaml not stamped (revised after this review)
Reviewed-Content-Hash: design/gdd/save-load.md not stamped (revised after this review)
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/settings-input.md 511eb9c7e373c3b762cfda55b5f34270f883917e
Reviewed-Content-Hash: design/gdd/player-controller.md ca401bfbf96fdb7811f051566364185f8f1a86df
Reviewed-Content-Hash: design/gdd/day-night-sleep.md ed7db8489371dd93f711098441de416e74d0cf59
Reviewed-Content-Hash: design/gdd/retro-rendering.md 8c514e2553667eaf29a691e54db937f86a1de140
Reviewed-Content-Hash: design/gdd/hud-catch-banner.md f62696963066573adf6e4886cb10c4bd162dafab
Reviewed-Content-Hash: design/gdd/interaction.md 2415e044ed38dc23e8868f61bcaa9e72b078ede1
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md 2c9f835361452d1da5c70e60bce0375fffbf47fd
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md daab540bbf6afac6d77f119a7294b40a27301295
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md 05c1d26b8f7f7b6359860b69d84a0661bf2de2ff

## Review — 2026-11-24 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean mode; no senior verdict)
Blocking items: 0 | Recommended: 7
Summary: Full read of the GDD against the registry, Save/Load, Settings & Input, Player Controller and Day, Night & Sleep. The fifth review's two blockers are resolved, no contradiction remains inside the GDD or against Save/Load, and every registry value and the Formula 1 arithmetic check out. What is left is cross-system edge paths (the Aborted outcome, an unnamed asker for back to the menu) and wording, none blocking.
Prior verdict resolved: Yes (both blocking items of the fifth review)
Findings:
- [RECOMMENDED] Rule 14 (Aborted) vs Player Controller and Day, Night & Sleep: neither Approved GDD handles an abort (no Boarding or Disembarking to On foot row; no re-run statement); add the owed edits or an Open Question
- [RECOMMENDED] Rule 4 / Overview / Interactions row: "Settings & Input (a forced exit)" is listed as asking for back to the menu, but Settings & Input rule 20 names only Turn & Burn; if any source has no Turn & Burn save, "Your game is saved" is false
- [RECOMMENDED] Rule 7: says the clock does not run in Hold, but the overnight's Hold runs Day, Night & Sleep's new-day step; the carve-out sits only in AC-4's parenthetical
- [RECOMMENDED] Edge Cases (queued quit) vs rule 14: a quit queued during an overnight that ends Aborted has no defined save
- [RECOMMENDED] Game Feel / Acceptance Criteria: "never silent or still" has no criterion (AC-25 checks name and picture only)
- [RECOMMENDED] Player Fantasy (advisory at standard): section absent; not added
- [RECOMMENDED] Open Question 2: the loading ADR and a Core engine reference must precede stories; unchanged
- [NICE-TO-HAVE] Formula 1: the "half the shortest skippable cutscene" bound assumes push-off and climb-out; record the 2.0 s floor for Start's intro and Travel's cutscene
- [NICE-TO-HAVE] Registry: `transition_time` output_range is at default knobs while AC-16 tests 0.2 s; say so in its note
Reviewed-Content-Hash: design/gdd/scene-flow-loading.md 12bd948307520223b81987af797d4d4c40229350
Reviewed-Content-Hash: design/registry/entities.yaml f1be8cbcbd24ab5bb623dcfe92d7bf62d5e021ad
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/save-load.md 5d52c2960d475a2ad173fa8e55c4357300456ffb
Reviewed-Content-Hash: design/gdd/settings-input.md 511eb9c7e373c3b762cfda55b5f34270f883917e
Reviewed-Content-Hash: design/gdd/player-controller.md ca401bfbf96fdb7811f051566364185f8f1a86df
Reviewed-Content-Hash: design/gdd/day-night-sleep.md ed7db8489371dd93f711098441de416e74d0cf59
Reviewed-Content-Hash: design/gdd/retro-rendering.md 8c514e2553667eaf29a691e54db937f86a1de140
Reviewed-Content-Hash: design/gdd/hud-catch-banner.md f62696963066573adf6e4886cb10c4bd162dafab
Reviewed-Content-Hash: design/gdd/interaction.md 2415e044ed38dc23e8868f61bcaa9e72b078ede1
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md 2c9f835361452d1da5c70e60bce0375fffbf47fd
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md daab540bbf6afac6d77f119a7294b40a27301295
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md 05c1d26b8f7f7b6359860b69d84a0661bf2de2ff
