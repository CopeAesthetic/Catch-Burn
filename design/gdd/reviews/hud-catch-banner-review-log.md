# Review Log — HUD & Catch Banner

## Review — 2026-11-23 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L (the systems index says M; producer to verify)
Specialists: none (lean)
Blocking items: 3 | Recommended: 9
Summary: A sound presentation layer: it decides nothing about play, the priority and queue model is clear, and every cross-system event name, signature and value matches its owner (registry search found no conflicts). The three blockers were small contradictions in the text: an AC-7 arithmetic slip, the Inventory event order in rule 11, and the undefined Settings / Rebind Capture contexts in rule 5. All three and seven of the nine recommended items were revised the same day (owner decisions 2026-11-23: a changed cash or stringer restarts the hold only; Settings and Rebind Capture keep the HUD drawn; every banner a Midnight Grace landing raised is held to the wake; the late head-home cue is not raised for a player in bed).
Prior verdict resolved: First review
Findings:
- [BLOCKING] Acceptance Criteria (AC-7): "fully faded at t = 5.8" contradicts the States table (a change restarts Holding only); correct end is 5.4. Fixed: AC-7 reads 5.4, rule 7 says restart the hold only.
- [BLOCKING] Detailed Rules 11: said `catch_kept` and `catch_let_go` follow the landing "in that order"; Inventory emits `catch_let_go(bumped)` then `catch_kept` on a bump. Fixed: the three cases are listed.
- [BLOCKING] Detailed Rules 5: Settings and Rebind Capture were not covered, so opening Settings could clear every queue. Fixed: the HUD stays drawn and clears nothing there; edge case and AC-5 added.
- [RECOMMENDED] Detailed Rules 15: solo-only wording, and companion unlock / milestone banners from a grace landing were dropped unstated. Fixed: every banner that landing raised is held; a part-shown banner restarts; AC-14 extended.
- [RECOMMENDED] Detailed Rules 7: "Both are also shown" (cash and stringer) against the stringer-only table and AC-7. Fixed: the stringer count only.
- [RECOMMENDED] Detailed Rules 12: eviction order for an arriving unlock banner and the unbounded catch overflow. Fixed: rank catch > unlock > milestone, overflow bounded by pace of play; AC-11 extended.
- [RECOMMENDED] Acceptance Criteria (AC-2): "pixel-identical apart from the values shown" could not be run. Fixed: same fake values in both runs, difference 0.
- [RECOMMENDED] Acceptance Criteria: missing criteria. Fixed: `stringer_full` line (AC-10), priority 1 drop rule (AC-9), quip repeat (new AC-22), short-name fallback and tag wrap (new AC-23).
- [RECOMMENDED] Detailed Rules 14 / Formula 2: the late head-home cue for a player in bed was unspecified. Fixed: suppressed in bed (`in_bed` added); AC-13 extended.
- [RECOMMENDED] Formula 3: chevron count used float floor. Fixed: integer division.
- [RECOMMENDED] Formula 3: hook-set window "at least 1.5 s" against Bite Timing's 1.0–2.0 s base range. Fixed: reworded.
- [RECOMMENDED] Player Fantasy and Tuning Knobs: advisory at `standard`, not added; knobs sit in Formula 4 and "Other timings".
Receipt: the GDD's own hash is not stamped, because it was revised after this review; the next run must be a full re-review. The files this review read for cross-document facts:
Reviewed-Content-Hash: design/registry/entities.yaml 8436ce4fc2d98eea114e97f162ef0055aa79047a
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/inventory-storage.md 3cc08deeb24488084785b875355d415ba2b57511
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 7e52126e5ed4d61e4a4528f60de17d15f03a410d
Reviewed-Content-Hash: design/gdd/day-night-sleep.md fbe8d410fcc8c98b4b7967b514aa7d9b558ee90a
Reviewed-Content-Hash: design/gdd/settings-input.md 35579f145783d413833db4b5042461cddbd6aa8e
Reviewed-Content-Hash: design/gdd/reel-in-needle.md 091951cc1c821b7c3700aa727365a355c585ffa4
Reviewed-Content-Hash: design/gdd/bite-timing.md 150ed71def56da93e551b3c7593e38329644ad7f
Reviewed-Content-Hash: design/gdd/economy.md d11e98b45d514bf5de215cd756a2204622fadd0f
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md 80830884144bb8f5067fae5411f376ec89aa99ef
Reviewed-Content-Hash: design/art/art-bible.md c672bb8db5ffd7853f2ae61cd9ea87fccffe2492
Reviewed-Content-Hash: design/game-brief.md 2c9f835361452d1da5c70e60bce0375fffbf47fd
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0

## Review — 2026-11-23 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L (the systems index says M; producer to verify)
Specialists: none (lean)
Blocking items: 2 | Recommended: 9
Summary: A second full review, after the first review's three blockers were fixed (AC-7 arithmetic, Inventory event order, Settings and Rebind Capture contexts; all verified resolved). Event names, signatures and values again match their owners, and the brief and art bible agree with the presentation (sober anchor, slashed lower-third, Broadcast Navy). Two new contradictions were found: the reserved prompt slot's position against Interaction's `prompt_y_frac` 0.62, and an undefined banner order within one landing. All of both and the nine recommended items were revised the same day (owner decisions 2026-11-23: the HUD follows Interaction's prompt band; no aiming mark at the MVP; `capsized` gets a priority 3 message; a catch landed in the Midnight Grace always shows "Didn't keep till morning.").
Prior verdict resolved: Yes (NEEDS REVISION, 3 blockers, all resolved)
Findings:
- [BLOCKING] UI Requirements / Interactions: the prompt slot was "Bottom centre", but Interaction draws its prompt at `prompt_y_frac` 0.62 (0.55 to 0.75), in the same band as the HUD's centre-lower cues and message line. Fixed: a reserved prompt band at 0.55 to 0.75 of the window height, the fishing cues below it, the message line at the bottom centre; owed edit to Interaction recorded.
- [BLOCKING] Detailed Rules 11 / 12: the catch banner is queued at the end of the frame while unlock and milestone banners queue on arrival, so the milestone would show first, against AC-11, AC-14 and Formula 4's example. Fixed: a landing's banners are queued catch first, then the rest in event order; AC-11 reworded.
- [RECOMMENDED] Detailed Rules 11 / Edge Cases / AC-21: "a catch can carry all three tags" cannot happen (Fishing Log: a first catch is never a PB). Fixed: at most two in play, the layout still handles three; AC-21 and AC-23 reworded.
- [RECOMMENDED] Detailed Rules (rules 4, 9): an aiming mark and a capsize message were left to this system by Player Controller and Interaction but never decided. Fixed: no aiming mark at the MVP (Open Question 8); `capsized` is a priority 3 message (AC-24); owed edits to Player Controller recorded.
- [RECOMMENDED] Formula 2: `head_home_full` read as a level condition, so a load with a full stringer in the Kayak state would raise a cue against rule 5. Fixed: evaluated only on `catch_kept`; AC-13 extended.
- [RECOMMENDED] Detailed Rules 15: the quip of a grace catch shown live in co-op was unspecified. Fixed: always "Didn't keep till morning."; AC-14 extended.
- [RECOMMENDED] Detailed Rules 7 / States / AC-7: a change during a fade-out was undefined. Fixed: snaps back to full opacity and holds; AC-7 extended.
- [RECOMMENDED] Formula 3: "1.5 to 2.0 s at the shipped data" was not supported by Bite Timing or the registry. Fixed: never below the base, gear only lengthens it.
- [RECOMMENDED] Formula 4: `hold(b)` ignored the shortened hold of an overflow catch banner. Fixed.
- [RECOMMENDED] Dependencies: Save/Load does not name this system though it draws in the reserved corner. Recorded as owed edit 10 (not yet made; Interaction and Player Controller are items 8 and 9).
- [RECOMMENDED] Detailed Rules 10 / Edge Cases: message dedup was by identical text. Fixed: by string-table id.
- [NICE] Rule 5 now says Settings keeps the HUD drawn when opened from play. Not done: stale "inferred" wording in the systems index (l.60, l.178), a PB showing the same rounded weight, a queued hint outliving its line state, a consolidated Tuning Knobs table.
Receipt: the GDD's own hash is not stamped, because it was revised after this review; the next run must be a full re-review. The files this review read for cross-document facts:
Reviewed-Content-Hash: design/registry/entities.yaml 8436ce4fc2d98eea114e97f162ef0055aa79047a
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/inventory-storage.md 3cc08deeb24488084785b875355d415ba2b57511
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 7e52126e5ed4d61e4a4528f60de17d15f03a410d
Reviewed-Content-Hash: design/gdd/day-night-sleep.md fbe8d410fcc8c98b4b7967b514aa7d9b558ee90a
Reviewed-Content-Hash: design/gdd/settings-input.md 35579f145783d413833db4b5042461cddbd6aa8e
Reviewed-Content-Hash: design/gdd/reel-in-needle.md 091951cc1c821b7c3700aa727365a355c585ffa4
Reviewed-Content-Hash: design/gdd/bite-timing.md 150ed71def56da93e551b3c7593e38329644ad7f
Reviewed-Content-Hash: design/gdd/economy.md d11e98b45d514bf5de215cd756a2204622fadd0f
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md 80830884144bb8f5067fae5411f376ec89aa99ef
Reviewed-Content-Hash: design/gdd/interaction.md a47b200cc871f194ea3482d8844b31a600c94bda
Reviewed-Content-Hash: design/gdd/player-controller.md b8c9b83f6707ad26779860049a9696d1213331bd
Reviewed-Content-Hash: design/gdd/save-load.md 43b96f4d88dc3615994c490e88432911afb60d36
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md 6f448b02128c75083330cbd99c15375cb06b002f
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md 05c1d26b8f7f7b6359860b69d84a0661bf2de2ff
Reviewed-Content-Hash: design/gdd/casting-tangle.md 269e7d28a72e8928cab849712a053a0108fb1914
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md bae9b2681958527bebe9094abd26b027c4ffbda8
Reviewed-Content-Hash: design/art/art-bible.md c672bb8db5ffd7853f2ae61cd9ea87fccffe2492
Reviewed-Content-Hash: design/game-brief.md 2c9f835361452d1da5c70e60bce0375fffbf47fd

## Review — 2026-11-23 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L (the systems index says M; producer to verify)
Specialists: none (lean)
Blocking items: 1 | Recommended: 8
Summary: A third full review, after the second review's two blockers were fixed (prompt band against Interaction's `prompt_y_frac`, banner order within a landing; both verified resolved). Event names, signatures and values again match their owners (all 123 registry entry names searched, no conflicts). One new defect: the message queue deduplicated only against the showing message, so a mashed refusal could stack copies. The blocker and all eight recommended items were revised the same day (owner decisions 2026-11-23: the banner is capped at 40% of the width so it never meets the centre cues; the grace quip "Didn't keep till morning." goes only on catches that go on the stringer).
Prior verdict resolved: Yes (NEEDS REVISION, 2 blockers, all resolved)
Findings:
- [BLOCKING] Detailed Rules 10 / AC-9: "mashing a refused input never stacks copies" held only for the showing message; a copy arriving while an identical one waited in the queue stacked. Fixed: a queued duplicate is dropped, the arriving message competes for a full queue's drop slot, edge case and AC-9 case added.
- [RECOMMENDED] UI Requirements / Detailed Rules 11 / AC-4: the lower-third banner could not fit left of the centre-lower cues at UI scale 150% and could meet the cast-power bar. Fixed: `banner_max_width_frac` 0.40, anchored left, never over a cue; the UX spec checks the fit (Open Question 2).
- [RECOMMENDED] Detailed Rules 7 / States / AC-7: a single change had two possible end times (3.8 s or 3.4 s). Fixed: the hold is counted from the change; AC-7 case added.
- [RECOMMENDED] Formula 2 example: "sells two ... lands a third (5/5 again)" is 4/5. Fixed: lands two more.
- [RECOMMENDED] Detailed Rules 15 / Edge Cases / AC-14: the grace quip on junk and a Lost Legend contradicted "Photographed and released". Fixed: stringer catches only; AC-14 case added.
- [RECOMMENDED] UI Requirements: the top-left row said "Always" for the chosen kind, which rule 7 shows on change. Fixed.
- [RECOMMENDED] Interactions / Dependencies: `catch_cancelled` (closes the gauge at once) was not listed. Fixed.
- [RECOMMENDED] AC-2: pixel-identical captures of animated parts were not deterministic. Fixed: fixed fake clock, same frame.
- [RECOMMENDED] Edits owed to Approved GDDs: items 8 to 10 (Interaction, Player Controller, Save/Load) are still not made; systems-index l.60, 103 and 178 still say "(inferred)". Not done: they touch other Approved GDDs.
- [NICE] A PB can show the same rounded weight; a queued hint can outlive its line state; no consolidated Tuning Knobs table or Player Fantasy (advisory at standard); a dropped unlock banner is never shown (say The Guy's menu marks the strain new). Not done.
Receipt: the GDD's own hash is not stamped, because it was revised after this review; the next run must be a full re-review. The files this review read for cross-document facts:
Reviewed-Content-Hash: design/registry/entities.yaml 8436ce4fc2d98eea114e97f162ef0055aa79047a
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/inventory-storage.md 3cc08deeb24488084785b875355d415ba2b57511
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 7e52126e5ed4d61e4a4528f60de17d15f03a410d
Reviewed-Content-Hash: design/gdd/day-night-sleep.md fbe8d410fcc8c98b4b7967b514aa7d9b558ee90a
Reviewed-Content-Hash: design/gdd/settings-input.md 35579f145783d413833db4b5042461cddbd6aa8e
Reviewed-Content-Hash: design/gdd/reel-in-needle.md 091951cc1c821b7c3700aa727365a355c585ffa4
Reviewed-Content-Hash: design/gdd/bite-timing.md 150ed71def56da93e551b3c7593e38329644ad7f
Reviewed-Content-Hash: design/gdd/economy.md d11e98b45d514bf5de215cd756a2204622fadd0f
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md 80830884144bb8f5067fae5411f376ec89aa99ef
Reviewed-Content-Hash: design/gdd/interaction.md a47b200cc871f194ea3482d8844b31a600c94bda
Reviewed-Content-Hash: design/gdd/player-controller.md b8c9b83f6707ad26779860049a9696d1213331bd
Reviewed-Content-Hash: design/gdd/save-load.md 43b96f4d88dc3615994c490e88432911afb60d36
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md 6f448b02128c75083330cbd99c15375cb06b002f
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md 05c1d26b8f7f7b6359860b69d84a0661bf2de2ff
Reviewed-Content-Hash: design/gdd/casting-tangle.md 269e7d28a72e8928cab849712a053a0108fb1914
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md bae9b2681958527bebe9094abd26b027c4ffbda8
Reviewed-Content-Hash: design/gdd/retro-rendering.md bcce0855366cf41389b28bf89366359e7855c555
Reviewed-Content-Hash: design/art/art-bible.md c672bb8db5ffd7853f2ae61cd9ea87fccffe2492
Reviewed-Content-Hash: design/game-brief.md 2c9f835361452d1da5c70e60bce0375fffbf47fd
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0

## Review — 2026-11-23 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L (the systems index says M; producer to verify)
Specialists: none (lean)
Blocking items: 2 | Recommended: 7
Summary: A fourth full review, after the third review's blocker was fixed (queued duplicate messages; verified resolved, with all eight recommended items). Event names, signatures and values again match their owners (all 123 registry entry names searched, no conflicts). Two new defects: the grace-quip rule said junk takes no slot, against Inventory rule 4 (junk takes a slot and never spoils), and the "Lower third" zone overlapped the reserved prompt band. Both and seven recommended items were revised the same day (owner decisions 2026-11-23: the late "Head home" cue is Kayak-only; the midnight-grace line stays up until the catch ends; the banner zone is the "Lower band", 0.78 to 1.0 of the window height; the owed edits to Interaction, Player Controller, Save/Load and the systems index were made).
Prior verdict resolved: Yes (NEEDS REVISION, 1 blocker, resolved)
Findings:
- [BLOCKING] Detailed Rules 15 / Edge Cases / AC-14: "neither takes a slot or spoils" is wrong for junk (Inventory rule 4: junk takes a slot, never spoils), and "when the catch goes on the stringer" would give an old boot "Didn't keep till morning.". Fixed: the quip is for a fish that goes on the stringer; junk's stringer line stated (rule 11, Edge Cases, AC-10, AC-14).
- [BLOCKING] UI Requirements / AC-4: the "Lower third" zone (0.667 to 1.0) overlapped the prompt band (0.55 to 0.75) that no element may enter, and AC-4 had no rectangles to check. Fixed: renamed "Lower band", extents 0.78 to 1.0 stated, AC-4 waits on the UX spec for rectangles.
- [RECOMMENDED] Dependencies: owed edits 8 to 10 still not made after three reviews. Fixed: made in Interaction, Player Controller and Save/Load.
- [RECOMMENDED] Systems index: "(inferred)" on rows l.60 and l.103. Fixed.
- [RECOMMENDED] Formula 2 / Detailed Rules 14: the late cue had no Kayak condition. Fixed: Kayak-only (`in_bed` variable dropped, implied); AC-13 extended.
- [RECOMMENDED] Detailed Rules 9 / 15: the grace line held 2.5 s against a grace of up to 45 s. Fixed: held until the catch ends; AC-14 extended.
- [RECOMMENDED] Formula 4: `banner_wait(k)` and `k` had no consumer. Fixed: removed.
- [RECOMMENDED] Edge Cases: a Lost Legend's NEW tag unstated. Fixed.
- [RECOMMENDED] Acceptance Criteria: no criterion for "no aiming mark". Fixed: AC-25.
- [NICE] `fade_s` (max 1.0) can equal `info_hold_s` (min 1); a PB can show the same rounded weight; a queued hint can outlive its line state; a dropped unlock banner is never shown; no Player Fantasy or consolidated Tuning Knobs (advisory at standard). Not done.
Receipt: the GDD's own hash is not stamped, because it was revised after this review; the next run must be a full re-review. The files this review read for cross-document facts (Interaction, Player Controller, Save/Load and the systems index are stamped as edited):
Reviewed-Content-Hash: design/registry/entities.yaml 8436ce4fc2d98eea114e97f162ef0055aa79047a
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/inventory-storage.md 3cc08deeb24488084785b875355d415ba2b57511
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 7e52126e5ed4d61e4a4528f60de17d15f03a410d
Reviewed-Content-Hash: design/gdd/day-night-sleep.md fbe8d410fcc8c98b4b7967b514aa7d9b558ee90a
Reviewed-Content-Hash: design/gdd/settings-input.md 35579f145783d413833db4b5042461cddbd6aa8e
Reviewed-Content-Hash: design/gdd/reel-in-needle.md 091951cc1c821b7c3700aa727365a355c585ffa4
Reviewed-Content-Hash: design/gdd/bite-timing.md 150ed71def56da93e551b3c7593e38329644ad7f
Reviewed-Content-Hash: design/gdd/economy.md d11e98b45d514bf5de215cd756a2204622fadd0f
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md 80830884144bb8f5067fae5411f376ec89aa99ef
Reviewed-Content-Hash: design/gdd/interaction.md 2415e044ed38dc23e8868f61bcaa9e72b078ede1
Reviewed-Content-Hash: design/gdd/player-controller.md 81e5ff23d2dcdd4f6fe8f778687ff9660570040e
Reviewed-Content-Hash: design/gdd/save-load.md 72ab42ef6f188c2ee2ed215bf6f6b3ad5a04cb5b
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md bae9b2681958527bebe9094abd26b027c4ffbda8
Reviewed-Content-Hash: design/gdd/systems-index.md 07ba508a46e3df75c63ef261cef7e6f3cc3a5cf5
Reviewed-Content-Hash: design/art/art-bible.md c672bb8db5ffd7853f2ae61cd9ea87fccffe2492
Reviewed-Content-Hash: design/game-brief.md 2c9f835361452d1da5c70e60bce0375fffbf47fd
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0

## Review — 2026-11-23 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L (the systems index says M; producer to verify)
Specialists: none (lean)
Blocking items: 1 | Recommended: 2
Summary: A fifth full review, after the fourth review's two blockers were fixed (the grace quip for junk, the lower band against the prompt band; both verified resolved, with all seven recommended items and the owed edits in Interaction, Player Controller, Save/Load and the systems index). Event names, signatures and values again match their owners (all 123 registry entry names searched, no conflicts). One new defect: Bite Timing publishes `line_in_shade(player, bool)` every cast and leaves the open-water line to this system, which never decided it. The blocker, both recommended items and one nice-to-have were revised the same day (owner decision 2026-11-23: show both hint lines, shade when true, open water when false).
Prior verdict resolved: Yes (NEEDS REVISION, 2 blockers, both resolved)
Findings:
- [BLOCKING] Detailed Rules 8 / Edge Cases / AC-8: the shade hint showed on every `line_in_shade` raise with no rule for `false`, so an open-water cast could read "Line in the SHADE" (Bite Timing UI Requirements l.349 makes it this system's call). Fixed: both lines, rule 9 hint row, edge case, AC-8 case added.
- [RECOMMENDED] Detailed Rules 15 / Interactions / Dependencies: rule 15 reads "a catch in progress" but `catch_in_progress(player)` was not listed as an input. Fixed: named in rule 15 and both Bite Timing rows.
- [RECOMMENDED] Detailed Rules 15 / AC-14: a grace fish let go at `stringer_full` kept its own quip only by implication, and AC-14 did not give `catch_kept`. Fixed: stated; AC-14 given and a let-go case added.
- [NICE] Formula 4 "does not happen in solo play": banners are local-only, so co-op too. Fixed. Still open: `fade_s` can equal `info_hold_s`; a PB can show the same rounded weight; a queued hint can outlive its line state; a dropped unlock banner is never shown; Casting l.317's Munchies-bar pulse is left to Hunger's content unnamed; no Player Fantasy or consolidated Tuning Knobs (advisory at standard).
Receipt: the GDD's own hash is not stamped, because it was revised after this review; the next run must be a full re-review. The files this review read for cross-document facts (the systems index is stamped as edited):
Reviewed-Content-Hash: design/registry/entities.yaml 8436ce4fc2d98eea114e97f162ef0055aa79047a
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/bite-timing.md 150ed71def56da93e551b3c7593e38329644ad7f
Reviewed-Content-Hash: design/gdd/day-night-sleep.md fbe8d410fcc8c98b4b7967b514aa7d9b558ee90a
Reviewed-Content-Hash: design/gdd/inventory-storage.md 3cc08deeb24488084785b875355d415ba2b57511
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 7e52126e5ed4d61e4a4528f60de17d15f03a410d
Reviewed-Content-Hash: design/gdd/casting-tangle.md 269e7d28a72e8928cab849712a053a0108fb1914
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md 6f448b02128c75083330cbd99c15375cb06b002f
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md 05c1d26b8f7f7b6359860b69d84a0661bf2de2ff
Reviewed-Content-Hash: design/gdd/reel-in-needle.md 091951cc1c821b7c3700aa727365a355c585ffa4
Reviewed-Content-Hash: design/gdd/interaction.md 2415e044ed38dc23e8868f61bcaa9e72b078ede1
Reviewed-Content-Hash: design/gdd/player-controller.md 81e5ff23d2dcdd4f6fe8f778687ff9660570040e
Reviewed-Content-Hash: design/gdd/save-load.md 72ab42ef6f188c2ee2ed215bf6f6b3ad5a04cb5b
Reviewed-Content-Hash: design/gdd/systems-index.md d6fb2d107b8a2c2d2dab6cb31944706e8dd51874
Reviewed-Content-Hash: design/art/art-bible.md c672bb8db5ffd7853f2ae61cd9ea87fccffe2492
Reviewed-Content-Hash: docs/engine-reference/godot/modules/ui.md 30ad166ab8c4e92c15aa37ed3464483b92b7845b

## Review — 2026-11-23 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L (the systems index says M; producer to verify)
Specialists: none (lean)
Blocking items: 1 | Recommended: 5
Summary: A sixth full review, after the fifth review's blocker was fixed (the open-water shade hint; verified resolved, with both recommended items). Event names, signatures and values again match their owners (all 123 registry entry names searched, no conflicts). One new defect: the flag Day, Night & Sleep reads (`catch_in_progress`) is also raised by Casting & Tangle while the line is Tangled, but rule 15 reads only Bite Timing's half and words the midnight line for a fish, so a player tangled at 24:00 held the overnight with no defined line. The blocker and all five recommended items were revised the same day (owner decisions 2026-11-23: a tangled player gets their own priority 1 line, "Midnight. Get free and you're out."; in co-op a player with no catch of their own sees "Midnight. Waiting on [names].", an Alpha line that needs Multiplayer's flag).
Prior verdict resolved: Yes (NEEDS REVISION, 1 blocker, resolved)
Findings:
- [BLOCKING] Detailed Rules 15 / Interactions / Dependencies / Edge Cases / AC-14: a tangle at 24:00 holds the overnight (Day, Night & Sleep Formula 3, Casting & Tangle rule 7) but rule 15 named only Bite Timing's flag and a fish-only line. Fixed: three midnight lines by reason (own fish, own tangle, another player's catch), replaced in place when the reason changes; two edge cases, three AC-14 cases and the Casting, Bite Timing and Multiplayer rows added.
- [RECOMMENDED] Formula 3: `chevrons_lit` was not clamped while t was, so the deciding stop's `pulls` (above `pulls_needed` on a landing, -1 on an escape) gave 7 of 5 or a negative count. Fixed: clamp, output range, AC-17 case.
- [RECOMMENDED] Formula 3 / Cross-References: `pulls_needed` 2 to 10 is Reel-in Needle's starting values only (data range 2 to 15 plus 0 to 5). Fixed: worded as at the starts, never below 2.
- [RECOMMENDED] Detailed Rules 15 / Edge Cases: a co-op player with no catch of their own saw nothing while another's catch held the overnight. Fixed: the "Waiting on [names]" midnight line (Alpha).
- [RECOMMENDED] Detailed Rules 13 / Formula 2 / Interactions: Day, Night & Sleep publishes no named signal for the two warnings, and `seconds_to_midnight` was listed as an input but unused. Fixed in this GDD: the signal is marked owed (owed edit 11, not yet made) and the unused input dropped from the row.
- [RECOMMENDED] UI Requirements / Open Question 2: the 0.78 to 1.0 band (about 158 px at 720p, about 105 authored px at UI scale 150%) has no height budget for the stacked centre-lower cues and the message line. Not resolvable here: recorded in Open Question 2 as the UX spec's first output, returning to this GDD if the stack does not fit.
- [NICE] AC-5's co-op clause had no GIVEN setup. Fixed. Still open: `fade_s` can equal `info_hold_s`; a PB can show the same rounded weight; a dropped unlock banner is never shown; no Player Fantasy or consolidated Tuning Knobs table (advisory at standard).
Receipt: the GDD's own hash is not stamped, because it was revised after this review; the next run must be a full re-review. The files this review read for cross-document facts (the systems index is stamped as edited):
Reviewed-Content-Hash: design/registry/entities.yaml 8436ce4fc2d98eea114e97f162ef0055aa79047a
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/bite-timing.md 150ed71def56da93e551b3c7593e38329644ad7f
Reviewed-Content-Hash: design/gdd/casting-tangle.md 269e7d28a72e8928cab849712a053a0108fb1914
Reviewed-Content-Hash: design/gdd/day-night-sleep.md fbe8d410fcc8c98b4b7967b514aa7d9b558ee90a
Reviewed-Content-Hash: design/gdd/reel-in-needle.md 091951cc1c821b7c3700aa727365a355c585ffa4
Reviewed-Content-Hash: design/gdd/inventory-storage.md 3cc08deeb24488084785b875355d415ba2b57511
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 7e52126e5ed4d61e4a4528f60de17d15f03a410d
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md 6f448b02128c75083330cbd99c15375cb06b002f
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md 05c1d26b8f7f7b6359860b69d84a0661bf2de2ff
Reviewed-Content-Hash: design/gdd/interaction.md 2415e044ed38dc23e8868f61bcaa9e72b078ede1
Reviewed-Content-Hash: design/gdd/player-controller.md 81e5ff23d2dcdd4f6fe8f778687ff9660570040e
Reviewed-Content-Hash: design/gdd/save-load.md 72ab42ef6f188c2ee2ed215bf6f6b3ad5a04cb5b
Reviewed-Content-Hash: design/gdd/retro-rendering.md bcce0855366cf41389b28bf89366359e7855c555
Reviewed-Content-Hash: design/gdd/settings-input.md 35579f145783d413833db4b5042461cddbd6aa8e
Reviewed-Content-Hash: design/gdd/economy.md d11e98b45d514bf5de215cd756a2204622fadd0f
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md 80830884144bb8f5067fae5411f376ec89aa99ef
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md bae9b2681958527bebe9094abd26b027c4ffbda8
Reviewed-Content-Hash: design/gdd/systems-index.md 26334ee756c701243f4a8cf94392b9b4bb8d7341
Reviewed-Content-Hash: design/art/art-bible.md c672bb8db5ffd7853f2ae61cd9ea87fccffe2492
Reviewed-Content-Hash: design/game-brief.md 2c9f835361452d1da5c70e60bce0375fffbf47fd
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: docs/engine-reference/godot/modules/ui.md 30ad166ab8c4e92c15aa37ed3464483b92b7845b

## Review — 2026-11-23 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L (the systems index says M; producer to verify)
Specialists: none (lean)
Blocking items: 1 | Recommended: 4
Summary: A seventh full review, after the sixth review's blocker was fixed (the tangle and co-op midnight lines; verified resolved, with the recommended items except Open Question 2, which waits for the UX spec). Event names, signatures and values again match their owners (all 123 registry entry names searched, no conflicts). One new defect: rule 8's line-state table mapped Casting & Tangle's Busy (the whole of Bite Timing's Biting and Hooked) to "none", contradicting the Biting and Fighting rows, and left Flying and Recovering without a row. The blocker, all four recommended items and one nice-to-have were revised the same day (owner decision 2026-11-23: "Head home" fires only when the stringer goes from not full to full, never on a bump onto an already full one).
Prior verdict resolved: Yes (NEEDS REVISION, 1 blocker, resolved)
Findings:
- [BLOCKING] Detailed Rules 8 / AC-8: "Idle, Busy: none" contradicted the Biting and Fighting rows, and Flying and Recovering had no row. Fixed: table read per source, row now "Idle, Flying, Recovering", two AC-8 cases added.
- [RECOMMENDED] Detailed Rules 11 / 15: the end-of-frame banner collection had no order against the overnight hide. Fixed: banners are queued before the frame's context change takes effect; AC-14 same-frame case added.
- [RECOMMENDED] Detailed Rules 15: a queued midnight line was not removed when its reason ended. Fixed: replaced in place by the remaining reason's line, or dropped; two AC-14 cases added.
- [RECOMMENDED] Detailed Rules 14 / Formula 2: "makes the stringer full" vs count == cap fired on a bump onto a stringer that started the day full. Fixed: `was_full` added, rule 14 and the example reworded, AC-13 case added.
- [RECOMMENDED] Dependencies: Bite Timing and Casting rows do not name `catch_in_progress` for the HUD. Recorded as owed edit 12, not made.
- [NICE] `info_hold_s` could equal `fade_s`. Fixed: load check and AC-18. Still open: a PB can show the same rounded weight; a dropped unlock banner is never shown; Casting l.317 Munchies-bar pulse left to Hunger unnamed; AC-15 "named by" is a reviewer judgement; no Player Fantasy or consolidated Tuning Knobs (advisory at standard); Open Question 2 height budget waits for /ux-design.
Receipt: the GDD's own hash is not stamped, because it was revised after this review; the next run must be a full re-review. The files this review read for cross-document facts:
Reviewed-Content-Hash: design/registry/entities.yaml 8436ce4fc2d98eea114e97f162ef0055aa79047a
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/bite-timing.md 150ed71def56da93e551b3c7593e38329644ad7f
Reviewed-Content-Hash: design/gdd/casting-tangle.md 269e7d28a72e8928cab849712a053a0108fb1914
Reviewed-Content-Hash: design/gdd/day-night-sleep.md fbe8d410fcc8c98b4b7967b514aa7d9b558ee90a
Reviewed-Content-Hash: design/gdd/inventory-storage.md 3cc08deeb24488084785b875355d415ba2b57511
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 7e52126e5ed4d61e4a4528f60de17d15f03a410d
Reviewed-Content-Hash: design/gdd/reel-in-needle.md 091951cc1c821b7c3700aa727365a355c585ffa4
Reviewed-Content-Hash: design/gdd/gear-item-database.md d22f5036ce57bacd551bf99398bc1f089a53a0d1
Reviewed-Content-Hash: design/gdd/systems-index.md 26334ee756c701243f4a8cf94392b9b4bb8d7341

## Review — 2026-11-23 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L (the systems index says M; producer to verify)
Specialists: none (lean)
Blocking items: 0 | Recommended: 8
Summary: An eighth full review, after the seventh review's blocker was fixed (the per-source line-state table; verified resolved, with its four recommended items and the `info_hold_s` load check). No new contradiction found: the revised rules 8, 11, 14 and 15, Formulas 1 to 4 and AC-7, AC-11, AC-13, AC-16 and AC-17 agree with each other, and every restated registry value (`midnight_grace_s`, `hookset_window_base`, `cash_max`, `stringer_slots`, `pulls_base`, `trophy_pulls`) matches its owner. Every file stamped by the earlier reviews is byte-identical. Approved in lean mode; the Creative Director gate was skipped, so this is a single-session approval.
Prior verdict resolved: Yes (NEEDS REVISION, 1 blocker, resolved)
Findings:
- [RECOMMENDED] Dependencies: owed edits 11 (Day, Night & Sleep names no signal for the two warnings; its interface table lists "the warnings" in prose) and 12 (Bite Timing and Casting HUD rows omit `catch_in_progress`) are still not made. Not blocking: the interface exists in prose.
- [RECOMMENDED] Detailed Rules 14: "on no other event" is followed by "and again when 'Getting late' fires"; split into two triggers (Formula 2 is correct).
- [RECOMMENDED] Detailed Rules 8: "(a message, rule 10)" should cite rule 9.
- [RECOMMENDED] AC-1: "no fake records a call from the HUD" conflicts with rule 1's per-frame reads; reword to no write or command call.
- [RECOMMENDED] Detailed Rules 15 / Edge Cases: a catch landed seconds before 24:00 (outside the grace) loses its banner when the overnight hides the HUD; state it, or extend the hold to any landing within `banner_total` of midnight.
- [RECOMMENDED] Detailed Rules 14: "Head home" is not excluded from the Midnight Grace; in co-op a last fish that fills the stringer at 24:00 raises it beside "Waiting on [names]".
- [RECOMMENDED] Visual/Audio / AC-7: the cash count-up over `fade_s` is a rule only in the Visual/Audio table with no AC (including a change mid-count), and `cash_max` fitting the panel at UI scale 150% has none.
- [RECOMMENDED] Acceptance Criteria: none for the "+n" bed-line overflow, the blackout card on the wake, or `warning_hold_s`; the Lost Legend banner has none until Alpha.
- [NICE] A PB can show the same rounded weight; a dropped unlock banner is never shown; Casting l.317's Munchies-bar pulse is left to Hunger unnamed; AC-15 "named by" is a reviewer judgement; no Player Fantasy or consolidated Tuning Knobs table (advisory at standard); Open Question 2's height budget waits for /ux-design.
Receipt: the GDD's Status line and the systems index were edited to Approved before stamping, so the hashes below are of the approved files. The files this review read for cross-document facts:
Reviewed-Content-Hash: design/gdd/hud-catch-banner.md f35dc1d02eca75bfab36284b3dee2b0fa3956bac
Reviewed-Content-Hash: design/registry/entities.yaml 8436ce4fc2d98eea114e97f162ef0055aa79047a
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/bite-timing.md 150ed71def56da93e551b3c7593e38329644ad7f
Reviewed-Content-Hash: design/gdd/casting-tangle.md 269e7d28a72e8928cab849712a053a0108fb1914
Reviewed-Content-Hash: design/gdd/day-night-sleep.md fbe8d410fcc8c98b4b7967b514aa7d9b558ee90a
Reviewed-Content-Hash: design/gdd/inventory-storage.md 3cc08deeb24488084785b875355d415ba2b57511
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 7e52126e5ed4d61e4a4528f60de17d15f03a410d
Reviewed-Content-Hash: design/gdd/reel-in-needle.md 091951cc1c821b7c3700aa727365a355c585ffa4
Reviewed-Content-Hash: design/gdd/settings-input.md 35579f145783d413833db4b5042461cddbd6aa8e
Reviewed-Content-Hash: design/gdd/economy.md d11e98b45d514bf5de215cd756a2204622fadd0f
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md 80830884144bb8f5067fae5411f376ec89aa99ef
Reviewed-Content-Hash: design/gdd/interaction.md 2415e044ed38dc23e8868f61bcaa9e72b078ede1
Reviewed-Content-Hash: design/gdd/player-controller.md 81e5ff23d2dcdd4f6fe8f778687ff9660570040e
Reviewed-Content-Hash: design/gdd/save-load.md 72ab42ef6f188c2ee2ed215bf6f6b3ad5a04cb5b
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md 6f448b02128c75083330cbd99c15375cb06b002f
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md 05c1d26b8f7f7b6359860b69d84a0661bf2de2ff
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md bae9b2681958527bebe9094abd26b027c4ffbda8
Reviewed-Content-Hash: design/gdd/retro-rendering.md bcce0855366cf41389b28bf89366359e7855c555
Reviewed-Content-Hash: design/gdd/gear-item-database.md d22f5036ce57bacd551bf99398bc1f089a53a0d1
Reviewed-Content-Hash: design/gdd/systems-index.md 5f695cc10cf6cec7228fded18b137ca1a84b29bc
Reviewed-Content-Hash: design/art/art-bible.md c672bb8db5ffd7853f2ae61cd9ea87fccffe2492
Reviewed-Content-Hash: design/game-brief.md 2c9f835361452d1da5c70e60bce0375fffbf47fd
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: docs/engine-reference/godot/modules/ui.md 30ad166ab8c4e92c15aa37ed3464483b92b7845b
