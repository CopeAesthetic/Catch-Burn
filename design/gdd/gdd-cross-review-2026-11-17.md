# Cross-GDD Review Report (Run 2)

Date: 2026-11-17 (second run the same day; Run 1's report is kept below as an appendix)
Skill: `/review-all-gdds`, full focus. The `since-last-review` scope also came to all 8 GDDs, because every GDD changed after Run 1.
GDDs Reviewed: 8 of 8 present
Not read: none
Focus: full (consistency, design theory, scenario walkthrough)
Systems Covered: Player Controller, Interaction (E), Day, Night & Sleep, Settings & Input, Retro Rendering, Fish Database & Spawn Tables, Gear & Item Database, Save/Load (Repack)

**How it ran:**
- Phases 2 and 3 ran as parallel `game-designer` sub-agents. Each was given section line ranges and Run 1's report as a baseline, and asked to (1) verify the fixes made since Run 1 and (2) re-check its whole checklist for anything new.
- Phase 4 ran in the main session.
- Coverage limit: for Fish Database and Gear, the consistency re-check used targeted searches only. Their full Detailed Design sections were not re-read; nothing in them changed except wording.
- Key new claims (D-18, N-01, N-02, N-03) were spot-checked against the GDD text.

**Changes since Run 1 (owner-approved 2026-11-17):**
- **C-01 fix:** Interior zones in Retro Rendering rule 13.
- **S4 fix:** Player Controller rule 22 adds the In Bed state, `lie_down`, `get_up` and AC-40. Matching edits went into Day, Night & Sleep rule 7 and Interaction rules 2 and 5 (Open Question 2 closed).
- **Quick fixes:** C-03, C-04, C-08, C-10, C-11, C-12, C-13, C-16.

---

## Fix verification

| Fix | Result | What is still behind |
|---|---|---|
| C-01 Interior zone | Core VERIFIED; secondary INCOMPLETE | `retro-rendering.md:365` Dependencies row and `player-controller.md:119`, `:379` omit the `aim_ray` origin reader. PC rule 6 (l.40) still says "nothing else needs the camera's transform" |
| S4 In Bed | Core VERIFIED; secondary INCOMPLETE | `interaction.md:263` state list omits In Bed. `:386` qa gap still says In Bed is undefined. `:337` CR omits PC rule 22. `player-controller.md:377` DNS row omits `lie_down`/`get_up`. `:442` CR omits DNS rule 7. `day-night-sleep.md` CR (288–298) has no PC row. No DNS AC checks `lie_down`/`get_up` |
| C-03 | VERIFIED | — |
| C-04 | INCOMPLETE | `day-night-sleep.md:256` still says Player Controller is a soft dependent "not on the index yet" |
| C-08 | INCOMPLETE | `save-load.md:240` CR still credits `game_time_paused` to DNS. `:243` Settings row doesn't cite rule 17 |
| C-10, C-11, C-13, C-16 | VERIFIED | — |
| C-12 | INCOMPLETE | `retro-rendering.md:391` "Player Controller (designed 2026-11-17)". The concept doc's own status is still ambiguous (`game-concept.md:4` "In Review" vs Fish DB l.391 "In Review" vs Gear l.355 "Approved"). That is the owner's call |

**Both Run 1 blockers are resolved in the rules.** What remains is stale cross-reference text, which is Warning level.

---

## Consistency Issues

### Blocking
None.

### Warnings

⚠️ **N-01: Interaction never drops the "Get up" target** (quick fix)
- `interaction.md:98`, Ready/Refused → Idle, fires only when "the cast no longer hits the target… or `at_berth` becomes false".
- Nothing covers leaving In Bed, so after `get_up()` the "Get up" target has no exit.
- It also has two sources for one fact: rule 2 reads Player Controller's In Bed state, while rule 5 and l.96 read DNS's "In Bed (waiting)".
- Options: (a) add the exit "Day, Night & Sleep stops reporting In Bed (waiting)"; (b) key "Get up" on Player Controller's state only.

⚠️ **N-02: Look in bed has no formula**
- `player-controller.md:84` (rule 22) clamps `look` with `bed_yaw_max_deg` and `bed_pitch_min/max`.
- Formula 2 (l.157–171) defines only On foot and In the kayak. Rule 3 lists two eye heights, and no "lying eye point" exists.
- AC-40 tests a clamp no formula defines.
- Options: (a) add an In Bed line and variables to Formula 2, and make the lying eye point part of `lie_point`; (b) a separate small formula.

⚠️ **N-03: The index's Foundation layer is "no hard dependencies", but Save/Load has one**
- `systems-index.md:143` heads the layer "Foundation Layer (no hard dependencies)", and l.150 lists Save/Load with only a soft Gear note.
- But `save-load.md:176` makes Day, Night & Sleep **Hard**, and Save/Load now also reads Player Controller (Core, soft).
- Options: (a) move Save/Load to the Core layer; (b) reword l.150 to state both links.

⚠️ **Carried open from Run 1** (each awaits an owner decision; confirmed still present):
- C-02: Puff-Go "usable while paddling" has no source.
- C-05: an undeclared Interaction ↔ Player Controller cycle.
- C-06: DNS and Interaction disagree on hard vs soft (Interaction OQ7).
- C-07: nothing enters Cutscene / Loading for the overnight at MVP.
- C-09: Player Controller doesn't list Inventory.
- C-17: Save/Load cites a Fish DB AC that tests something else.

### Info
- **N-04:** Status labels are inconsistent while the three GDDs sit at Needs Revision. Several GDDs still call them "Approved" (PC l.377, l.379; Interaction l.263, l.265, l.266; Save/Load l.176; Retro l.362). Either leave this until re-approval, or drop statuses from cross-GDD rows.
- **N-05:** `gear-item-database.md:137` and `:350` still treat Player Controller as unwritten. It defines `paddle_max_base` and `tip_resistance_base`, and the registry has them.
- **N-06:** Retro Rendering's and Save/Load's Cross-References tables have no Player Controller row, though both cite it. `retro-rendering.md:389` and `save-load.md:196` describe index rows as they were before the fixes. Retro AC-32 sits before AC-31.
- **Carried:** C-14 (MVP interactables owned by Vertical Slice systems) and C-15 (the MVP boarding fade leaves `fish`/`smoke`/`phone` live).

**Checks that found nothing:**
- In Bed breaks no existing AC: PC AC-4, AC-23, AC-40; Interaction AC-7, AC-8, AC-9, AC-14; DNS AC-6, AC-8, AC-11, AC-15; no Settings AC lists controller states.
- The PC and Interaction states tables agree on In Bed.
- Interior zones contradict no Retro Rendering AC (27–31) or edge case. PC rule 9 and Interaction AC-15 still hold with one home scene.
- No new registry entries are needed: the bed look values are local, and the points are scene markers.
- C-03 left no "pond's shack" anywhere.

---

## Game Design Issues

### Blocking
None.

### Run 1 findings
D-01 to D-17 are all **still open** and unchanged. None of the edits touched them:
- D-01 free trip home
- D-02, D-03 beaten-outright smoking items and the Unc Stick
- D-04 gear can flatten the needle
- D-05 warning lead vs trip home
- D-15 5–6 active decisions on the kayak
- D-06 to D-14, D-16, D-17 as in Run 1

### New warnings

⚠️ **D-18: Lying down and getting up cut the camera with no fade** (quick fix)
- `player-controller.md:419` says: "no state change moves the camera without a fade, except a capsize".
- Rule 22 moves the camera to the lying eye point on `lie_down`, and `get_up()` is a bare `place`. Both are instant cuts.
- Options: (a) both play the `placeholder_fade_s` fade (0.5 s), like boarding; (b) a short camera move with no black; (c) add the bed to l.419's exceptions.

⚠️ **D-19: In co-op, the last player up decides when everyone's day ends, and is never told anyone is waiting** (3c, Pillar 5)
- DNS l.36: the overnight starts when every connected player is in bed, or at midnight.
- The waiting list shows only to players already in bed (DNS l.282), and a joiner counts as up (l.220).
- It is not a trap: a waiting player can get up, and midnight caps the wait. But going to bed at 14:00 can mean up to 600 real seconds of waiting, and an AFK friend (stepped away from the keyboard) holds the day.
- Options:
  - (a) A small "Sam's in bed" cue for players still up.
  - (b) Start the overnight when most players are in bed. Risky: the others could end the day on someone holding fish on their stringer, which spoils them. That is against Pillar 2 and a new griefing route.
  - (c) Accept it, since midnight caps it.

### New info
- **D-20:** In bed, `smoke`, `fish` and the phone stay live in the Gameplay context, and no owner has yet said which are blocked. Chill Meter & Smoking and Casting & Tangle should decide. Smoking in bed fits the fantasy; `fish` should probably be blocked.
- **D-21:** With windows that show only sky colour, a waiting player never sees the pond or their friends. Options: accept; a static pond picture in each window, tinted by `time_of_day` (art-director's call); or leave it for level design later.

### Pillar alignment changes
- Player Controller: P2, P4, P5. In Bed adds a co-op moment; D-18 and D-20 apply.
- Day, Night & Sleep: P2, P5; D-05 and D-19 apply.
- Retro Rendering: P4 (one scene, no load at the door) and P1; D-09 and D-21 apply.
- The other five GDDs are unchanged from Run 1.

---

## Cross-System Scenario Issues

Scenarios walked: 5
1. **SA: Walking through the shack door at 23:00** (Retro Rendering rule 13, Player Controller, Interaction)
2. **SB: Co-op bedtime with the In Bed state** (DNS rule 7, PC rule 22, Interaction rules 2 and 5)
3. **SC: Midnight on the pond with a fish on** (DNS, catch-state flags, PC `place`)
4. **SD: Turn & Burn or a quit, then Repack** (Save/Load, DNS, PC)
5. **SE: Boarding at the dock at MVP** (Interaction, PC, Settings & Input)

### Blockers
None.

### Warnings

⚠️ **SA: A see-through-proof door may not stop the interaction cast** (Retro Rendering, Interaction, Player Controller)
- Retro Rendering rule 13 lets the door be "a closed door the player passes through". A door the body passes through has no body collision.
- But Interaction rule 3 hides objects only behind "anything solid".
- If the door is not solid to the sphere cast, a player on the porch can get a prompt and tint for an object inside the shack within 2.0 m (for example The Drop Box) that they cannot see.
- Options:
  - (a) Rule 13 or the level rules require the door to block the interaction cast while letting the body through (a separate collision layer).
  - (b) Use only "an entry with a turn" or "a dark threshold", whose walls already block the cast.

⚠️ **SB: Leaving In Bed by any route other than "Get up" leaves Day, Night & Sleep counting the player as in bed** (DNS, PC, Hunger, Munchies & Drunk not designed)
- PC rule 22 says "Any other `place` from In Bed… works as from any state", so the player ends On foot.
- But DNS rule 7 clears a waiting player only when they "get up with `interact`".
- A `place` that is not the overnight or a load leaves DNS still counting the player as asleep, so the overnight could start while they walk around. The 10-beer blackout calls the wake-in-bed routine (DNS rule 9), which would do this if a player can drink in bed.
- Option: DNS clears a player's in-bed flag whenever Player Controller leaves In Bed by any route. Hunger, Munchies & Drunk should also say whether drinking is possible in bed.

⚠️ **SB (cont.):** N-01 (no exit for the "Get up" target), D-18 (camera cut) and D-19 (no cue for players still up) all show up in this scenario.

### Info
- **SC, SD:** fully defined. C-03's wording now places every load in the saved area's shack.
- **SE:** unchanged from Run 1. C-15 is carried.

---

## GDDs Flagged for Revision

| GDD | Reason | Type | Priority |
|-----|--------|------|----------|
| player-controller.md | S4 and C-01 secondary references; N-02 (no bed look formula); D-18 (camera cut); N-05 is in Gear | Consistency / Design | Warning |
| interaction.md | N-01 ("Get up" exit); S4 secondary references; its own `/design-review` still pending | Consistency | Warning |
| day-night-sleep.md | SB (in-bed flag on other exits); D-19; C-04 l.256; S4 cross-reference and AC | Scenario / Design | Warning |
| retro-rendering.md | SA (the door must block the interaction cast); C-01 l.365; C-12 l.391; N-06 | Scenario / Consistency | Warning |
| save-load.md | C-08 l.240 and l.243; N-06 | Consistency | Warning |
| gear-item-database.md | N-05 | Consistency | Info |
| systems-index.md (not a GDD) | N-03 (Save/Load's layer) | Consistency | Warning |

---

## Verdict: CONCERNS

There are no blocking issues:
- Both Run 1 blockers (C-01, S4) are resolved in the rules.
- No new contradiction, missing mechanic or undefined behaviour of blocking severity was found.

What remains:
- **Consistency:** 3 new warnings (N-01 to N-03) and 4 fixes with stale secondary references, plus 6 warnings carried from Run 1 awaiting your decisions.
- **Design:** 17 Run 1 findings still open and 2 new warnings (D-18, D-19).
- **Scenarios:** 2 new warnings (SA, SB).

Many of the new items are one-line edits: the secondary references, N-01, N-05, N-06, the C-04/C-08/C-12 leftovers, and D-18 option (a).

Architecture can begin on CONCERNS. The three GDDs at Needs Revision still need their own re-approval (`/design-review`), and Interaction still needs its first `/design-review`.

---

# Appendix: Run 1 report (superseded by Run 2 above)

## Run 1: Cross-GDD Review Report

Date: 2026-11-17
Skill: `/review-all-gdds` (first run; full focus; lean review mode, standard workflow, guided automation)
GDDs Reviewed: 8 of 8 present
Not read: none
Focus: full (consistency + design theory + scenario walkthrough)
Systems Covered: Player Controller, Interaction (E), Day, Night & Sleep, Settings & Input, Retro Rendering, Fish Database & Spawn Tables, Gear & Item Database, Save/Load (Repack)
Context read: `game-concept.md` (pillars and anti-pillars), `systems-index.md`, `design/registry/entities.yaml` (37 entries)

**How it ran.** The GDDs were read by section (coordination rule 6), not whole. Phase 2 (consistency) and Phase 3 (design theory) ran as parallel `game-designer` sub-agents. Each was given exact section line ranges instead of pasted text, a deviation from the skill so that about 350 KB was not copied into two prompts. The Phase 2 agent hit its turn limit once and was resumed. For acceptance-criteria coverage (2f), it read every GDD's AC section except Player Controller AC-1..23 and AC-26..36 and most of Retro Rendering's ACs, which it only scanned with Grep. Phase 4 (scenarios) was run in the main session from the Detailed Design and Edge Cases sections of Day, Night & Sleep, Save/Load, Player Controller and Interaction. Key claims from both agents were spot-checked against the GDD text.

Status note: `player-controller.md` line 3 still says "In Review", but the systems index and `reviews/player-controller-review-log.md` record it as Approved at its 2nd review. It was treated as Approved.

---

## Consistency Issues

### Blocking (must resolve before architecture begins)

🔴 **C-01: One light profile per scene, but the home scene holds both the shack interior and the dock**
- `retro-rendering.md` States (l.70–76): the shack is "Interior", the dock is "Outdoor", and "A profile changes only when a scene loads … There is never a blend between profiles."
- `player-controller.md` rule 9 (l.48): "The walkable area is the home scene's own collision: the shack inside, the porch, the path and the dock."
- `interaction.md` AC-15 (l.370) loads every shack and dock interactable in "the home scene".
- Walking out of the shack onto the dock has no lighting rule that can be built. Architecture would inherit a scene structure that no GDD defines.
- Options:
  - (a) Retro Rendering adds zone or volume profiles within a scene, with a hard switch or a short blend at the door.
  - (b) The shack and the dock become separate scenes with a load at the door. Player Controller rule 9 and Interaction AC-15 change, and Scene Flow owns the door transition.
  - (c) The home scene is Outdoor, with an interior override volume.

### Warnings

⚠️ **C-02: The Puff-Go's "usable while paddling" has no data source**
- `gear-item-database.md` l.229 and AC-31 (l.408) need to know whether the player is paddling.
- `player-controller.md` l.371 says Chill Meter & Smoking read nothing from it, and "paddling" is undefined: it could mean the Kayak state, or `move.y` ≠ 0.
- Options: (a) Player Controller publishes its state to Chill Meter, which becomes a soft dependent; (b) Gear redefines the flag as "in the kayak".

⚠️ **C-03: "the pond's shack" vs "the saved area's shack"** (quick fix, ~1 min)
- `player-controller.md` l.68, AC-25 (l.477) and CR l.432, plus `save-load.md` l.189, all say a load places the player in "the pond's shack".
- `save-load.md` rule 7 (l.40) says "The saved pond does not place the player": only the area's home pond has a shack.
- So PC AC-25 cannot pass for a save made on a non-home pond.
- Fix: reword all four places to "the saved area's shack".

⚠️ **C-04: `place` is listed as downstream on both sides** (quick fix)
- `player-controller.md` l.366–367 lists Day, Night & Sleep and Save/Load as callers of `place`.
- `day-night-sleep.md` l.252 and `save-load.md` l.189 each list Player Controller as *their* dependent.
- Fix: pick one direction. Player Controller owns `place`, so DNS and Save/Load depend on it. Move the rows and align index rows 1, 3 and 24.

⚠️ **C-05: Interaction and Player Controller form a cycle that isn't declared**
- `interaction.md` l.263 has Player Controller as a hard upstream.
- `interaction.md` l.277 also has it as a soft downstream: "The kayak and 'Get out' prompts that start Boarding".
- PC's upstream table (l.350–357) and index row 1 have no Interaction row. PC l.110 and l.363 still mark Interaction "(not designed)".
- Options: (a) add Interaction (soft) to PC and to row 1, and record the cycle and how it is resolved under the index's Circular Dependencies; (b) treat the kayak `use` as a PC-owned callback that Interaction only relays, so it is not a dependency.

⚠️ **C-06: Day, Night & Sleep and Interaction disagree on hard vs soft, and each lists the other in both directions**
- `day-night-sleep.md` l.244: Interaction is "Hard".
- `interaction.md` l.265 lists DNS as a soft upstream, and l.278 lists it as a soft downstream. This is already Interaction OQ7.
- Options: (a) soft both ways, with DNS owning the bed's `query`/`use`; (b) make it hard. Either way, keep one direction only.

⚠️ **C-07: At MVP, nothing enters the Cutscene / Loading context for the overnight**
- `day-night-sleep.md` rule 8 (l.38): "the Cutscene / Loading context begins".
- `settings-input.md` l.190 says Scene Flow & Loading starts and ends that context, and Scene Flow is Vertical Slice (index row 5).
- DNS's MVP fallback (l.232) covers only the wake and the clock. Interaction AC-8 and Settings AC-58 rely on the overnight changing the context.
- Options: (a) DNS enters and leaves the context itself at MVP, as Player Controller does for its placeholder fade, and Settings allows DNS as a starter; (b) pull a minimal Scene Flow stub into MVP.

⚠️ **C-08: Save/Load says Day, Night & Sleep owns `game_time_paused`** (quick fix, ~1 min)
- `save-load.md` Formula 2 (l.127) cites "Day, Night & Sleep rule 2 (the solo pause)".
- `settings-input.md` rule 17 (l.129) owns it.
- Fix: cite Settings rule 17, and add the flag to both GDDs' Settings ↔ Save/Load rows.

⚠️ **C-09: Player Controller needs Inventory to know the equipped kayak, but does not list it**
- `gear-item-database.md` l.120: "The caller fetches the loadout from Inventory and passes it in."
- PC's Dependencies (l.355) and index row 1 do not list Inventory & Storage.
- Options: (a) add Inventory (soft) to PC and row 1; (b) Gear's `resolve` fetches the loadout itself.

⚠️ **C-10: Index row 3 is missing Day, Night & Sleep's catch-state upstreams** (quick fix)
- `day-night-sleep.md` l.234 lists Casting & Tangle, Bite Timing and Reel-in Needle as soft (`catch_in_progress`).
- Index row 3 omits them, and rows 8 and 10 do not list DNS.

⚠️ **C-11: Index row 6 is missing two Retro Rendering upstreams** (quick fix)
- `retro-rendering.md` l.364–365 lists Player Controller and Scene Flow & Loading (soft).
- Row 6 does not.

⚠️ **C-12: Stale statuses and references** (quick fixes)
- `player-controller.md` l.354 and `retro-rendering.md` l.362 say Settings & Input is "In Review". It is Approved.
- `retro-rendering.md` l.364 and `save-load.md` l.189 say Player Controller is "Designed". It is Approved.
- `fish-database-spawn-tables.md` CR l.388 says Gear is "Not written", and l.129 and l.326 say "None of these systems has a design doc yet". Gear has been Approved since 2026-11-16.
- `gear-item-database.md` l.313 cites "kayak Open Question 3", which is closed at l.434.
- The concept doc's status is cited differently: Gear CR l.355 says "Approved", Fish DB CR l.391 says "In Review". `game-concept.md` l.4 still says "In Review", while its Next Steps say APPROVED.
- `player-controller.md` l.3 still says "In Review".

⚠️ **C-13: Interaction's bidirectional check and OQ8 are stale, and one priority label is wrong** (quick fix)
- `interaction.md` l.286 and OQ8 (l.402) say Inventory, Flip Phone and Pond & Area Travel do not list Interaction. Index rows 19, 25 and 14 now do, so OQ8 can close.
- `interaction.md` l.275 calls Flip Phone & FishMail "MVP". It is Vertical Slice (row 25).

### Info

ℹ️ **C-14: MVP interactables owned by Vertical Slice systems**
- `interaction.md` rule 7 (l.44–57) routes the fridge, dresser, Tackle Box and Cooler through Home & Dock Menus, the Computer through Flip Phone, and the Map through Pond & Area Travel. These are Vertical Slice or Alpha systems.
- By its own AC-15, those objects would load dimmed at MVP.
- Options: name MVP stand-in owners, as Deliveries does for its dock order screen, or mark those rows as post-MVP. (See also S1.)

ℹ️ **C-15: The MVP boarding fade leaves `fish`, `smoke` and `phone` live**
- `player-controller.md` states table (l.87): Boarding has no live actions.
- At MVP, though, PC drops only `move`, `look` and `interact`, while `settings-input.md` l.151 keeps `fish`, `smoke` and `phone` live in Gameplay.
- Options: PC publishes its state to Casting and Chill Meter, or the MVP fade switches context.

ℹ️ **C-16: Wording** (quick fix)
- `gear-item-database.md` l.74 says "hit Space". It should say press `fish`, which can be rebound.
- `interaction.md` rule 9 (l.65) gives "the bed in a cutscene" as a dimmed-text example. That case can't happen, because Interaction is Suspended in Cutscene / Loading (rule 2).

ℹ️ **C-17: Save/Load cites a Fish DB AC that tests something else**
- `save-load.md` CR l.242 cites Fish DB AC-41 for "unknown ids ignored". That AC tests a catch request's logged set, not loading a save.
- Options: add Fish DB (soft, entry ids) to Save/Load's Dependencies, or drop the citation.

**Consistency checks that found nothing:**
- Gear kayak steps → PC Formulas 4 and 6, with ranges matching the registry.
- DNS phase hours → Retro Rendering Formulas 2–3, and the 0.1 s `dt` cap.
- Settings Formula 1 → PC Formulas 2–3.
- Fish DB Formula 1 → Gear AC-23 bands.
- Chill levels → Retro Rendering vibrance.
- Interaction's reach, berth and walk values → PC.
- The overnight's wake-up save order: DNS rule 8 matches Save/Load rules 5–6.
- The forced-exit path: Settings rule 20 matches Save/Load and DNS AC-19.
- Spoilage touches only fish.
- No tuning knob is owned twice, apart from C-08.

---

## Game Design Issues

### Blocking
None. No anti-pillar is violated, and there is one dominant progression loop (3a).

### Warnings

⚠️ **D-01: Turn & Burn then Repack defeats the midnight race**
- `save-load.md` rule 7 (l.40) accepts this on purpose: "Turn & Burn then Repack is a free trip home".
- It undercuts a key dynamic in `game-concept.md` l.76: "race midnight to get the catch in the box before it spoils".
- It also makes the same decision cost different players different amounts: players who play optimally route through the menus, everyone else pays the trip.
- Options: (a) keep it as accepted; (b) add an in-game "head home" action so the free trip happens in the game rather than through the menus; (c) load a Turn & Burn save at the pond the player left. Option (c) conflicts with rule 7's reason that only the home pond has a shack.

⚠️ **D-02: Some smoking items are beaten outright by others**
- `gear-item-database.md` Formula 2 (l.217–229):
  - Puff-Go equals the Dab Rig (3.0 / 1.0) and is also usable while paddling.
  - Heady Bong (2.5 / 1.0) beats the Beaker Bong (2.0 / 1.0).
  - The Dab Rig beats the Mini Rig, which beats the Nectar Collector.
  - Rolling Papers (1.25 chill per gram) are worse per gram than the starter One Hitter (2.0).
- Options: (a) treat it as a price ladder that Economy must price in order; (b) give each beaten item a niche; (c) cut the redundant items, which also helps Pillar 4.

⚠️ **D-03: The Unc Stick is better at everything**
- `gear-item-database.md` l.199 already accepts this, but only if Economy prices it late.
- Options: (a) late price only; (b) unlock it from a Fishing Log milestone. Option (b) is Pillar 1-safe.

⚠️ **D-04: Gear limits vs needle difficulty: gear could flatten the mastery hook**
- `gear-item-database.md` l.179: gear can halve or double any stat.
- Gear also adds +2 forgiveness (capped by `flat_max`) and +0.5 s of hook-set window.
- Put together, that is roughly 4× easier on the needle's two main axes.
- If Reel-in Needle spreads difficulty by rarity across less than that range, a fully geared player lands a Legendary more easily than a starter player lands a Common. That erodes "Mastery: landing a Legendary on a faster needle" (`game-concept.md` l.137).
- Options: (a) the Needle GDD guarantees a rarity spread wider than the gear band; (b) narrower per-key `pct_floor`/`pct_cap` for the needle keys; (c) accept it.

⚠️ **D-05: The midnight warning lead time isn't tied to how long a trip home takes**
- `day-night-sleep.md` rule 4 (l.30): the first warning comes 180 real seconds before midnight.
- The Drop Box is in the shack, so a trip home means paddle to the berth, climb out, then walk. No document ties the lead time to the longest return trip on a pond.
- The concept's own risk (l.248) asks that midnight "rarely surprises".
- Options: (a) a level-design limit, such as the round trip from any fishable spot ≤ 0.7 × `warn1_lead_s`; (b) work out each pond's lead time from its size; (c) a drop-off point on the dock.

⚠️ **D-15: Attention budget: 5–6 active decisions on the kayak**
- At the core moment the player is deciding:
  1. Shade position.
  2. Cast, bite and needle.
  3. When to smoke.
  4. When to eat.
  5. When to go home (clock and spoilage).
  6. Stringer capacity (the starter Rope Stringer holds 5).
- That is more than 4, and Submission is the top-ranked aesthetic. Mitigations already exist: 3 and 4 merge into one "one more hit?" decision, and Night removes 1.
- Options: (a) one HUD "head home" cue that merges 5 and 6; (b) a larger starter stringer; (c) keep the clock passive until the first warning.

**Forward risks (they depend on systems not designed yet; they are not defects in the eight GDDs):**
- ⚠️ **D-10: Pillar 1 vs "buy weed"**
  - Strains are consumable and specific to each pond (Fish DB l.66), so money is an input to rarity access that keeps recurring.
  - Pillar 1's design test (`game-concept.md` l.148) says only "Money buys travel and gear".
  - Options: reword Pillar 1 (the log unlocks a strain, money restocks it); make the first gram free; or accept it.
- ⚠️ **D-11: A possible Legendary farm through YAK LOCK on a finished pond**
  - Gear l.197: a raised YAK LOCK bonus pays a guaranteed Epic or Legendary. How often is undecided (Gear OQ15).
  - Dab Rig + Gas Mask gives ×6 chill per hit.
  - Fish DB l.363: once a pond is complete, a Legendary comes in every 6.5–10 Top Shelf bites.
  - Owners: Chill Meter (a cap per state or per day) and Economy (lower prices for repeat entries).
- ⚠️ **D-12: Sleeping may replace eating**
  - The bed works at any hour, and each system "decides its own reset" (`day-night-sleep.md` l.42; already DNS OQ3).
  - Hunger must not reset in full overnight, or the "one more hit vs Munchies" dynamic disappears.
- ⚠️ **D-13: Co-op: whose cash ends up in the Drop Box?**
  - `save-load.md` l.82 makes The Drop Box a *world* section, and l.83 makes cash a *player* section.
  - The overnight puts "the cash … in the box" (`day-night-sleep.md` l.40), so nothing says whose cash it is.
  - Owners: Deliveries & Drop Box, Economy and Multiplayer.
- ⚠️ **D-14: Co-op: does passing a joint pass the tier?**
  - Rolling Papers are "shareable in co-op" (Gear l.218).
  - If a shared hit sets the receiver's tier, a new guest catches Legendaries on their first join.
  - Owners: Chill Meter and Multiplayer.

### Info
- ℹ️ **D-06: Shade is always the better spot.** Shade changes bite speed, never what bites. That works as a positioning skill, but it is not a trade-off.
- ℹ️ **D-07: Smoking gear moves rarity odds through the Chill state.** The owner decided this is intended. Pillar 1's design test could add a clause so that later reviews stop flagging it.
- ℹ️ **D-08: Only two GDDs have `## Player Fantasy`.** That is advisory at the standard workflow, and the other six imply a fantasy clearly in their Overview and Game Feel sections.
- ℹ️ **D-09: The YAK LOCKED blur isn't covered by the shade guarantee.** The 3:1 shade-gap guarantee (`retro-rendering.md` l.12) lists time, Brightness and vibrance, not the blur. Decide whether the blur may impair the shade.
- ℹ️ **D-16: No difficulty increase between ponds.** Needle difficulty scales by rarity, not by pond, so the difficulty curve is a sawtooth with no rising baseline.
- ℹ️ **D-17: Money has no late-game sink.** After the last ticket, only weed and food spend money.
- ℹ️ **"Top fisherman in the USA" has no system that measures "top".** Fishing Log & Unc could own a title.

### Pillar alignment

| GDD | Pillars served | Drift / anti-pillar |
|---|---|---|
| Fish Database & Spawn Tables | P1 (enforces it), P3, P5 | none |
| Gear & Item Database | P1, P2 (gear never lost), P4 | D-07 is wording only; "NOT a simulation" holds |
| Day, Night & Sleep | P2, P5 | the daily deadline is a known concept risk (l.248); D-05 |
| Save/Load (Repack) | P2, P5 | D-01 |
| Player Controller | P2, P4, P5 | tipping a friend is a comic setback, not PvP |
| Interaction (E) | P2, P5 | none |
| Settings & Input | P2, P4, P5 | none |
| Retro Rendering | P4, P1 (makes the high visible) | D-09 |

### Resources: sources and sinks

| Resource | Sources | Sinks | Flag |
|---|---|---|---|
| Money | Jimmy's payout, Quick Sell, junk | Weed (recurring), gear (once), food and beer, pond pictures, tickets | D-11, D-17 |
| Fish | Catches | Drop Box, Quick Sell, spoilage (down to the Quick Sell price), blackout | Healthy, pending Economy |
| Weed / concentrate | The Guy (overnight) | `grams_per_hit` | Each pond's strains are dead stock at the next pond: a soft sink |
| Chill | Hits | Drain; the daily reset is undefined | D-12 |
| Hunger / Munchies | Smoking, time | Food | D-12 |
| Gear | Purchase | None (never lost) | Each ladder ends in a top step |
| Time | 1080 s a day, unlimited days | An early sleep | No calendar pressure (good for P2) |

3a: one dominant loop (log → strain → rarity → pond → area), with money and gear as support. 3g: one coherent identity, a calm collector who gets better with tools, on a gentle daily rhythm, in a world that never trips him up.

---

## Cross-System Scenario Issues

Scenarios walked: 5
1. S1: Solo bedtime at any hour → overnight → wake-up save → wake (Interaction, DNS, Settings & Input, Save/Load, Player Controller, Inventory, Deliveries)
2. S2: Midnight on the pond with a fish on (DNS, Casting/Bite/Needle `catch_in_progress`, Settings pause, Player Controller `place`, Inventory spoilage)
3. S3: Turn & Burn or a quit at 23:50 or during Midnight Grace, then Repack (Save/Load, DNS, Player Controller, Scene Flow)
4. S4: Co-op bedtime with a friend still on the water (DNS rule 7, Interaction rule 5, Player Controller, Multiplayer, Deliveries)
5. S5: Boarding and getting out at the dock at MVP (Interaction, Player Controller, Settings & Input, DNS clock)

### Blockers

🔴 **S4: Co-op bedtime: nothing defines the body or camera of a player In Bed (waiting)** (DNS, Interaction, Player Controller, Multiplayer)
- At the step "player A uses the bed while B is up":
  - `day-night-sleep.md` rule 7 (l.36) says A "lies in bed and waits; the world runs on around them", and the clock keeps running, so A's context stays Gameplay.
  - `interaction.md` rule 5 (l.38) makes "Get up" the target "because the lying player's view is not the player's to aim".
  - `player-controller.md` has no In Bed state (its states table l.84–100), so `move` and `look` stay live.
- Undefined:
  - Can A walk out of bed with `move`?
  - Who places A in the bed (`place` resets to On foot, rule 17)?
  - What does A's camera show?
  - What does "Get up" return A to?
- Already open as Interaction OQ2. It only affects co-op (Alpha), but Multiplayer constrains state from day one (index l.188).
- To resolve: choose an owner, either (a) a Player Controller In Bed state (no `move`, limited `look`, entered by DNS, left by "Get up" to a bedside point), or (b) DNS holds the body through Settings & Input's context (an "In Bed" context with only `interact` and `menu` live).

### Warnings

⚠️ **S1: The MVP has a bed, a Drop Box and a wake in the shack, but the concept puts the shack interior in the Vertical Slice** (concept, DNS, Interaction, Deliveries)
- `game-concept.md` l.291: "Explicitly NOT in MVP: The shack interior…".
- But these MVP pieces all need it:
  - `day-night-sleep.md` (MVP): the bed is "an interact object in the shack" (rule 5), and the wake is in "the current area's shack bed" (rule 9).
  - The Drop Box (MVP) is a shack object (`interaction.md` l.52).
  - Interaction's rule 7 heading calls all ten objects "The MVP interactables".
- Nothing says what the MVP greybox shack contains. Together with C-07 (no context owner for the overnight at MVP) and C-14 (Vertical Slice owners), the MVP sleep loop has an undefined frame.
- To resolve: one line in the concept or the index naming the MVP greybox shack's objects (bed, Drop Box, and the dock order screen), or move the bed and Drop Box to the dock for MVP.

⚠️ **S3: Placement wording** (Save/Load, Player Controller)
- The mid-grace and 23:50 cases are fully defined: `save-load.md` l.151 and DNS edge cases save 24.0, and loading starts the overnight at once.
- The remaining issue is C-03's "pond's shack" wording, which would place a non-home-pond save wrongly. D-01's free trip home is the accepted design consequence.

⚠️ **S4 (cont.): Drop Box cash attribution in co-op is undefined.** See D-13. It belongs to the Deliveries, Economy and Multiplayer GDDs.

### Info

ℹ️ **S2: Midnight with a fish on is fully defined**
- Grace, pause during grace, timeout loss, and drift-off from the kayak via `place` "from any state" are all covered (`day-night-sleep.md` rule 6 and Edge Cases).
- One thing to watch: a fish landed during the grace shows a catch banner and then spoils minutes later. That is by design (rule 6), but HUD & Catch Banner should not celebrate it as sellable.

ℹ️ **S5: The MVP boarding fade**
- During the 0.5 s `placeholder_fade_s` the context stays Gameplay, so the clock runs for 0.5 s (negligible) and `fish`, `smoke` and `phone` stay live (C-15).
- Midnight during the fade is covered by `place` "from any state".

---

## GDDs Flagged for Revision

| GDD | Reason | Type | Priority |
|-----|--------|------|----------|
| retro-rendering.md | C-01: one profile per scene vs a home scene that holds the shack and the dock | Consistency | Blocking |
| player-controller.md | C-01 (rule 9 "home scene"); S4: no In Bed state; also C-03, C-04, C-05, C-09, C-12, C-15 | Consistency / Scenario | Blocking |
| day-night-sleep.md | S4: In Bed (waiting) has no body or camera owner; also C-06, C-07 | Scenario | Blocking |
| interaction.md | C-01 (AC-15), C-05, C-06, C-13, C-14, C-16; S4 (OQ2); its first `/design-review` is pending | Consistency | Warning |
| save-load.md | C-03, C-08, C-17; D-01 | Consistency / Design | Warning |
| gear-item-database.md | C-02, C-12, C-16; D-02, D-03, D-04 | Consistency / Design | Warning |
| settings-input.md | C-07: allow a Cutscene / Loading starter at MVP | Consistency | Warning |
| fish-database-spawn-tables.md | C-12: stale status references | Consistency | Warning |
| systems-index.md (not a GDD) | C-04, C-05, C-10, C-11: dependency rows | Consistency | Warning |
| game-concept.md (not a system GDD) | S1: MVP shack scope; C-12: status line; D-07 and D-10: Pillar 1 wording | Design | Warning |

---

## Verdict: FAIL

There are two blocking issues, and both are narrow:
- **C-01:** a rule contradiction about scene and lighting structure.
- **S4:** undefined behaviour for the co-op In Bed (waiting) player.

There are 12 consistency warnings (6 of them quick edits), 6 design warnings plus 5 forward risks, and 3 scenario warnings. No anti-pillar is violated, and the progression structure is coherent.

### Required actions before re-running
1. **C-01:** owner decision on the home scene's structure (zone profiles in Retro Rendering, or a scene split at the shack door, or an Outdoor scene with an interior override). Then edit `retro-rendering.md` States/rule 13, or `player-controller.md` rule 9 and `interaction.md` AC-15, to match.
2. **S4:** owner decision on who holds the body and camera of a player In Bed (waiting): a Player Controller state, or a Settings & Input context entered by Day, Night & Sleep. Then edit `player-controller.md` (states table, rule 17) and `day-night-sleep.md` rule 7, and close Interaction OQ2.
3. Recommended in the same pass: the quick fixes C-03, C-04, C-08, C-10, C-11, C-12, C-13 and C-16.
