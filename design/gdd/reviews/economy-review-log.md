# Review Log — Economy

## Review — 2026-11-23 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 2 | Recommended: 9
Summary: The design is sound: every formula, example and AC re-derives, the 11 registry constants and 5 formulas match, and all nine approved neighbours list Economy back. The two blockers were text and contract mismatches, not design flaws: the rules left the Quick Sell price undamped and unscaled by area while Formula 2, AC-6, AC-7 and the registry damped and scaled it, and the Economy-to-Deliveries payout was "one total" where the payout screen needs a per-fish list. Both fixed the same day, with 8 of the 9 recommended items; re-review pending.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Detailed Rules 5-6 vs Formula 2 / AC-6 / AC-7: the quick price was 50% of the base price in the rules but multiplied by area_mult and repeat_mult in the formula, so an implementer following the rules got an undamped $40 Legendary Quick Sell farm. Fixed the same day: rules 5-6 and the Summary now state the formula.
- [BLOCKING] Detailed Rules 8 / UI Requirements: Economy handed Deliveries "one total per player" while the payout screen needs each fish, its price and the total. Fixed the same day: rule 8 hands a payout per player (ordered price lines plus total); Interactions and Dependencies rows updated; AC-22 added.
- [RECOMMENDED] Interactions / Dependencies: the owner of the area index was unclear (Fish Database vs Pond & Area Travel). Fixed: the Fish Database owns it, a load check and AC-18(g) added.
- [RECOMMENDED] Cross-References: the brief's "about 60%" and "unappraised sell at a flat price" lines were silently superseded. Fixed: recorded in the brief row; the brief itself is not edited.
- [RECOMMENDED] Core Rules (Appraise): the full price never changes box versus Quick Sell (the box pays at least 2x), so Appraise informs no sell decision. Left to the playtest (playtest question 2, OQ6), owner's call.
- [RECOMMENDED] Detailed Rules 8: dropping a plain Legendary before a trophy of the same entry damped the trophy. Fixed: Legendaries of one entry are priced highest first; AC-22.
- [RECOMMENDED] Formula 4: the income table used Chill-1 odds and showed Top Shelf at $480 (about $440), and the 2.5 g a day is only the MVP ceiling (about 4 g with shop food). Fixed: income, shares, a 4 g column, and the Game Feel wording.
- [RECOMMENDED] Formulas: floor and round over float products were unspecified. Fixed: an Arithmetic paragraph (fixed order, 1e-9 epsilon) and two boundary ACs.
- [RECOMMENDED] Formula 3 / AC-18(f): the Appraise fee check used the first-area quick price, which a repeat Legendary at leg_repeat_floor 0.1 falls below. Fixed: checks the lowest quick price of the rarity.
- [RECOMMENDED] Acceptance Criteria: AC-1 was not deterministic and cap-sale and appraised-then-spoiled had no AC. Fixed: AC-1 reworded, AC-23 and AC-24 added.
- [RECOMMENDED] Registry: item_price output_range [600, 200000] excluded food and beer. Fixed: [175, 200000].

Receipt: none stamped. The document was revised after this review, so a hash of it would make the next /design-review treat the revised document as already reviewed; the re-review must read it in full.

## Review — 2026-11-23 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: L
Specialists: none (lean)
Blocking items: 0 | Recommended: 4
Summary: Re-review of the revised document, read in full. Both blockers of the first review are fixed in the text (rules 5-6 match Formula 2, AC-6 and AC-7; rule 8 returns per-player payouts, AC-22) and 8 of the 9 recommended items are applied. Every formula, worked example, AC and registry value re-derives, and all ten neighbouring GDDs list Economy back. What remains is wording and tracking: the stringer-capacity assumption behind the pace estimate, a data-check wording mismatch, the deferred Appraise question, and one missing refund AC.
Prior verdict resolved: Yes (2 of 2 blockers; 8 of 9 recommended, the Appraise hinge deferred to the playtest by the owner)
Findings:
- [RECOMMENDED] Formulas (pace) / First day: the Rope Stringer holds 5, but the "about 30 catches, $70 a day" estimate and "twenty Commons" first-day plan do not state the kept-catches-per-trip assumption (at least four dock trips for the first order); every share in the Formula 4 table rests on it.
- [RECOMMENDED] Edge Cases (data load) / AC-18(f): the Appraise fee check says "lowest first-area quick price of its rarity" without Formula 3's repeat-floor qualification (a Legendary's is 1,600, not 4,000); make both match Formula 3 and give the fixture a number.
- [RECOMMENDED] Game Feel / Open Questions: Appraise never changes a decision (the box pays at least 2x Quick Sell). Owner deferred it to the playtest; add it to Open Questions so it is tracked.
- [RECOMMENDED] Acceptance Criteria: rule 11's cancelled-order refund (`add_cash(..., "refund")`, including at `cash_max`) has no Economy-side criterion.
- [NICE] Registry: economy_full_price output_range excludes junk (15 cents); item_price lower bound 175 is only the starting food, beer_price allows 50.
- [NICE] Status line still reads "re-review pending".
- [ADVISORY at standard] Player Fantasy and Tuning Knobs sections absent; the Overview and Game Feel carry the first, the variable tables and registry carry the second.
Reviewed-Content-Hash: design/gdd/economy.md 3200667f670dced3b5c0c3f94ec5ca204d0dabdc
Reviewed-Content-Hash: design/registry/entities.yaml 146df40552f71d03297dc070f5548592db4efa19
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 09b73e8d80837f2b13a82c10c2cd3ad79b4920c3
Reviewed-Content-Hash: design/gdd/inventory-storage.md 13f51787a016ad6fa96d7d18fe8e57706ad5604c
Reviewed-Content-Hash: design/gdd/day-night-sleep.md de22af3e3b0cbda84cddf1cea5f84fcd8d6d027a
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md fd45fb1be4fa105411f8600e9fea0f71be72d8cd
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md a00689f1b24340aaab2627156427e1439b5682ab
Reviewed-Content-Hash: design/gdd/gear-item-database.md 5712f5579c8d8b19c9dc78930a1497e565dd3ac0
Reviewed-Content-Hash: design/gdd/save-load.md a96561f42a6bf4c4b14010c43ab2a171dea1605f
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md e21e6c0008fedb450d5f519c334b238b487ad303
Reviewed-Content-Hash: design/gdd/chill-meter-smoking.md b9229ea5fbb8f8c7b78a2cce0dea754f3f0bd6fc
Reviewed-Content-Hash: design/gdd/deliveries-drop-box.md af5bfe1a76d920260e6a09a0540f965f5ddb0a7c
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
