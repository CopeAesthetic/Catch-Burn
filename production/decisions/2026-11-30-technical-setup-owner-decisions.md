# Owner Decisions: Technical Setup Gate Follow-ups

**Date**: 2026-11-30
**Decided by**: the owner, one decision at a time
**Source**: `production/gate-checks/gate-technical-setup-2026-11-30.md`, "Owner decisions the architecture needs" and Recommendation 4
**Needed before**: `/create-architecture`, which also waits for the rendering ADR

The gate named three decisions the architecture needs, separate from the engine prototype. All three are decided below.

---

## D1. Save/Load at MVP: stub it, with the real contract

**Decision**: At MVP, Save/Load (Repack) is an in-memory stub built on its real section contract. Save/Load stays in the **Vertical Slice** tier.

**The conflict**: `game-concept.md` (MVP Definition, "Explicitly NOT in MVP") defers save/load to the Vertical Slice. But two MVP systems depend hard on Save/Load: Fishing Log & Unc (`systems-index.md` row 16) and Deliveries & Drop Box (row 22). Inventory & Storage depends on it softly (row 19).

**What the stub is**:
- Save/Load's section registry (`save-load.md` rule 9) is built as **Foundation** code at MVP. A system registers its section's name, whether it is world or player state, and a version. It saves only stable ids and plain values (rule 9).
- Every stateful MVP system registers its section and can write it to plain values and read it back. This covers the Log, Deliveries, Economy, Inventory, Hunger and Day, Night & Sleep.
- New-game values come from each system's registered defaults (rules 11 and 13). Under D2, the MVP is solo only.
- **Not built at MVP**: disk writes, the three slots, the envelope header and checksum, backups and atomic writes (rules 1–4, 8 header, 10–11), save moments (rules 5–7), the co-op rules (rules 12–18), and all save UI (Repack, New Sesh slots, Turn & Burn, the "Couldn't save" notice).
- Progress lasts one session. Quitting loses everything. `fishing-log-unc.md` already says this for the log (Dependencies: "At MVP, where Save/Load is not built yet, the log lives for the session only").

**Why**:
- The MVP's kill test asks whether the loop is fun for 15 minutes on one pond. It doesn't need saving between sittings.
- Full Save/Load means 33 acceptance criteria. It also needs the slot list (Main Menu & Intro), the Repack loading screen (Scene Flow & Loading) and Turn & Burn (Flip Phone), all of them Vertical Slice.
- Building the section contract now does what the technical director asked: "The architecture must treat save ... authority as Foundation now". So the Vertical Slice adds files and UI on top and doesn't need to retrofit every system.
- Integration criteria such as Log AC-22 and Deliveries AC-18 can be tested at MVP as round trips in memory (to plain values and back). The file-level part waits for the Vertical Slice.

**Options not chosen**:
- A minimal real save: one slot, wake-up save only, auto-continue. This was rejected because it adds about 10–12 Save/Load criteria to an MVP that is already too large.
- Pulling full Save/Load into the MVP. This was rejected because it costs the most and drags parts of three Vertical Slice systems in with it.

**For the architecture**: the save-format ADR (technical director's ADR 3, "Save format and state ownership") must define the section registry interface now. The format and write method (`save-load.md` Open Question 4) can wait until the first Save/Load story, but the in-memory contract cannot.

---

## D2. MVP date against scope: split into a loop milestone and a full MVP

**Decision**: **2027-02-14 becomes the date for a loop milestone**: the kill-test build. The full 19-system MVP gets its own date once about **4 weeks of coding velocity** have been measured.

**The numbers**:
- The 19 MVP GDDs carry **591 acceptance criteria**, counted 2026-11-30 from the `AC-` lines in each GDD. There is no code yet.
- About 220 hours remain to 2027-02-14 at 20 h/week. That is about 22 minutes per criterion, before setup, ADRs, greybox and two tuning passes. The producer flagged this at the gate.

**The loop milestone**:
- **In**: 14 systems that hold about 473 of the 591 criteria. They are Player Controller, Interaction (E), Day, Night & Sleep, Settings & Input, Retro Rendering, Shade Sweet Spots, Casting & Tangle, Bite Timing, Reel-in Needle, Chill Meter & Smoking, Hunger, Munchies & Drunk, Fish Database & Spawn Tables (one pond), Gear & Item Database, and HUD & Catch Banner.
- **Trimmed**: each of the 14 is cut back to its loop-critical criteria. 473 is still about 2× what the time allows, so the trim is required, not optional.
- **Stubbed or fixed**: a fixed starter strain instead of the unlock chain, stubbed cash and log, and only as much Inventory as the loop needs (stringer, food, stash).
- **Deferred to the full MVP**: Strains & Unlock Chain, Fishing Log & Unc, Economy and Deliveries & Drop Box, plus most of Inventory & Storage. Together they hold about 118 criteria.
- **Pass or fail**: unchanged. It is the brief's kill condition, the loop fun for 15 minutes on one pond after two tuning passes.

**Why**:
- The kill condition tests only the loop: cast, bite, needle, smoke, and Chill against Munchies.
- Building progression and the economy before that test passes risks spending hours on a loop that gets redesigned.
- A date set from measured velocity replaces one set before any code existed.

**Options not chosen**:
- Moving the date and keeping the full scope. The rough estimate was 18–25 weeks, around April to late May 2027, assumed rather than measured.
- Accepting the risk as it stands.
- Running `/estimate` first.

**Still open**:
- The per-system trim, meaning which criteria are loop-critical. It needs a `/cut` or `/scope-check` pass, recorded before the first sprint plan.
- The full MVP date, set after about 4 weeks of coding.

---

## D3. Stage: accept both gates' concerns and advance to Technical Setup

**Decision**: The owner accepts the concerns of the 2026-11-16 Concept → Systems Design gate (`gate-systems-design-2026-11-16-rerun-2.md`, 6 concerns) and of the 2026-11-30 Systems Design → Technical Setup gate (`gate-technical-setup-2026-11-30.md`, 9 concerns) on the record, in one decision. The stage moves from **Concept** to **Technical Setup**, with no separate stop at Systems Design.

**Why**:
- The Systems Design work is done: 23 of 30 GDDs are approved, all 19 MVP GDDs among them. The producer called a stop at Systems Design "a paper step".
- No concern in either gate is a blocker, and neither gate had a check marked NOT ASSESSED.
- Accepting a concern records the risk. It doesn't close it: each one stays owed work, listed in each gate report's Accepted Risks section.

**Stage write**: `bash .claude/scripts/set-stage.sh "Technical Setup"` sets `project.yaml` `project.stage` and `production/stage.txt`.

---

## Owed edits (files this session was not cleared to change)

Another session is editing the GDDs and the systems index. These edits are left for that session or the next one.

**From D1 (save stub):**
1. `design/gdd/systems-index.md`
   - Rows 16 (Fishing Log), 19 (Inventory) and 22 (Deliveries): mark the Save/Load dependency "in-memory stub at MVP (owner decision 2026-11-30)".
   - Row 24 (Save/Load): keep the Vertical Slice tier and note "section registry (rule 9) built at MVP as Foundation".
2. `design/gdd/save-load.md`, Overview or Dependencies: add a note that at MVP only the rule 9 section contract exists, in memory, and rules 1–8 and 10–18 arrive with the Vertical Slice.
3. `design/gdd/deliveries-drop-box.md`
   - Dependencies, line ~175: "Without it: Nothing survives a quit" should add "At MVP the section lives in memory (stub); nothing survives a quit".
   - AC-18: mark it "in-memory round trip at MVP; file round trip at Vertical Slice".
4. `design/gdd/fishing-log-unc.md`, AC-22: add the same MVP note as AC-18. Its Dependencies row already says the log is session-only at MVP.
5. Other stateful MVP GDDs (Economy, Inventory & Storage, Hunger, Day, Night & Sleep): add a one-line note that each registers its section with the MVP stub. This is optional, and it can be left to their first story.

**From D2 (loop milestone):**
6. `design/game-brief.md`, line 4: "**MVP target date: 2027-02-14**" should become the loop milestone date, with the full MVP date to be set after about 4 weeks of velocity. The MVP frame (line ~293) should also name the loop milestone. `game-concept.md` says the brief wins where the two disagree, so this edit is needed for the concept change to hold.
7. `design/gdd/systems-index.md`, Priority Tiers: add the loop milestone as an MVP sub-milestone that lists the 14 systems. The tier column stays unchanged.
8. A `/cut` or `/scope-check` pass that picks the loop-critical criteria in each of the 14 systems. This is a task to run, not an edit.

**From D3 (stage):**
9. `design/gdd/systems-index.md` Next Steps, and any stage mentions in the GDDs: the stage is now Technical Setup.

**Done in this session**:
- `game-concept.md` MVP Definition and Scope Tiers updated for D1 and D2.
- Both gate reports have Accepted Risks sections.
- The stage files are written.
