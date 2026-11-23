# Review Log — Deliveries & Drop Box

## Review — 2026-11-23 — Verdict: NEEDS REVISION
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean)
Blocking items: 1 | Recommended: 6
Summary: The contracts line up: the payout interface matches Economy rule 8 (each catch with its dropper and `seq`; per-player ordered price lines plus a total; Legendaries of one entry highest first; `fish_sold` to the dropper is Economy's), refunds use `add_cash(player, paid, "refund")` held at `cash_max`, every owed edit to the eight neighbours is present, and the registry search (123 names) found no conflict. The one blocker was the guest-eviction edge case, which discarded a removed guest's boxed catches while Economy (edge case, AC-19) pays them to the host and this doc's own line 129 and AC-5 tested that path. All findings applied the same day; re-review pending.
Prior verdict resolved: First review
Findings:
- [BLOCKING] Edge Cases (Co-op, `guest_record_cap`): boxed catches were "discarded" with an unreachable "exception" (removal happens at a first join, never inside the overnight), contradicting Economy's edge case and AC-19. Fixed: owner decision 2026-11-23, the boxed catches stay and are paid to the host at the next overnight; orders, waiting payouts and arrivals go with the record; AC-19, line 129 and OQ7 (closed) aligned.
- [RECOMMENDED] Detailed Rules 8 / AC-10: Collect all called `add_cash` first and promised all-or-nothing with no way to undo it. Fixed: arrivals are checked first (a stale one is refunded), items go home, `add_cash` last; no call can fail; AC-10 tests a realistic stale arrival.
- [RECOMMENDED] Detailed Rules 5: "empties the box of catches" contradicted the refused-catch edge case. Fixed: removes every catch Economy priced.
- [RECOMMENDED] Edge Cases / AC-13: cancel cut-off was "overnight starts" in the rule but "after step 3" in the AC and edge-case reason. Fixed: refused at any step once the overnight starts; AC-13 tests step 1 and after step 3.
- [RECOMMENDED] Acceptance Criteria AC-21: the money invariant was wrong (delivery removed pending `paid` with no charge). Fixed: per-step invariant over wallet + waiting + pending and arrived `paid`.
- [RECOMMENDED] Detailed Rules 5 / Edge Cases: a stale order's refund was paid with reason "payout" and had no line shape. Fixed: owner decision, sale lines and refund lines; Collect pays refunds with reason "refund".
- [RECOMMENDED] Interactions / Dependencies: Economy labelled In Review. Fixed: Approved.
- [NICE-TO-HAVE] Rule 14 "fifth MVP interactable" (fourth dock interactable); AC-5 line order; Jane gear already owned (new edge case). All applied.

Receipt: the target document is deliberately not stamped. It was revised after this review, so stamping its hash would make the next /design-review treat the revised document as already reviewed; the re-review must read it in full. The cross-document files this review read are stamped:
Reviewed-Content-Hash: design/registry/entities.yaml 146df40552f71d03297dc070f5548592db4efa19
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/economy.md 3200667f670dced3b5c0c3f94ec5ca204d0dabdc
Reviewed-Content-Hash: design/gdd/save-load.md a96561f42a6bf4c4b14010c43ab2a171dea1605f
Reviewed-Content-Hash: design/gdd/inventory-storage.md 13f51787a016ad6fa96d7d18fe8e57706ad5604c
Reviewed-Content-Hash: design/gdd/interaction.md 4fbf62fd28b61f96935fa3a1d7af2f852ad3c418
Reviewed-Content-Hash: design/gdd/day-night-sleep.md de22af3e3b0cbda84cddf1cea5f84fcd8d6d027a
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md e21e6c0008fedb450d5f519c334b238b487ad303
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md fd45fb1be4fa105411f8600e9fea0f71be72d8cd
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md a00689f1b24340aaab2627156427e1439b5682ab

## Review — 2026-11-23 — Verdict: APPROVED
Review mode: lean · Workflow: standard
Scope signal: M
Specialists: none (lean)
Blocking items: 0 | Recommended: 1
Summary: Full re-review (the GDD read whole in heading ranges). All seven first-review findings are fixed in the text: the guest-eviction case pays boxed catches to the host in line with Economy's edge case and AC-19; Collect all checks arrivals first, sends items home and calls `add_cash` last ("payout", then "refund"), and AC-10's 1,800 adds up; rule 5 removes every priced catch with sale and refund lines; cancels are refused at any step once the overnight starts (AC-13); AC-21's invariant holds step by step; Economy is labelled Approved. The registry search (123 names, `_` as `[_ ]`) matched lines 35, 45, 107, 129, 139, 145, 153, 259, all naming `midnight_grace_s`, `cash_max`, `gram_step_mg` or `guest_record_cap` with no value: no conflict. AC-5's cents match Economy AC-8.
Prior verdict resolved: Yes
Findings:
- [RECOMMENDED] Formulas (conservation rule 1): "the cash a player collects is the sum of their waiting totals" missed a stale arrival's refund at Collect (rule 8). Fixed the same day with owner approval; AC-21 already tested the right invariant.
- [NICE-TO-HAVE] Dependencies (owed edit 3): "the fifth MVP object" was a miscount; Interaction's MVP frame and AC-15 list six. Fixed: "the sixth MVP object (the fourth on the dock)".
- [ADVISORY] Player Fantasy and Tuning Knobs absent (advisory at standard); AC-20's 250 ms is the one knob without a Tuning Knobs entry.
Not this document's finding: Economy's Status header still reads "re-review pending" and its guest edge case "Provisional until Deliveries & Drop Box … designed".
Index row 22 left In Review at the owner's choice (the index update was not selected).
Receipt (taken after the two text fixes):
Reviewed-Content-Hash: design/gdd/deliveries-drop-box.md 11251ce6a32ab6efbcbf5b6219298c9bddac6666
Reviewed-Content-Hash: design/registry/entities.yaml 146df40552f71d03297dc070f5548592db4efa19
Reviewed-Content-Hash: .claude/skills/design-review/SKILL.md 4dcc8b81162613c757144532f1b72708ab3ba27f
Reviewed-Content-Hash: design/gdd/economy.md 3200667f670dced3b5c0c3f94ec5ca204d0dabdc
Reviewed-Content-Hash: design/gdd/save-load.md a96561f42a6bf4c4b14010c43ab2a171dea1605f
Reviewed-Content-Hash: design/gdd/inventory-storage.md 13f51787a016ad6fa96d7d18fe8e57706ad5604c
Reviewed-Content-Hash: design/gdd/interaction.md 4fbf62fd28b61f96935fa3a1d7af2f852ad3c418
Reviewed-Content-Hash: design/gdd/day-night-sleep.md de22af3e3b0cbda84cddf1cea5f84fcd8d6d027a
Reviewed-Content-Hash: design/gdd/hunger-munchies-drunk.md e21e6c0008fedb450d5f519c334b238b487ad303
Reviewed-Content-Hash: design/gdd/fishing-log-unc.md fd45fb1be4fa105411f8600e9fea0f71be72d8cd
Reviewed-Content-Hash: design/gdd/strains-unlock-chain.md a00689f1b24340aaab2627156427e1439b5682ab
Reviewed-Content-Hash: design/game-brief.md 2c9f835361452d1da5c70e60bce0375fffbf47fd
Reviewed-Content-Hash: design/gdd/game-concept.md 6431198d13ab0cc49b8a421e7638f8201858afd0
