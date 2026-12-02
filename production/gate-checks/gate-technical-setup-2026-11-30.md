# Gate Check: Systems Design → Technical Setup

**Date**: 2026-11-30
**Checked by**: gate-check skill (`/gate-check technical-setup`)
**Settings**: `workflow: standard` · `review_mode: lean` · `qa.level: standard` · `team.size: individual` · no `workflow_overrides`
**Stage at check time**: **Concept** (`project.yaml`, `production/stage.txt`). The Concept → Systems Design gate (`gate-systems-design-2026-11-16-rerun-2.md`) returned CONCERNS. The owner never accepted those concerns, so the stage was never advanced, though Systems Design work went ahead.

## Verdict: CONCERNS

Every required artifact is present and no blocker stands in the way of Technical Setup. All 19 MVP GDDs are Approved, and each has the 5 standard sections plus Formulas. No design review returned MAJOR REVISION NEEDED. Both directors returned CONCERNS. The concerns are about stale records, a cross-GDD review that covers too little, MVP systems that lean on later-tier systems, and the schedule. None of them is a missing artifact.

**Stage**: stays at **Concept**. Neither this gate's concerns nor the previous gate's were accepted, so the stage was not written.

## Required Artifacts: 2/2 present

- [x] `design/gdd/systems-index.md`: 30 systems, MVP tier enumerated (19 MVP · 6 Vertical Slice · 4 Alpha · 1 Full Vision).
- [x] All 19 MVP GDDs exist in `design/gdd/`, and each review log's latest entry is APPROVED.

## Recommended at `standard`

- [~] Cross-GDD review report: `design/gdd/gdd-cross-review-2026-11-17.md` (Run 2, `Focus: full`, verdict **CONCERNS**, 0 blocking). **It covers only 8 GDDs** (Player Controller, Interaction, Day, Night & Sleep, Settings & Input, Retro Rendering, Fish Database, Gear Database, Save/Load). The 15 GDDs approved since were never reviewed together: 12 MVP (Fishing Log, Strains, Shade, Inventory, Casting, Chill Meter, Hunger, Bite Timing, Needle, Economy, Deliveries, HUD) and 3 Vertical Slice (Scene Flow, Main Menu, Audio). `/consistency-check` ran on 2026-11-22 and 2026-11-24. It found 5 conflicts, all resolved (`docs/consistency-failures.md`), but it checks values against the registry, not design theory or scenarios.

## Quality Checks: 4/6 passing, 2 partial

- [x] All MVP GDDs pass individual design review at the standard tier. `gdd-structure-check.sh` finds all 5 standard sections plus Formulas in every MVP GDD, with no placeholder sections. No review log contains MAJOR REVISION.
- [x] `/review-all-gdds` verdict is not FAIL: Run 2 is CONCERNS and its focus is full.
- [~] Cross-GDD issues resolved or accepted. Of Run 2's open items, N-01, N-02, N-03, D-18, SA and SB were spot-checked and are fixed in the GDDs. Many Run 1 design findings were answered through the index's "Constraints from the Cross-GDD Review" table (`systems-index.md:265–284`). Some are still neither resolved nor accepted, for example D-17 (late-game money sink), D-05 (warning lead vs trip home) and D-21 (window views).
- [~] Dependencies bidirectional. A scan of every index row against the GDD it depends on found one gap: Inventory & Storage lists Settings & Input (soft, provisional, an input context for the dock menus; `inventory-storage.md:76`), but `settings-input.md` never names Inventory & Storage.
- [x] MVP priority tier defined (`systems-index.md:128–137`).
- [ ] **No stale GDD references.** This fails on status text and cross-reference wording, not on rules:
  - Seven MVP GDD status headers disagree with their review logs and the index. `shade-sweet-spots.md:3` reads "In Review". `bite-timing.md:3` reads "Revised". `casting-tangle.md:3`, `deliveries-drop-box.md:3`, `economy.md:3`, `hud-catch-banner.md:3` and `reel-in-needle.md:3` read "Designed". Each log's latest entry is APPROVED.
  - `shade-sweet-spots.md:38` still calls Casting & Tangle "provisional: not designed". The technical director flagged more at `:75`, `:77`, `:199` and `:201`.
  - `systems-index.md:3` still says "Status: Draft". Its tracker (`:291–293`) says 22 reviewed / 22 approved against 23 Approved rows. The Next Steps "Design MVP-tier systems" and "Run `/design-review` on each" (`:303`, `:308`) are still unchecked.
  - `game-concept.md:4` is still "In Review". Its revision after the 2026-11-16 NEEDS REVISION has not been re-reviewed (index Next Steps `:302`, `:307`).

## Director Panel Assessment

Panel: 2 of 4 (`workflow: standard`). The Creative and Art perspectives were not consulted. For the full panel, raise `modes.rigor` to `full` (or set `modes.workflow: full`).

**Technical Director: CONCERNS**
- The MVP GDDs are specific enough to architect from. Retro Rendering hands its engine choices to ADRs by name (rule 3, rule 13, Open Question 2 a–e) and has numeric acceptance criteria (AC-12). Shade Sweet Spots is a pure, deterministic contract (rule 10, Formula 3). The budget is set: 60 fps on Steam Deck (`project.yaml`).
- Concerns:
  1. Stale status headers and cross-references; ADR authors will cite them.
  2. 11 MVP GDDs never cross-reviewed. Owed edits were made to sibling GDDs without re-review. Run `/review-all-gdds` before the interface and event-contract ADRs are locked.
  3. MVP systems depend on later tiers. Fishing Log and Deliveries depend hard on Save/Load (Vertical Slice). Shade rule 10 and Economy rule 8 assume host authority, but Multiplayer (Alpha) is not designed and GodotSteam is absent from `docs/engine-reference/godot/modules/networking.md`. The architecture must treat save and net authority as Foundation now.
  4. Engine questions not sourced: the loading mechanism (`scene-flow-loading.md:453`) and scripting (`inventory-storage.md:395`). Add core and scripting module references.
- Risks the engine prototype must retire:
  - Retro Open Question 2 (a)–(e): per-vertex shading in Forward+, the 270-line `scaling_3d_scale`, Compositor effects at internal resolution, affine UVs, HDR off.
  - AC-12 measured at 3:1 or better at Brightness 0.8 with CRT on.
  - Moving shade wedges readable through dither (Shade Open Question 5).
  - Steam Deck frame time and the per-object tint (rule 18).
- ADRs to write first:
  1. Rendering pipeline, gated by the prototype.
  2. Network authority: host-authoritative, GodotSteam with an ENet fallback.
  3. Save format and state ownership.
  4. Scene structure and loading: an outdoor scene plus Interior zones.
  5. Data and resource format for the Fish and Gear databases, and the inter-system signal contracts.
  6. Kayak body: kinematic or Jolt (`player-controller.md:544`).

**Producer: CONCERNS**
- Nothing stops entering Technical Setup. The required design artifacts are in place.
- Concerns:
  1. **The MVP date does not match the build size.** The MVP GDDs carry about 590 acceptance criteria (738 across all GDDs). There is no code and no `project.godot`. About 220 hours remain to 2027-02-14 at 20 h/week, which is roughly 22 minutes per criterion before setup, ADRs, the prototype, greybox art and two tuning passes. The owner should re-baseline the date or cut the MVP to a loop-first subset.
  2. **MVP systems depend on Vertical Slice systems.** Fishing Log & Unc depends hard on Save/Load (`systems-index.md:96`), and Deliveries lists it too (`:102`). Yet `game-concept.md:290` excludes save/load from the MVP. Technical Setup needs a ruling, such as an in-memory stub at MVP.
  3. **The engine prototype comes first** in Technical Setup, before the rendering and shade ADRs. GodotSteam can wait until Alpha as a recorded risk.
  4. The unwritten Vertical Slice GDDs (Flip Phone, Home & Dock Menus) need not hold this gate. Run `/review-all-gdds` over all MVP GDDs before Pre-Production.
  5. The stage jump: accept both gates' concerns in one decision, then advance. Going via Systems Design is a paper step.
  6. Stale records, as in the Quality Checks.

## Blockers

None. No check is NOT ASSESSED.

## Concerns

1. The cross-GDD review covers only 8 of the 23 approved GDDs. 12 MVP GDDs have never been reviewed together.
2. Stale references. Seven MVP GDD status headers contradict their APPROVED review logs. Shade Sweet Spots has stale Casting cross-references. The index has a Draft status, a wrong tracker count and unchecked done steps.
3. The revised concept (`game-concept.md`) has still not been re-reviewed (carried from the previous gate).
4. MVP systems depend on later-tier ones. Fishing Log and Deliveries depend hard on Save/Load, which the concept excludes from the MVP. Shade and Economy assume a host-authority model that Multiplayer has not designed.
5. Schedule: about 590 MVP acceptance criteria, no code, about 220 hours to 2027-02-14.
6. The retro look and the 3:1 shade gap are unproven in Godot 4.7 (carried).
7. GodotSteam on 4.7 is untested and not in the engine reference (carried). The loading and scripting engine references are NOT SOURCEABLE in `docs/engine-reference/godot/`.
8. Cross-review findings neither resolved nor accepted (D-17, D-05, D-21 among them). One dependency is listed one way only (Inventory → Settings & Input).
9. The stage is two steps behind the work. The previous gate's concerns are still unaccepted.

## Required before or alongside the Godot engine prototype (retro look, 3:1 shade gap)

- **Before:** nothing blocks starting it. The prototype is throwaway work outside the code root (`prototypes/`), and both directors put it first in Technical Setup.
- **Alongside or right after, before any rendering or shade ADR:**
  - Retire Retro Open Question 2 (a)–(e).
  - Measure AC-12 at 3:1 or better at Brightness 0.8 with CRT on.
  - Check that moving wedges read through dither (Shade Open Question 5).
  - Record Steam Deck frame time and the per-object tint cost.
  - Write the result down: proceed, pivot or kill, plus screenshots in `production/qa/evidence/`. The browser sketch's result was never written down, and the previous gate flagged that.
- **Owner decisions the architecture needs (not the prototype):**
  - Save/Load at MVP: stub it or pull it in.
  - MVP date vs scope.
  - The stage.

## Recommendations

1. Fix the stale status headers and references (Concern 2). These are short edits.
2. Run `/review-all-gdds` over all 19 MVP GDDs before the interface and signal-contract ADRs, at the latest before Pre-Production.
3. Run `/design-review design/gdd/game-concept.md` in a fresh session.
4. Decide Save/Load at MVP and the date vs scope question before `/create-architecture`.
5. Add the core/loading and scripting module references, and a GodotSteam entry before the network-authority ADR.
6. Then `/create-architecture`, which produces the ADR work plan (the technical director's six ADRs are a starting order).

Chain-of-Verification: 5 questions checked, verdict unchanged.
- Could a concern be a blocker? The "no stale references" check fails. But the rules agree, and only status and wording text is stale. Every one of the seven GDDs has an APPROVED latest review log entry [TOOL ACTION: grep of each review log's last heading]. So it stays a concern.
- Is the Save/Load dependency real? Yes [TOOL ACTION: `game-concept.md:288–290` excludes save/load from the MVP; `systems-index.md:96` lists it as hard for Fishing Log]. It needs an architecture ruling, not a GDD rewrite.
- Did I soften a FAIL? The cross-GDD report is recommended at `standard`, and its verdict is CONCERNS, not FAIL or NOT ASSESSED. No required artifact is missing.
- Unchecked artifacts? Every MVP GDD's structure was checked by script and each review log's verdict by grep. The design theory of the newer GDDs is unreviewed, which is Concern 1.
- Do the concerns add up to a blocker? No. Each one belongs to Technical Setup's own work or is a short edit. Together they argue for accepting them on the record rather than ignoring them.

## Addendum 2026-11-30: owner decisions and stage

Decision record: `production/decisions/2026-11-30-technical-setup-owner-decisions.md`.

- **Concern 4 (Save/Load at MVP)**, answered by D1. At MVP, Save/Load is an in-memory stub built on its real section contract (rule 9), and that contract is Foundation code. Save/Load stays in the Vertical Slice tier. Host authority for Shade rule 10 and Economy rule 8 is still open and goes to the network-authority ADR.
- **Concern 5 (schedule)**, answered by D2. 2027-02-14 is now a loop milestone: the kill-test build on 14 systems trimmed to their loop-critical criteria. The full 19-system MVP gets a date after about 4 weeks of measured velocity.
- **Stage**, answered by D3. The owner accepted this gate's concerns and the 2026-11-16 gate's concerns together, and the stage moved from Concept to **Technical Setup**.

### Accepted Risks

The owner accepted these on 2026-11-30, explicitly and on the record. Accepting a concern records the risk. The concern stays owed work.

1. The cross-GDD review covers only 8 of the 23 approved GDDs, and 12 MVP GDDs have never been reviewed together. Owed: `/review-all-gdds` over all MVP GDDs before the interface and signal-contract ADRs.
2. Stale references: seven MVP GDD status headers, the Casting cross-references in Shade Sweet Spots, and the index's status, tracker and Next Steps.
3. The revised concept has not been re-reviewed. Owed: `/design-review design/gdd/game-concept.md`.
4. MVP systems depend on later tiers. Save/Load is answered by D1. The host-authority model, which Multiplayer hasn't designed, is still open.
5. The schedule: about 590 MVP criteria and about 220 hours. Answered by D2. The per-system trim is still owed.
6. The retro look and the 3:1 shade gap are unproven in Godot 4.7. The engine prototype (`prototypes/retro-shade-concept/REPORT.md`) gave PROCEED on the same day, but Steam Deck frame time (AC-31) and the tint cost are NOT ASSESSED and must be measured before the rendering ADR is accepted.
7. GodotSteam on 4.7 is untested and missing from the engine reference. The loading and scripting module references are NOT SOURCEABLE.
8. Cross-review findings D-17, D-05 and D-21, among others, are neither resolved nor accepted. One dependency is listed one way only (Inventory → Settings & Input).
9. The stage was two steps behind the work. Resolved by D3.
