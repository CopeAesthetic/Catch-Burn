# Scene Flow & Loading

> **Status**: Approved 2026-11-24 (sixth design review, lean: APPROVED, 0 blocking and 7 recommended; cross-GDD wording fixes from the consistency check of 2026-11-24 applied, not re-reviewed). Designed 2026-11-23 (lean, guided). First design review 2026-11-23: NEEDS REVISION, 5 blocking items, revised the same day. Second design review: NEEDS REVISION, 3 blocking items (Start's load failing in the intro, the menu kind's classification, the quit rules), revised 2026-11-24. Third design review 2026-11-24: NEEDS REVISION, 1 blocking item (a quit during Repack's load) and 15 recommended, all revised the same day. Fourth design review 2026-11-24: NEEDS REVISION, 2 blocking items (AC-18's pair check that could never fire, Save/Load rule 5's back to the menu) and 12 recommended, revised the same day. Fifth design review 2026-11-24: NEEDS REVISION, 2 blocking items (the `load_min_s` pair check that could never fire, Save/Load's Edge Case and AC-8 still running a Travel's quit at the load's end) and 8 recommended, revised the same day (not re-reviewed); see `design/gdd/reviews/scene-flow-loading-review-log.md`
> **Creative Director Review (CD-GDD-ALIGN)**: skipped — Lean mode
> **Author**: owner + Claude (design-system, lean review)
> **Last Updated**: 2026-11-24
> **Last Verified**: 2026-11-24
> **Implements Pillar**: Pillar 2 (Chill First, Never Punishing); Pillar 4 (Budget Charm); Pillar 5 (Better With Friends, Whole Alone)

## Summary

Scene Flow & Loading moves the player from one place to another and covers the move: the main menu to the shack, a saved game to its area (Repack), the kayak push-off and climb-out, the way back to the menu and the overnight's fade, with travel to other ponds and areas sketched for later. For each one it starts and ends the Cutscene / Loading context, plays a fade, a cutscene or a loading screen, and has the player placed behind the cover. A move takes no game time and writes no save of its own (New Sesh's first save is the one exception), and the push-off and climb-out can be skipped by a held press, though a skip never cuts a load.

> **Quick reference** — Layer: `Core` · Priority: `Vertical Slice` · Key deps: `Save/Load (Repack), Settings & Input, Player Controller` (soft: Day, Night & Sleep, Retro Rendering)

## Overview

*`creative-director`, `systems-designer` and `gameplay-programmer` not consulted for this section — Lean mode. Review manually before production.*

Scene Flow & Loading is the Core system that moves a player from one place to another and covers the move, so the player never sees a half-built level or a hard cut. It takes one kind of request, a **transition**, that names where the player is going, which entry point they arrive at, and which cover plays over the gap. **Six kinds are designed in full for the Vertical Slice:** **Start** (New Sesh: the menu, then the intro, then the shack), **Repack** (a loading screen of the saved area, then that area's shack), **push-off** (the dock to the kayak at the pond's launch point), **climb-out** (the kayak at its berth to on foot at the dock), **back to the menu** (Turn & Burn) and **overnight** (the fade Day, Night & Sleep asks for). Travel to another pond or area from the shack Map (Alpha) is sketched as further kinds and stays provisional until Pond & Area Travel is designed. In every kind this system does the same four things: it starts the Cutscene / Loading context (Settings & Input), plays the cover, has the player placed behind it (Player Controller's `place(point)`; Day, Night & Sleep's `wake_in_bed` for the overnight; the menu kind places no one), and ends the context. It owns when the screen is covered and for how long, not what happens behind the cover: Player Controller owns placement, Day, Night & Sleep owns the overnight's steps, Save/Load owns the save, Retro Rendering owns the light profile a scene brings, and Main Menu & Intro owns the menu screens and the intro's content.

Players meet this system as the kayak ritual. Every trip out is the climb in and the push-off, and every return is the climb out, so the loading screen the brief calls a problem is a short, characterful beat instead (brief: "turned into a feature"). Without it, every system that moves a player would invent its own fade and its own context handling, as Day, Night & Sleep and Player Controller each do now as an MVP stand-in. It serves **Pillar 2 (Chill First, Never Punishing)**: a move takes no game time, loses no save and never traps the player, and the push-off and climb-out can be skipped by a held press (owner decision 2026-11-23), though a skip only shortens the animation and never cuts a load. It serves **Pillar 4 (Budget Charm)** by using one cover set for every kind, and **Pillar 5 (Better With Friends, Whole Alone)** by designing solo first and leaving co-op transitions provisional (Open Questions).

**Decisions made for this section** (owner, 2026-11-23): this GDD defines one transition contract with the Vertical Slice kinds fully designed and travel sketched as provisional kinds, and the push-off and climb-out are skippable. Framing: technical, because Scene Flow is a Core system the player feels only through its covers. No ADR is cited because none exists yet. The Godot mechanism for loading a level in the background and swapping scenes is **NOT SOURCEABLE** from `docs/engine-reference/godot/` (there is no `modules/core.md`), so this GDD states what the player sees and when, and leaves the mechanism to an ADR (→ becomes an ADR).

## Detailed Design

### Core Rules

*`systems-designer`, `gameplay-programmer` and `engine-programmer` not consulted for this section — Lean mode. Review manually before production.*

Values named here (`cover_fade_s` and the rest) are in Formulas. Rules marked *owner decision* were chosen on 2026-11-23; the rest are proposed and open to review.

**The transition**

1. **One contract** (owner decision). Any system that moves a player asks for a **transition**: `transition(kind, owner, target)`. `kind` is one of the kinds in the table under rule 4. `owner` is the system that does the real work while the screen is covered. `target` is a scene id and an entry point id from data, and is empty for a kind that stays in the same scene. A transition is **per player**: it covers that player's screen and holds that player's input context.
2. **Three phases, always in this order.** **Cover** is the lead-in: a cutscene and then a fade to black, or just the fade (Start's is a fade from the menu, the intro, then a fade; rule 4). **Hold** is the time behind full cover, when the owner does its work (the overnight's steps run, the player is placed, a load finishes). A load can begin earlier: Start's and Travel's start behind their cutscene (rule 13). **Reveal** is the fade back up. The screen is never partly built on show, because the owner's work finishes before Reveal starts.
3. **The owner finishes by calling `release()`.** Hold ends when the owner has released **and** the Hold minimum is met (`load_min_s` for a loading screen, none otherwise). This system never decides that the owner's work is done; it only enforces the minimum and the failure rule (rule 14). Where several systems contribute to one Hold, the system named as `owner` collects their work and calls `release()` once the last one is done: Main Menu & Intro for Start (after Player Controller's `place` and Save/Load's first save, rule 12) and Save/Load for Repack, whose Loading state owns the read (its rule 11), after Player Controller's `place` (proposed, fourth design review 2026-11-24). For **back to the menu** this system is the owner: it performs the menu scene's load (rule 13) and releases once that scene has loaded; Save/Load (Turn & Burn, a forced exit under Settings & Input rule 20) only asks for it (owner decision 2026-11-24, fifth design review).

**Kinds**

4. **The six Vertical Slice kinds, and the provisional travel kinds:**

| Kind | Asked for by | Cover | Hold (owner's work) | Skippable |
|---|---|---|---|---|
| **Start** (New Sesh) | Main Menu & Intro | A fade from the menu to black (`cover_fade_s`), then the intro plays from black as the cutscene (Main Menu & Intro's content, any length) while the home level loads in the background; then a fade | If the home level is not yet loaded, the loading card with no minimum (rule 10); then `place` at the new game's wake point, then the first save (rule 12) | The intro: yes if Main Menu & Intro allows it, by the same hold (rule 8) |
| **Repack** | Main Menu & Intro, with Save/Load | Fade from the menu | **Loading screen** of the saved area (rule 10) while Save/Load reads the save and the area's home level loads. Then `place` each player at the wake point (Save/Load rule 7) | No |
| **Push-off** | Player Controller (its rule 15) | The push-off cutscene (`pushoff_s`), then a fade | Player Controller puts the player in the Kayak state at `launch_point` | Yes |
| **Climb-out** | Player Controller (its rule 16) | The climb-out cutscene (`climbout_s`), then a fade | Player Controller puts the player on foot at `disembark_point`, the kayak at its berth | Yes |
| **Back to the menu** | Save/Load (Turn & Burn; in co-op, a guest who leaves the session, Save/Load rule 17, provisional) | Fade | The menu scene is loaded (this system is the owner, rule 3), then the area is freed and the menu is shown at its pinned light (rule 14) | No |
| **Overnight** | Day, Night & Sleep (its rule 8; also its blackout wake, rule 9) | Fade | Day, Night & Sleep's steps, then its `wake_in_bed` places the player | No |
| **Travel** *(provisional)* | Pond & Area Travel | A cutscene (the push-off for another pond; an area travel scene is Pond & Area Travel's to decide), then a fade | A loading screen of the destination while its level loads, then the owner places at the entry (`launch_point` for a pond, the new shack for an area) | The cutscene only |

   Only the **load kinds** have a failure rule and a load against `hold_cap_s`: Start, Repack, Travel and **back to the menu**, whose load is the menu scene (owner decision 2026-11-24). Back to the menu is a load kind with no loading screen and no minimum, so its Hold is black (rule 10). Repack and Travel show the loading screen for at least `load_min_s`; Start shows it only if its level is not loaded when the intro and its fade end, and with no minimum, because the intro already covered the wait (rule 10). The push-off and the climb-out never load anything at the Vertical Slice, because Home and Lil' Puffin' Pond are one continuous space (brief). Player Controller's own `placeholder_fade_s` fade keeps covering the stuck placement, `lie_down` and `get_up` (its rule 17 and 22); those are not transitions.
5. **Placement is the owner's, and it happens behind full cover.** The owner calls `place(point)` (Player Controller rule 17) or its own state change, during Hold only, and it is the owner's **last act before `release()`** (Start's first save is the one act after it, rule 12), so Reveal always begins on a placed player (Day, Night & Sleep's `wake_in_bed` included). `place` never fades; this system's cover is the fade. The player's own position is never changed before Hold, so a transition that fails leaves them where they were (rule 14).

**Context, time and input**

6. **The context changes before input is read** (Day, Night & Sleep rule 8). The frame a request is accepted, the player's context becomes Cutscene / Loading and held actions are cancelled (Settings & Input rule 7). It becomes Gameplay (or Main Menu, for the menu kind) when Reveal completes, so the first live frame is fully visible. A transition that starts from the Phone, Settings or Rebind Capture is a forced exit (Settings & Input rule 20).
7. **In solo, game time stops for the whole transition** (Pillar 2). This is the answer Day, Night & Sleep (rule 2) and Chill Meter & Smoking (rule 8) were waiting for: the clock, the Chill drain and the Munchies and Hunger rates do not run in Cover, Hold or Reveal, so a trip out never costs daylight. Stopped means nothing advances: the overnight's Hold still runs Day, Night & Sleep's steps, which set the clock to sunrise and apply each system's daily reset (its rule 8; AC-4). In co-op the context is per player; whether the host's clock stops for one player's transition is Day, Night & Sleep's Open Question 8 (provisional below, rule 16).
8. **Skip is a hold of `interact`** (owner decision). During a skippable Cover, the live action is `interact` and nothing else. Holding it for `skip_hold_s` jumps the cutscene to its last frame, and the fade starts at once. A held action is cancelled at the context change (Settings & Input rule 7), so a player who is still holding `interact` from boarding must release and press again; mashing cannot skip by accident. A skip never shortens a Hold, a load or a loading screen (Formula 1). It has no "seen once" flag: every trip can be skipped, the first included. Start's intro is such a Cover cutscene (rule 4), so the same hold skips it; it is not in Hold. Main Menu & Intro decides whether the intro is skippable; this system supplies the same hold if it is.
9. **Nothing else is live.** `move`, `look`, `phone`, `menu`, and every other action are dropped in a transition. A quit request is not an action, and what it does depends on the kind (Edge Cases, Owner and quit). Save/Load queues it for the overnight, which runs it after the handover, and for a Travel, which runs it when the transition returns to Idle, the fade up complete and the player placed at the destination (its rule 6; owner decision 2026-11-24, fourth design review). In every other transition it is **not queued**: during a push-off or climb-out it runs Turn & Burn's steps, saves and exits; during a Repack (from the request until its fade up completes), during Start (until its first save begins writing) and during back to the menu, the game exits at once with nothing more written (rules 12 and 13; Repack: owner decision 2026-11-24, third design review). A Repack writes nothing: Save/Load's backup promotion runs only after it returns to Idle (Edge Cases; owner decision 2026-11-24, fifth design review).

**What the player sees**

10. **The loading screen** shows only for Repack, Travel and Start (back to the menu is a load kind but never shows it), during Hold: for Repack and Travel for at least `load_min_s` and until the load is done; for Start only if the load is not done when the intro and its fade end, until it is done, with no minimum. It shows the destination area's name and its picture (Visual/Audio Requirements), so a player always knows where they are going. It cannot be skipped, because it is the wait itself. Every other Hold, the menu kind's included, shows black.
11. **Every cover is drawn in the UI layer**, above the HUD and the Phone, at native resolution with no world effects (Retro Rendering rule 1). Vibrance, Brightness, dither and CRT scanlines never lighten black (Retro Rendering Edge Cases). The HUD is hidden and its message queues emptied in the context (HUD & Catch Banner rule 5), except the banners of a fish landed in the Midnight Grace, which the HUD keeps and shows after the overnight's wake (its rule 15).

**Working with Save/Load**

12. **Start's first save is the last act of its Hold** (proposed; Save/Load rule 6 updated to match 2026-11-23). It is written after `place` and before Reveal, so Reveal begins on a placed player whose game is already saved. The overnight's wake-up save runs the other way round (save, then `wake_in_bed`'s `place`; Day, Night & Sleep rules 8 and 9); what the two share is that both are written behind full cover, before Reveal. Save/Load rule 6 forbids a save during a scene load, so that rule gains this one exception. **A quit** that arrives at any point from the Start request until the first save **begins writing** is **not queued**: there is no new game to save yet, so the game exits at once with nothing written and the replaced slot untouched (Save/Load rules 2 and 6). One that arrives **while that write is running** lets it finish, then the game exits (a running save is never abandoned; owner decision 2026-11-24); if that write fails, the game exits without saving and shows no notice, because the new game is seconds old and the replaced slot is untouched (owner decision 2026-11-24, consistency check). **If the first write fails** (full disk, read-only folder), it is treated as a failed wake-up save (Save/Load rule 10; owner decision 2026-11-24): the slot New Sesh was replacing is untouched, Hold is released, play continues, the "Couldn't save" notice shows once, after the fade up completes, and the next save moment retries. A failed first save never fails the Start.
13. **`load_started(kind)` and `load_finished(kind, ok)`** are raised by this system for Start, Repack and Travel (proposed, 2026-11-24). **This system performs the scene load**: it starts the background load of `target` and sees it finish or fail, while the owner does the rest of Hold's work (Save/Load reads the save, Player Controller places) and may report a failure of its own, such as a missing entry point (rule 14). The load starts, and `load_started` is raised, when the request is accepted for Start and Travel (so the load runs behind the intro or the cutscene), and on the first frame of Hold for Repack, because Save/Load must read the save to learn the area. `load_finished(kind, ok)` is raised when the scene has loaded or failed. Back to the menu is a load kind too but raises neither: a quit during it is not queued (rule 9), so Save/Load has nothing to wait for. Save/Load uses the two events to know that no save may be written while a scene loads (its rule 6); a Travel's queued quit runs on `transition_finished` (rule 9), and a quit during Start or Repack is never queued (rules 9 and 12). The 10 s `quit_wait_cap_s` is Save/Load's; this system does not know about it. How the engine loads a scene is an ADR (Open Question 2).

**Failure**

14. **A load that fails never ends the save** (Pillar 2). It fails when the scene load fails, when the owner reports a failure of its own (a missing entry point, Save/Load's failed read), or when Hold passes `hold_cap_s`. **A failure reported before Hold begins is held** (owner decision 2026-11-24): Start's home level can fail to load while the intro is still playing, and a Travel can fail behind its cutscene. The cutscene and the fade out run to their end, then the state goes from Hold straight to Failed in Hold's first frame. A failure message is never shown mid-cutscene and the intro is never cut. The **old scene is freed only after the new one is loaded and the player placed**, so there is always something to go back to. On failure: Repack and Start return to the menu with the message "Couldn't load [area]. Your save is untouched." (nothing was written, so it is true); a Travel fails back to the origin, the player never having left it, with the same message in the HUD message line. **The menu kind** frees the area only after the menu scene is loaded, so a menu scene that fails to load, whether the owner reports it or `hold_cap_s` passes, ends in Failed and reveals the area again, the context returns to Gameplay, and the HUD message line says "Couldn't reach the main menu. Your game is saved." (Turn & Burn's save was written before the transition; proposed wording). The push-off, climb-out and overnight have no load to fail, but `hold_cap_s` is also a **watchdog** for them, and it ends in **Aborted**, not Failed: the screen is revealed where the player was, an error is logged, the owner is told the transition was aborted, `transition_finished(player, kind, false)` is raised, and **no message is shown** (a load message would be wrong for a push-off or an overnight). That is a defect path, never a design path, and it exists so a stuck owner can never leave the player on a black screen. This system rolls nothing back: an overnight aborted after its new-day step stays applied, and Day, Night & Sleep, which is told the transition was aborted, owns whether its steps can be re-run. A Failed or Aborted outcome fades up in one `cover_fade_s`. **The context changes when that fade completes, as in rule 6** (Main Menu for Repack and Start; Gameplay for Travel and a failed menu load), and the failure message is posted on the first frame of the new context, so the HUD's emptied queue accepts it and it shows on a fully visible screen, never during the cover.

**Requests and priority**

15. **One transition per player at a time, and the first one wins, with one exception.** A second request while one is running is refused, and the requester decides what that means (a second press on the kayak does nothing). Every transition raises `transition_finished(player, kind, ok)` when it returns to Idle, so a requester that was refused can ask again then (Day, Night & Sleep rule 9 does exactly this when a blackout's wake is running). The exception is a **forced** kind, the overnight (midnight, bed, the blackout wake), which cancels a running push-off or climb-out cutscene: the cutscene stops, the fade starts at once, and the owner's `place` wins (Player Controller Edge Cases). In solo this takes a same-frame race (midnight falling due on the frame a push-off is accepted), because time stops in Cover (rule 7); the real case is co-op, where the overnight covers everyone and a guest may be mid-cutscene. The cancelled transition's owner is told it was cancelled (so Player Controller lets `place` win) and the cancelled kind raises no `transition_finished`; the forced kind raises its own when it returns to Idle. A forced kind that arrives in a push-off's or climb-out's Hold or Reveal is refused like any second request and asks again on `transition_finished`. The menu kind is never forced over an overnight, because Turn & Burn is not offered in that context and a quit is queued (Save/Load rule 6).

**Co-op** *(provisional until Multiplayer is designed)*

16. **A transition covers only the player who asked.** In co-op a guest's push-off covers that guest's screen and nothing else; the host's world and the other players keep playing. The overnight covers everyone, since the day ends for all (Day, Night & Sleep). Travel in co-op, and which player's context stops the host's clock, are open (Open Questions).

### States and Transitions

One state machine per player, always one of five:

| State | What is happening | Context | Game time | Screen |
|---|---|---|---|---|
| **Idle** | No transition | Whatever the player's context is | Per Day, Night & Sleep | The world |
| **Cover** | The lead-in: the cutscene, then the fade out (Start: the fade from the menu comes first) | Cutscene / Loading | Stopped | World animating, then black |
| **Hold** | Behind full cover: the owner's work, a load, a minimum | Cutscene / Loading | Stopped | Black, or the loading screen |
| **Reveal** | The fade up | Cutscene / Loading | Stopped | Fading up from black |
| **Failed** | A load failed (rule 14) | Cutscene / Loading until the fade up completes, then Main Menu or the origin's context (rule 14) | Stopped until then | Black, then fading up to the old scene; the message posts on the first frame of the new context, never a crash |

| From | To | Trigger |
|---|---|---|
| Idle | Cover | A request is accepted (rules 1, 15); the context changes that frame (rule 6) |
| Cover | Cover (skipped) | `interact` held for `skip_hold_s` during a skippable cutscene (rule 8): the cutscene jumps to its last frame |
| Cover | Hold | The screen is fully black: the cutscene and the fade out are done |
| Cover | Hold (forced) | A forced kind cancels a running cutscene (rule 15): the fade starts at once |
| Hold | Reveal | The owner has called `release()` **and** the Hold minimum has passed (rule 3) |
| Hold | Failed | The owner reports a failed load (one reported earlier, during Cover, is held and fires in Hold's first frame), or a load kind's Hold passes `hold_cap_s`. The load kinds are Start, Repack, Travel and back to the menu (rule 14) |
| Hold | Reveal (aborted) | A non-load kind's Hold passes `hold_cap_s` (rule 14): the fade up shows the player where they were, with `ok` false and no message |
| Reveal | Idle | The fade up is complete; the context returns to Gameplay (or Main Menu) (rule 6) |
| Failed | Idle | The old scene fades up in one `cover_fade_s`; the context then becomes Main Menu for Repack and Start, and Gameplay for Travel and for a failed menu load, and the message posts on that first frame (rule 14) |

### Interactions with Other Systems

| System | Flows in | Flows out | Owner of the interface |
|---|---|---|---|
| Settings & Input | The context table; rule 7 (cancel held actions at every change) and rule 20 (forced exits) | `interact` as the live action in a skippable Cover (rule 8); the context changes (rule 6) | Settings & Input owns the contexts. Its Cutscene / Loading row lists `interact` as live (made); no new action |
| Player Controller | A push-off or climb-out request, its `place` and its state change in Hold, and its release | The cover; the start and end of Boarding and Disembarking | Player Controller owns the player's state and placement; this system owns the cover and the timing |
| Day, Night & Sleep | The overnight request (its rule 8) and its blackout wake (rule 9), and its release | The fade, so DNS's own stand-in fade (its rule 8) is retired; the context and the time stop (rule 7) | Day, Night & Sleep owns the steps and `wake_in_bed`; this system owns the fade and the context |
| Save/Load | Requests for back to the menu (Turn & Burn; a co-op guest who leaves) and, with Main Menu & Intro, Repack (rule 4); the saved area and the wake points (its rule 7); Start's first save (rule 12) | `load_started` and `load_finished` (rule 13); no save is asked for during a transition | Save/Load owns the save and the quit queue; this system owns the loading screen |
| Retro Rendering | The scene's light profile and region (its rule 13 and States) | Applies the scene's profile and region in Hold, behind the cover, before Reveal | Retro Rendering owns the profiles; this system chooses when the scene's one is applied |
| Main Menu & Intro (`design/gdd/main-menu-intro.md`, Designed 2026-11-24) | The Start and Repack requests; the intro's content; the menu scene | The cover, the loading screen, the skip hold for the intro, the failure message (rule 14) | Main Menu & Intro owns the screens and the intro; this system owns the covers |
| HUD & Catch Banner | — | The context: hidden and queues emptied (its rule 5) | HUD owns the hiding; this system owns the context |
| Interaction (E) | — | The context: Suspended in Cutscene / Loading (its rule 2) | Interaction |
| Chill Meter & Smoking; Hunger, Munchies & Drunk | — | Time stopped (rule 7) | Each owns its own rates; this system owns the time rule |
| Audio (`design/gdd/audio.md`, Designed 2026-11-24) | — | The cover's start and end, and the area, for the cover's audio and the area's ambience (Visual/Audio Requirements) | Audio owns the mix |
| Pond & Area Travel *(not designed)* | The Travel request, the destination and its entry | The loading screen, the failure rule | Pond & Area Travel owns where; this system owns how it is covered |
| Multiplayer *(Alpha)* | Which player a transition covers | Per-player transitions (rule 16) | Multiplayer |

## Formulas

*`systems-designer` lens applied for this section (Lean mode runs it for Formulas): every variable was worked at its minimum, its maximum and 0; the bounds it found are in the Variables tables and in the load checks below. Review manually before production.*

All values are starting values for the first Godot playtest (Open Questions). None of these formulas touches a registered value, a cost or a reward, so no registry entry is overridden and there is no feedback loop.

### Formula 1: Transition time

The transition_time formula is defined as:

`transition_time_s = lead_s + cover_fade_s + hold_s + cover_fade_s`

with `lead_s = cutscene_s` if the cutscene runs out, or `lead_s = min(cutscene_s, p + skip_hold_s)` if the player skips it, and `hold_s = max(owner_s, hold_min_s)` (a Hold that passes `hold_cap_s` fails if the kind is a load kind (Start, Repack, Travel, back to the menu) and is aborted if it is not, rule 14). **Start** adds one `cover_fade_s` to `lead_s` for the fade from the menu to black before its intro (rule 4).

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| `cutscene_s` | float | 0 or 2.0–6.0 (Start's intro: Main Menu & Intro's Formula 2, 9.0–84.5 s; not bounded here) | data file (`pushoff_s` 4.0, `climbout_s` 2.5; 0 for a fade kind) | Length of the kind's cutscene. 0 when the kind is a plain fade. Start's intro is its cutscene, so it never counts against `hold_cap_s`; Start's `lead_s` adds one more `cover_fade_s` for the fade from the menu (rule 4) |
| `p` | float | 0 to `cutscene_s` | calculated | Seconds into the cutscene when the player starts the skip hold. At least about 0.2 in practice, because the press that started the trip was cancelled at the context change (rule 8) |
| `skip_hold_s` | float | 0.3–1.0 | data file (0.6) | How long `interact` is held to skip (rule 8). Capped at 1.0, half the 2.0 s cutscene floor, so a skip is never longer than half the shortest skippable cutscene |
| `cover_fade_s` | float | 0.1–1.0 | data file (0.4) | One fade, out or in |
| `owner_s` | float | 0 to `hold_cap_s` | calculated: the owner's work, plus the part of a load this system performs that is left (rule 13) | How long the owner's work takes behind the cover: a level load, the overnight's steps, a `place` (about 0). For Start it is the part of the home level's load left after the intro and its fade, plus the placement and the first save |
| `hold_min_s` | float | 0 or `load_min_s` | data file (`load_min_s` 1.5 for Repack and Travel, 0 otherwise, Start included) | The shortest Hold (rule 3) |
| `hold_cap_s` | float | 20–120 | data file (60) | The longest any Hold may last: a load kind fails past it, any other kind is aborted by the watchdog (rule 14) |

**Output Range:** 0.8 s at the defaults (a fade kind whose owner takes 0 s: two fades; 0.2 s at the 0.1 s fade floor) to 4.8 s for an unskipped push-off; Repack and Travel are 2.3 s at least; every load kind is cut off as Failed at `hold_cap_s` (60.8 s with both fades for a kind with no cutscene; add `lead_s` for the others, so a Travel is 64.8 s, and Start adds its intro, which is unbounded); the other kinds are aborted at the same cap. A skipped cutscene never goes below `p + skip_hold_s` plus the two fades. Start's intro is the kind's `cutscene_s` and is Main Menu & Intro's length. A Failed or Aborted outcome ends in one `cover_fade_s` after Hold.

**Boundaries worked:** `owner_s` 0 gives a one-frame Hold, so at least one fully black frame is rendered before Reveal (Edge Cases). `cutscene_s` 0 makes `lead_s` 0 and the skip cannot apply. `skip_hold_s` above `cutscene_s − p` makes `min()` return `cutscene_s`, so the skip never beats the natural end; the ranges keep `skip_hold_s` (at most 1.0) at or below half the shortest skippable cutscene (2.0 s; 0.6 against 2.5 here), so a skip held early always beats the natural end. `cover_fade_s` at its 0.1 floor makes the shortest transition 0.2 s. `hold_min_s` (at most `load_min_s`'s 5.0 cap) stays below `hold_cap_s` (at least 20) by the ranges alone, so a load can always finish inside the cap.

**Example:** the push-off, played through: `lead_s` 4.0, 0.4, `hold_s` 0 (Player Controller's `place` is instant), 0.4 → **4.8 s**. Skipped, the player starts the hold at `p` = 0.2: `lead_s` = min(4.0, 0.8) = 0.8, so **1.6 s**. The climb-out: 2.5 + 0.8 = **3.3 s**, skipped **1.6 s**. A Repack whose load takes 2.4 s: 0 + 0.4 + max(2.4, 1.5) + 0.4 = **3.2 s**; a 0.3 s load still shows the card for 1.5 s: **2.3 s**. A load that reaches 70 s: Failed at 60 s.

**Budget check** (real seconds, not game time; time stops, rule 7): ten round trips in a day cost 10 × (4.8 + 3.3) = **81 s unskipped**, 7.5 % of the 1080 s day_length_s, and about 32 s skipped. The day itself is never shortened.

### Formula 2: Skip progress

The skip_progress formula is defined as:

`skip_progress = clamp(held_s / skip_hold_s, 0, 1)`

The skip fires on the frame `skip_progress` reaches 1. A release before that sets `held_s` back to 0 at once.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| `held_s` | float | 0 to `skip_hold_s` | calculated | Seconds `interact` has been held without a break during a skippable Cover |
| `skip_hold_s` | float | 0.3–1.0 | data file (0.6) | As Formula 1; the floor of 0.3 keeps the divisor above 0 and still beats an accidental double press |

**Output Range:** 0 to 1; it drives the progress ring (UI Requirements).

**Example:** held 0.3 s of 0.6 s → **0.5**, the ring half full; released at 0.4 s → `held_s` 0 and the ring empties; held 0.6 s → **1**, the cutscene jumps to its last frame.

### Formula 3: Fade alpha

The fade_alpha formula is defined as:

`alpha_out(t) = clamp(t / cover_fade_s, 0, 1)` and `alpha_in(t) = 1 − clamp(t / cover_fade_s, 0, 1)`

The cover is a black layer of opacity `alpha` drawn in the UI layer over the encoded image, so a mid-fade pixel is `(1 − alpha)` of its display value. The fade is linear in display value; no linear-light claim is made (Retro Rendering's CRT note is the reason for saying so).

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| `t` | float | 0 to `cover_fade_s` | calculated | Seconds since this fade began (real time, not game time) |
| `cover_fade_s` | float | 0.1–1.0 | data file (0.4) | As Formula 1 |

**Output Range:** 0 (clear) to 1 (black). A forced cancel (rule 15) starts `alpha_out` from the live frame at that moment, from 0, so it never jumps.

**Example:** `cover_fade_s` 0.4, `t` 0.1 s → alpha 0.25, so the picture is at 75 % of its brightness; `t` 0.4 s → alpha 1, fully black, and Hold begins.

**Load checks:** every range above, checked at start. A value outside its range falls back to its default and the data check names it (Edge Cases). No pair needs a check of its own, because the ranges alone keep `skip_hold_s` (at most 1.0) at or below half the shortest cutscene (2.0 s; fourth design review) and `load_min_s` (at most 5.0) below `hold_cap_s` (at least 20; fifth design review, 2026-11-24).

## Edge Cases

*`systems-designer` not consulted for this section — Lean mode. Review manually before production.*

**Requests and priority**

- **If midnight arrives, or a blackout falls due, during a push-off or climb-out cutscene** (co-op, or a same-frame race in solo: time stops in Cover, rule 7): the overnight (or the blackout wake) is a forced kind (rule 15). The cutscene stops on its current frame, the fade out starts from that frame (Formula 3), and the owner's `place` wins: the player wakes on foot in the bed and the kayak is at its berth (Player Controller Edge Cases). The cancelled push-off or climb-out is not resumed.
- **If a blackout's wake is running and the overnight falls due** (in co-op, the last player getting into bed): the overnight's request is refused and it asks again on `transition_finished` (rule 15; Day, Night & Sleep rule 9). Two transitions never run at once for one player.
- **If a forced kind arrives during a push-off's or climb-out's Hold or Reveal** (co-op): it is refused like any second request and asks again on `transition_finished` (rule 15). Only a running cutscene is cancelled.
- **If a second request arrives for a running transition** (a second `interact` on the kayak, a second Repack press): it is refused, nothing is queued and nothing restarts. The first transition runs as if it had not happened.
- **If two players each have a transition running** (co-op): each has its own state machine and its own screen; neither refuses the other (rule 16).

**Skip**

- **If `interact` is still held from the press that started the trip**: it was cancelled at the context change (Settings & Input rule 7), so `held_s` starts at 0 only on a fresh press (rule 8). Holding through the whole cutscene never skips it.
- **If `interact` is released, or input focus is lost, before `skip_progress` reaches 1**: `held_s` is 0 at once and the ring empties (Formula 2). Nothing is skipped.
- **If the hold completes on the same frame the cutscene ends by itself**: the natural end wins. There is one fade, never two.
- **If `interact` is held during a fade, a loading screen, a black Hold or Reveal**: nothing happens. `interact` is live only while a skippable cutscene is running (rule 8).
- **If the player skips a Travel's cutscene while the level is still loading**: the cutscene jumps to its last frame, the fade runs, and Hold waits for the load as normal (rule 8). A skip never cuts a load.
- **If Start's intro ends (played out or skipped) before the home level has loaded**: the fade runs, then Hold shows the loading card with no minimum until the load is done, then the `place` and the first save (rule 12). `hold_cap_s` counts from the start of Hold, so the intro's length never counts against it. A load that finishes during the intro shows no card at all: Hold lasts only as long as the `place` and the first save take (Save/Load budgets a save at 1 s or less).

**Loads and failure**

- **If a load finishes in less than `load_min_s`**: the loading screen still shows for the full `load_min_s` (Formula 1), so a fast load never flashes the card.
- **If a load reaches `hold_cap_s`, or the owner reports it failed**: the transition fails (rule 14). Repack and Start go back to the menu, the old scene still loaded, with "Couldn't load [area]. Your save is untouched."; Save/Load's slot is exactly as it was, because no new save is written during a load (Save/Load rule 6) and a backup promotion runs only after a Repack's fade up (below).
- **If Start's home level fails to load while the intro is still playing** (or a Travel's behind its cutscene): the failure is held (rule 14). The intro and its fade run out, Hold begins and ends at once in Failed, and the menu is revealed with the message. The intro is never cut and no message shows during it; a player who skips the intro reaches the message sooner. `hold_cap_s` still counts from the start of Hold.
- **If the menu scene fails to load, or `hold_cap_s` passes, during back to the menu**: the transition ends in Failed, not Aborted (the menu kind is a load kind, rule 4). The area was never freed, so it is revealed in one `cover_fade_s` with "Couldn't reach the main menu. Your game is saved.", the context returns to Gameplay and `transition_finished(player, kind, false)` is raised once (rule 14).
- **If the destination scene loads but has no entry point with the id the owner asked for** (a data error): the owner reports it as a failure and rule 14 applies. A player is never placed at the origin of the scene or in the water.
- **If the loading screen's picture is missing**: the card shows the area's name on black, with the same minimum. A missing picture is never a failed load.
- **If the save Repack is loading is Damaged with no good backup, or newer than this build, while the transition is already in Hold**: reading and checking the slot is Save/Load's Loading state (its rule 11), and it is the owner of that part of Hold. It reports the failure, and **Save/Load's own notice replaces this system's message** (Damaged, newer version); the old scene (the menu) is revealed as in rule 14. A Damaged slot that is already known is listed and cannot be picked (Save/Load, Main Menu row), so most of these never start a transition.
- **If Save/Load loads the backup instead** (the newest file is Damaged and the backup is good): this is a success, not a failure. Hold continues as for any Repack, and Save/Load's notice "Loaded the backup from Day N" posts on the first frame of Gameplay, once Reveal completes (rule 14's order). Save/Load's **promotion** of that backup over the Damaged file (its rule 11) runs once the Repack returns to Idle (`transition_finished`), never inside its Hold, so a Repack writes nothing: a quit during it exits with both files as they were, and a scene load that fails after the backup was read still leaves "Your save is untouched" true (owner decision 2026-11-24, fifth design review; it replaces the fourth review's promotion inside Hold). The promotion is a copy, not a save: a quit that arrives while it runs lets it finish (a copy is never abandoned half done), then follows the normal rules.
- **If Repack names an area this build has no level for** (a save from a build with more areas): it is treated as the owner reporting a failed load (rule 14), with the message of rule 14.
- **If a load is still running when the old scene must be freed to make room** (a low-memory device): that trade-off, and how many scenes may exist at once, is **NOT SOURCEABLE** from `docs/engine-reference/godot/` (no `modules/core.md`); the rule that the old scene outlives the new one's `place` stands, and the mechanism is an ADR (Open Questions).

**Owner and quit**

- **If the owner never calls `release()`** (a defect): the watchdog at `hold_cap_s` ends the transition in **Aborted**: it reveals the screen anyway, logs an error, aborts the owner's transition and raises `transition_finished(player, kind, false)` with no message (rule 14). The player is revealed where they were, which for a push-off is on the dock.
- **If the owner releases before the minimum is met**: Hold lasts until the minimum; for Repack and Travel that is `load_min_s`, and every other kind, Start and back to the menu included, has none (rules 3 and 10). The owner is not told to wait; the release is held.
- **If a quit request arrives during a push-off or climb-out**: it is not queued (Save/Load rule 6 queues only the overnight and a scene load). Settings & Input rule 20's steps run, the save is written as for Turn & Burn, and the game exits with the cutscene abandoned. No position is saved (Save/Load rule 7), so the next Repack puts the player in the shack.
- **If a quit request arrives during a Travel (its cutscene, its load or its fades) or the overnight**: it is queued. The overnight's runs after the handover; if the overnight ends Aborted, it exits without saving (below; Save/Load rule 6). A Travel's runs when the transition returns to Idle (`transition_finished`), after Reveal, with the player placed at the destination, so it saves the area the player arrived in; if the Travel fails, it runs once the origin is revealed (rule 9; owner decision 2026-11-24, fourth design review; Save/Load rule 6). The `quit_wait_cap_s` is Save/Load's, and past it the game exits without saving; whether a long Travel can outlast it is Open Question 12.
- **If a quit request arrives during a Repack**, at any point from the request until its fade up completes (the fade, the loading screen, the minimum): it is **not queued**. The game exits at once with nothing written. What is in memory is the slot as it was read, so nothing is lost, and the slot and its backup stay byte for byte as they were, because a backup promotion never runs inside a Repack (above) (owner decision 2026-11-24, third design review; Save/Load rule 6).
- **If a quit request arrives during Start, at any point before its first save begins writing** (the fade from the menu, the intro, its fade, or its Hold): it is not queued. The game exits at once with nothing written, and the replaced slot is untouched (rule 12). **If it arrives while that write is running**, the write finishes and then the game exits (rule 12); if that write fails, the game exits without saving and with no notice, and the replaced slot is untouched (owner decision 2026-11-24, consistency check; Save/Load rule 10). After the first save the request follows the normal rules.
- **If Start's first save fails to write**: the Start does not fail (rule 12). The slot being replaced is untouched, Hold is released, play begins, and the "Couldn't save" notice shows once when the fade up completes; the next save moment retries (Save/Load rule 10).
- **If a quit request arrives during back to the menu** (its Cover, its Hold, or the fade up of a menu load that failed): it is not queued. The game exits at once with nothing more written, because Turn & Burn's save was written before the transition began (rule 9; owner decision 2026-11-24). Save/Load rule 6 says the same (owed edit 11, made 2026-11-24).
- **If a quit request arrives during the fade up of a Failed or Aborted transition** (proposed, extends the decision above): after a failed Repack or Start the menu is shown and nothing is in memory, so the game exits at once (Save/Load rule 5). After a failed Travel or an Aborted push-off or climb-out the game is live again and its load is over, so the request follows the normal rules: Turn & Burn's steps, the save, the exit. **After an Aborted overnight it exits without saving**, and so does a quit that was queued during that overnight: the handover may be half-applied (rule 14 rolls nothing back), so the last save stays the save (owner decision 2026-11-24, consistency check; Save/Load rule 6).
- **If the player tries Turn & Burn during any transition**: the phone is not live in the context (rule 9), so it cannot start. Only a quit request (the window's close button, Steam's Exit Game) can arrive, and it follows the two cases above.

**Drawing**

- **If the display mode changes, or the window is resized, during a cover**: the cover is a UI-layer rectangle over the whole window, so it covers the new size from the next frame, and Retro Rendering recomputes its internal size behind it (Retro Rendering Edge Cases: size or display-mode change). Settings & Input rule 20 reverts any display-change countdown that was open when the transition began.
- **If CRT is on, or Brightness is raised**: black stays black under both, and the fade's mid-values follow Formula 3 only (rule 11).
- **If a transition completes with the HUD still holding a message**: the HUD emptied its queues on entering the context, so nothing stale shows on the first live frame (rule 11; HUD & Catch Banner AC-5). The one exception is the Midnight Grace banners, kept on purpose and shown after the overnight's wake (HUD & Catch Banner rule 15).

## Dependencies

**Upstream (this system reads from them):**

| System | Hard / Soft | Interface | Without it |
|---|---|---|---|
| Save/Load (`design/gdd/save-load.md`, Approved) | Hard | Which area Repack loads and the wake points (its rules 3 and 7); "no save during a load" and its quit rules (queued only for the overnight and a Travel load, its rule 6); the first save's place in Start (rule 12 here; its rule 6, updated 2026-11-23); its Loading state, the owner of reading a save (its rule 11) | Repack and Start have nothing to load; the quit rule has nothing to wait for |
| Settings & Input (`design/gdd/settings-input.md`, Approved) | Hard | The Cutscene / Loading context and its table; rule 7 (held actions cancelled at every change) and rule 20 (forced exits); `interact` as the one live action in a skippable cover | There is no context to start or end, and no input to drop |
| Player Controller (`design/gdd/player-controller.md`, Approved) | Hard | `place(point)` (its rule 17), the Boarding and Disembarking states (its rules 15 and 16), `launch_point`, `disembark_point` and each slot's wake point | The push-off and climb-out have no one to place; Repack and Start cannot place a player |
| Day, Night & Sleep (`design/gdd/day-night-sleep.md`, Approved) | Soft | The overnight request and `wake_in_bed` (its rules 8 and 9); the clock stops in the context (its rule 2, which waited on this system) | The overnight keeps its own stand-in fade and its own context handling (its rule 8, MVP) |
| Retro Rendering (`design/gdd/retro-rendering.md`, Approved) | Soft | A scene's light profile and region; the main menu's pinned Dusk; covers drawn in the UI layer (its rule 1) | A scene loads with the Outdoor profile and North East (its Dependencies row) |

**Downstream (other systems depend on this):**

| System | Hard / Soft | What it relies on |
|---|---|---|
| Main Menu & Intro (`design/gdd/main-menu-intro.md`, Designed 2026-11-24) | Hard | The Start and Repack kinds, the loading screen, the failure message, the skip hold for the intro (rules 4, 8, 10, 14) |
| Pond & Area Travel (not designed) | Hard | The provisional Travel kind: its cover, its loading screen and its failure rule (rules 4, 14); it owns where, this system owns how it is covered |
| Audio (Designed 2026-11-24) | Hard | The covers' start and end, and the destination area, for the cover audio and the area's ambience (Visual/Audio Requirements) |
| Player Controller (Approved) | Soft | The push-off and climb-out covers; until this system exists it plays its own `placeholder_fade_s` fade |
| Day, Night & Sleep (Approved) | Soft | The overnight's fade and the context; the answer that time stops (rule 7) |
| Settings & Input (Approved) | Soft | Starts and ends the Cutscene / Loading context (its own row) |
| Retro Rendering (Approved) | Soft | The scene's light profile and region on load |
| Save/Load (Approved) | Hard | The loading screen of the saved area, `load_started` and `load_finished` (Save/Load row for this system) |
| HUD & Catch Banner (Approved) | Soft | The context (read through Settings & Input): hidden, queues emptied, drawn under the cover (its rule 5); it lists this system under "Not dependencies" for that reason |
| Chill Meter & Smoking (Approved) | Soft | Time stopped in the context (rule 7) |
| Multiplayer (Alpha, not designed) | Soft | Per-player transitions and the co-op rules in Open Questions (rule 16) |

**Not dependencies** (decision 2026-11-24, third design review): Interaction (E) and Hunger, Munchies & Drunk read the Cutscene / Loading context and the stopped game time through Settings & Input and Day, Night & Sleep, and do not name this system, as HUD & Catch Banner does not. Hunger's blackout wake reaches this system through Day, Night & Sleep's `wake_in_bed`.

**Edits owed to Approved GDDs: all 8 made 2026-11-23** (owner request, the same session), after those GDDs' approvals; they have not been re-reviewed. Two more were made after the first design review the same day (items 9 and 10). One more, item 11, was found by the second design review and made 2026-11-24. Items 12 to 15 were found by the third design review and made 2026-11-24. Items 16 and 17 were found by the fourth design review and made 2026-11-24. Items 18 to 20 were found by the fifth design review and made 2026-11-24. Each is a wording change that records a decision made here, and none changes a value those GDDs compute from.

1. **Settings & Input.** ✅ The Cutscene / Loading row of its context table lists `interact` (held, in a skippable cutscene) as the only live action and game time as stopped; its Scene Flow rows (Interactions, Dependencies) say Designed, that the skip is a hold of `interact`, and that no new action or rebinding row is added.
2. **Player Controller.** ✅ Rules 15 and 16 request the push-off and climb-out transitions (skippable); its Scene Flow rows (Interactions, Dependencies) say Designed, add `transition_finished`, and keep `placeholder_fade_s` its own for `get_up`, `lie_down` and the stuck placement; its bidirectional note records this system.
3. **Day, Night & Sleep.** ✅ Rule 2: time stops in every kind of transition (scoped to solo by item 14). Rule 8: once this system exists, the handover is its overnight kind, released after the wake-up save. Rule 9: a refused request asks again on `transition_finished`. Its Scene Flow rows say Designed; Open Questions 8 and 9 point here (this GDD's Open Questions 4 and 6).
4. **Save/Load.** ✅ Rule 6 gains the second exception: New Sesh's first save is the last act of Start's Hold (rule 12). Its Scene Flow rows say Designed, name `load_started` and `load_finished`, and give its own Damaged, backup and newer-version notices precedence over this system's message.
5. **Retro Rendering.** ✅ Its Scene Flow rows say Designed and that a loaded scene's profile is applied in Hold, behind the cover, before Reveal; its bidirectional note records this system.
6. **Chill Meter & Smoking.** ✅ Rule 8, Formula 3's step text, Edge Cases and AC-11: "unless Scene Flow says time runs there" now reads that Scene Flow never runs time in a transition.
7. **HUD & Catch Banner.** ✅ Its "Not dependencies" line says why this system is not one: the context is read through Settings & Input, and the covers draw above the HUD. Its rule 5 needed no change.
8. **Systems index.** ✅ Row 5 is Designed with this file; rows 14 (Pond & Area Travel), 27 (Main Menu & Intro) and 29 (Audio) already listed this system and needed no change.
9. **Day, Night & Sleep.** ✅ Rules 8 and 9: the wake's `place` is the last act of the overnight's Hold, before the release (it was "at the start of the fade up"), so Reveal begins on a placed player (this GDD's rule 5, AC-11).
10. **Save/Load.** ✅ Rule 6 and its quit edge case: a quit that arrives during New Sesh's Start, before its first save is written, is not queued; the game exits at once with nothing written (this GDD's rule 12, AC-9).
11. **Save/Load.** ✅ Made 2026-11-24 (not re-reviewed). Rule 6: a quit that arrives during Scene Flow's back-to-the-menu transition is not queued and the game exits at once with nothing more written, because Turn & Burn's save was already written. Without it, rule 5's quit would write a second save during a scene load, which rule 6 forbids (this GDD's rules 9 and 13, Edge Cases; owner decision 2026-11-24).
12. **Save/Load.** ✅ Made 2026-11-24 (not re-reviewed). Rules 5, 6 and 10, an Edge Case, the Interactions and Dependencies rows and AC-8, plus a new AC-32 (renumbered AC-33 by item 18): a Repack is not a queued load (a quit during it exits at once with nothing written), only the overnight and a Travel load queue a quit, a quit during Start's first write lets the write finish, and a failed first save is treated as a failed wake-up save (this GDD's rules 9, 12 and 13; owner decisions 2026-11-24).
13. **Settings & Input.** ✅ Made 2026-11-24 (not re-reviewed). A Cutscene / Loading to Main Menu row (the menu kind, and a failed Repack or Start), and the Cutscene / Loading to Gameplay row names a failed Travel or menu load (this GDD's rule 14).
14. **Day, Night & Sleep.** ✅ Made 2026-11-24 (not re-reviewed). Rule 2: the clock stops in every transition **in solo**; in co-op, whose transition stops the host's clock stays its Open Question 8 (this GDD's rule 7 and Open Question 4).
15. **Registry.** ✅ Made 2026-11-24. `skip_hold_s` range 0.3-1.2 becomes 0.3-1.0, so the load check against half the shortest cutscene (2.0 s) can always pass.
16. **Save/Load.** ✅ Made 2026-11-24 (not re-reviewed). Rule 5: the scene load whose quit is queued excludes back to the menu as well as Repack and Start. Rule 6: a Travel's queued quit runs when the transition returns to Idle (after the fade up, the player placed), not at `load_finished`, and a backup promotion already running in a Repack finishes before an at-once exit (superseded by item 19: the promotion now runs after the Repack). Rule 11: the promotion is not a save (this GDD's rule 9 and Edge Cases; owner decisions 2026-11-24).
17. **Registry.** ✅ Made 2026-11-24. `transition_time` output_range upper bound 60.8 becomes 64.8 (a Travel at the cap; Start's intro excluded); the `skip_hold_s`, `pushoff_s` and `climbout_s` notes lose the pair check (the ranges already keep `skip_hold_s` under half the shortest cutscene); `load_min_s` gains the range 0-5.0.
18. **Save/Load.** ✅ Made 2026-11-24 (not re-reviewed). Its quit edge case, AC-8 and its Scene Flow Dependencies row: a Travel's queued quit runs on `transition_finished`, not when the load finishes. Rule 5: a quit during back to the menu exits at once with nothing more written. The note under its States table no longer says every quit in a scene load waits. The AC-32 added by item 12 becomes AC-33, because the guest-record AC-32 already had the number. Rule 6's first-save sentence no longer says the wake-up save "ends the handover" (this GDD's rules 9 and 12, AC-23; fifth design review).
19. **Save/Load.** ✅ Made 2026-11-24 (not re-reviewed). Rules 6 and 11, an Edge Case and AC-14: the backup promotion runs once the Repack returns to Idle (`transition_finished`), never inside its Hold, so a Repack writes nothing (this GDD's rule 9, Edge Cases, AC-32 and AC-35; owner decision 2026-11-24, fifth design review).
20. **Registry.** ✅ Made 2026-11-24. The `load_min_s` note loses "must stay below hold_cap_s": the ranges (0-5.0 and 20-120) already keep it below, so there is no pair check.
21. **Consistency check, 2026-11-24.** ✅ Made 2026-11-24 with the owner's approval (not re-reviewed). Save/Load rule 5 and its Day, Night & Sleep row: the wake's `place`, not the wake-up save, is the handover's last act. Day, Night & Sleep: AC-22 and Game Feel give the overnight's time with this system's `cover_fade_s` (3.3 s), the States table gains an aborted-overnight row, and new Open Question 13 covers re-running its steps and a quit queued in an aborted overnight. Player Controller: Boarding and Disembarking change state in Hold, return on an abort, and its cancel edge case follows rule 15. Settings & Input: Turn & Burn enters Cutscene / Loading (back to the menu), not the Main Menu at once. Solo scoping of time stopping (item 14) carried to Day, Night & Sleep's States and row, Settings & Input's context row, and Chill Meter & Smoking rule 8, Formula 3 and Edge Cases. HUD & Catch Banner's Not-dependencies line names this system's two failure messages. Here: Settings & Input is no longer named as asking for back to the menu (rules 3 and 4, Overview), rule 7 says what "stopped" means in the overnight's Hold, and rule 11, Edge Cases and AC-26 keep the HUD's Midnight Grace banners. The quit during Start's failing first write is item 23.
22. **Save/Load and Day, Night & Sleep.** ✅ Made 2026-11-24 (owner decision, consistency check; not re-reviewed). A quit queued during an overnight that ends Aborted, or one arriving during that fade up, exits without saving, so a half-applied overnight is never saved: Save/Load rule 6, its quit edge case and AC-8; Day, Night & Sleep's quit edge case and Open Question 13 (whose quit part is closed); here, Edge Cases (Owner and quit).
23. **Save/Load.** ✅ Made 2026-11-24 (owner decision, consistency check; not re-reviewed). If New Sesh's first write fails while a quit request waits on it, the game exits without saving and shows no notice; the replaced slot is untouched: Save/Load rules 6 and 10 and AC-33; here, rule 12, Edge Cases (Owner and quit) and AC-33. The registry gains `quit_wait_cap_s` (Save/Load) and `placeholder_fade_s` (Player Controller), each referenced here. Here only: the Save/Load row of Interactions with Other Systems names the kinds Save/Load asks for as rule 4 does (back to the menu, and Repack with Main Menu & Intro), not Start.
24. **Main Menu & Intro.** ✅ Made 2026-11-24 by Main Menu & Intro's design session (its owed edit 1; not re-reviewed). Its Interactions and Dependencies rows name the file; Formula 1's `cutscene_s` for Start points to its Formula 2 (9.0–84.5 s); Open Question 7 closed (the intro is skippable).

## Visual/Audio Requirements

*`art-director` and `audio-director` not consulted for this section — Lean mode. Review manually before production.*

**Visual**

- **The cover is pure black**, a UI-layer rectangle at native resolution that no world effect reaches (rule 11; art bible UI palette: "the UI … never receives fog, tint, dither or vibrance"). It is not Plate (`#14171A`): a fade that ends on a dark grey would read as a dim world rather than a cut.
- **The loading card** (rule 10) sits on Plate `#14171A` with the area's name in Label Cream `#E4DCB8` and one picture of the area. The picture is a dusk silhouette in the main menu's mood (art bible §2: "Black spruce silhouette over an Ember band mirrored in flat water"), so every card feels like arriving. It uses the art bible's chunky UI shape grammar and no soft gradients (Principle 1, Budget Charm). A small looping paddle animation shows that it is working. **It has no percentage and no bar**, because a true load fraction depends on the engine's loading interface, which is **NOT SOURCEABLE** here.
- **The push-off and climb-out are first-person camera animations in the live dock scene**, using the real dock and kayak (Pillar 4: no separate cutscene scene to build). The push-off shows hands taking the kayak's edge, the step in and the shove off, and its last frame is the launch pose. The climb-out is the reverse: the kayak drawn in, tied, the step onto the dock. Cinematic art direction and the exact animation are the art director's call.
- **The skip prompt and ring** use the art bible's UI palette and the pill-and-plate grammar (see UI Requirements).

**Audio** *(requirements for Audio; met by its rule 14, Designed 2026-11-24: the cover duck lowers Ambient, Music and Sound effects by `cover_duck_db` over `cover_fade_s`, the loading screen plays the destination's ambience on Ambient, and the overnight's bed is Audio's)*

- **Cover start:** the world's ambience ducks over `cover_fade_s` to a quiet bed under black.
- **Push-off:** a wooden thunk of the shove-off, water, and a paddle dip as the cutscene ends. **Climb-out:** the kayak knocking the dock, a rope tie and a step on boards.
- **Loading screen:** the destination area's ambience (the pond at dusk: loons, peepers, lapping water, wind in pines, per the brief) at a low level, so the wait sounds like the place.
- **Reveal:** the destination's ambience comes up over `cover_fade_s`. No sting and no jingle on a skip; a skip changes only how fast the same sounds play out.
- **Overnight:** the ambience cuts to the night bed over the fade and returns at Reveal; the morning's sounds are Day, Night & Sleep's and Audio's.

> 📌 **Asset Spec** — Visual/Audio requirements are defined. After the art bible is approved, run `/asset-spec system:scene-flow-loading` to produce per-asset visual descriptions, dimensions and generation prompts from this section.

## Game Feel

**Feel targets** (the numbers a build can measure; the feeling itself is a playtest question, Open Questions):

- **A press is acknowledged at once.** From an accepted request to the first frame of Cover is at most 1 frame; the push-off's and climb-out's cutscene starts that frame, with no dead second on the dock (Start's first frame of Cover is the fade from the menu, and its intro starts when that fade ends).
- **The skip answers the hold exactly.** The ring appears on the first frame of a fresh press and fills linearly over `skip_hold_s` (Formula 2). The skip fires within 1 frame of the hold reaching `skip_hold_s`, and the fade out starts that same frame.
- **A skipped trip ends where an unskipped trip ends.** The last frame, the placement and the first live frame are identical either way, so skipping never feels like missing something or arriving somewhere odd.
- **Fades are even and quick.** 0.4 s each way, linear (Formula 3), never a bounce, a flash, or a hold on a half-dark frame. The screen is black for at least one full frame and then comes up.
- **The wait is never silent or still.** A loading screen always has a moving element and the area's sound, so a long load reads as "on its way" rather than as a hang.
- **The player is never punished for the trip.** Time stops (rule 7), no catch or stringer is changed, and nothing is lost on a failure (rule 14).

## Tuning Knobs

All six are data-file values and registered (`design/registry/entities.yaml`), starting values to tune in the first Vertical Slice playtest (Open Question 1). A value outside its range falls back to its default and the data check says so; the ranges alone keep every pair valid, so there is no pair check (Formulas, load checks).

| Knob | Default | Safe range | What it affects |
|---|---|---|---|
| `cover_fade_s` | 0.4 s | 0.1–1.0 | One fade out or in; every transition has two. Longer reads as heavier and adds 2 × the change to every trip; shorter risks a flash |
| `pushoff_s` | 4.0 s | 2.0–6.0 | The push-off cutscene, the longest part of the kayak ritual (Open Question 1). The 2.0 floor is twice the `skip_hold_s` cap |
| `climbout_s` | 2.5 s | 2.0–6.0 | The climb-out cutscene. The 2.0 floor is twice the `skip_hold_s` cap |
| `skip_hold_s` | 0.6 s | 0.3–1.0 | How long `interact` is held to skip. Below 0.3 a double press can skip by accident; above 1.0 the skip stops being worth holding for |
| `load_min_s` | 1.5 s | 0–5.0, so always below `hold_cap_s`'s 20 floor (0 turns the minimum off; proposed 2026-11-24) | The shortest loading card for Repack and Travel, so a fast load never flashes it |
| `hold_cap_s` | 60 s | 20–120 | The watchdog: a load kind fails and any other kind is aborted past it. Day, Night & Sleep's overnight handover must finish inside it |

## UI Requirements

- **Skip prompt:** shown during a skippable cutscene only, bottom centre, as "Hold [glyph] to skip" on a Plate pill, with the glyph of the current device's `interact` binding (Interaction owns glyph choice for `interact`; this system uses the same glyph). It is visible from the first frame so the option is learned, and is hidden the frame the cover begins to fade.
- **Skip ring:** a ring around the glyph filling with `skip_progress` (Formula 2) in Label Cream on Plate. It never relies on colour alone: the text and the ring's fill carry the state (colourblind backups, art bible §4).
- **Loading card:** area name, one picture, and a looping paddle animation, centred, inside the screen's safe area, scaled by the UI scale setting. Nothing else is shown: no tips, no percentage, no HUD.
- **Failure message:** "Couldn't load [area]. Your save is untouched." on the main menu's notice line, or on the HUD message line for a Travel failure (HUD & Catch Banner owns the line and where this message ranks in its priority order; that is an owed UX detail). The failed menu load's "Couldn't reach the main menu. Your game is saved." uses the HUD message line too. Each posts on the first frame of the returning context (rule 14), never during the cover.
- **HUD, phone and prompts are hidden** for the transition (rule 11; HUD & Catch Banner rule 5; Interaction rule 2). The saving indicator's corner (Save/Load) is not used by a transition.

> **📌 UX Flag — Scene Flow & Loading**: This system has UI requirements. In Phase 4 (Pre-Production), run `/ux-design` to create a UX spec for the loading card and the skip prompt **before** writing epics. Stories that reference UI should cite `design/ux/[screen].md`, not the GDD directly.

## Cross-References

| Document | Section | What this GDD uses |
|---|---|---|
| Game brief (`design/game-brief.md`) | First minute; the shack and dock (Kayak: "Loading screen = cutscene of climbing into the kayak and pushing off"); every area has its own home base; the pond is one continuous space with Home | The push-off as the loading screen; Repack's loading screen of the current area; the intro never shown on Repack; other ponds are separate levels reached from the Map |
| Game concept (`design/gdd/game-concept.md`) | Pillars 2, 4 and 5; Technical Considerations (Networking) | Soft failure; chunky and budget; co-op adds and never requires; architected for networking from day one |
| Art bible (`design/art/art-bible.md`) | §2 main menu mood; §3 UI shape grammar; §4 UI palette and colourblind backups | The loading card's picture and palette; the UI never receives world effects |
| Systems index (`design/gdd/systems-index.md`) | Row 5 (Scene Flow & Loading); rows 14, 27, 29 | Core, Vertical Slice, depends on Save/Load; the three systems that depend on this one |
| Settings & Input (`design/gdd/settings-input.md`) | Rule 7 (held actions cancelled at every change); rule 20 (forced exits); the Cutscene / Loading row and the context transitions table | The context this system starts and ends, `interact` as the live action, forced exits |
| Player Controller (`design/gdd/player-controller.md`) | Rules 15 and 16 (getting in and out); rule 17 (`place`); rule 22 and `placeholder_fade_s`; Edge Cases (a midnight or load during Boarding) | The push-off and climb-out; placement behind the cover; its own fade stays for `get_up`, `lie_down` and the stuck placement |
| Day, Night & Sleep (`design/gdd/day-night-sleep.md`) | Rules 2, 8 and 9; Open Questions 8 and 9 | Time stops in the context; the overnight and the blackout's wake; the co-op clock and the trip home, both left open |
| Save/Load (`design/gdd/save-load.md`) | Rules 2, 3, 5, 6, 7 and 11; `quit_wait_cap_s`; the Main Menu & Intro row | Repack's area and wake points; no save during a load; the queued quit; the first save; its own Damaged notices |
| Retro Rendering (`design/gdd/retro-rendering.md`) | Rule 1 (UI layer); rule 13 and States (profiles); Edge Cases (a fade to black) | Covers in the UI layer; the scene's profile applied in Hold; the main menu's pinned Dusk |
| HUD & Catch Banner (`design/gdd/hud-catch-banner.md`) | Rule 5; AC-5; the message line | Hidden in the context, queues emptied; the failure message line |
| Interaction (E) (`design/gdd/interaction.md`) | Rule 2; Edge Cases (a cutscene opening under a prompt) | Suspended in the context |
| Chill Meter & Smoking (`design/gdd/chill-meter-smoking.md`) | Rule 8; AC-11 | The meter does not drain in the context |
| Hunger, Munchies & Drunk (`design/gdd/hunger-munchies-drunk.md`) | Rule 13 (the blackout's wake) | The blackout wake is a transition, via Day, Night & Sleep |
| Cross-GDD review (`design/gdd/gdd-cross-review-2026-11-17.md`) | C-01, C-07 | The shack and dock are one scene with Interior zones, so no load at the door; the MVP stand-in for the overnight's fade |

## Acceptance Criteria

*`qa-lead` lens applied (Lean mode runs it for this section): every core rule and formula has a criterion, and the edge cases that could ship broken have their own. Review manually before production.*

Test types: **Logic** needs an automated unit test in `tests/unit/scene_flow/` using a fake owner, a fake clock and a fake scene loader (no real level loads); **Integration** is an automated test or a documented playtest with the named system; **UI** and **Visual** need a retained screenshot in `production/qa/evidence/`. Times are real seconds at the defaults (`cover_fade_s` 0.4, `pushoff_s` 4.0, `climbout_s` 2.5, `skip_hold_s` 0.6, `load_min_s` 1.5, `hold_cap_s` 60). Every timing criterion carries a tolerance of 1 frame unless it says otherwise.

**The transition**

- **AC-1** (Logic, rules 1 and 2) — **GIVEN** a player in Gameplay and a fake owner, **WHEN** a push-off is requested and accepted, **THEN** the state goes Idle, Cover, Hold, Reveal, Idle in that order with none skipped, and the owner's work call is made only while the state is Hold (never in Cover or Reveal).
- **AC-2** (Logic, rule 3) — **GIVEN** a Repack with `load_min_s` 1.5, **WHEN** the owner releases 0.3 s into Hold, **THEN** Reveal starts 1.5 s into Hold, not before. **WHEN** the owner releases 2.4 s into Hold, **THEN** Reveal starts at 2.4 s.
- **AC-3** (Logic for the state machine; Integration with Settings & Input's real input loop for "before input is read", rule 6) — **GIVEN** a player in Gameplay pressing `fish` on the frame a push-off is accepted, **THEN** the context is Cutscene / Loading that frame before input is read, the `fish` is dropped, and held actions are cancelled. **THEN** the context is still Cutscene / Loading while the fade up is at alpha above 0, and becomes Gameplay (Main Menu for the menu kind) on the frame alpha reaches 0.
- **AC-4** (Logic, rule 7) — **GIVEN** `time_of_day` 12.0 and the Chill meter at 50, **WHEN** a push-off, then a climb-out, then an overnight's Hold each run in turn, **THEN** `time_of_day` and the meter are unchanged while each runs (the overnight's own `time_of_day` step is Day, Night & Sleep's).
- **AC-5** (Logic, rules 5 and 14) — **GIVEN** a player at a known position and a Repack whose load fails, **THEN** `place` was never called and the position is unchanged. **GIVEN** a push-off, **THEN** the first `place` or state change arrives while the state is Hold, and not before alpha 1.

**The kinds**

- **AC-6** (Integration, rule 4, Player Controller rule 15) — **GIVEN** a player on the dock facing the kayak, **WHEN** `interact` is pressed, **THEN** a push-off runs and afterwards the state is Kayak at `launch_point` with `head_yaw` 0, velocity 0 and `at_berth` false, and the unskipped total is 4.8 s ±1 frame (AC-16).
- **AC-7** (Integration, rule 4, Player Controller rule 16) — **GIVEN** the kayak at its berth and `at_berth` true, **WHEN** "get out" is used, **THEN** a climb-out runs and afterwards the player is on foot at `disembark_point` with the kayak at its berth, in 3.3 s ±1 frame unskipped.
- **AC-8** (Integration, rules 4, 10 and 13, Save/Load rules 3 and 7) — **GIVEN** a save in area X, **WHEN** Repack is chosen, **THEN** the loading screen of X shows for at least 1.5 s, `load_started` then `load_finished(ok)` are raised, each player is placed at their wake point in X's shack, the HUD is hidden, and no file in the slot is written (modification times unchanged) before the transition returns to Idle; a backup promotion runs only after that (AC-35).
- **AC-9** (Integration, rule 12, Save/Load rules 2 and 5) — **GIVEN** a New Sesh into an empty slot, **THEN** the first save is written once, after the player is placed and before Reveal begins. **GIVEN** slot 2 holding Day 5, **WHEN** a quit request arrives during the fade from the menu, the intro, its fade, or Start's Hold before the first save, **THEN** the game exits at once, nothing is written and slot 2 still holds Day 5 byte for byte. **GIVEN** a quit request while the first save is being written, **THEN** the write finishes, then the game exits, and slot 2 holds the new game's Day 1.
- **AC-10** (Integration, rule 4, Save/Load rule 5) — **GIVEN** Turn & Burn, **THEN** the save is written, the screen fades to black, the area is freed, the main menu shows at its pinned Dusk light, and the context is Main Menu once the fade up is complete.
- **AC-11** (Integration, rule 4, Day, Night & Sleep rules 8 and 9) — **GIVEN** the overnight starting, **THEN** Day, Night & Sleep's steps run only while alpha is 1, `wake_in_bed`'s `place` is the last act of Hold, after the wake-up save and before `release()`, while alpha is still 1, so the first Reveal frame already shows the placed player, and the context is Gameplay when the fade up completes.

**Skip**

- **AC-12** (Logic, rule 8, Formula 2) — **GIVEN** a push-off 0.5 s in, **WHEN** `interact` is pressed freshly and held 0.3 s, **THEN** `skip_progress` is 0.5. **WHEN** it is released at 0.4 s, **THEN** `held_s` is 0 and nothing is skipped. **WHEN** it is held 0.6 s, **THEN** the cutscene jumps to its last frame, the fade starts, and the unskipped end never also fires.
- **AC-13** (Logic, rule 8) — **GIVEN** `interact` held from the press that started the trip and never released, **WHEN** the whole 4.0 s cutscene runs, **THEN** it plays to its natural end and is not skipped. **WHEN** the player releases and presses again, **THEN** the hold counts from 0.
- **AC-14** (Logic, rule 8, Edge Cases) — **GIVEN** a Travel whose level is still loading, **WHEN** the cutscene is skipped, **THEN** the loading screen and Hold wait for the load. **GIVEN** `interact` held during a fade, a loading screen, a black Hold and Reveal, **THEN** nothing happens.
- **AC-15** (Logic, rule 9) — **GIVEN** any transition, **WHEN** `move`, `look`, `phone`, `menu`, `fish`, `smoke` are pressed, **THEN** none of them reaches its system. Only `interact` is read, and only in a skippable cutscene.

**Formulas**

- **AC-16** (Logic, Formula 1) — **THEN** the total, each ±1 frame, is: push-off unskipped 4.8 s; push-off skipped with `p` 0.2 s 1.6 s; climb-out 3.3 s; Repack with a 2.4 s load 3.2 s; Repack with a 0.3 s load 2.3 s; a non-load kind with `owner_s` 0 0.8 s with at least one fully black frame before Reveal; at `cover_fade_s` 0.1 and `owner_s` 0, 0.2 s.
- **AC-17** (Logic, Formula 3) — **GIVEN** `cover_fade_s` 0.4, **THEN** alpha at 0.1 s is 0.25 and at 0.4 s is 1.0, and a fully black frame is rendered before Reveal. **GIVEN** a forced cancel 2.0 s into a cutscene, **THEN** the fade starts from alpha 0 at that frame (no jump).
- **AC-18** (Logic, load checks) — **GIVEN** `skip_hold_s` 1.2, `load_min_s` 6.0 or `hold_cap_s` 10 (each outside its range, one at a time), **WHEN** the data loads, **THEN** that value falls back to its default, the others load unchanged, and the data check names it. **GIVEN** the in-range extremes `skip_hold_s` 1.0 and `pushoff_s` 2.0, **THEN** both load unchanged, and a skip held from `p` 0.2 ends the cutscene at 1.2 s, never past 2.0 s. **GIVEN** the in-range extremes `load_min_s` 5.0 and `hold_cap_s` 20, **THEN** both load unchanged, and a Repack whose owner releases 0.3 s into Hold reveals 5.0 s into Hold.

**Failure and priority**

- **AC-19** (Logic, rule 14) — **GIVEN** a Repack whose owner reports a failed load 1.0 s into Hold, **THEN** the state is Failed, the menu is revealed with "Couldn't load [area]. Your save is untouched.", the save file is unchanged, and the context is Main Menu. **GIVEN** the same on Start, **THEN** no first save was written.
- **AC-20** (Logic, rule 14, Formula 1) — **GIVEN** a load whose owner has not released at 60 s, **THEN** the transition fails at 60 s. **GIVEN** a non-load owner that never releases, **THEN** at 60 s the outcome is Aborted: the screen is revealed where the player was, an error is logged, the owner is told it was aborted, `transition_finished(player, kind, false)` is raised and no message shows.
- **AC-21** (Logic, rule 15) — **GIVEN** a transition running, **WHEN** a second request arrives for the same player, **THEN** it is refused and the first is unaffected. **THEN** `transition_finished(player, kind, ok)` is raised once when the first returns to Idle, and a refused requester that asks again then is accepted.
- **AC-22** (Logic, rule 15, Day, Night & Sleep rule 8, Player Controller Edge Cases) — **GIVEN** a push-off 2.0 s into its cutscene and a fake forced request (the overnight), **THEN** the cutscene stops on its frame, the fade out starts from that frame, the push-off's owner is told it was cancelled and `place` wins, the push-off raises no `transition_finished`, and the overnight raises its own when it returns to Idle. **GIVEN** a forced request in the push-off's Hold or Reveal, **THEN** it is refused and asks again on `transition_finished`. In the game the trigger is co-op (the last other player getting into bed) or a same-frame race; the integration check (the player wakes on foot in the bed, the kayak at its berth, the push-off does not resume) waits on Multiplayer with AC-28.
- **AC-23** (Integration, rule 13, Save/Load rule 6) — **GIVEN** a quit request during a Travel (its cutscene or its fake load; provisional), **THEN** it is queued, no save is written during the load, and the quit runs after the transition returns to Idle (Reveal complete, the player placed), saving the arrived area; if the fake load fails, it runs once the origin is revealed. **GIVEN** a quit during a push-off, **THEN** it is not queued: Turn & Burn's steps run, the save is written, and the game exits with no position saved.

**Drawing and the other systems**

- **AC-24** (UI, rule 11) — **GIVEN** CRT on and Brightness at its maximum, **WHEN** a cover is fully black, **THEN** the sampled pixels are 0, the cover is above the HUD and the phone, and it is at native resolution. A screenshot of a mid-fade (alpha about 0.5) and of the fully black frame is retained.
- **AC-25** (UI, rule 10) — **GIVEN** a Repack, **THEN** the loading screen shows the destination area's name and picture for at least 1.5 s, and a screenshot is retained. **GIVEN** the picture is missing, **THEN** the area's name shows on black with the same minimum, and the load does not fail.
- **AC-26** (Integration, rule 11, HUD & Catch Banner AC-5) — **GIVEN** a banner and a message showing, **WHEN** a transition begins, **THEN** the HUD is hidden and its queues are empty; **WHEN** the context returns to Gameplay, **THEN** nothing stale is on the first live frame. **GIVEN** a fish landed in the Midnight Grace, **WHEN** the overnight's fade up completes, **THEN** its banner shows (HUD & Catch Banner rule 15), and no other banner or message from before the overnight does.
- **AC-27** (Visual, rule 4, Retro Rendering) — **GIVEN** a Repack into an area with a different light profile, **THEN** the profile is applied while alpha is 1, and the first frame at alpha below 1 on Reveal already shows it. A screenshot is retained.
- **AC-28** (Integration, rule 16, provisional — waits on Multiplayer) — **GIVEN** two players, **WHEN** the second starts a push-off, **THEN** only the second's context is Cutscene / Loading, the first stays in Gameplay, and the overnight covers both.
- **AC-29** (Integration, rules 4, 10 and 12, Formula 1) — **GIVEN** a Start whose intro runs 20 s and a home level that loads in 3 s, **THEN** no loading card shows and Hold lasts only the `place` and the first save. **GIVEN** a 2 s intro and a 7 s load, **THEN** after the intro and its fade the card shows until the load is done with no 1.5 s minimum added, and `hold_cap_s` is measured from the start of Hold (a 70 s intro with a 3 s load does not fail).
- **AC-30** (Logic, rule 14) — **GIVEN** a Back-to-the-menu whose menu scene fails to load, **THEN** the area was not freed, it is revealed with "Couldn't reach the main menu. Your game is saved.", the context is Gameplay, and `transition_finished(player, kind, false)` is raised once. **GIVEN** a menu scene that has not loaded at 60 s, **THEN** the outcome is the same Failed result, not Aborted. In both, the context stays Cutscene / Loading until the fade up completes and the message posts on the first Gameplay frame.
- **AC-31** (Logic, rules 13 and 14) — **GIVEN** a Start with a 20 s intro whose home level reports a failed load 5 s in, **THEN** the intro plays to its end (or is skipped), the fade runs, Hold begins and ends in Failed in its first frame, and the menu is revealed with "Couldn't load [area]. Your save is untouched." No message or state change is visible before the fade, the slot is byte for byte unchanged, and no first save was written.
- **AC-32** (Integration, rule 9, Save/Load rule 6) — **GIVEN** Turn & Burn's back-to-the-menu transition in Hold, **WHEN** a quit request arrives, **THEN** the game exits at once and no second save is written (the slot's modification time is that of Turn & Burn's own save). **GIVEN** a quit during the fade up of a failed Repack, **THEN** the game also exits at once with nothing written. **GIVEN** a quit request during a Repack's loading screen (a fake slow load), **THEN** the game exits at once and the slot and its backup are byte for byte unchanged. **GIVEN** a Repack of a Damaged slot with a good backup (a fake) and a quit during its loading screen, **THEN** the game exits at once and both files are byte for byte unchanged (the promotion runs only after the fade up). **GIVEN** a quit that arrives while that promotion runs after the fade up, **THEN** the copy finishes and the quit then follows the normal rules.
- **AC-33** (Integration, rule 12, Save/Load rule 10) — **GIVEN** New Sesh into a slot holding Day 5 and a save folder made read-only, **WHEN** Start's first save fails, **THEN** slot 2 still holds Day 5, Hold is released, play begins, the "Couldn't save" notice shows once after the fade up completes (not during it), and the next save moment retries. **GIVEN** the same failing write with a quit request that arrived while it ran, **THEN** the game exits with no notice and nothing written, and slot 2 still holds Day 5.
- **AC-34** (Logic, rules 4 and 8) — **GIVEN** a Start whose 20 s intro Main Menu & Intro marks skippable, **WHEN** `interact` is freshly held 0.6 s, **THEN** the intro jumps to its last frame and the fade starts. **GIVEN** an intro marked not skippable, **THEN** no prompt or ring shows and `interact` does nothing.
- **AC-35** (Integration, Edge Cases, Save/Load rule 11) — **GIVEN** a Repack of a slot that is Damaged with no good backup (a fake), **THEN** Save/Load's notice shows instead of "Couldn't load [area]. Your save is untouched." and the menu is revealed. **GIVEN** a Damaged slot with a good backup, **THEN** the Repack completes, "Loaded the backup from Day N" posts on the first Gameplay frame, and both files are unchanged until `transition_finished`, when the backup is copied over the Damaged file. **GIVEN** the same slot and an area level that fails to load, **THEN** "Couldn't load [area]. Your save is untouched." shows and both files are byte for byte unchanged.
- **AC-36** (Logic, Edge Cases, rule 14) — **GIVEN** a Repack or Travel whose owner asks for an entry point id the destination does not have, **THEN** the owner reports a failure, rule 14 applies, and `place` was never called.
- **AC-37** (Integration, Edge Cases, Retro Rendering Edge Cases) — **GIVEN** a cover fully black, **WHEN** the window is resized or the display mode changes, **THEN** the cover covers the new size from the next frame with no gap, and a display-change countdown that was open is reverted (Settings & Input rule 20).
- **AC-38** (Logic, rule 14, provisional) — **GIVEN** a Travel whose scene load fails 1 s into its cutscene, **THEN** the cutscene and the fade run out, Hold ends in Failed in its first frame, the origin fades up with the player never moved, the context returns to Gameplay when the fade completes, and the message posts in the HUD line on that frame.
- **AC-39** (Logic, rule 13) — **GIVEN** a fake scene loader, **THEN** `load_started` is raised on acceptance for Start and Travel and on the first frame of Hold for Repack, `load_finished(kind, ok)` follows when the loader reports, and back to the menu raises neither.
- **AC-40** (Logic, rules 4 and 6, Game Feel) — **GIVEN** a push-off request accepted on frame N, **THEN** frame N is the first frame of Cover and of the cutscene. **GIVEN** `interact` freshly pressed in a skippable cutscene, **THEN** the ring shows on the first frame of the press. **GIVEN** a Start request on frame N, **THEN** frame N is the first frame of the fade from the menu, and the intro's first frame is the frame after that fade reaches alpha 1 (no hard cut from the menu).

**Playtest questions, not automated** (a threshold cannot be written until the Godot build exists): whether a 4.0 s push-off feels like a ritual or a delay on the tenth trip; whether `load_min_s` 1.5 s feels right on a fast load and a Steam Deck; the on-device load time of a pond. The Godot mechanism for the load, and the memory cost of two scenes existing together, are **NOT SOURCEABLE** and wait for the ADR (Open Questions).

## Open Questions

| # | Question | Owner | Target |
|---|---|---|---|
| 1 | **Starting values.** `pushoff_s` 4.0, `climbout_s` 2.5, `cover_fade_s` 0.4, `skip_hold_s` 0.6, `load_min_s` 1.5 and `hold_cap_s` 60 are reasoned, not measured (Formulas). Does ten unskipped round trips a day (81 s, 7.5 % of the 1080 s day) feel like a ritual or a delay? | game-designer | The Vertical Slice playtest |
| 2 | **Answered 2026-12-16 by ADR-0013 (Accepted), pending its story-014 verification** (threaded `ResourceLoader`; the old scene stays disabled until Reveal, at most two scenes at once). ~~**The Godot loading mechanism.**~~ How a level loads in the background, whether two scenes can exist at once on the Steam Deck (rule 14's old scene outlives the new one's `place`), and whether a real load fraction is available are **NOT SOURCEABLE** from `docs/engine-reference/godot/` (there is no `modules/core.md`). This GDD states what the player sees, not how. If two scenes cannot coexist, rule 14's failure return changes and this GDD is reopened | technical-director with godot-specialist | `/architecture-decision` before Vertical Slice stories; add a Core engine reference first (no Scene Flow story starts until it is accepted) |
| 3 | ~~**Start's first save.**~~ **Closed 2026-11-23:** Save/Load rule 6 now names New Sesh's first save as the last act of Start's Hold (rule 12), the same moment as its "after the intro". | — | — |
| 4 | **Co-op clock.** Whose Cutscene / Loading context stops the host's clock: one player's push-off must not stop the day for everyone. This GDD only says a transition covers one player (rule 16). Proposed: the clock stops only when every connected player is in a transition (Day, Night & Sleep Open Question 8) | game-designer | Multiplayer design |
| 5 | **Co-op Travel.** Does a Travel by one player cover only that player, or does the party travel together? Where does a guest arrive if the host has not travelled? | game-designer | Multiplayer and Pond & Area Travel |
| 6 | **The Travel kinds.** Are other ponds reached with the push-off cutscene and a loading screen, as sketched? What covers an area change (a flight, per the brief's "fly to a new area")? How does a player return from a pond to the shack, and how long is the worst trip home (Day, Night & Sleep Open Question 9)? | game-designer | Pond & Area Travel design |
| 7 | ~~**Intro skip.**~~ **Closed 2026-11-24:** Main Menu & Intro makes the intro skippable by this system's hold (its rule 12; owner decision). | — | — |
| 8 | **Always skip.** Should Settings & Input offer an "always skip cutscenes" option, for players who find 4.0 s every trip too long, or who want less motion? Not needed to ship the hold; an accessibility choice | ux-designer | The accessibility requirements pass |
| 9 | **Loading card content.** One picture per area, or also a pun caption (Pillar 3) per area? Tips and a percentage are excluded here; a caption is not decided. | writer with art-director | The Vertical Slice art pass |
| 10 | ~~**Cover audio ownership.**~~ **Closed 2026-11-24:** Audio rule 14 puts the cover duck (`cover_duck_db`, −18 dB) on Ambient, Music and Sound effects, plays the loading ambience on Ambient, and makes the overnight's night bed Audio's. | — | — |
| 11 | **To be measured in ADR-0013's story 014.** **Post-load frame cost.** The Reveal's first frames follow a level instantiation, which may hitch. There is no budget for it here, because the cost depends on the mechanism (question 2). | technical-director | The architecture pass, then a performance profile on the Steam Deck |
| 12 | **A Travel's quit against `quit_wait_cap_s`.** A Travel's queued quit runs on `transition_finished` (rule 9), so its wait includes the rest of the cutscene, both fades, the load and `load_min_s`. With the 4.0 s push-off as the cutscene and Save/Load's 10 s `quit_wait_cap_s`, a quit at the start of a Travel whose load takes more than about 5.2 s exits without saving and loses the day since the last save (Pillar 2). Either the cap covers the longest Travel, or the wait counts from a later point (fifth design review, 2026-11-24) | game-designer with Save/Load's owner | Pond & Area Travel design |
