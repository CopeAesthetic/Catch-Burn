# Lost Legends — Review Log

## Review — 2026-12-18 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean)
Blocking items: 2 | Recommended: 6
Summary: A tight design true to Pillars 1 and 2: it gates nothing, failing costs nothing, and it reuses existing systems instead of adding a mechanic. Every value checked against the registry and the owning GDDs matched (67 lines searched, no conflicts), and nearly every rule citation held. The two blockers were contract gaps, not design flaws: Ask Unc's `legend_route` needed data that no request carried, and a shared hit raised no event this system could hear.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Rule 11, AC-10, owed edit 1: Fishing Log rule 11 reads only the phone's Ask Unc request, but `legend_route` needs `key_strain`, which only this system computes and no request carried; the tip lines had no strain-name slot. Fixed (owner decision): this system publishes `legend_route(player, pond)` → key strain or none; the phone puts it in the request; Fishing Log's tip reads it with a strain-name slot; AC-10 tests only the query.
- [BLOCKING] Rules 4, 7, 12, owed edit 6: a shared hit arrives through Chill's `apply_shared_hit` call and raises no event, so the flag could neither rise nor lapse on a shared hit (a friend's joint of another strain left the flag up under the wrong strain). Fixed (owner decision): Chill owes `strain_in_effect_changed(player, strain)` for any cause; this system raises from it plus own `smoked`, and lapses on it (a change to none is left to `sobered`/`reset`).
- [RECOMMENDED] Rules 3, 7; Formula 1; OQ 2–3: aligned with the Pond & Area Travel draft — `pond_changed(old, new)` replaces `left_pond`; current pond is world state per session; the home level counts as the home pond (OQ3 answered provisionally); pond order is Travel's 1–4 (OQ2 answered provisionally); the order's load check is owed to Travel. Applied.
- [RECOMMENDED] Edge Cases: a one-pond slice save keeps `area:north_east`, so in Alpha all four North East Legends open at 9 fish and Unc's message never comes. Applied as an accepted edge case (owner decision: pre-Alpha saves are not expected to carry).
- [RECOMMENDED] Rule 14, AC-13, Edge Cases: `debug_lost_legend_due` was called a command and a toggle; it is now a dev-only command not registered in release builds. Applied.
- [RECOMMENDED] Formula 2 cost note: the "9 to 17 stops, 10 to 19 s" upper bound was a Legendary's (8 pulls), not a Legend's; hit size is 100 mg with the starting One Hitter. Corrected. Applied.
- [RECOMMENDED] AC-5, AC-16: AC-5's "reported as spent" was ambiguous; AC-16 did not check that no line shows on `reset` or `pond_changed`. Applied.
- [RECOMMENDED] Owed edit 13: the brief's Progression paragraph still opens "hidden until all 288"; the owed edit now covers it. Applied (to the owed-edit list only; the brief is not edited).
- [NICE-TO-HAVE] Tuning Knobs section added ("none"); flag table gains Due(p, debug); AC-18 added (concentrate raises like flower; one own hit raising both events emits one raise). Applied. Player Fantasy stays absent (advisory at standard; Game Feel covers it).
Revisions: all 2 blockers, 6 recommended and 3 nice-to-have items applied 2026-12-18 in the review session with the owner's approval; not re-reviewed.
Receipt note: `design/gdd/lost-legends.md` is deliberately not stamped. It was revised after this verdict, so stamping it would let the next run mistake the revised document for the one that failed; with no stamp the next run reads it as NEW and does a full re-review.
Reviewed-Content-Hash: design/registry/entities.yaml 9764e113fa9c7bfe8ff3ec511a1d975cb8fc6ba1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md c2c1c4d875edb7f03a8743e10b8b20d9e1a102ef
Reviewed-Content-Hash: design/gdd/bite-timing.md 2f9dcb608b90c2d01b3941a4c57a0532cc06605d
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 5f12a4bac2676c4cdb3d19bb8b75f172f141d239
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 078e3d303c5d16854a1d1053f6da73e742496ee4
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md ddee1f07e773ff0dc13ef084b9fbe426b9d87cc6
Reviewed-Content-Hash: design/gdd/reel-in-needle.md 5c0316bca78f7ac33e4ace35b224d1d7a0b76a45
Reviewed-Content-Hash: design/gdd/save-load.md d5fa90a02b241000e05fdc6b36e5fb192fd01674
Reviewed-Content-Hash: design/gdd/economy.md 620539341328f06922af5dbe34ae3a2026190c35
Reviewed-Content-Hash: design/gdd/hud-catch-banner.md 6b17c73c0d7282f17ae8bb5ba0d38ba4fcb21843
Reviewed-Content-Hash: design/game-brief.md 6e82e5b4b167ea957bcc2d2223a42db015fee0f8
Reviewed-Content-Hash: design/gdd/pond-area-travel.md 47da8bbd48b10596742e2c83b59f62310d31c0c8

## Review — 2026-12-20 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode; independent reviewer agent, fresh context)
Blocking items: 1 | Recommended: 6
Summary: The revision closed both prior blockers coherently (shared hits through `strain_in_effect_changed`; Ask Unc's route from a published `legend_route`), and every registry value matches. One new blocker came from a sibling written in parallel: Flip Phone & FishMail (revised 2026-12-19) owns the event-to-text mapping and already sends an Unc text on `area_completed`, so rule 11's "ask the phone to deliver" and AC-10 meant a missing API or a double text. The recommended items fixed stale cross-references (the phone's Ask Unc tuple, Cosmetics' Legend photos, the Strains slice wording, sibling statuses) and two ACs that `tests/unit` cannot run.
Prior verdict resolved: Yes (2/2 blockers, 6/6 recommended, 3/3 nice-to-have)
Findings:
- [BLOCKING] Detailed Design, rule 11 / AC-10: the "they're awake" request conflicts with Flip Phone rule 21 (applied 2026-12-20, owner decision: the riddles ride on Unc's `area_completed` text; this system publishes `legend_riddle_ids(area)`)
- [RECOMMENDED] Dependencies, owed edit 11: `legend_route` as the Ask Unc request's seventh field (applied; taken by Flip Phone the same day)
- [RECOMMENDED] Detailed Design, rule 9 / OQ 7: Cosmetics' Legend photos and set piece (applied)
- [RECOMMENDED] Detailed Design, rule 14 / owed edit 2: debug toggle "from Alpha"; Strains rule 14's one-pond wording (applied)
- [RECOMMENDED] Dependencies: stale sibling statuses and owed edits 10, 12 (applied)
- [RECOMMENDED] Acceptance Criteria, AC-13: release build injected as `is_release` (applied)
- [RECOMMENDED] Acceptance Criteria, AC-12: no file I/O (applied)
- [NICE-TO-HAVE] rule 6 Bite Timing outcomes; rule 7 two lapse reasons; AC-2 moves to Travel (applied)
Reviewed-Content-Hash: design/registry/entities.yaml 9764e113fa9c7bfe8ff3ec511a1d975cb8fc6ba1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md c2c1c4d875edb7f03a8743e10b8b20d9e1a102ef
Reviewed-Content-Hash: design/gdd/bite-timing.md 2f9dcb608b90c2d01b3941a4c57a0532cc06605d
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 5f12a4bac2676c4cdb3d19bb8b75f172f141d239
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 078e3d303c5d16854a1d1053f6da73e742496ee4
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md ddee1f07e773ff0dc13ef084b9fbe426b9d87cc6
Reviewed-Content-Hash: design/gdd/reel-in-needle.md 5c0316bca78f7ac33e4ace35b224d1d7a0b76a45
Reviewed-Content-Hash: design/gdd/save-load.md d5fa90a02b241000e05fdc6b36e5fb192fd01674
Reviewed-Content-Hash: design/gdd/economy.md 620539341328f06922af5dbe34ae3a2026190c35
Reviewed-Content-Hash: design/gdd/hud-catch-banner.md 6b17c73c0d7282f17ae8bb5ba0d38ba4fcb21843
Reviewed-Content-Hash: design/game-brief.md 6e82e5b4b167ea957bcc2d2223a42db015fee0f8
Reviewed-Content-Hash: design/gdd/inventory-storage.md 940fcfa8e98285f1159ea44328fa27e5352f4765
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 285d735d74b7e794499ba7ba95fed356706b70a9
Reviewed-Content-Hash: design/catch-n-burn/content-areas-fish-strains.md 97bf12165da48899589d88a7f54cd42121a0be6f

> lost-legends.md is left unstamped on purpose: it was revised after this verdict, so the next run must do a full re-review. The in-flux siblings (Travel, Flip Phone, Multiplayer, Cosmetics, the systems index) are also left out, since they change in this same pass.

## Review — 2026-12-20 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean mode; independent reviewer agent, fresh context)
Blocking items: 0 | Recommended: 5
Summary: The 2026-12-20 revision closes the blocker exactly as the owner decided: the "they're awake" riddles ride on the Flip Phone's single Unc text for a live `area_completed`, and this system only publishes `legend_riddle_ids(area)`. `legend_route` as the Ask Unc request's seventh field reads the same here and in Flip Phone rule 10 and AC-17. All 17 registry-value lines match, Travel's revised rule 1 and AC-1 carry the order load check, and no sibling contradicts it apart from owed edits it already lists. The five recommended items were wording and test precision.
Prior verdict resolved: Yes (1/1 blocking, 6/6 recommended, 3/3 nice-to-have)
Findings:
- [RECOMMENDED] Rule 11: Ask Unc's tip is chosen by Fishing Log Formula 3, not guaranteed (applied after approval)
- [RECOMMENDED] Rule 11 / AC-10: riddle id format, content source, load refusal (applied after approval)
- [RECOMMENDED] Dependencies: Flip Phone row carries `legend_riddle_ids`; status wording (applied after approval)
- [RECOMMENDED] AC-11: the guest case drives the Chill stub (applied after approval)
- [RECOMMENDED] Owed edit 14 stale (applied after approval)
- [NICE-TO-HAVE] header dates; Cross-References rows; rule 7's overnight lapse reason (applied after approval)
Reviewed-Content-Hash: design/gdd/lost-legends.md 8752d44095021bd84228721b449c7e2ecc4e919c
Reviewed-Content-Hash: design/registry/entities.yaml 9764e113fa9c7bfe8ff3ec511a1d975cb8fc6ba1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 078e3d303c5d16854a1d1053f6da73e742496ee4
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md ddee1f07e773ff0dc13ef084b9fbe426b9d87cc6
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md c2c1c4d875edb7f03a8743e10b8b20d9e1a102ef
Reviewed-Content-Hash: design/gdd/bite-timing.md 2f9dcb608b90c2d01b3941a4c57a0532cc06605d

> The lost-legends.md hash is of the document as approved. The fixes above were applied after this APPROVED verdict and are not re-reviewed (the project's usual pattern). Siblings still in this pass (Flip Phone, Travel, Cosmetics, Multiplayer, the index) are left out.
