# Review Log — Strains & Unlock Chain

## Review — 2026-11-22 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean)
Blocking items: 0 | Recommended: 6
Summary: The design is tight: an unlock is a pure function of the Fishing Log, Strains saves nothing, and money only restocks, so Pillar 1 holds and nothing can relock (Pillar 2). The four contract points with the newly approved Fishing Log all match: Ask Unc now gets `highest_unlocked_tier`, the silent load back-fill agrees with rule 7 and AC-10, the milestone keys use lowercase rarity ids, and strain stories trigger on either form. The findings were stale text and one ambiguity about whether the milestone event or the log's key comes first. With the owner's OK, R3 to R6 and the nits were applied after approval and not re-reviewed. R1 and R2 were not applied (owner's choice). The hashes below are of the revised file.
Prior verdict resolved: First review
Findings:
- [RECOMMENDED] Rule 12, Dependencies, Cross-References, Open Question 1: Fishing Log rule 11 now passes `highest_unlocked_tier`; the doc still calls this unconfirmed. NOT applied (owner's choice)
- [RECOMMENDED] Rule 14, Interactions (Save/Load row), Dependencies (bidirectional check, Fishing Log status "In Review"), Cross-References, Open Question 6: the approval bookkeeping is already done on disk but still reads as pending. NOT applied (owner's choice)
- [RECOMMENDED] Rule 7, Formula 1: the order between `rarity_completed` and the log adding its key was ambiguous, so `has_reached` could still be false when the listener runs. Applied: the event itself is the unlock; AC-5 tests it with a stub log that adds the key after emitting. Owner follow-up (not edited here): ask Fishing Log rule 6 to say the key is added before the event is emitted
- [RECOMMENDED] Rule 7: `strain_unlocked` could repeat for a Silver Smoke the debug toggle had already unlocked. Applied: raised only on Locked to Unlocked; AC-17 extended
- [RECOMMENDED] Edge Cases, AC-10: the silent load back-fill was not named or tested. Applied: edge case names it; AC-10 covers a data update that removes the last unlogged Common
- [RECOMMENDED] AC-4: "the Chill state at each of its five values" did not name the values. Applied: 1 to 4 and YAK LOCKED
- [NICE] Formula 3 boundary: `logged_n` cannot pass `n` (rows for removed entries count toward nothing); sentence replaced
- [NICE] Interactions intro: Save/Load also has a design doc; rule 6 keys written `rarity:<pond_id>:<rarity>`; a Tuning Knobs table added (the debug toggle; advisory at standard)
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md 344ea534855e06054e56ddbdacccca1794ffcdc8
Reviewed-Content-Hash: design/registry/entities.yaml 4bd68b73b4331a790044617f2c2617ef8ecbad59
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md 0f0134d9bc196bab7322bfe63b887e27abbf5468
Reviewed-Content-Hash: design/gdd/fish-database-spawn-tables.md 0ee7654e6a3a9f60153c60116227c9652534f34c
Reviewed-Content-Hash: design/gdd/gear-item-database.md a5d9c0c430f41169a32ff257d2b7e748cde3c020
Reviewed-Content-Hash: design/gdd/save-load.md a70f8a74b1d6807c94829d6897ab94f2272b8a59
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
Reviewed-Content-Hash: design/game-brief.md c20444d780da67b6fff24028d1cac1b9b82e481d
