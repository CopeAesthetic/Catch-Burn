# HUD & Catch Banner

> **Status**: Designed 2026-11-23 (lean, guided); first `/design-review` 2026-11-23: NEEDS REVISION (3 blocking, 9 recommended), revised the same day; second `/design-review` 2026-11-23 (full re-review): NEEDS REVISION (2 blocking, 9 recommended), revised the same day; third `/design-review` 2026-11-23 (full re-review): NEEDS REVISION (1 blocking, 8 recommended), revised the same day; fourth `/design-review` 2026-11-23 (full re-review): NEEDS REVISION (2 blocking, 7 recommended), revised the same day; fifth `/design-review` 2026-11-23 (full re-review): NEEDS REVISION (1 blocking, 2 recommended), revised the same day; sixth `/design-review` 2026-11-23 (full re-review): NEEDS REVISION (1 blocking, 5 recommended), revised the same day; seventh `/design-review` 2026-11-23 (full re-review): NEEDS REVISION (1 blocking, 4 recommended), revised the same day; eighth `/design-review` 2026-11-23 (full re-review, lean): **APPROVED** (0 blocking, 8 recommended; the owed edits 11 and 12 and the recommended wording fixes are still open, see the review log)
> **Creative Director Review (CD-GDD-ALIGN)**: skipped, Lean mode (not an approval)
> **Author**: owner + Claude (`/design-system`, lean, guided)
> **Last Updated**: 2026-11-23
> **Last Verified**: 2026-11-23
> **Implements Pillar**: Pillar 2 (Chill First, Never Punishing); art bible Principle 1 (Budget Charm, Built to Show)

## Summary

HUD & Catch Banner draws everything over the world while the player plays: the Chill Meter and Hunger bar (always on), the cash and stringer (when they change), the fishing cues from the cast to the landing, one priority-ordered message line, the midnight warnings, and a "TV broadcast" banner for every landed fish with its name, rarity, weight and a cheesy line. It decides nothing about play; every value comes from the system that owns it, and this system owns only where, when and for how long it is shown. It is the game's sober anchor: crisp and unmoved at every Chill level, so the world can go wild behind it.

> **Quick reference** — Layer: `Presentation` · Priority: `MVP` · Key deps: `Chill Meter & Smoking; Hunger, Munchies & Drunk; Casting & Tangle; Bite Timing; Reel-in Needle; Economy` (soft: Inventory & Storage; Fishing Log & Unc; Strains & Unlock Chain; Fish Database & Spawn Tables; Day, Night & Sleep; Settings & Input; Player Controller; Retro Rendering)

## Overview

HUD & Catch Banner is everything drawn over the world while the player plays: the Chill Meter and the Hunger / Munchies bar, the cash, the stringer count, the fishing cues from the cast to the landing (the cast-power bar, TANGLED!, the shade hint, FISH ON, the hook-set bar, the needle gauge), the one-line messages each system sends in the game's voice, the two midnight warnings, and the **catch banner**, a "TV broadcast" lower-third that announces every landed fish with its name, rarity, weight and a cheesy voiced line. It draws and decides nothing about play: every number and event it shows is published by another system (Chill Meter & Smoking, Hunger, Munchies & Drunk, Casting & Tangle, Bite Timing, Reel-in Needle, Economy, Inventory & Storage, Fishing Log & Unc, Strains & Unlock Chain, Day, Night & Sleep), and this system owns only **what is shown, where, when, for how long, and what gives way when two things want the same place**.

The player meets it every second of play and should never have to read it hard. It is the **sober anchor** of the art bible: crisp, saturated and in the same place at every Chill level, so the world can blur, glow and smear behind it while the cues stay exactly where the hand expects them. The banner is the one loud beat: a small win played as big-time television, the way the brief's fishing-game presentation promises. Without this system the game would be playable only by reading logs: no FISH ON, no gauge, no meter, and a first Pumpkinseed with no fanfare.

## Detailed Design

### Core Rules

*`game-designer`, `ux-designer`, `ui-programmer`, `art-director` and `technical-artist` not consulted for this section: Lean mode. Review manually before production.*

Owner decisions of 2026-11-23 are marked. Every element's **content** (its words, colours, icons and the data behind it) is owned by the system that publishes it, in that system's UI Requirements; this system owns **placement, timing, priority and what gives way**.

**What this system is**

1. **It draws and decides nothing about play.** Each frame it reads the state the play systems publish, and it listens to their events. It never calls into a play system, never changes a value, and never holds a fact another system does not already hold. It draws for the **local player only**: in co-op each machine draws its own player's HUD, and the only other players it names are in the bed lines (rule 13).
2. **The sober anchor.** Everything here is drawn in Retro Rendering's UI layer (its rule 1, step 4): at native resolution, after the world, with no fog, tint, dither, vibrance, blur or Brightness. It looks the same at every Chill level and every time of day (art bible, Mood: "the HUD is the sober anchor").
3. **It never takes input.** No HUD element can take mouse focus or keyboard / gamepad focus (Godot 4.6 and later keep the two apart; engine reference, UI module), and none consumes a mouse click. `fish`, `smoke`, `eat` and `strain_next` are gameplay actions and always reach the systems that own them.
4. **Fixed places.** Every element has one anchor in the **layout map** (UI Requirements), authored at the 1280 × 720 reference and scaled by Settings & Input's UI scale (its Formula 5). The whole HUD is laid out inside the world's rectangle, so nothing sits over a 21:9 or 32:9 bar (Retro Rendering's edge case). An element never moves to make room for another; when two want the same place, the rules below say which one shows. Fixed places are the colourblind backup for the meters (art bible, Colourblind backups). **No aiming mark at the MVP** (owner decision 2026-11-23, second design review; answers Player Controller and Interaction (E), which leave any mark to this system): the view centre stays clear, casting throws along `aim_ray` (Player Controller rule 6), and the first Godot playtest judges whether a player misses a mark (Open Question 8).
5. **It is shown only in play.** The HUD is drawn in the Gameplay and Phone contexts and **stays drawn under Settings and Rebind Capture when they are opened from play** (Settings & Input's six contexts; owner decision 2026-11-23, design review): there it freezes with `game_time_paused` in solo and runs on in co-op, and nothing is cleared. It is hidden in the Cutscene / Loading context (which includes the overnight) and under the Main Menu; the pause menu (solo) and full-screen menus draw over it. A load restores the HUD from the loaded state and raises no banner, message or warning (Hunger rule 9: "the HUD reads the state").

**What is always on, and what shows on change** (owner decision 2026-11-23)

6. **Always on: the two meters.** The **Chill Meter** (Chill Meter & Smoking, UI Requirements: the lime bar with ticks at 25, 50 and 75, the state word and leaf icon; in YAK LOCKED the striped bar, lock icon, "YAK LOCKED" and the seconds left; the full-window pulse and prompt; the bonus icon) and the **Hunger / Munchies bar** with the snack counter (Hunger, Munchies & Drunk, UI Requirements; the Drunk pips arrive with the fridge in the Vertical Slice) are drawn whenever the HUD is.
7. **On change: cash and the stringer.** The **cash** (Economy's `cash_changed`; Money `#E4DCB8` with `$`) and the **stringer count** ("4/5": Inventory & Storage's count and capacity, on `catch_kept` and `catch_let_go`, and when the count changes at The Drop Box or a Quick Sell) fade in when they change, hold for `info_hold_s` (counted from the change, so the fade-in is inside it), and fade out. A change while shown (a fade-out included, which snaps back to full opacity) restarts the hold only, with no new fade-in (owner decision 2026-11-23, design review), so the element is gone at the last change + `info_hold_s` + `fade_s`. The **stringer count** (not the cash) is also held on screen while the stringer is full and the player is in the Kayak state, so a full stringer is never a surprise on the water. **The chosen kind** of weed follows Chill Meter's own rule (shown when it changes and while the meter is above Sober).
8. **Fishing cues are contextual.** Each is shown exactly while its source says (the sources' UI Requirements):

   | Line state (the source that publishes it: Casting & Tangle, Bite Timing, Reel-in Needle) | Shown |
   |---|---|
   | Charging | The cast-power bar and its "HOLD / PRESS [glyph]" prompt |
   | Tangled | "TANGLED!", the tangle bar and its "MASH / HOLD [glyph]" prompt |
   | Waiting | The shade hint, once per cast, on `line_in_shade(player, in_shade)` (a message, rule 10): "Line in the SHADE: quick bites" when it is true, "Line on OPEN WATER: slower bites" when it is false (owner decision 2026-11-23, fifth design review; answers Bite Timing's UI Requirements, which leave the choice to this system) |
   | Biting | "FISH ON" (shaking), the hook-set bar and "[glyph] SET THE HOOK!" |
   | Fighting, and the pause after each stop | "FISH ON" with its ramp, the gauge, the pulls bar, the spare misses, the stop result, and on the first sweep "[glyph] STOP THE NEEDLE" |
   | Idle, Flying, Recovering | None of the above: the cast-power bar closes at the throw, and "TANGLED!" and the tangle bar close the frame the line frees |

   **The table is read per source, and the three machines overlap** (seventh design review 2026-11-23). Casting & Tangle's **Busy** is the whole of Bite Timing's Biting and Hooked (the fish, from `bite_started`), so the Biting and Fighting rows apply to it; Casting itself shows nothing there or while Waiting (its UI Requirements), and the Waiting row is Bite Timing's shade hint. Busy is therefore never a row of its own. Casting's Flying and Recovering, and Idle, show none of the cues above (a message or a banner may still show).

   The cast-power and tangle bars share one place (they never coexist); FISH ON and the gauge have their own. The glyph is always the active device's binding for the action (Settings & Input), changed the same frame as a rebind or a device switch.

**Messages** (owner decision 2026-11-23)

9. **One message line.** Every one-line message from every system goes to a single **message line** at the bottom centre, below the fishing cues. Each message has a **priority** and a **hold**:

   | Priority | Messages | Hold |
   |---|---|---|
   | 1 Warning | The midnight-grace lines (rule 15: a fish, a tangle, or another player's catch); "Head home" (rule 14) | `message_hold_s`; a midnight-grace line holds until its reason ends (rule 15) |
   | 2 Refusal | `cast_refused`, `smoke_refused` (each reason), `eat_refused` (`no_food`, `stuffed`) | `message_hold_s` |
   | 3 Result | `capsized` (Player Controller; owner decision 2026-11-23, second design review; the wording is the writer's), `fish_escaped` ("It got away."), `hook_missed` ("Too slow. It spat the hook."), `line_lost`, the Munchies flip ("Here come the Munchies."), `munchies_maxed`, the fridge top-up toast, `bonus_lapsed`, the first beer ("Easy, there.", Vertical Slice) | The source's stated time (1.5 s for the escape and miss lines), else `message_hold_s` |
   | 4 Hint | `line_in_shade` (either line, rule 8), `bonus_not_ready` | `message_hold_s` |

10. **What gives way.** A message of **higher** priority than the one showing replaces it at once (the replaced one is dropped, not queued). One of **equal or lower** priority waits in a queue ordered by priority, then by arrival, holding at most `message_queue_max`; when the queue is full, the arriving message competes with the queued ones and the lowest-priority, oldest of them all is dropped, which can be the arriving message itself. When the showing message's hold ends, the head of the queue shows. **The same message (the same string-table id: two systems that say the same line share one id) arriving while it is showing restarts its hold** instead of queueing, and one arriving while a copy already waits in the queue is dropped (the waiting copy keeps its place; third design review 2026-11-23), so mashing a refused input never stacks copies. The queue is cleared when the HUD is hidden (rule 5).

**The catch banner** (owner decisions 2026-11-23)

11. **One banner for every landing.** When Reel-in Needle raises `fish_landed(player, catch_result)` for the local player, this system collects that frame's follow-on events (the Fishing Log's `entry_logged`, `personal_best` and `trophy_landed`; Inventory & Storage's `catch_kept` alone, `catch_let_go(stringer_full)` alone, or on a bump `catch_let_go(bumped)` then `catch_kept`, all following the landing) and, at the end of the frame, queues one **catch banner** (before that frame's input-context change takes effect, so a landing that starts the overnight in the same frame has its banners queued first and the hide of rule 5 cannot clear what does not exist yet; rule 15; seventh design review 2026-11-23): a lower-third strip with a slashed end (art bible, UI shape grammar) on Broadcast Navy `#1C2A4A`, carrying:
    - **the name** (the short name if the full one does not fit at the current UI scale);
    - **the rarity**: its word, 1 to 5 pips and a stripe in its colour (art bible, Semantic colours); junk has the grey stripe, the word JUNK and no pips; a Lost Legend has the pink stripe, a photo-frame icon and the words LOST LEGEND;
    - **the weight**, formatted by Formula 1 (lb, and oz under a pound); junk shows none;
    - **tags**: **NEW** on `entry_logged` (a first catch of that entry), **PB** on `personal_best`, **TROPHY** when the catch is a trophy; NEW and PB never come together (a first catch is never a personal best, Fishing Log Formula 4), so a banner carries at most two in play, NEW or PB with TROPHY, and the layout handles all three;
    - **the quip**: one cheesy line in the game's voice, picked from the string table by rarity (junk and Lost Legend have their own sets; never the same line twice in a row). At the MVP it is text only; recorded voice arrives with Audio in the Vertical Slice using the same line ids (owner decision 2026-11-23), spoken by a TV fishing-show announcer and started `quip_delay_s` (0.6 s) after the banner (Audio rule 16; owner decision 2026-11-24);
    - **the stringer line** under the strip, from the Inventory events: "On the stringer 4/5", "Let the [name] go: kept your [rarity]" (a bump), or "Stringer full: let it go" (`stringer_full`). A Lost Legend shows "Photographed and released" (it never takes a slot). Junk takes a slot like a fish (Inventory & Storage rule 4), so a junk banner has the stringer line too.

    The banner holds `banner_hold_s` between a `banner_in_s` slide-in and a `banner_out_s` slide-out, never blocks input, and never covers the meters, the message line, the prompt band or the fishing cues. It is anchored left and capped at `banner_max_width_frac` of the world rectangle's width (0.40 at the defaults; owner decision 2026-11-23, third design review), and the centre-lower and bottom-centre zones are laid out to its right at every UI scale. A long name takes the fallbacks in Edge Cases and the tags wrap, so the strip grows taller, not wider. Whether that fits the lower band at UI scale 150% is the UX spec's first check (Open Question 2); if it cannot, the question returns to this GDD, and the banner does not overlap a cue.
12. **One banner at a time.** The catch banner, the **unlock banner** ("New at The Guy: [name]", on `strain_unlocked`; Strains & Unlock Chain) and the **milestone banner** (`rarity_completed`, `pond_completed`, `area_completed`, `title_raised` and `story_unlocked` from the Fishing Log, a one-line banner at the MVP until Unc texts on the Flip Phone) share the lower band (UI Requirements). They are queued in arrival order, at most `banner_queue_max` waiting, **with one exception (second design review, the order AC-11 and AC-14 already assumed): the banners one landing raises are queued catch first**, then the unlock and milestone banners in the order their events arrived (the catch banner is queued at the end of the frame, so a landing's unlock and milestone events are held until then); banners rank catch > unlock > milestone. When the queue is full, the newest banner of the lowest rank is dropped: an arriving milestone banner is dropped itself; an arriving unlock banner evicts the newest waiting milestone banner (and is dropped itself if none waits); a catch banner is never dropped: it evicts the newest waiting milestone, then the newest unlock, and if only catch banners wait it is still queued beyond `banner_queue_max` with a shorter hold (Edge Cases). That overflow is bounded by the pace of play: a landing takes a cast, a wait and at least two stops. So the last Common of a pond plays as three beats: the catch, "All Commons logged", "New at The Guy: Reggie". Unlock and milestone banners have no rarity stripe and no quip.

**The day's end**

13. **The warnings.** On Day, Night & Sleep's "Getting late" and "Last call" this system shows the warning banner, top centre on a Plate, for `warning_hold_s`; "Last call" is a little more insistent (a heavier outline and a second pulse), never an alarm (Day, Night & Sleep, Visual/Audio). A player who is in bed when a warning fires does not see it then (Day, Night & Sleep rule 4); **if they get up during Night, the latest warning they missed is shown once** (owner decision 2026-11-23, answers Day, Night & Sleep Open Question 11). In co-op the **bed lines** sit under the warning place: a player in bed sees "Waiting for [names]" (the players still up), and a player up sees "[name]'s in bed" (one line, the first two names and "+n" after), both changed in the frame `players_in_bed` changes (Day, Night & Sleep AC-23). **There is no permanent clock**: the sky is the clock and the phone shows the time (answers Day, Night & Sleep Open Question 7 for the HUD).
14. **The "head home" cue** (owner decision 2026-11-23, cross-GDD review D-15). The message "Head home: [n]/[cap] on the stringer" is raised, priority 1, when a `catch_kept` takes the stringer from not full to full while the player is in the Kayak state: the stringer held fewer than `cap` catches when the fish was landed, so a bump onto a stringer that was already full (it can start a day full of unsold spoiled fish) leaves it full and raises nothing (owner decision 2026-11-23, seventh design review); and on no other event: a load, or boarding the kayak, with a full stringer raises none, rule 5, and again when "Getting late" fires if the stringer holds anything **and the player is in the Kayak state** (owner decision 2026-11-23, fourth design review: a player on foot, at the shack or in bed is not told to head home). Each fires at most once a day (Formula 2). A player in bed gets neither warning (rule 13; owner decision 2026-11-23, design review), and one who gets up after "Getting late" sees only the missed warning. It adds no timer of its own; the warning is Day, Night & Sleep's.
15. **Midnight with a fish on, a tangle, or another player's catch** (owner decision 2026-11-23, cross-GDD review S2; answers the first half of Day, Night & Sleep Open Question 12; the tangle and co-op lines are owner decisions of the sixth design review, 2026-11-23). The flag Day, Night & Sleep rule 6 reads is the per-player `catch_in_progress`, raised by **two** sources: Bite Timing from FISH ON to the end of the catch, and Casting & Tangle while the line is Tangled (Day, Night & Sleep Formula 3; Casting & Tangle rule 7). When the clock enters the Midnight Grace, one **midnight line** is raised, priority 1, chosen by why the overnight is waiting:
    - **the local player's own fish** (Bite Timing's flag, the line Biting or Hooked): "Midnight. Land it and you're out.";
    - **the local player's own tangle** (Casting & Tangle's flag, the line Tangled): "Midnight. Get free and you're out." (the wording is the writer's);
    - **another player's catch** (co-op only; the local flag is false and another player's is true): "Midnight. Waiting on [names]." with the first two names and "+n" after, one line. It needs the other players' flag from Multiplayer *(Alpha, not designed)*, so solo and the MVP never raise it.

    **A midnight line stays up until its reason ends (the local flag clears: landed, lost, cancelled or freed; or, for the waiting line, every other player's flag clears) or the overnight starts**, not for `message_hold_s` (owner decision 2026-11-23, fourth design review): the grace can run `midnight_grace_s`, up to 45 s (Day, Night & Sleep Formula 3), and a queued message waits behind it. The three lines are one message: when the reason changes (a local player with no catch who casts into a tangle during another player's grace, the waiting line giving way to their tangle line; or their own flag clearing while another's is still up, the other way), the showing midnight line is **replaced in place**, not queued behind itself. A midnight line still **waiting in the queue** (behind "Head home", say) when its reason ends is likewise replaced in its place by the line for whatever reason still holds the overnight, or dropped if none does; a midnight line is never shown after its reason has gone (seventh design review 2026-11-23). A fish (not junk, not a Lost Legend) landed during the grace and put on the stringer gets its catch banner with the quip "Didn't keep till morning.", whether the banner is shown live (co-op, while another player's catch keeps the overnight waiting) or held over the night (owner decision 2026-11-23, second design review). Landing the last catch in play starts the overnight in the same frame and hides the HUD (in co-op the overnight waits for every player's catch, so a banner may be part-way through its hold when the HUD hides). **Every banner that landing raised** (the catch banner and any unlock or milestone banner it caused, in order) is kept, not cleared with the queue (rule 5); one part-way through its hold is kept whole and restarts from its slide-in. They are the **first things shown after the wake**, and the catch banner's **quip is replaced by "Didn't keep till morning."** (owner decisions 2026-11-23, the second at the design review) **when the catch is a fish that goes on the stringer**; a junk catch or a Lost Legend landed in the grace keeps its own quip set, because neither spoils overnight: junk takes a slot but never spoils (Inventory & Storage rules 4 and 11) and a Lost Legend takes no slot (owner decision 2026-11-23, third design review; the reason corrected at the fourth). A fish let go because the stringer is full (`catch_let_go(stringer_full)`) never goes on the stringer either, so it keeps its own quip and shows "Stringer full: let it go" (fifth design review). Banners queued before the landing are cleared as usual. The catch is celebrated for the log, with its NEW, PB and TROPHY tags, and never promised as a sale: it spoiled overnight on the stringer (Day, Night & Sleep rule 6).

**Accessibility**

16. **Nothing by colour alone.** Each meter has a fixed place, a word and an icon; each rarity a word and pips; the gauge's zones differ in width, hatching and end caps; every prompt has a glyph and a word (the art bible's backups and each source's UI Requirements).
17. **Text follows the settings.** All text comes from string tables with room for longer translations. It follows the UI scale and the minimum text size (Settings & Input). The banner's quip is drawn at the **Subtitle size**; at the MVP it is always shown, and once it is voiced (Vertical Slice) it follows the Subtitles setting like any voiced line (Settings & Input AC-40). Strokes are at least 2 screen pixels so the CRT filter cannot erase them (Retro Rendering's edge case).
18. **Announced to a screen reader (provisional).** The catch, unlock and milestone banners, the warnings and priority 1 and 2 messages are exposed as polite live announcements through Godot's AccessKit support (engine reference, UI module, 4.5; `accessibility_live` retyped in 4.7). This is a knowledge gap to verify before implementation (Open Questions).

### States and Transitions

This system has no gameplay state. Three of its parts have short presentation lives:

| Part | States | Transitions |
|---|---|---|
| **On-change element** (cash, stringer count) | Hidden → Fading in → Holding → Fading out → Hidden | A change starts Fading in (or, if already shown, restarts Holding at full opacity, from Fading out too); Holding ends `info_hold_s` after the last change (the fade-in is inside it); a full stringer in the Kayak state holds it until either ends |
| **Message line** | Empty ⇄ Showing (with a queue of at most `message_queue_max`) | Rule 10: a higher priority replaces; equal or lower queues; the same message restarts the hold; the hold's end shows the queue head or empties |
| **Banner** (catch, unlock, milestone) | Idle → Sliding in → Holding → Sliding out → Idle (with a queue of at most `banner_queue_max`) | A queued banner starts Sliding in when the place is Idle; Holding lasts `banner_hold_s` for a catch and `minor_banner_hold_s` for an unlock or milestone (Formula 4); Sliding out ends in Idle, and the next queued banner starts |

Every part goes straight to Hidden / Empty / Idle, with its queue cleared, when the HUD is hidden (rule 5), and comes back empty. The one exception is the banners raised by a fish landed in the Midnight Grace, which are kept and shown after the wake (rule 15). Settings and Rebind Capture do not hide the HUD, so they clear nothing (rule 5).

### Interactions with Other Systems

| System | Comes in | What this system shows | Who owns the line between them |
|---|---|---|---|
| Chill Meter & Smoking (Approved) | The meter, state, chosen kind and grams, `yak_locked` and seconds left, `yak_bonus_due`; `smoked`, `smoke_refused`, `strain_next` changes, `bonus_raised`, `bonus_not_ready`, `bonus_lapsed` | The Chill Meter (rule 6), the chosen kind, refusal and hint messages | Chill owns the content (its UI Requirements); this system places and times it |
| Hunger, Munchies & Drunk (Approved) | `phase`, `hunger`, `munchies`, `maxed`, `drunk`; `munchies_started`, `munchies_maxed`, `munchies_cleared`, `ate`, `eat_refused`, `drank`, `blackout` | The bar, snack counter, toasts and messages; the blackout card on the wake | Hunger owns the content |
| Casting & Tangle (Approved) | Line state, `c`, tangle share; `catch_in_progress(player)` while Tangled; `cast_refused`, `line_tangled`, `tangle_freed`, `line_reeled_in`, `line_lost`, `charge_cancelled` | The cast-power and tangle bars and prompts, the cast-refused message; the tangle's midnight line (rule 15) | Casting owns the content and its half of the flag |
| Bite Timing (Approved) | `line_in_shade(player, bool)`, `fish_on`, the hook-set window's time left, `catch_in_progress(player)` from FISH ON (the fish's half of the flag), `catch_over(player, outcome)` | The shade hint (either line, rule 8), FISH ON, the hook-set bar, the miss line; whether the fish's midnight line is raised and when it ends (rule 15) | Bite Timing owns the content; this system chose the two hint lines |
| Reel-in Needle (Approved) | The gauge each step, `needle_stop`, `fish_escaped`, `catch_cancelled(player)` (the gauge closes at once), `fish_landed(player, catch_result)` | The gauge, pulls, stop results, the escape line; the catch banner's trigger | The Needle owns the content; this system owns the banner |
| Fish Database & Spawn Tables (Approved) | In the catch result: name, short name, rarity, weight, trophy flag, junk or Lost Legend | The banner's name, rarity and weight | Fish Database owns the facts |
| Fishing Log & Unc (Approved) | `entry_logged`, `personal_best`, `trophy_landed`; `rarity_completed`, `pond_completed`, `area_completed`, `title_raised`, `story_unlocked` | NEW / PB / TROPHY tags; milestone banners at the MVP | The Log owns the events; this system decides the marks (answers its Open Question 7) |
| Inventory & Storage (Approved) | `catch_kept`, `catch_let_go(reason)`; stringer count and capacity | The stringer count and the banner's stringer line; the head-home cue's count | Inventory owns the stringer |
| Strains & Unlock Chain (Approved) | `strain_unlocked(player, strain)` | The unlock banner | Strains owns the event; this system owns the banner |
| Economy (Approved) | `cash_changed(player, cash, delta, reason)` | The cash (rule 7) | Economy owns cash |
| Day, Night & Sleep (Approved) | The two warnings (a named signal, owed edit 11), the Midnight Grace state, who is in bed (`players_in_bed`), `day_started`; `seconds_to_midnight` is not used (no HUD clock, rule 13) | Warning banners, the missed warning, bed lines, the midnight lines | Day, Night & Sleep owns when; this system owns how |
| Settings & Input (Approved) | The active device and bindings (glyphs), UI scale, minimum text size, Subtitles and their size, the input context | Glyphs in every prompt; scaling; hiding outside play | Settings owns the values |
| Retro Rendering (Approved) | The UI layer, the world rectangle, the CRT filter | — | Retro Rendering guarantees no world effect reaches the HUD |
| Interaction (E) (Approved) | — | A reserved **prompt band** at the centre, just below the view centre (0.55 to 0.75 of the window height, Interaction's `prompt_y_frac` range), that no HUD element enters | Interaction draws its prompt there (answers its Open Question 5: Interaction owns the prompt, this system owns the layout) |
| Save/Load (Approved) | — | A reserved corner for the saving indicator, clear of the meters | Save/Load draws the indicator |
| Player Controller (Approved) | The state (Kayak, On foot, In Bed); `capsized` | Rule 7's full-stringer hold; rule 13's "got up"; the capsize line (rule 9) | Player Controller owns the state |
| Deliveries & Drop Box (Approved) | — | Nothing at the MVP (a "waiting" signal outside the shack is its Open Question 4) | Deliveries owns the lamp |
| Audio (`design/gdd/audio.md`, Designed 2026-11-24) | — | Voiced quip line ids; it plays the sounds the sources' tables name | Audio owns sound (its rule 16: the announcer, `quip_delay_s`) |
| Flip Phone & FishMail *(Vertical Slice, not designed)* | — | Draws over the HUD; Unc's texts take over the milestone banners | The phone owns its screen |
| Multiplayer *(Alpha, not designed)* | Other players' names, in-bed state and `catch_in_progress` | Bed lines and the "Waiting on [names]" midnight line (rule 15) | Multiplayer owns replication |

## Formulas

*`systems-designer` lens applied (lean mode runs it for Formulas): every variable worked at 0, its minimum and its maximum.* This system computes no game value. Its numbers are display rules and timings, all data-driven, and the four formulas below are the ones a programmer would otherwise guess.

### Formula 1: weight display

The `weight_text` formula is defined as:

`oz = round_half_up(w × 16)`
`weight_text = (w × 16 < 1) ? "< 1 oz" : (oz < 16) ? "[oz] oz" : "[round_half_up(w, 1)] lb"`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| w | float | > 0 (the catch's weight; from a fraction of an ounce for the smallest species to the heaviest species' maximum) | calculated (Fish Database catch result) | The catch's weight in pounds |
| oz | int | 1–15 when shown | calculated | Whole ounces, for a fish under a pound |

**Output Range:** "< 1 oz" for a fish under an ounce (a Mosquitofish, Fish Database Open Question 1), "1 oz" to "15 oz" for fish under a pound, then "1.0 lb" upward with one decimal. Junk has no weight and shows none (rule 11).
**Example:** a Yellow Perch of 0.66 lb: oz = round(10.56) = 11, shown "11 oz". A 0.97 lb fish: oz = round(15.52) = 16, so it is shown "1.0 lb", never "16 oz". A 2.44 lb Bass: "2.4 lb". At the extreme, a weight of 0.01 lb is 0.16 oz, under one ounce, so it reads "< 1 oz": never "0 oz" and never a false "1 oz".

### Formula 2: the "head home" cue

The `head_home` formula is defined as:

`head_home_full = (count == cap) AND NOT was_full AND kayak AND NOT fired_full_today`
`head_home_late = getting_late_fired AND (count ≥ 1) AND kayak AND NOT fired_late_today`

`head_home_full` is evaluated only when `catch_kept` is raised, so a load, or boarding the kayak, with a full stringer raises nothing (rule 5). `was_full` is the count read at the landing, before the bump's `catch_let_go`, which is why a bump onto a full stringer (let go, then kept, still `cap`) raises nothing even though `catch_kept` finds the count back at `cap`. Either true raises the message "Head home: [count]/[cap] on the stringer" (rule 14) and sets its own `fired_*_today` flag; both flags clear on `day_started`.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| count | int | 0–cap | calculated (Inventory & Storage) | Catches on the stringer |
| cap | int | 5–18 | calculated (Inventory & Storage, `stringer_slots` via Gear Formula 3) | Stringer capacity |
| was_full | bool | — | calculated (this system, from Inventory & Storage's count read when `fish_landed` is raised, before any `catch_let_go`) | The stringer already held `cap` catches at the landing; true for a bump onto a full stringer, so that landing raises no cue |
| kayak | bool | — | calculated (Player Controller) | The player is in the Kayak state (so not on foot and not in bed; a player in bed gets no warning, Day, Night & Sleep rule 4) |
| getting_late_fired | bool | — | calculated (Day, Night & Sleep's warning signal, owed edit 11) | "Getting late" fired this frame |
| fired_full_today, fired_late_today | bool | — | calculated (this system, not saved) | Whether each cue has fired since the day started |

**Output Range:** at most two cues a day. With an empty stringer at "Getting late", or with the player not in the Kayak state, none (the warning banner alone is shown).
**Example:** the Rope stringer (cap 5) fills on the water at 15:10: "Head home: 5/5 on the stringer". The player sells two at The Drop Box (3/5), paddles out and lands two more (5/5 again): no second cue, `fired_full_today` is set. A player who starts the day with 5 spoiled fish on the stringer and lands a better one (5/5 after the bump) gets no cue, since `was_full` is true; the cue waits until they sell one and fill it again. At 21:00 "Getting late" fires with 5 on the stringer and the player in the kayak: the late cue fires once (a player on foot at the shack with the same 5 gets the warning banner alone). At the boundary cap = count = 0 cannot happen (cap is at least 5). The flags are not saved, so a load mid-day can repeat a cue once; that is harmless.

### Formula 3: the FISH ON ramp and the hook-set bar

The `fish_on_ramp` formula is defined as:

`t = clamp(pulls ÷ pulls_needed, 0, 1)`
`fish_on_colour = lerp(#D8342B, #8CF25A, t)` (in linear light)
`chevrons_lit = (clamp(pulls, 0, pulls_needed) × fish_on_chevrons) div pulls_needed` (integer division, so no float rounding; it equals `floor(t × fish_on_chevrons)`; the clamp covers the deciding stop, whose published `pulls` can be above `pulls_needed` on a landing or −1 on an escape)
`hookset_fill = clamp(time_left ÷ hookset_window, 0, 1)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| pulls | int | 0 to pulls_needed − 1 while Fighting; the deciding stop's value can be −1 (an escape) or above pulls_needed (a landing, a blue stop adds 3) | calculated (Reel-in Needle) | Pulls won so far, as `needle_stop` publishes it |
| pulls_needed | int | 2 to 10 at the starting values, never below 2 (data range: `pulls_base` 2–15 plus `trophy_pulls` 0–5) | calculated (Reel-in Needle Formula 2) | Pulls to land this fish |
| fish_on_chevrons | int | 3–8, default 5 | data file | Chevrons under FISH ON, the colourblind backup (art bible) |
| time_left | float | 0 to hookset_window | calculated (Bite Timing) | Seconds left to set the hook |
| hookset_window | float | never below the base (`hookset_window_base`, 1.0–2.0 s, default 1.5; gear can only lengthen it, `bite_hookset_window`) | calculated (Bite Timing Formula 3) | The hook-set window |

**Output Range:** t from 0 (red, no chevrons) to 1 (green, all lit), and `chevrons_lit` from 0 to `fish_on_chevrons` whatever `pulls` is published; during Biting, before any pull, FISH ON is red with no chevrons. `hookset_fill` runs from 1 down to 0. `pulls_needed` is at least 2, so there is no division by zero; `hookset_window` is at least `hookset_window_base` (1.5 s by default, data range 1.0–2.0 s, Bite Timing Formula 3, never below the base).
**Example:** a Rare needing 5 pulls with 3 won: t = 0.6, three of five chevrons lit, the text 60% of the way from red to green. With 1.0 s left of a 1.5 s window, the hook-set bar is two-thirds full.

### Formula 4: the banner timeline

The `banner_total` formula is defined as:

`banner_total(b) = banner_in_s + hold(b) + banner_out_s`, with `hold(b) = banner_hold_s` for a catch banner and `minor_banner_hold_s` for an unlock or milestone banner and for a catch banner queued beyond `banner_queue_max` (rule 12)

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| banner_hold_s | float | 2–8 s, default 4 | data file | How long a catch banner holds (owner decision 2026-11-23) |
| minor_banner_hold_s | float | 1.5–5 s, default 2.5 | data file | How long an unlock or milestone banner holds |
| banner_in_s, banner_out_s | float | 0.1–0.6 s, default 0.3 each | data file | Slide in and slide out |
| banner_queue_max | int | 1–6, default 3 | data file | Banners waiting at most (rule 12) |

**Output Range:** a catch banner is on screen 4.6 s at the defaults, a minor one 3.1 s. The worst full queue at the defaults (a catch showing, three waiting) ends within 4.6 + 3 × 4.6 = 18.4 s if all are catches, which needs three landings inside 4.6 s and does not happen in play, solo or co-op (banners are the local player's only, rule 11).
**Example:** the last Common of Lil' Puffin' Pond: the catch banner (4.6 s), "All Commons logged" (3.1 s), "New at The Guy: Reggie" (3.1 s): 10.8 s in all. The next landing needs a cast, a wait of at least 0.6 s and a fight of at least two stops, so it rarely queues. With `banner_hold_s` at the 2 s floor a long pun name at UI scale 150% is still on screen 2.6 s.

**Other timings** (data file, no formula): `info_hold_s` 3 s (1–6) for the cash and stringer; `fade_s` 0.4 s (0.1–1.0) for their fades; `message_hold_s` 2.5 s (1.5–5) and `message_queue_max` 2 (0–4) for the message line; `warning_hold_s` 4 s (2–8) for the warning banners; `banner_max_width_frac` 0.40 (0.30–0.45) for the catch, unlock and milestone banner's width cap (rule 11). A load check refuses any outside its range, naming it, and an `info_hold_s` that is not above `fade_s`.

## Edge Cases

*`systems-designer` not consulted for this section: Lean mode (its lens ran for Formulas). Review manually before production.*

**Banners**

- **If a fish is landed in the Midnight Grace**: the message "Midnight. Land it and you're out." has been shown (rule 15); the overnight starts in the landing frame, the HUD hides, and every banner the landing raised is held and shown first after the wake, the catch banner with the quip "Didn't keep till morning." and its tags (owner decision 2026-11-23; for a fish that goes on the stringer, while junk, which takes a slot but never spoils, and a Lost Legend keep their own quips, rule 15). If the game quits during that overnight, the held banner is lost with it (it is not saved, rule 5); the Fishing Log still has the entry.
- **If a catch banner arrives with the queue full** (`banner_queue_max` waiting): the newest waiting milestone banner is dropped, then the newest unlock banner; if every waiting banner is a catch banner, the new one is still queued, and each catch banner waiting beyond `banner_queue_max` holds `minor_banner_hold_s` instead of `banner_hold_s`. A catch banner is never dropped. An arriving unlock banner evicts the newest waiting milestone banner, else is dropped itself; an arriving milestone banner is dropped itself (rule 12).
- **If the catch is junk**: the banner has the grey stripe, JUNK, no pips, no weight, a junk quip, and no NEW, PB or TROPHY tag (junk is not logged and has no trophy; Fish Database rule 7). Junk takes a stringer slot like a fish (Inventory & Storage rule 4), so its banner carries the stringer line from the same Inventory events as a fish's.
- **If the catch is a Lost Legend** (Alpha, with Lost Legends): the pink stripe, the photo-frame icon, LOST LEGEND and "Photographed and released"; no Inventory event follows (it never takes a slot), and none is waited for. Its `entry_logged` gives a first photograph the NEW tag (Fishing Log rule 3); it is never a trophy.
- **If no Inventory event follows a landing in the same frame** (a fault): the banner shows without the stringer line; a debug build logs it.
- **If the name does not fit at the current UI scale or language**: the short name is used; if that does not fit either, it is cut with an ellipsis at the strip's end. The rarity word, pips and weight are never cut.
- **If the tags (NEW or PB, with TROPHY) and a long name compete for width**: the tags wrap to a second row inside the strip; they are never dropped.
- **If a fish is landed while a warning banner shows**: both show; they have different places (lower band, top centre).

**Messages**

- **If the same text is raised by two systems in one frame** (Casting's `cast_refused` and Chill's `smoke_refused(munchies)` both say "Munchies maxed. Eat first."): both map to one string-table id, and the same id counts as the same message (rule 10), so it shows once.
- **If a refusal arrives while a hint shows**: the refusal replaces it at once, and the hint is dropped (rule 10).
- **If more messages arrive than the queue holds**: the arriving message and the queued ones compete, and the lowest-priority, oldest of them is dropped (so an arriving hint meets a full queue and is itself dropped); a priority 1 message is dropped only by a newer priority 1.
- **If the same message arrives while one copy waits in the queue** (mashing `smoke` with no item while a cast refusal shows): the arriving copy is dropped and the waiting one keeps its place (rule 10), so the line shows once.
- **If the shade hint comes on every cast**: it is shown each time `line_in_shade` is raised (once per cast, Bite Timing), the shade line when the value is true and the open-water line when it is false (rule 8), so an open-water cast is never told it is in shade; a player who casts often sees it often, which is its purpose. Its priority 4 means any refusal or result replaces it.

**The day's end**

- **If the local player is Tangled at 24:00** (no fish; Casting & Tangle raises `catch_in_progress` while Tangled, and the overnight waits for it up to `midnight_grace_s`): the midnight line is "Midnight. Get free and you're out.", held until the tangle frees (a tangle has no timer and cannot be failed, Casting & Tangle rule 7) or the overnight starts; the TANGLED! headline and bar stay as usual. No catch banner follows, since nothing was landed (rule 15).
- **If another player's catch holds the overnight in co-op** and the local player has none: the local player is still up and can act for at most `midnight_grace_s`, and sees "Midnight. Waiting on [names]." until every other flag clears. If the local player then casts and tangles, the line is replaced in place by their own tangle line (rule 15); in solo it never appears.
- **If both warnings fired while a co-op player was in bed**: only the latest ("Last call") is shown when they get up.
- **If the player gets up after "Last call" with under `warning_hold_s` to midnight**: the missed warning is still shown; the drift-off at midnight hides it with the HUD.
- **If "Getting late" fires with an empty stringer, or with the player not in the Kayak state** (on foot, or in bed): only the warning banner shows, or nothing for a player in bed; no head-home cue (Formula 2).
- **If a load restores a mid-day save**: the head-home flags are not saved, so a cue already shown that day can show once more; harmless, and nothing else replays (rule 5).
- **If a blackout ends the day early** (Hunger, Munchies & Drunk): the HUD hides with the blackout's fade; on the wake, Hunger's one-line card shows once in the warning place for `warning_hold_s`, and no warning or banner from before the blackout is carried over.
- **If more than two other players are in bed (or up)**: the bed line shows the first two names and "+n", so it never grows past one line.

**Meters, cash and stringer**

- **If `cash_changed` arrives with a delta of 0** (a wallet already at `cash_max`): nothing is shown.
- **If the cash is very large**: it is printed in dollars and cents with the locale's thousands separator ("$999,999.99" at `cash_max`), which fits the cash panel at UI scale 150%.
- **If the stringer is full while the player is on foot**: the count is shown only on change; the always-on hold applies only in the Kayak state (rule 7).
- **If the solo game is paused**: every HUD timer (holds, fades, slides) stops with `game_time_paused` and resumes where it stopped; the Phone context does not pause them (time keeps running). Settings and Rebind Capture keep the HUD drawn and clear no queue (rule 5).
- **If the active device changes during a prompt**: the glyph changes the same frame; the prompt does not restart.
- **If the HUD is shown at UI scale 150% on 1280 × 720 or 1280 × 800**: the layout map is checked to have no two elements overlapping at that size (Settings & Input gives this check to this system; Acceptance Criteria).

## Dependencies

### What this system needs

| System | Type | What it uses | Without it |
|---|---|---|---|
| Chill Meter & Smoking (Approved) | Hard | The meter, state, chosen kind, YAK LOCKED, bonus and refusal events | No Chill Meter on screen |
| Hunger, Munchies & Drunk (Approved) | Hard | The bar's phase and values, the snack counter's data, its events | No Hunger bar or Munchies warning |
| Casting & Tangle (Approved) | Hard | Line state, `c`, tangle share, `catch_in_progress` while Tangled, its events | No cast-power or tangle bar; no midnight line for a tangle |
| Bite Timing (Approved) | Hard | `line_in_shade`, `fish_on`, the window's time left, `catch_in_progress` from FISH ON, `catch_over` | No FISH ON, hook-set bar or midnight line for a fish |
| Reel-in Needle (Approved) | Hard | The gauge each step, `needle_stop`, `fish_escaped`, `catch_cancelled`, `fish_landed` | No gauge and no catch banner |
| Economy (Approved) | Hard | `cash_changed` | No cash shown |
| Inventory & Storage (Approved) | Soft | `catch_kept`, `catch_let_go`, stringer count and capacity | The banner has no stringer line; no head-home cue |
| Fishing Log & Unc (Approved) | Soft | `entry_logged`, `personal_best`, `trophy_landed`, milestone events | No NEW / PB / TROPHY tags or milestone banners |
| Strains & Unlock Chain (Approved) | Soft | `strain_unlocked` | No unlock banner |
| Fish Database & Spawn Tables (Approved) | Soft (through the catch result) | Name, short name, rarity, weight, trophy, junk, Lost Legend | The banner has nothing to name |
| Day, Night & Sleep (Approved) | Soft | The warnings, the Midnight Grace state, `players_in_bed`, `day_started` | No warnings or bed lines |
| Settings & Input (Approved) | Soft | Active device and bindings, UI scale, minimum text size, Subtitles and size, input context | Default glyphs and scale; the HUD still works |
| Player Controller (Approved) | Soft | The state (Kayak, On foot, In Bed); `capsized` | No full-stringer hold; no "got up" for the missed warning; no capsize line |
| Retro Rendering (Approved) | Soft | The UI layer, the world rectangle, the CRT stroke rule | The HUD would receive world effects |
| Interaction (E) (Approved) | Layout only | The prompt it draws in the reserved band | — |
| Save/Load (Approved) | Layout only | The saving indicator it draws in the reserved corner | — |
| Audio (Vertical Slice, Designed 2026-11-24) | Soft | Voiced quip lines by id | Quips stay text only |
| Flip Phone & FishMail *(Vertical Slice, not designed)* | Soft, provisional | Draws over the HUD; takes over milestone banners as Unc texts | Milestones stay banners |
| Multiplayer *(Alpha, not designed)* | Soft, provisional | Other players' names, bed state and `catch_in_progress` | Solo bed lines and the "Waiting on" midnight line are empty |

### What needs this system

Nothing in play depends on it: it is the presentation layer. The sources above depend on it for their **presentation acceptance criteria** (Chill AC-30, Hunger AC-30 and AC-31, Reel-in Needle AC-25, Fish Database AC-30, Day, Night & Sleep AC-23 and its banner criteria, Settings & Input AC-40), which wait on this system.

### Not dependencies

Shade Sweet Spots (its answer reaches this system only through Bite Timing's `line_in_shade`), Gear & Item Database (through the sources' published values and food icons), Deliveries & Drop Box (its lamp is in the world; a HUD "waiting" signal is its Open Question 4), Scene Flow & Loading (Approved 2026-11-24: it starts and ends the Cutscene / Loading context, which this system reads through Settings & Input, and its covers draw above the HUD; added 2026-11-23, not re-reviewed. Its two failure messages, "Couldn't load [area]. Your save is untouched." for a failed Travel and "Couldn't reach the main menu. Your game is saved.", reach the message line as any system's do (rule 9); their priority is not set yet, an owed UX detail (Scene Flow & Loading rule 14 and UI Requirements; added 2026-11-24, consistency check, not re-reviewed), Main Menu & Intro.

### Edits owed to Approved GDDs (bidirectional check)

**Items 1 to 7 were made 2026-11-23** (owner request), after those GDDs' approvals; they have not been re-reviewed. **Items 8 to 10 were made 2026-11-23** (fourth design review, owner request: Interaction, Player Controller and Save/Load; not re-reviewed); the second design review raised them and the third found them still open. The list is kept as the record:

1. **Every source's HUD row** (Chill Meter, Hunger, Casting & Tangle, Bite Timing, Reel-in Needle, Economy, Fish Database, Settings & Input, Day, Night & Sleep, Fishing Log, Inventory, Strains, Retro Rendering, Shade Sweet Spots, Deliveries & Drop Box) loses "not designed" and reads "HUD & Catch Banner (Designed 2026-11-23)".
2. **Day, Night & Sleep.** Open Question 7 answered (no HUD clock); Open Question 11 answered (the latest missed warning shows once on getting up); Open Question 12's first half answered (the midnight-grace line and the banner held to the wake).
3. **Fishing Log & Unc.** Open Question 7 answered: NEW and PB (and TROPHY) tags on the banner; milestones are one-line banners at the MVP.
4. **Interaction (E).** Open Question 5 answered: Interaction owns and draws the prompt; this system reserves its slot and owns the layout.
5. **Inventory & Storage.** Open Question 11 answered: the head-home cue fires when the stringer fills on the water and at "Getting late" with anything on it (Formula 2).
6. **Fish Database & Spawn Tables.** Its weight-unit Open Question answered for display: pounds, whole ounces under a pound, and "< 1 oz" below an ounce (Formula 1); a per-species unit stays open (Open Question 6).
7. **Systems index.** Row 26 Designed; its dependencies add Inventory & Storage, Fishing Log & Unc, Strains & Unlock Chain, Player Controller and Retro Rendering (soft); the D-15, D-19 and S2 constraints are answered.
8. **Interaction (E).** Its prompt sits at `prompt_y_frac` 0.62 (range 0.55 to 0.75), so this system reserves that band rather than a bottom-centre slot: reword its Open Question 5 answer, and answer its aiming-mark sentence (l.336): no mark at the MVP.
9. **Player Controller.** Answer its l.443 ("any aiming mark or capsize banner belongs to HUD & Catch Banner"): no aiming mark at the MVP, and `capsized` raises a priority 3 message line, not a banner.
10. **Save/Load.** Its saving indicator sits in this system's reserved bottom-right corner: add this system to its Dependencies as a layout-only row.
11. **Day, Night & Sleep** (sixth design review 2026-11-23; **not yet made**). Name the signal for the two warnings (for example `warning_raised(which)`, `which` being `getting_late` or `last_call`) in its interface table, since rule 13 and Formula 2 depend on it; and note beside Open Question 12 that the HUD gives a tangled player and, in co-op, a player without a catch their own midnight line (rule 15). Multiplayer must publish each player's `catch_in_progress` when it is written.
12. **Bite Timing and Casting & Tangle** (seventh design review 2026-11-23; **not yet made**). Both name `catch_in_progress(player)` only as an output to Day, Night & Sleep (Bite Timing Interactions and Dependencies; Casting Interactions and Dependencies). Add it to each one's HUD & Catch Banner row, since this system reads it for the midnight lines (rule 15).

Flip Phone & FishMail and Multiplayer must list this system, with the interfaces above, when they are written. Audio does (Designed 2026-11-24).

## Visual/Audio Requirements

*`art-director` lens applied from the art bible, sections 1 to 4 (UI shape grammar, semantic colours, UI palette, Vibrance rule, colourblind backups). Section 7, the HUD direction, is not written yet, so every choice below is provisional until it is. `audio-director` and `sound-designer` not consulted: Lean mode; the audio column is a brief.*

| Event | Visual | Audio |
|---|---|---|
| Catch banner | A Broadcast Navy lower-third with a slashed end slides in from the left over `banner_in_s`, the rarity stripe along its top edge, the brief rainbow flash before it (art bible, "The catch") | The catch jingle (Reel-in Needle's table); from the Vertical Slice, the voiced quip |
| NEW / PB / TROPHY tags | Small slanted chips on the strip, Label Cream on Plate; TROPHY with a cup icon | A short sting on NEW (Fishing Log's log jingle) |
| Unlock and milestone banners | The same strip with no rarity stripe and no quip | A softer sting |
| Warning banners | Top centre on a Plate; "Last call" with a heavier outline and a second pulse | The flip-phone chime (Day, Night & Sleep) |
| Message line | Label Cream on Plate, fading in over `fade_s`; refusals never in Warning red (Pillar 2: red means blocked, and only Maxed is blocked) | The source's sound (each source's table) |
| Cash and stringer | Fade in, hold, fade out; the cash counts to its new value over `fade_s` | None (Economy's register sounds are on the screens) |
| Head-home cue, midnight-grace line | As the message line | The flip-phone chime, softer than a warning |

- **The HUD's shapes stand apart from the world**: pill bars with tick segments on Plate `#14171A`, thick outlines, glossy and chunky; the banner's slash is the only diagonal in the UI, so it reads as an event (art bible, UI shape grammar).
- **The HUD looks the same at every Chill level** and never takes fog, tint, dither, vibrance, blur or Brightness (rule 2).
- **Strokes are at least 2 screen pixels** at the 1280 × 720 reference and UI scale 80%, so the CRT filter keeps them readable (Retro Rendering AC-25).

## Game Feel

**Targets**, judged in play, not tests:

- **Glanceable.** A player paddling should read the two meters with a glance and never hunt for them; nothing else asks for attention until it changes.
- **The fight owns the centre.** From FISH ON to the landing, FISH ON and the gauge are the brightest things on screen and nothing else moves near them (art bible, "The fight").
- **The catch is a small win played as big-time television.** The banner arrives fast, says the name and the weight before anything else, and is gone before the next cast matters.
- **Nothing scolds.** Every refusal is one short line in the game's voice, never red unless something is truly blocked (Pillar 2).
- **No lag between the world and the HUD.** A published change is drawn in the same frame; the needle's stop is on screen inside Settings & Input's 3-frame input budget (its Game Feel), of which the HUD's draw is part.

**Playtest questions** (owner, at the first Godot playtest):

1. Is 4 s right for the catch banner on a busy pond, or does it outstay its welcome by the tenth Pumpkinseed?
2. Do players notice the shade hint, or does it become noise?
3. Does "Head home" land as a friendly nudge or as nagging?
4. Is the midnight-grace line clear enough that the player understands the day ends with this fish?

## UI Requirements

This system is the HUD. Its **layout map** places every element in one fixed zone of the world's rectangle; the UX spec sets the pixel positions inside the zones.

| Zone | Element(s) | Shown |
|---|---|---|
| Top left | Chill Meter, the chosen kind under it, the bonus icon at the bar's end; the Hunger / Munchies bar and snack counter beneath; the Drunk pips (Vertical Slice) | The meters always (rule 6); the chosen kind as rule 7 says |
| Top right | Cash; the stringer count under it | On change (rule 7) |
| Top centre | Warning banners, the blackout card; the bed lines beneath | On the event (rule 13) |
| Centre, upper | "FISH ON" / "TANGLED!" headline; the hook-set bar and prompt under it | Biting, Fighting, Tangled |
| Centre, lower (below the prompt band) | The cast-power bar or the tangle bar (one place, never both); the gauge, pulls bar and spare misses; the stop result | Charging, Tangled; Fighting (rule 8) |
| Bottom centre | The message line, below the fishing cues | On a message (rules 9, 10) |
| Lower band, left | Catch, unlock and milestone banners, at most `banner_max_width_frac` of the width (rule 11) | On the event (rules 11, 12) |
| Centre, prompt band | **Reserved: Interaction's prompt**, centred at 0.55 to 0.75 of the window height (its `prompt_y_frac` range), just below the view centre; no HUD element enters the band | Interaction decides |
| Bottom right | **Reserved: Save/Load's saving indicator** | Save/Load decides |

- **Vertical extents** (owner decision 2026-11-23, fourth design review; the rectangles inside them are the UX spec's): the prompt band, 0.55 to 0.75 of the window height, holds only Interaction's prompt. The centre-lower, bottom-centre and lower-band zones all lie below it, from **0.78 to 1.0** (a 0.03 margin under the band), so the banner, the fishing cues and the message line share that space and never enter the band. The "lower band" is the zone's name for the strip a TV lower-third occupies; it is not the bottom third of the window.
- **No two zones overlap** at UI scale 150% on 1280 × 720 and 1280 × 800 (Settings & Input gives this check to this system), and none sits over a 21:9 or 32:9 bar (Retro Rendering). Where a long translation would overflow its zone, it wraps inside the zone, then falls back to a short form (rule 11 and Edge Cases); it never spills into another zone.
- **No element takes focus or consumes input** (rule 3).
- **All text from string tables**, at the UI scale and minimum text size; the quip at the Subtitle size (rule 17).

> **📌 UX Flag — HUD & Catch Banner**: This system has UI requirements. In Pre-Production, run `/ux-design` for the HUD (`design/ux/hud.md`) before writing epics; it should also fill art bible Section 7 (the HUD direction). Stories that reference the HUD should cite `design/ux/hud.md`, not this GDD.

## Cross-References

| Source | Section | What this doc takes from it | Where used |
|---|---|---|---|
| Game brief (`design/game-brief.md`) | Look and feel; the first-catch beat | "TV broadcast" catch banners with cheesy voiced lines; "FISH ON"; a first Pumpkinseed with a broadcast banner | Overview; rules 11, 17 |
| Game concept (`design/gdd/game-concept.md`) | MVP scope item 7; audio needs | The HUD and catch banner in the retro look; voiced banner lines | Overview; rule 11 |
| Art bible (`design/art/art-bible.md`) | 2 Mood; 3 UI shape grammar; 4 semantic colours, UI palette, Vibrance rule, colourblind backups | The sober anchor, pill bars on Plates, the lower-third with a slash, every colour, the backups | Rules 2, 11, 16; Visual/Audio |
| Chill Meter & Smoking | UI Requirements; rules 3, 4, 10, 11 | The meter, YAK LOCKED, chosen kind, refusal and hint lines | Rules 6, 9 |
| Hunger, Munchies & Drunk | UI Requirements; rules 9, 13 | The bar, snack counter, toasts, the blackout card; "the HUD reads the state" on load | Rules 5, 6, 9; Edge Cases |
| Casting & Tangle | UI Requirements | Cast-power and tangle bars, prompts, the refused line | Rules 8, 9 |
| Bite Timing | UI Requirements; rules 4, 6, 10 | Shade hint, FISH ON, hook-set bar, miss line | Rules 8, 9; Formula 3 |
| Reel-in Needle | UI Requirements; rules 5, 8, 9; Formula 2 | The gauge, stop results, the escape line, `fish_landed`, `pulls_needed` 2 to 10 at the starts | Rules 8, 11; Formula 3 |
| Fish Database & Spawn Tables | Catch result; rule 7; weight in pounds | Name, short name, rarity, weight, trophy; junk and Lost Legend | Rule 11; Formula 1 |
| Fishing Log & Unc | Rule 3; events; Open Question 7 | NEW, PB, TROPHY; milestones as banners at the MVP; junk is not logged | Rules 11, 12 |
| Inventory & Storage | Rule 3; Open Question 11; cross-GDD D-15 | `catch_kept` / `catch_let_go` order; the head-home cue | Rules 7, 11, 14; Formula 2 |
| Strains & Unlock Chain | Its event and UI Requirements | "New at The Guy: [name]" | Rule 12 |
| Economy | Rules 1, 2 | `cash_changed`, cents, `cash_max` | Rule 7; Edge Cases |
| Day, Night & Sleep | Rules 4, 6, 7; Open Questions 7, 11, 12; AC-23 | Warnings, the Midnight Grace, bed lines, no HUD clock | Rules 13 to 15 |
| Settings & Input | Formula 5; Accessibility tab; AC-40 | UI scale, minimum text size, Subtitles, glyphs, the 150% overlap check | Rules 3, 4, 17; UI Requirements |
| Retro Rendering | Rule 1 step 4; Edge Cases; AC-25 | The UI layer, the world rectangle, the 2-pixel stroke | Rules 2, 4, 17 |
| Interaction (E) | Rule 9; Open Question 5 | The prompt is Interaction's; the band is reserved here | UI Requirements |
| Cross-GDD review (`design/gdd/gdd-cross-review-2026-11-17.md`) | D-15, D-19, S2 | Head-home cue, bed lines, the midnight-grace catch never sold | Rules 13 to 15 |
| Engine reference (`docs/engine-reference/godot/modules/ui.md`) | 4.5, 4.6, 4.7 changes | Separate mouse and keyboard focus; AccessKit; `accessibility_live` | Rules 3, 18 |

## Acceptance Criteria

The `qa-lead` lens was applied (lean mode runs it for this section): every core rule and formula has a criterion, each edge case that could ship broken has one, and cross-system criteria use fakes for the publishing systems. **Logic** criteria are automated in `tests/unit/hud/` against the HUD's presentation logic (queues, timers, formatting) with no scene; **Integration** criteria run the HUD scene with fake sources in `tests/integration/hud/`; **UI** criteria need retained screenshots in `production/qa/evidence/`. Times are in seconds at 60 fps and allow ±1 frame.

- **AC-1** (Integration, rule 1) — **GIVEN** the HUD with fakes for every source that record each call made into them, **WHEN** a scripted 60 s session raises every event in the Interactions table at least once, **THEN** no fake records a call from the HUD and every fake's state is unchanged.
- **AC-2** (UI, rule 2) — **GIVEN** the home pond with the Chill Meter, Hunger bar, gauge and a catch banner on screen, **WHEN** the UI layer is captured alone at Sober, Brightness 1.0, noon, and again at YAK LOCKED, Brightness 1.2, 20:00, with the world's effects on in both, **THEN** the two UI-layer captures are pixel-identical (difference 0). The fake sources feed the HUD the same values in both runs, so only the world's rendering differs. The animated parts (FISH ON's shake, the full-bar pulse, a banner's slide) run on a fixed fake clock and both captures are taken on the same frame. Screenshots retained.
- **AC-3** (Integration, rule 3) — **GIVEN** the gauge, the Chill Meter and a banner on screen, **WHEN** the mouse clicks on each of them and then `fish` is pressed, **THEN** neither the mouse focus owner nor the keyboard / gamepad focus owner is a HUD Control after any click, and Reel-in Needle's fake receives the `fish` press.
- **AC-4** (Integration, rule 4, UI Requirements) — **GIVEN** every element filled with its longest string-table entry in every shipped language, **WHEN** the HUD is laid out at UI scale 150% at 1280 × 720 and at 1280 × 800, and at 100% at 2560 × 1080 (21:9) and 3840 × 1080 (32:9), **THEN** no two zones' rectangles intersect, the lower-band zone is no wider than `banner_max_width_frac` of the world rectangle and lies left of the centre-lower and bottom-centre zones, the centre-lower, bottom-centre and lower-band zones all lie between 0.78 and 1.0 of the window height, the prompt band (0.55 to 0.75) and the saving-indicator corner are clear, and every element lies inside the world's rectangle. *Waits on the UX spec for the zone rectangles; until then the vertical extents above are the check.*
- **AC-5** (Integration, rule 5) — **GIVEN** a banner showing, one queued, and a message showing, **WHEN** the input context becomes Loading, **THEN** the HUD is hidden and both queues are empty; **WHEN** the context returns to Gameplay, **THEN** nothing is shown but the meters. **GIVEN** a save with Munchies Maxed and cash 500 cents, **WHEN** it loads, **THEN** the bar shows MAXED with the lock and hatching and no message, banner or warning is raised. **GIVEN** solo play with a banner 1.0 s into its hold and a message showing, **WHEN** Settings opens and closes 10 s later, **THEN** the HUD stayed drawn, neither queue was cleared and both resume where they stopped. **GIVEN** the same state in co-op, **WHEN** Settings opens and closes 10 s later, **THEN** the HUD stayed drawn, nothing was cleared, and both timers ran on meanwhile (the banner's hold ended and the next queued banner, if any, showed).
- **AC-6** (UI, rule 6) — **GIVEN** the pond, **WHEN** screenshots are taken in the line states Idle, Waiting, Biting, Fighting and Tangled, **THEN** the Chill Meter and the Hunger bar with the snack counter are in the same place in all five. Screenshots retained.
- **AC-7** (Logic, rule 7) — **GIVEN** `info_hold_s` 3 and `fade_s` 0.4, **WHEN** `cash_changed` arrives at t = 0 and again at t = 2, **THEN** the cash is visible from t = 0 and fully faded at t = 5.4 (the second change restarts the hold only: 2 + 3 + 0.4); **WHEN** a `cash_changed` with delta 0 arrives, **THEN** nothing is shown. **GIVEN** a full stringer and the Kayak state, **THEN** the stringer count stays shown until the stringer is not full or the state is not Kayak, then fades after `info_hold_s`. **GIVEN** the first run above, **WHEN** a further `cash_changed` arrives at t = 5.1 (during the fade-out), **THEN** the cash is at full opacity again at t = 5.1 and fully faded at t = 8.5. **GIVEN** a single `cash_changed` at t = 0, **THEN** the cash is fully faded at t = 3.4 (the hold is counted from the change). *Last sentence added by the third design review 2026-11-23.*
- **AC-8** (Integration, rule 8) — **GIVEN** fakes driving the line through Charging, Tangled, Waiting, Biting, Fighting and Idle, **THEN** in each state exactly the elements of rule 8's table for that state are shown, and the glyph in each prompt is the active device's binding for `fish`. **WHEN** Waiting is entered once with `line_in_shade(player, true)` and once with `line_in_shade(player, false)`, **THEN** the message line shows "Line in the SHADE: quick bites" the first time and "Line on OPEN WATER: slower bites" the second, each once. *Last sentence added by the fifth design review 2026-11-23.* **GIVEN** fakes in which Casting & Tangle's line state is Busy while Bite Timing is Biting and then Hooked (the Needle Fighting, then Settling), **THEN** FISH ON, the hook-set bar (Biting only) and the gauge show as rule 8's Biting and Fighting rows say, and nothing from Casting shows. **GIVEN** Casting in Flying and in Recovering (after a reel-in and after a tangle frees), **THEN** none of the rule 8 cues is shown: the cast-power bar is gone from the frame of the throw, and "TANGLED!" and the tangle bar from the frame the line frees. *These two cases added by the seventh design review 2026-11-23.*
- **AC-9** (Logic, rules 9 and 10) — **GIVEN** `message_queue_max` 2 and a hint showing, **WHEN** a refusal arrives, **THEN** the refusal shows at once and the hint is not queued. **GIVEN** a refusal showing, **WHEN** two results and then a hint arrive, **THEN** the queue holds the two results and the hint is dropped. **WHEN** the showing refusal arrives again at 2.0 s into its hold, **THEN** its hold restarts and the queue is unchanged. **GIVEN** a priority 1 message showing and two priority 1 messages queued, **WHEN** a priority 3 message arrives, **THEN** it is dropped; **WHEN** a third priority 1 arrives, **THEN** the oldest queued priority 1 is dropped and the new one queued. **GIVEN** a refusal showing and `smoke_refused(no_item)` waiting in the queue, **WHEN** `smoke_refused(no_item)` arrives twice more, **THEN** the queue still holds one copy and the line shows once. **WHEN** `cast_refused` and `smoke_refused(munchies)` arrive in one frame, **THEN** "Munchies maxed. Eat first." shows once.
- **AC-10** (Integration, rule 11, Fish Database, Fishing Log, Inventory) — **GIVEN** fakes, **WHEN** a first Yellow Perch of 0.66 lb (not a trophy) is landed with `entry_logged` and `catch_kept` at 1/5, **THEN** one banner shows "Yellow Perch", COMMON with 1 pip and the Common stripe, "11 oz", the NEW tag, a quip, and "On the stringer 1/5", for 4.6 s from the start of its slide-in. **WHEN** a Rare is landed onto a full stringer holding a Pumpkinseed as its lowest (`catch_let_go(bumped)` then `catch_kept`), **THEN** the stringer line reads "Let the Pumpkinseed go: kept your Rare". **WHEN** a catch lands on a full stringer and is let go (`catch_let_go(stringer_full)`), **THEN** the stringer line reads "Stringer full: let it go". **WHEN** an old boot is landed onto a stringer at 2/5, **THEN** the banner shows JUNK with the grey stripe, no pips, no weight and no tags, and the stringer line "On the stringer 3/5" (junk takes a slot, Inventory & Storage rule 4).
- **AC-11** (Logic, rule 12, Formula 4) — **GIVEN** defaults, **WHEN** `rarity_completed`, then `strain_unlocked`, then the landing's own catch events arrive in one frame, **THEN** the banners show catch first, then the milestone, then the unlock, starting at 0, 4.6 and 7.7 s, and the last ends at 10.8 s. **GIVEN** three catch banners waiting and one showing, **WHEN** a fourth catch arrives, **THEN** it is queued and holds `minor_banner_hold_s`; **WHEN** a milestone arrives with the queue full of a milestone and two catches, **THEN** the arriving milestone (the newest) is dropped and the queue is unchanged. **WHEN** an unlock banner arrives with the queue full of a milestone and two catches, **THEN** the milestone is dropped and the unlock queued.
- **AC-12** (Integration, rule 13, Day, Night & Sleep) — **GIVEN** co-op with Sam in bed through both warnings, **WHEN** Sam gets up at 23:10, **THEN** Sam's HUD shows "Last call" once for `warning_hold_s` and never "Getting late". **GIVEN** Sam in bed and Alex and Jo up, **THEN** Sam sees "Waiting for Alex, Jo" and Alex sees "Sam's in bed", and both lines change in the frame `players_in_bed` changes (Day, Night & Sleep AC-23).
- **AC-13** (Logic, rule 14, Formula 2) — **GIVEN** a cap-5 stringer, **WHEN** it fills in the Kayak state at 15:10, **THEN** "Head home: 5/5 on the stringer" is raised once; **WHEN** it is emptied and filled again that day, **THEN** it is not raised again; **WHEN** "Getting late" fires with 2 on the stringer, **THEN** the cue is raised once more; **WHEN** "Getting late" fires with 0, **THEN** it is not raised; **WHEN** it fires with 2 on the stringer and the player in bed or on foot, **THEN** it is not raised. After `day_started` both can fire again. **GIVEN** a stringer carried into the day full (5/5, spoiled) and the Kayak state, **WHEN** a better fish is landed (`catch_let_go(bumped)` then `catch_kept`, 5/5), **THEN** no cue is raised and `fired_full_today` stays clear; **WHEN** the player then sells one (4/5) and lands another (5/5), **THEN** the cue is raised once. *Added by the seventh design review 2026-11-23.* **GIVEN** a save with a full stringer and the player in the Kayak state, **WHEN** it loads, or the player boards the kayak, **THEN** no cue is raised.
- **AC-14** (Integration, rule 15, Day, Night & Sleep, cross-GDD S2) — **GIVEN** a fight in progress at 24:00, **THEN** "Midnight. Land it and you're out." shows and is still showing 10 s later while the fight goes on (it does not time out at `message_hold_s`), and is gone when the catch ends; **WHEN** the fish (a first catch) is landed with `catch_kept` onto a stringer with room and the overnight runs, **THEN** no catch banner is shown before the overnight, and the first thing shown after the wake is its banner with the NEW tag and the quip "Didn't keep till morning.". **GIVEN** the landing is the last Common of a pond (it completes a rarity and unlocks a strain), **THEN** after the wake the banners show in order: the catch, "All Commons logged", "New at The Guy: [name]". **GIVEN** co-op with another player's catch holding the grace and a banner 2.0 s into its hold when the overnight starts, **THEN** it restarts from its slide-in after the wake. **GIVEN** co-op where another player's catch keeps the overnight waiting, **WHEN** a fish is landed in the grace, **THEN** its banner shows live with the quip "Didn't keep till morning.". **GIVEN** an old boot landed in the grace, **THEN** its banner carries a junk quip, not "Didn't keep till morning.", and its stringer line. **GIVEN** a fish landed in the grace onto a full stringer and let go (`catch_let_go(stringer_full)`), **THEN** its banner carries a quip from its rarity's set, not "Didn't keep till morning.", and "Stringer full: let it go". *Last case added by the fifth design review 2026-11-23.* **GIVEN** the local player's line Tangled at 24:00 (a fake Casting & Tangle raising `catch_in_progress`; no fish), **THEN** "Midnight. Get free and you're out." shows (not the fish line), is still showing 10 s later while the tangle goes on, is gone when the line frees, and no catch banner follows. **GIVEN** co-op where only another player's flag is up, **THEN** the local player sees "Midnight. Waiting on [name]." until that flag clears; **WHEN** the local player's line then tangles, **THEN** the line is replaced in place by their own tangle line (the queue is unchanged). **GIVEN** solo, **THEN** the waiting line is never raised. *These three cases added by the sixth design review 2026-11-23.* **GIVEN** co-op where the local player's own-fish midnight line waits in the queue behind "Head home" and another player's flag is up, **WHEN** the local fish is landed before it shows, **THEN** the queued line is replaced in place by "Midnight. Waiting on [name]." and "Land it and you're out." is never shown; **GIVEN** the same with no other flag, **THEN** the queued line is dropped. **GIVEN** a fake raising a fish landing and the Loading context in the same frame, in either order of delivery, **THEN** the catch banner and any unlock or milestone banner it caused are queued, kept through the hide, and shown first after the wake. *These two cases added by the seventh design review 2026-11-23.*
- **AC-15** (UI, rules 16 and 17) — **GIVEN** retained screenshots of the Chill Meter in each state and YAK LOCKED, the Hunger bar in Hunger, Munchies and Maxed, a banner of each rarity, junk, and the gauge with both zones, **WHEN** each is converted to greyscale, **THEN** every state is still named by its word, icon, pips, hatching or width. **GIVEN** Subtitle size Large, **THEN** the banner's quip is drawn at the Large size (Settings & Input AC-40).
- **AC-16** (Logic, Formula 1) — **GIVEN** weights 0.01, 0.07, 0.5, 0.66, 0.97, 1.0, 2.44 and 15.0 lb, **THEN** the text is "< 1 oz", "1 oz", "8 oz", "11 oz", "1.0 lb", "1.0 lb", "2.4 lb" and "15.0 lb".
- **AC-17** (Logic, Formula 3) — **GIVEN** `fish_on_chevrons` 5, **THEN** pulls 0 of 2 gives t 0, red `#D8342B` and no chevron lit; 3 of 5 gives t 0.6 and 3 lit; 2 of 2 gives t 1, green `#8CF25A` and 5 lit. **GIVEN** a 1.5 s window, **THEN** the hook-set bar is 1.0 full at 1.5 s left, 0.667 at 1.0 s and 0 at 0. **GIVEN** `needle_stop` publishing the deciding stop, **THEN** `pulls` 7 of 5 (a landing after a blue stop) lights 5 of 5 chevrons with t 1, and `pulls` −1 (an escape) lights 0 with t 0. *Last sentence added by the sixth design review 2026-11-23.*
- **AC-18** (Logic, Formulas, load check) — **GIVEN** a config with `banner_hold_s` 1.9 or 8.1, `message_queue_max` 5, `fish_on_chevrons` 2, `banner_max_width_frac` 0.5, `fade_s` 0, or `info_hold_s` 1 with `fade_s` 1 (a hold not above its fade), **WHEN** it loads, **THEN** each is refused, naming the value; the defaults load. *`info_hold_s` above `fade_s` added by the seventh design review 2026-11-23.*
- **AC-19** (Integration, Edge Cases) — **GIVEN** the "PRESS [glyph]" cast prompt showing with a keyboard, **WHEN** a gamepad button is pressed, **THEN** the glyph is the gamepad's in that frame and the prompt does not restart. **GIVEN** the solo game paused 1.0 s into a banner's hold, **WHEN** it resumes 10 s later, **THEN** the banner has 3.0 s of hold left.
- **AC-20** (Check, performance) — **GIVEN** a Steam Deck build with the meters, FISH ON, the gauge, a message and a banner all active, **WHEN** 600 frames are profiled, **THEN** the HUD's update and draw take no more than 0.5 ms of CPU a frame on average. The 0.5 ms is a starting value to tune; the project has no frame budget split yet.
- **AC-21** (UI, UI Requirements) — **GIVEN** the MVP scenes, **THEN** retained screenshots show every zone in use: the two meters; cash and stringer; a warning with a bed line; FISH ON with the hook-set bar; the gauge with a stop result; the cast-power bar; TANGLED! with its bar; a message; a catch banner with NEW and TROPHY tags and one with a PB tag; an unlock banner; the prompt band clear with Interaction's prompt in it. *Waits on the UX spec for the HUD.*

- **AC-22** (Logic, rule 11) — **GIVEN** a string table with 2 quips for a rarity, **WHEN** 20 catches of that rarity are bannered, **THEN** no two consecutive banners carry the same quip id; **GIVEN** a set with 1 quip, **THEN** it repeats and nothing loops or fails. *Added by the design review 2026-11-23.*
- **AC-23** (Integration, rule 11, Edge Cases) — **GIVEN** a name wider than the strip at UI scale 150%, **THEN** the short name is shown, then an ellipsis at the strip's end if that does not fit either, and the rarity word, pips and weight are never cut; **GIVEN** NEW, PB and TROPHY raised together by a fake (a layout stress; real play raises at most two) with a long name, **THEN** the tags wrap to a second row inside the strip and none is dropped. *Added by the design review 2026-11-23.*

- **AC-24** (Logic, rule 9) — **GIVEN** a fake Player Controller, **WHEN** `capsized` is raised, **THEN** the capsize line shows as a priority 3 message for `message_hold_s`, never in Warning red; **GIVEN** a priority 2 refusal showing, **THEN** the capsize line waits in the queue behind it. *Added by the second design review 2026-11-23.*

- **AC-25** (UI, rule 4) — **GIVEN** the pond, **WHEN** screenshots are taken in the line states Idle, Waiting, Biting, Fighting and Tangled at 1280 × 720 and UI scale 100%, **THEN** no HUD pixel lies within 16 px of the window's centre point in any of them (no aiming mark), and the prompt band (0.55 to 0.75 of the window height) holds no HUD element other than Interaction's prompt. Screenshots retained. *Waits on the UX spec for positions. The 16 px is a starting value. Added by the fourth design review 2026-11-23.*

**Gaps found by the `qa-lead` lens:** rule 18 (screen-reader announcements) has no criterion until AccessKit live regions are verified on Godot 4.7 (Open Questions); the voiced quip (Vertical Slice) has none until Audio exists; whether 4 s feels right, whether the shade hint is noticed and whether "Head home" nags are playtest questions (Game Feel), not criteria; AC-20's 0.5 ms is a stated starting value with no project budget behind it.

## Open Questions

| # | Question | Owner | Resolve by |
|---|---|---|---|
| 1 | **Screen-reader announcements** (rule 18). Do Godot 4.7's AccessKit live regions (`accessibility_live`) announce the banner, warnings and priority 1 and 2 messages politely on Windows, macOS, Linux and the Steam Deck, without stealing focus? If not, which are announced and how? | `ui-programmer` with the accessibility specialist | Before the HUD is implemented |
| 2 | **Pixel layout and art bible Section 7.** The zones are fixed here; the pixel positions, the typeface, its sizes and the UI animation feel are the UX spec's and the art bible's. The warning banner and the meters compete for the top row at UI scale 150% on 1280 × 720, and the fishing cues, the message line and the lower-band banner compete for the space below the prompt band (0.78 to 1.0 of the window height, UI Requirements) at the same scale: AC-4 is the check. The banner's width cap (`banner_max_width_frac` 0.40, rule 11) is a starting value: the first thing the UX spec settles is whether the gauge, the cast-power bar and the message line fit in the remaining 60% of the width at 150%. **Height budget** (sixth design review): the 0.78 to 1.0 band is about 158 px tall at 1280 × 720, which is about 105 authored px at UI scale 150%, and the centre-lower zone stacks the gauge, the pulls bar, the spare misses, the stop result and the "STOP THE NEEDLE" prompt with the message line beneath. The UX spec's first output is an authored-pixel height for each of them; if the stack does not fit, the band's upper edge or the cues' split between the centre-upper and centre-lower zones comes back to this GDD, and no cue overlaps another or enters the prompt band. | `/ux-design` (`design/ux/hud.md`); art director | Pre-Production, before epics |
| 3 | **Quip writing.** How many quips per rarity (and for junk, a Lost Legend, the grace catch) keep "never the same line twice in a row" fresh over a long session? Proposed: at least 8 per rarity at the MVP. | Writer; owner | Before the MVP content pass |
| 4 | **A Munchies forewarning.** Hunger's Open Question asks whether the flip needs a warning before it; this doc shows only the flip toast and the colour change. Would a one-time hint when Hunger reaches a low value help, or nag? | Owner, with Hunger, Munchies & Drunk | First Godot playtest |
| 5 | **Other players' highs in co-op.** Chill Meter's Open Question asks what a friend sees of another player's YAK LOCKED (a nameplate state, text over the head). The HUD draws only the local player now. | Multiplayer; HUD & Catch Banner | Alpha |
| 6 | **Per-species display units.** Formula 1 shows pounds and ounces; a species that reads better in inches (or a metric setting) would be a data field and a Settings option. | Owner; Fish Database | Before the Mid Atlantic content |
| 7 | **A "waiting at the box" signal outside the shack** (Deliveries & Drop Box Open Question 4). A HUD mark for "something is waiting" was not added at the MVP. | Owner; Flip Phone & FishMail | Vertical Slice |
| 8 | **An aiming mark at the view centre.** None at the MVP (rule 4, owner decision 2026-11-23). Does a first Godot playtest show players missing one while casting? | Owner; `ui-programmer` | First Godot playtest |
