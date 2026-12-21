# Review Log — Pond & Area Travel (`design/gdd/pond-area-travel.md`)

## Review — 2026-12-18 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L (2 formulas, ~10 upstream and ~9 downstream systems, an ADR-0007 amendment)
Specialists: none (lean mode)
Blocking items: 1 | Recommended: 7
Summary: A solid, well cross-referenced GDD; every registry value it restates matches (prices, `warn2_lead_s`, `paddle_max_base`, walk speed, 9/36). One internal contradiction blocked: rule 14 said the current pond changes only on a trip, while the overnight wake (rule 12) and a Repack (rule 15) also change it, leaving `pond_changed` undefined for Chill Meter's and Lost Legends' listeners. The Multiplayer draft contradicts two owner-approved co-op rules; the owner kept Travel's side of both.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Detailed Design rule 14: contradicts rules 12 and 15 on when the current pond changes and when `pond_changed` fires — FIXED (three placements named; trip and wake raise it, a load does not; AC-12 extended)
- [RECOMMENDED] Formulas, Formula 1: output range 990 m should be 880 m; "below about 56 s" should be 55 s — FIXED
- [RECOMMENDED] Detailed Design rule 10: "prompt range" undefined — FIXED (Player Controller `at_berth`, Formula 8)
- [RECOMMENDED] Detailed Design rule 6: Buy confirm (Game Feel owner decision) missing from the rule and AC-5 — FIXED
- [RECOMMENDED] Formulas, Formula 1: "Travel takes no game time" holds in solo only; co-op depends on Multiplayer's clock rule — FIXED (provisional note)
- [RECOMMENDED] Acceptance Criteria: no AC for Joe's four area states or co-op Fly; AC-18 omitted Fly — FIXED (AC-23, AC-24; AC-18 and the edge case now include Fly)
- [RECOMMENDED] Dependencies / Interactions: Lost Legends also reads `pond_changed` and the pond order — FIXED
- [RECOMMENDED] Tuning Knobs (advisory at standard): section missing; load check's 5 s margin hard-coded — FIXED (section added; margin named `last_call_margin_s`)
- [ADVISORY] Player Fantasy (advisory at standard): absent — OWNER-DECLINED (Game Feel carries the intent)
- [CROSS-DOC] Multiplayer draft: host-only buying from the host's wallet vs Travel rule 16 — owner kept Travel's rule; owed to Multiplayer (GDD owed item 9)
- [CROSS-DOC] Multiplayer draft: `travel_grace_s` vs Travel's refusal while anyone has a fish on — owner kept Travel's refusal; owed to Multiplayer (owed item 9)
- [CROSS-DOC] Flip Phone draft: guest Turn & Burn labelled "Head home", colliding with the put-in prompt — owed (owed item 10)
- [NICE-TO-HAVE] Fly on foot elsewhere on the home level; default for a save with no `travel` section; capsize-and-hit margin true only at default `warn2_lead_s` — open
Revisions applied 2026-12-18 in the review session (owner-approved "Revise now"); Status set to In Review, awaiting re-review.
Receipt note: the target GDD is deliberately NOT stamped, because it was revised after this review, so the next `/design-review` runs in full. Cross-document files read:
Reviewed-Content-Hash: design/registry/entities.yaml 9764e113fa9c7bfe8ff3ec511a1d975cb8fc6ba1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/economy.md 620539341328f06922af5dbe34ae3a2026190c35
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 078e3d303c5d16854a1d1053f6da73e742496ee4
Reviewed-Content-Hash: design/gdd/scene-flow-loading.md 4f62d2de4dc28388290660abb20c0cbe11fd5659
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 285d735d74b7e794499ba7ba95fed356706b70a9
Reviewed-Content-Hash: design/gdd/player-controller.md 0823e7b9657dd67c97f40bfdf5f5b6b9b86c71dd
Reviewed-Content-Hash: design/gdd/save-load.md d5fa90a02b241000e05fdc6b36e5fb192fd01674
Reviewed-Content-Hash: design/gdd/interaction.md 2064aa698337be41de905471110d5a99cb9341a3
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md c2c1c4d875edb7f03a8743e10b8b20d9e1a102ef
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md a9cf4c9e9e5f108fe78098f91be2ff0b5e8a8764
Reviewed-Content-Hash: design/gdd/inventory-storage.md 940fcfa8e98285f1159ea44328fa27e5352f4765
Reviewed-Content-Hash: design/gdd/game-concept.md c2414760c0fc3e1571dd87e24b62dd6d49ab93ea
Reviewed-Content-Hash: design/game-brief.md 6e82e5b4b167ea957bcc2d2223a42db015fee0f8
Reviewed-Content-Hash: design/catch-n-burn/content-areas-fish-strains.md 97bf12165da48899589d88a7f54cd42121a0be6f
Reviewed-Content-Hash: design/gdd/multiplayer.md 67da29ac66aefa1e5005d1c06a9022d2616b17c5
Reviewed-Content-Hash: design/gdd/lost-legends.md 99b34964c5abe94c1ad8ef117dce3024ae2f0448
Reviewed-Content-Hash: design/gdd/flip-phone-fishmail.md f0818576f636bc61326121bea448e2011f7794d1

## Review — 2026-12-20 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean mode; independent reviewer agent, fresh context)
Blocking items: 2 | Recommended: 11
Summary: All eight prior findings were fixed (two small leftovers: AC-9's "prompt range" and owed item 4's "+ 5"), and every registry value the GDD restates matches (66 lines searched, 0 conflicts). Two blockers were Travel restating other approved GDDs wrongly: rule 12 and an edge case treated a blackout as an overnight that can happen on a pond level (against Hunger, Munchies & Drunk rules 12–13), and an edge case said Scene Flow rule 15 cancels a Travel's cutscene. The main design gap was co-op: "a trip waits for every catch" could keep a party out past "Last call".
Prior verdict resolved: Yes (8/8; 2 leftovers logged as R9 and R10)
Findings:
- [BLOCKING] Detailed Design rule 12 / Edge Cases: a blackout is not an overnight and cannot happen on a pond level (applied 2026-12-20)
- [BLOCKING] Edge Cases: a Travel is not cancelled by the overnight; the overnight waits for `transition_finished` (applied; owed note to Scene Flow rule 15)
- [RECOMMENDED] Edge Cases / rule 11 / AC-18: co-op party stranded past "Last call" (applied, owner decision 2026-12-20: the trip is held, no new casts while held, starts when no one has a fish on; owed to Multiplayer rule 13, Casting & Tangle, HUD)
- [RECOMMENDED] Rule 14: the overnight sets the home pond in its Hold so the wake-up save names it; AC-12 (applied)
- [RECOMMENDED] Rule 14: a load's area and pond wording (applied)
- [RECOMMENDED] Rules 10 and 16: Head home refused during a paddle hold; a guest's dimmed prompt at a put-in (applied)
- [RECOMMENDED] Rule 13: Fly allowed only On foot (applied)
- [RECOMMENDED] Dependencies: stale sibling statuses; owed items 9 and 10 done (applied)
- [RECOMMENDED] Rule 1 / AC-1 / owed item 11: Lost Legends' pond-order load check (applied)
- [RECOMMENDED] Interactions: Go's outcome published for Home & Dock Menus rule 13 (applied)
- [RECOMMENDED] AC-9 `at_berth` wording (applied)
- [RECOMMENDED] Owed item 4 `last_call_margin_s` (applied)
- [RECOMMENDED] Formula 1 notes: Drunk gives no movement hook (applied)
- [NICE-TO-HAVE] 8 items (cash-line wording, capsize margin at minimum, per-area `reach_max_m`, area reorder, Fly guest wording, Tackle Box wording, no-`travel`-section default, AC numbering) — not applied; open for a later pass
Reviewed-Content-Hash: design/registry/entities.yaml 9764e113fa9c7bfe8ff3ec511a1d975cb8fc6ba1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/player-controller.md 0823e7b9657dd67c97f40bfdf5f5b6b9b86c71dd
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md a9cf4c9e9e5f108fe78098f91be2ff0b5e8a8764
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 285d735d74b7e794499ba7ba95fed356706b70a9
Reviewed-Content-Hash: design/gdd/scene-flow-loading.md 4f62d2de4dc28388290660abb20c0cbe11fd5659
Reviewed-Content-Hash: design/gdd/economy.md 620539341328f06922af5dbe34ae3a2026190c35
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 078e3d303c5d16854a1d1053f6da73e742496ee4
Reviewed-Content-Hash: design/gdd/save-load.md d5fa90a02b241000e05fdc6b36e5fb192fd01674
Reviewed-Content-Hash: design/gdd/interaction.md 2064aa698337be41de905471110d5a99cb9341a3
Reviewed-Content-Hash: design/game-brief.md 6e82e5b4b167ea957bcc2d2223a42db015fee0f8
Reviewed-Content-Hash: design/gdd/game-concept.md c2414760c0fc3e1571dd87e24b62dd6d49ab93ea
Reviewed-Content-Hash: design/catch-n-burn/content-areas-fish-strains.md 97bf12165da48899589d88a7f54cd42121a0be6f

> pond-area-travel.md is left unstamped: it was revised after this verdict, so the next run does a full re-review. Siblings revised in this same pass (Multiplayer, Flip Phone, Lost Legends, Home & Dock Menus) are left out.

## Review — 2026-12-20 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean mode; independent reviewer agent, fresh context)
Blocking items: 0 | Recommended: 9
Summary: All 13 findings from the second review are resolved: the blackout and Scene Flow rule 15 blockers check out against Hunger rule 12 and Scene Flow rule 15, the owner's held-trip decision reads the same in Travel and Multiplayer rule 13, and every registry value matches (53 lines, 0 conflicts). The remaining gaps sat around the new held trip (no Held state, no `held` outcome for Home & Dock rule 13, a same-frame race with the midnight overnight, waiting lines still biting), rule 14's self-contradiction on when the overnight raises `pond_changed`, the overnight's home-level load order and failure path, and three stale owed entries.
Prior verdict resolved: Yes (13/13; one leftover logged as R1)
Findings:
- [RECOMMENDED] Rule 14: when the overnight raises `pond_changed` (applied after approval)
- [RECOMMENDED] States: Held state and its transitions (applied after approval)
- [RECOMMENDED] Interactions: Go's outcome gains `held` (applied after approval)
- [RECOMMENDED] Edge case: a held trip never starts during the midnight grace (applied after approval)
- [RECOMMENDED] Waiting lines while held — owner decision 2026-12-20: no waiting line reaches FISH ON; owed item 15 to Bite Timing (applied after approval)
- [RECOMMENDED] Owed item 2: home-level load before the wake-up save; owner decision 2026-12-20: a failed load keeps the day and goes to the menu (applied after approval)
- [RECOMMENDED] AC-18: overnight drop, midnight case, Home & Dock outcome, no bite while held (applied after approval)
- [RECOMMENDED] Owed items 9, 11 and the Lost Legends dependency row out of date (applied after approval)
- [RECOMMENDED] Owed item 14: Flip Phone's Fly places (done the same day in Flip Phone rule 11)
- [NICE-TO-HAVE] Header dates; `travel_price` referenced_by (applied after approval). Index Home & Dock status (synced in this pass); Multiplayer line 382 wording (Multiplayer's); the 8 older nice-to-haves (still open)
Reviewed-Content-Hash: design/gdd/pond-area-travel.md febc9d9a47568ab42ff67cb5c9ffc36971cd7559
Reviewed-Content-Hash: design/registry/entities.yaml 9764e113fa9c7bfe8ff3ec511a1d975cb8fc6ba1
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/scene-flow-loading.md 4f62d2de4dc28388290660abb20c0cbe11fd5659
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md a9cf4c9e9e5f108fe78098f91be2ff0b5e8a8764
Reviewed-Content-Hash: design/gdd/day-night-sleep.md 285d735d74b7e794499ba7ba95fed356706b70a9
Reviewed-Content-Hash: design/gdd/interaction.md 2064aa698337be41de905471110d5a99cb9341a3
Reviewed-Content-Hash: design/gdd/player-controller.md 0823e7b9657dd67c97f40bfdf5f5b6b9b86c71dd

> The pond-area-travel.md hash is of the document as approved; the fixes above were applied after this APPROVED verdict and are not re-reviewed. Siblings still in this pass are left out.
