# Review Log — Day, Night & Sleep

## Review — 2026-11-17 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean mode)
Blocking items: 4 | Recommended: 10
Summary: The design is sound and consistent with the brief, the concept, Settings & Input, Fish Database and Gear. The four blockers were specification defects: wrong numbers in Formula 2 and AC-4, a grace rule written against an interface (`time_until_catch_ends`) that no upstream system can supply, a state machine with no Paused-during-grace path, and contradictory overnight timing. All four were revised the same day, so the document differs from the version reviewed.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Formula 2 / AC-4: `warn2_hour` at `day_length_s` 1440 is 23.25, not 23.5; the `night_start_hour` (16.5–22.5) and `warn2_hour` (21.0–23.625) ranges were wrong, so some in-range knob pairs are refused by the load check. Fixed: AC-4, both ranges, the load-check paragraph, and AC-5 (720 / 300 refusal).
- [BLOCKING] Rule 6 / Formula 3 / AC-9: `time_until_catch_ends` is not supplied by any upstream system and was not in the Interactions table; a catch began at the hook-set, so a bite inside the 1.5 s FISH ON window at midnight got no grace. Fixed (owner choice "from the bite"): per-player `catch_in_progress` flag plus a game-time grace timer; Formula 3, Interactions, Dependencies, AC-9.
- [BLOCKING] States / rule 6: a solo Settings pause during Midnight Grace was unspecified, so a real-time grace timer could cancel a frozen catch. Fixed: the grace runs on game time; Midnight Grace ↔ Paused rows, an edge case, and an AC-9 clause.
- [BLOCKING] Game Feel / AC-22: the parts sum to 3.25 s but the cap said 4.0 s, and "fully black" included the fades. Fixed (owner choice "cap at 3.25 s"): Game Feel wording (steps 1–4 under the hold, step 5 during the fade up) and AC-22 rewritten.
- [RECOMMENDED] Rule 4 / co-op: a player in bed gets neither warning and can get up after Night with no warning; show the latest missed warning once on getting up.
- [RECOMMENDED] Dependencies: a Core system reads `catch_in_progress` from Gameplay systems while Bite Timing reads `is_night` back, a soft loop; invert so the catch systems push a flag, and update index row 3's soft links.
- [RECOMMENDED] Rule 2 / co-op: whose Cutscene / Loading context stops the host clock (the kayak push-off) is unstated; a guest's context should never stop it.
- [RECOMMENDED] Warnings vs travel: ponds 2–4 are separate levels and The Drop Box is in the shack; require `warn1_lead_s` to cover the worst-case return trip and assign it to Scene Flow and level design as an Open Question.
- [RECOMMENDED] Cross-document drift: Settings & Input rule 17 and its dependency table list "spoilage" as running on game time (here it happens only at the overnight); the concept (line 270) and the brief still mark night-without-shade, slower bites and bed-at-any-hour as PROPOSED.
- [RECOMMENDED] Formula 1 example: at `day_length_s` 1440 an in-game hour is 80 s, not 75 s.
- [RECOMMENDED] Registry and index: register `day_length_s`, `warn1_lead_s`, `warn2_lead_s`, `midnight_grace_s`; set the index estimate (S) against the L scope signal; add this system to the rows for Chill, Retro Rendering, HUD, Flip Phone and Player Controller; update the progress tracker.
- [RECOMMENDED] Rule 10: state that no save is written during the overnight (AC-17 relies on it), and whether `phase_changed` fires on load.
- [RECOMMENDED] Visual/Audio: the "two in-game hours" Dawn and Dusk blend holds only at the defaults (Dusk is 0.5 to 2.75 hours across the day-length range); define the blend by fraction of the phase.
- [RECOMMENDED] Tuning Knobs and Player Fantasy sections absent (advisory at `standard`); a Tuning Knobs section is the place for the interplay constraints (warn lead vs return time, grace vs needle length, day length vs economy).
- [NICE] AC-21 "differ" could be a colour-delta threshold; ask Bite Timing to cap its night multiplier so the last three minutes are not also the slowest bites.
Note: the GDD's own hash is deliberately not stamped below. The file was revised after this review, so the next `/design-review` must read it as NEW and run in full.
Reviewed-Content-Hash: design/registry/entities.yaml 6d69f176ab1984e2db7ff77ad031cc11559dfc9c
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md 9575fa3b8e721823c815dd1750d82b8b10b89eaf
Reviewed-Content-Hash: design/game-brief.md 50dc6ce5ae4283ef7b7c16414c96c2d32d2db647
Reviewed-Content-Hash: design/gdd/settings-input.md fd61fc07df24b4d53768cf21a00e1a700f2a2800
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 3cf03b69015cd1a77a878f22618d49d29c5fd4c7
Reviewed-Content-Hash: design/gdd/gear-item-database.md 6a79e0d13d6c0c35587ef5e32c5b7617bb807428
Reviewed-Content-Hash: design/art/art-bible.md 4acf62dd6dd561cdd0470a8d195238df1c7f39e3
Reviewed-Content-Hash: design/gdd/systems-index.md 80ee3f1b4f4879e9c77fcb4ab33636caae806bb6

## Review — 2026-11-17 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean mode)
Blocking items: 0 | Recommended: 11
Summary: Second review, in a fresh session. All four first-review blockers verified resolved (Formula 2 and AC-4/AC-5 numbers recomputed at 720, 1080 and 1440; the pushed `catch_in_progress` flag; the Midnight Grace ↔ Paused rows; the 4.25 s overnight cap). Every worked number reproduces except one carried-over example. None of the first review's ten recommended items was applied, so most carry forward; the closest to a defect is the rule 2 vs rule 7 co-op clock contradiction, which lives in the Alpha-tier path.
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] Rule 2 / rule 7: the clock stops in Cutscene / Loading, but "in co-op nothing here ever pauses"; whose context counts, and what "unless Scene Flow says otherwise" means, are unstated (carried).
- [RECOMMENDED] Rule 4 / Open Questions: `warn1_lead_s` is not tied to the worst-case return trip to the shack's Drop Box; no Open Question or tuning constraint (carried).
- [RECOMMENDED] Rule 3 / rule 8: whether `phase_changed` fires at the new-day step (Night to Dawn) and on load is unspecified; AC-4 covers only in-day boundaries; a mid-day load shares the shack placement with the wake (Save/Load rule 7) (carried, widened).
- [RECOMMENDED] Rule 4 / co-op: a player in bed gets neither warning and can get up in Night having seen none; show the latest missed warning once (carried).
- [RECOMMENDED] Registry and index: register `day_length_s`, `warn1_lead_s`, `warn2_lead_s`, `midnight_grace_s`, `dawn_end_hour`, `dusk_start_hour`; index estimate is S against L; row 3 omits the catch systems the Quick reference lists; Chill, HUD, Flip Phone and Player Controller do not list this system (carried).
- [RECOMMENDED] Formula 1 example: at `day_length_s` 1440 an in-game hour is 80 s, not 75 s (carried).
- [RECOMMENDED] Rule 6 / Formula 3 / Visual-Audio / Game Feel: Midnight Grace has no player-facing cue before a needle fight is cut; rule 6 ("at that moment") and Formula 3 (every frame) disagree on a catch that starts after 24:00 (new).
- [RECOMMENDED] Settings & Input rule 17 and its dependency row still list spoilage as running on game time; the brief and concept do not record night-without-shade, slower night bites or bed-at-any-hour (carried).
- [RECOMMENDED] Visual/Audio: the "two in-game hours" Dawn and Dusk blend holds only at the defaults; define by fraction of the phase or defer to Retro Rendering Formula 3 (carried).
- [RECOMMENDED] Tuning Knobs and Player Fantasy absent (advisory at `standard`); Tuning Knobs is the place for the interplay constraints (carried).
- [RECOMMENDED] Acceptance criteria: AC-9's "waits for the catch like any other" has no number; AC-7 "longer" and AC-21 "differ" need thresholds; AC-12's log omits the wake-up save (partly carried).
- [NICE] Save/Load row "Flows in" omits the loaded values; solo-to-co-op join while Settings is open; bed use with `catch_in_progress`; AC-4 exact float hits; Bite Timing night-multiplier cap.
Reviewed-Content-Hash: design/gdd/day-night-sleep.md d1cb6f473bab9174ff38dd428610c191aaefd203
Reviewed-Content-Hash: design/registry/entities.yaml 28ef26aa2f19078a4399bb4a163acd36408b2862
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/game-concept.md 9575fa3b8e721823c815dd1750d82b8b10b89eaf
Reviewed-Content-Hash: design/game-brief.md 50dc6ce5ae4283ef7b7c16414c96c2d32d2db647
Reviewed-Content-Hash: design/gdd/settings-input.md f73341f3c98b31abfbabfca698b7a12ec80c9b6f
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 3cf03b69015cd1a77a878f22618d49d29c5fd4c7
Reviewed-Content-Hash: design/gdd/gear-item-database.md 6a79e0d13d6c0c35587ef5e32c5b7617bb807428
Reviewed-Content-Hash: design/gdd/retro-rendering.md 91ce9287f88819f9b250c291b60247006fdec0de
Reviewed-Content-Hash: design/gdd/save-load.md 69740d28765b12de6b2671c221f8344e552cfe2b
Reviewed-Content-Hash: design/art/art-bible.md c672bb8db5ffd7853f2ae61cd9ea87fccffe2492
Reviewed-Content-Hash: design/gdd/systems-index.md 112363cee2fe0fa8ab311b58570f75c27eec338d

## Review — 2026-11-22 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean mode)
Blocking items: 0 | Recommended: 17
Summary: Third review, a re-approval after `/review-all-gdds` 2026-11-17 set the GDD to Needs Revision. Today's cross-review edits hold together: rule 7's In Bed (`lie_down` / `get_up`) matches Player Controller rule 22, the SB exit and the D-19 "in bed" line are in the rules, AC-11 and the HUD rows, rule 8's MVP Cutscene / Loading entry (C-07) matches the Dependencies row, and Player Controller (Upstream) and Interaction (Soft both ways) agree with their own GDDs. The registry search found no conflict. The gaps the new edits left (no input for the SB exit, a stale Scene Flow Interactions row, the wake's fade) and three carried mechanical items were fixed with the owner's OK, and five carried design items became Open Questions 8–12. Open Question 1 was closed by Player Controller rule 17's per-slot wake point.
Prior verdict resolved: Yes (re-approval; the four cross-review edits verified)
Findings:
- [RECOMMENDED] Rule 7 / Interactions / States: the SB exit had no input (PC row "Flows in: —") and no In Bed (waiting) → Running row. Fixed: PC's published state as an input, a transition row, rule 7 sentence.
- [RECOMMENDED] Interactions: the Scene Flow row still had Scene Flow starting the context and owning the shack placement, against rule 8 (C-07) and PC's `place`. Fixed (and the Dependencies row's placement wording).
- [RECOMMENDED] Rule 9 / Game Feel: a fade inside `place` would break the 4.25 s cap. Fixed: the wake's `place` runs on black with no fade of its own (PC rule 17 now says `place` never fades).
- [RECOMMENDED] Quick reference: omitted Player Controller (soft). Fixed.
- [RECOMMENDED] Acceptance Criteria: no AC for the D-19 waiting / "in bed" lines. Fixed: AC-23 (UI, waits on HUD and Multiplayer).
- [RECOMMENDED] Open Questions: OQ1 stale against PC's player slots. Closed: PC rule 17 gives one wake point per slot.
- [RECOMMENDED] Formula 1 example: 75 s per hour at 1440 should be 80 s. Fixed (carried).
- [RECOMMENDED] Visual/Audio: the Dawn/Dusk blend was "two in-game hours". Fixed: across the whole phase, following Retro Rendering Formula 3 (carried).
- [RECOMMENDED] AC-9 "like any other" and AC-12's log without the wake-up save. Fixed (carried).
- [RECOMMENDED] Rule 2 co-op context and clock; `warn1_lead_s` vs the return trip; `phase_changed` at the new day and on load; missed warnings in bed; Midnight Grace cue and post-24:00 bites. Recorded as Open Questions 8–12 (carried).
- [RECOMMENDED] Index: estimate S against scope L. Fixed (row 4 of the design-order table). Still open: index rows 11, 25, 26 (Chill, Flip Phone, HUD) do not list this system (carried; outside this session's edit scope).
- [RECOMMENDED] Brief line 135 still marks night without shade, slower night bites and bed at any hour as [PROPOSED]; Settings & Input rule 17 and its line 454 still list spoilage as running on game time (carried; other documents).
- [RECOMMENDED] Tuning Knobs and Player Fantasy absent (advisory at `standard`; carried).
- [RECOMMENDED] AC-7 "longer" and AC-21 "differ" have no thresholds (carried; the numbers belong to Bite Timing and Retro Rendering).
- [RECOMMENDED] Cross-GDD: Player Controller line 111 (its list of readers of its published state) omits Day, Night & Sleep, which needs it for the SB exit. For the Player Controller owner.
Reviewed-Content-Hash: design/gdd/day-night-sleep.md dfd3ca6f72afe0d25432d7eb1ca7f06a18921a7b
Reviewed-Content-Hash: design/registry/entities.yaml 5b3f643852b53ba064bb4a5e38ab9a0b7a6b6abf
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/player-controller.md 62325d456a6e64ea692c7d5d97962e63f27ee031
Reviewed-Content-Hash: design/gdd/interaction.md f614a5e583bf9e8310e1a1706b07583ef34b756b
Reviewed-Content-Hash: design/gdd/settings-input.md 62a15a9b96e8e74f3a41ed9d4fc8599a814799fe
Reviewed-Content-Hash: design/game-brief.md 1a218db75ccfe8ec87b9840e3e7f567cd484ad1c
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/gdd/gdd-cross-review-2026-11-17.md d1192ce59076874af13d5f0964980e877f570f6b
Reviewed-Content-Hash: design/gdd/systems-index.md 35292696851abbe2372a6733b1a4b865929c64d2
