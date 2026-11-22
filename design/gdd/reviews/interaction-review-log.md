# Review Log — Interaction (E)

## Review — 2026-11-17 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean)
Blocking items: 6 | Recommended: 6
Summary: A careful Core spec: every formula example and AC number recomputes, and the cited Player Controller, Settings & Input and Retro Rendering rules and values match. The blockers were precision gaps (a "Get out" press that could end a catch, no identity for "Get out" and "Get up", a rule 4 vs Formula 1 mismatch, a divide by zero at fade 0) and two dependency items. All six were revised the same day with owner decisions.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Rules 5 and 10 / Edge Cases: "Get out" at the berth could end a cast, bite or reel by accident (`at_berth` ignores paddle holds). Fixed (owner choice): "Get out" is Refused ("Line is out") while any paddle hold is up; Player Controller answers its `query`; States row, Edge Case, AC-25.
- [BLOCKING] Rules 5 and 12 / events: "Get out" and "Get up" had no `id`, so the lockout could not span "Go to bed" then "Get up". Fixed: `kayak_get_out`; "Get up" shares the bed's `id`; AC-13 extended.
- [BLOCKING] Rule 4 vs Formula 1: a nearer interactable between `reach_m` and the extended reach could replace a held target. Fixed: Formula 1 gates takeover on `reach_m`; AC-4 extended.
- [BLOCKING] Formula 3: undefined at `highlight_fade_s` = 0 (range includes 0, AC-19 expects a pop). Fixed: `a` set to 1 or 0 directly; AC-19 extended.
- [BLOCKING] Dependencies (C-06): Day, Night & Sleep listed Interaction as Hard, this GDD as Soft. Fixed (owner choice: soft both ways): DNS l.245, OQ7 closed.
- [BLOCKING] Dependencies (C-05): Player Controller ↔ Interaction cycle not declared. Fixed (owner choice: declare, relay resolution): systems index Circular Dependencies, Player Controller Interactions row and stale line.
- [RECOMMENDED] Rule 7 / AC-15 (C-14, S1): all ten objects are called "MVP interactables" but the shack interior and most owners are Vertical Slice or Alpha. Open: owner decision (MVP stand-ins or tiered rows).
- [RECOMMENDED] Rule 3: the 0.12 m sphere also collides with solids (a shelf edge blocks a target the view centre clears); the cast's exclusion of the player's own body is not stated. Open.
- [RECOMMENDED] Edge Cases: a guest sees a dimmed prompt on every glance at a shared object until the host answers, which contradicts "never surprises". Open.
- [RECOMMENDED] AC-17: tests UI scale 80% only; the range is 80–150%. Open.
- [RECOMMENDED] Acceptance Criteria: Game Feel's one-physics-step budget has no AC (AC-13's exact 0.25 s edge now uses a stepped test clock). Open.
- [RECOMMENDED] OQ1: Retro Rendering (Approved) defines no per-object tint parameter; add one before the first Interaction story. Open.
- [NICE] Player Fantasy and Tuning Knobs absent (advisory at standard; ranges sit in Formulas and Reference values); register `reach_m` and `use_lockout_s` if other systems read them.
Note: interaction.md is deliberately not stamped below; it was revised after this review, so the next /design-review sees it as NEW and runs in full.
Reviewed-Content-Hash: design/registry/entities.yaml 5b3f643852b53ba064bb4a5e38ab9a0b7a6b6abf
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/player-controller.md 576c542cd109eff06a9ac9ed9147a01663c29695
Reviewed-Content-Hash: design/gdd/settings-input.md 63d456e42b5db85c1228286eb4ab4ad1ae4b002a
Reviewed-Content-Hash: design/gdd/day-night-sleep.md d8b4537cc9398e0dddd8f2fcab39fd01d86d09b5
Reviewed-Content-Hash: design/gdd/retro-rendering.md d63a3754a9c62b3fc34b8c3146bcf9cab6ff8816
Reviewed-Content-Hash: design/gdd/game-concept.md 9575fa3b8e721823c815dd1750d82b8b10b89eaf

## Review — 2026-11-22 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L by the rubric (3 formulas, 11 dependency rows, a Multiplayer ADR likely); M in practice with stubbed owners; the index says S
Specialists: none (lean)
Blocking items: 4 | Recommended: 7
Summary: All six blockers of the 2026-11-17 review are confirmed fixed, and every cited Player Controller, Settings & Input, Day, Night & Sleep and Retro Rendering rule and value still matches. The four new blockers are interface and precision gaps, three of them caused by those GDDs changing since the first review (Retro Rendering rule 18 now defines the tint; Player Controller defines no change signal for "Get out"'s answer).
Prior verdict resolved: Yes (6 of 6 blockers; of 6 recommended, 1 closed by Retro Rendering rule 18, 1 half-fixed, 4 still open)
Findings:
- [BLOCKING] Rules 6, 7, 9: the bed needs three verbs while usable ("Sleep", "Go to bed", "Get up"), but `text` replaces the verb only on a dimmed prompt; no mechanism for a usable verb change.
- [BLOCKING] Rules 5, 9, AC-25: the `query` answer is cached until the owner signals, and Player Controller defines no change signal for `kayak_get_out`, so "Line is out" would stay after the last hold lets go.
- [BLOCKING] Interactions, Dependencies, Open Questions 1: seven places say Retro Rendering defines no per-object tint; its rule 18 (2026-11-22) does, and RR does the blend in linear light.
- [BLOCKING] AC-15: requires every rule 7 object in the home scene, but rule 7's MVP frame has five of the ten.
- [RECOMMENDED] Rule 3, Formula 1: the cast's collision mask is undefined (own body, other players, cast-blocking layer from Retro Rendering rule 13).
- [RECOMMENDED] Formula 3: colour space (linear) and the "levels" figures are wrong (about 3.5 display levels, not 4.8); a pale object's tint can fall under the dither's noise.
- [RECOMMENDED] Rule 9, AC-16: "Waiting for [names]" has no trigger; DNS shows it in the HUD and never makes the bed unusable.
- [RECOMMENDED] Edge Cases: a guest sees a dimmed prompt on every glance at a shared object until the host answers (owner decision).
- [RECOMMENDED] AC-17: UI scale 80% only; the range is 80–150%.
- [RECOMMENDED] Game Feel: the one-physics-step budget has no AC.
- [RECOMMENDED] Dependencies: Inventory & Storage is Soft but owns the Tackle Box and Cooler at MVP; Home & Dock Menus is Hard but arrives at Vertical Slice.
Note: interaction.md is deliberately not stamped below; it is revised after this review, so the next /design-review sees it as NEW and runs in full.
Reviewed-Content-Hash: design/registry/entities.yaml c8543a2d8bf555408f5df2e700a4dab07853f22b
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/player-controller.md 62325d456a6e64ea692c7d5d97962e63f27ee031
Reviewed-Content-Hash: design/gdd/settings-input.md 62a15a9b96e8e74f3a41ed9d4fc8599a814799fe
Reviewed-Content-Hash: design/gdd/day-night-sleep.md dfd3ca6f72afe0d25432d7eb1ca7f06a18921a7b
Reviewed-Content-Hash: design/gdd/retro-rendering.md 9d23ca4ed3f46aee1b8fdaf36bccf3ed5d064b51
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md 1a218db75ccfe8ec87b9840e3e7f567cd484ad1c
Reviewed-Content-Hash: design/art/art-bible.md c672bb8db5ffd7853f2ae61cd9ea87fccffe2492

## Review — 2026-11-22 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: M (3 formulas, 4 designed upstream systems, stubbed owners; a Multiplayer ADR only at Alpha)
Specialists: none (lean)
Blocking items: 0 | Recommended: 9
Summary: Third review. All 4 blockers of the second review are confirmed fixed (rule 6 `text` replaces the verb usable or not; `kayak_get_out` asked every step; Open Question 1 closed against Retro Rendering rule 18; AC-15 tiered), every cited Player Controller, Settings & Input, Day, Night & Sleep and Retro Rendering rule and value still matches, and every formula example recomputes. The remaining items were precision gaps, all applied after approval with two owner decisions; the status mismatch (GDD In Review, index Needs Revision) is closed with both set to Approved.
Prior verdict resolved: Yes (4 of 4 blockers; of 7 recommended, all 7 now applied)
Findings:
- [RECOMMENDED] Formula 3: tint levels were counted as if display-encoded; rule 18 blends in linear light (3.2 levels at 0.25, 1.3 at 0.1, 5.9 at 0.5; under 1 on a pale object). Applied: figures corrected, `base` linear, hue note on `highlight_colour`.
- [RECOMMENDED] AC-19: asserted the blended channel (Retro Rendering AC-33's job) while the qa note said it tests `a` and `w`. Applied: restated in `w`.
- [RECOMMENDED] Rule 3 / Formula 1: cast mask incomplete. Applied: own body and kayak excluded, rule 13's cast-blocking layer named, an interactable's own solid counts as that interactable.
- [RECOMMENDED] Rule 7: no `query` for the kayak's "Get in"; four kayaks in co-op. Applied (owner decision): Player Controller answers, always usable, own kayak only; a friend's kayak is solid and never a target; AC-7 extended, Edge Case added.
- [RECOMMENDED] Rules 6, 9, Interactions, Edge Cases, Cross-References: "Waiting for [names]" as a dimmed bed text has no trigger (DNS rule 5: bed usable at any hour; it is DNS's HUD line). Applied.
- [RECOMMENDED] Dependencies: Inventory & Storage owns the Tackle Box and Cooler at MVP but was Soft. Applied: Hard at MVP; Home & Dock Menus Hard from Vertical Slice.
- [RECOMMENDED] AC-17 / UI Requirements: UI scale 80% only, 16:10 untested, and whether the prompt follows UI scale was unstated. Applied.
- [RECOMMENDED] Game Feel: the one-physics-step budget had no AC. Applied: AC-26.
- [RECOMMENDED] Edge Cases: a guest saw a dimmed prompt on every glance at a shared object. Applied (owner decision): no prompt and no tint until the owner's first answer; rule 9, States, AC-16.
- [NICE] Overview gave the Map to Home & Dock Menus (rule 7: Pond & Area Travel); Edge Cases contradicted each other on the Suspended fade. Applied.
- [FOLLOW-UP] Other docs, for their owners (not edited): Player Controller Interactions row should add `query` for the own kayak, and its l.380 Dependencies row still says "Designed"; Day, Night & Sleep Interactions row l.83 still sends "Waiting for [names]" to Interaction; systems index row 19 lists Interaction as soft for Inventory & Storage.
Note: interaction.md is stamped after the fixes, so an unchanged re-run can reuse this verdict. The registry and game brief changed on disk during this review (a parallel Fishing Log session); neither touches Interaction, and their current versions are stamped.
Reviewed-Content-Hash: design/gdd/interaction.md 2577e8b8fe6088e1b848533e755f425008e6684a
Reviewed-Content-Hash: design/registry/entities.yaml 2e49e30d20f9fa1ee1b4b6306137b4e50bd66117
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/player-controller.md 62325d456a6e64ea692c7d5d97962e63f27ee031
Reviewed-Content-Hash: design/gdd/settings-input.md 62a15a9b96e8e74f3a41ed9d4fc8599a814799fe
Reviewed-Content-Hash: design/gdd/day-night-sleep.md dfd3ca6f72afe0d25432d7eb1ca7f06a18921a7b
Reviewed-Content-Hash: design/gdd/retro-rendering.md 9d23ca4ed3f46aee1b8fdaf36bccf3ed5d064b51
Reviewed-Content-Hash: design/game-brief.md c3868fbabd95aaf7ae6ad77012e4cfe1839bb767
