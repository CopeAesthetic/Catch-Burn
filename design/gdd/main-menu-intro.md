# Main Menu & Intro

> **Status**: Approved 2026-11-24 — fifth design review (lean): APPROVED, 0 blocking and 5 recommended (the first four each NEEDS REVISION with 1 blocking, all revised the same day: first 1 blocking and 8 recommended; second 1 and 7; third 1 and 6; fourth 1 and 8). Recommended items not yet applied: Formula ranges stated at default knobs, AC-36's first-launch capture, the intro skip with a mouse alone, AC-16's Delete dialog wording and highlight, and owed edits 9 to 12 (log: `design/gdd/reviews/main-menu-intro-review-log.md`)
> **Author**: owner + Claude Code (`/design-system`, lean, guided)
> **Last Updated**: 2026-11-24
> **Last Verified**: 2026-11-24
> **Implements Pillar**: Pillar 2 (Chill First, Never Punishing); Pillar 4 (Budget Charm); Pillar 5 (Better With Friends, Whole Alone)
> **Creative Director Review (CD-GDD-ALIGN)**: skipped — Lean mode

## Summary

Main Menu & Intro is the title screen at dusk the game opens on, and the placeholder intro that starts every new game. From it the player starts a New Sesh in one of three slots, Repacks a saved game, reads Help or Credits, opens Settings or quits, and it asks Scene Flow & Loading for the Start and Repack moves and plays the intro as Start's skippable cover. It exists so the game can start, resume or replace a save without ever losing one by accident.

> **Quick reference** — Layer: `Presentation` · Priority: `Vertical Slice` · Key deps: `Save/Load (Repack), Settings & Input, Scene Flow & Loading, Day, Night & Sleep` (soft: Retro Rendering)

## Overview

*`game-designer`, `ux-designer`, `ui-programmer` and `art-director` not consulted for this section — Lean mode. Review manually before production.*

Main Menu & Intro is the game's front door. It owns the title screen the game opens on, the screens behind its items (the slot lists for New Sesh and Repack, Help, Credits) and the placeholder intro that plays at the start of every new game. It owns what the player sees and chooses before play begins, not the save, the transition or the settings. Save/Load owns the slots and what each one shows. Scene Flow & Loading owns the covers and the load. Settings & Input owns the Settings screen behind the lower-right icon. Retro Rendering lights the menu's backdrop at the Dusk hour this GDD pins.

The player meets it at every launch: a still pond at dusk, the title, and one choice already highlighted, which is Repack if a game is saved and New Sesh if not. **New Sesh** picks a slot (on a first launch, with every slot empty, it goes straight to slot 1), asking "Replace Day N at [area]?" if the slot is used, then asks Scene Flow for the Start transition. During Start this system plays the intro: a few still cards with captions, the backstory, then each core mechanic in a sentence. The intro can be skipped by holding `interact` (owner decision 2026-11-24). **Repack** picks a used slot and asks for the Repack transition, and the intro never plays. **Help** shows the Weather Report's controls and tips. **Credits** and **Quit** finish the list. **Join a friend** is written provisionally and stays hidden until co-op exists at Alpha (owner decision 2026-11-24).

Without this system the game could not start, choose or resume a save. It serves **Pillar 2 (Chill First, Never Punishing)**: no save is replaced or deleted without a confirmation, a failed load comes back here with "Your save is untouched", and the intro can be skipped. It serves **Pillar 4 (Budget Charm)** with one small backdrop scene and still cards instead of an animated cutscene. It serves **Pillar 5 (Better With Friends, Whole Alone)**: everything works solo, and joining a friend is one extra item that appears only when co-op exists.

**Decisions made for this section** (owner, 2026-11-24): the intro is skippable (answers Scene Flow & Loading Open Question 7); the intro is still cards with captions; the menu offers Quit, Help, Credits and a provisional Join a friend besides New Sesh, Repack and the settings icon; the backdrop is a small 3D diorama. Framing: both the player's side and the system's boundaries, because this is a UI system. No ADR is cited because none exists yet.

## Detailed Design

### Core Rules

*`game-designer`, `ux-designer`, `ui-programmer`, `art-director` and `technical-artist` not consulted for this section — Lean mode. Review manually before production.*

Values named here (`menu_pinned_hour`, `card_s`, `card_cut_s`) are in Formulas. Rules marked *owner decision* were chosen on 2026-11-24; the rest are proposed and open to review.

**The title screen**

1. **Boot.** `main.tscn` is the project's main scene; at the Vertical Slice the menu diorama is a scene Scene Flow loads under `AreaSlot` and the title UI is this system's `CanvasLayer` below the cover (ADR-0013 point 4). Boot is not a Scene Flow & Loading transition (that system has no Boot kind). The game opens on black while the menu scene's UI and diorama load. Until the fade up completes, the input context is Cutscene / Loading with nothing live and the cursor hidden (Settings & Input's table lets only a skippable cutscene's `interact` through, and none runs at Boot; owed edit 10 gives it a Launch row). When the menu scene is ready, the screen fades up over `cover_fade_s` (borrowed from Scene Flow & Loading), and the context becomes Main Menu (Settings & Input) on the frame the fade completes. There is no splash or "press start" screen in this system.
2. **Items, top to bottom** (owner decision): **Repack** (only when at least one slot is used; a Damaged or newer-version slot counts as used, so Repack still shows and the player can reach Delete, Save/Load UI Requirements), **New Sesh**, **Join a friend** (provisional, hidden until Multiplayer exists, rule 19), **Help**, **Credits**, **Quit**. The **settings icon** sits in the lower right. The highlight starts on Repack when it is shown, otherwise on New Sesh. On first launch the list is New Sesh, Help, Credits and Quit (owner decision; the brief's First minute was updated to match, 2026-11-24).
3. **Input** is the Main Menu context's live actions, `ui_*` and `menu` (Settings & Input States), plus the GUI's own pointer hover and click (its rule 3). Keyboard and gamepad focus and mouse hover are separate in Godot 4.6+ (`docs/engine-reference/godot/modules/ui.md`), so both paths are built and tested. `menu` and `ui_cancel` go back one level and do nothing on the title's top level (Settings & Input rule 19).
4. **The notice line** is one strip that shows on the title (under the items), on the New Sesh list and on the Repack list. It shows Scene Flow's "Couldn't load [area]. Your save is untouched." (its rule 14), Save/Load's Damaged and newer-version notices (its rule 11), Settings & Input's "Some controls were reset" (its rule 20), and this system's own Damaged-pick and "Couldn't delete that save." messages (rule 13 and Edge Cases). A notice from outside the menu posts on the first frame of the Main Menu context. One posted from a list shows on that list at once. It clears when the player accepts a choice that leaves the screen or backs out of it, and a dialog opening over a list does not clear it. If several arrive together the order, top to bottom, is Save/Load, then Scene Flow, then Settings & Input, then this system's own, two lines at most (the third is dropped, Edge Cases). **Exception:** a notice that answers the player's own action (rules 13 and 15, Edge Cases) is never dropped: it replaces this system's previous notice, or the lowest external line if two show, so an action never goes without an answer. *(Owner decision 2026-11-24, first design review; the exception, second design review.)*
5. **The backdrop is a small 3D diorama** (owner decision) built from home-pond assets: the dock's end, the kayak, spruce silhouettes over flat water. It is always North East and is lit by North East's light keys at the pinned hour `menu_pinned_hour` (Retro Rendering rule 14). The camera is still. Water, vertex wobble and dither run as in the world. The game clock does not run in the Main Menu context (Day, Night & Sleep rule 2). The diorama reads Retro Rendering's light-key weights at `menu_pinned_hour` and never `phase`: that hour is the boundary where `phase` turns Night (Day, Night & Sleep AC-4), while the Night weight `w_night` is 0 there (Retro Rendering Formula 3), so only the weights give the Sunset key.

**New Sesh**

6. **With every slot empty, New Sesh skips the slot list and starts in slot 1 at once** (owner decision 2026-11-24), so a first launch goes title, New Sesh, intro. **Otherwise New Sesh opens the slot list:** all three slots (`save_slot_count`) in fixed order 1 to 3, each empty or showing its summary (Save/Load rule 8). The highlight starts on the first empty slot, or on the slot saved longest ago if none is empty; a slot whose save time cannot be read counts as the oldest, and ties go to the lower slot number.
7. **An empty slot starts at once. A used slot asks "Replace Day N at [area]?"** (Save/Load rule 2). A Damaged slot asks "Replace this damaged save?" and a newer-version slot asks "Replace a save from a newer version?". Each dialog offers Replace and Cancel, with the highlight on Cancel. Nothing is deleted here: the old save goes only when the new game's first save is written (Save/Load rule 2). **Save/Load re-reads the slot as it is picked:** if a save has appeared in a slot the list showed as empty (a cloud sync, a file copied in), the Replace dialog shows instead of starting. With every slot empty (rule 6) the same check runs when New Sesh is accepted, and if a slot is now used the slot list opens instead.
8. **Start.** This system asks Scene Flow for `transition(Start, owner = Main Menu & Intro, target = the home level and its new-game entry)`. From the frame the request is accepted, the player cannot back out: `menu` and `ui_cancel` do nothing, and the only live action is `interact` (the skip, rule 12), and only while the intro's cards play. Only a quit request or a failed load ends Start early (Scene Flow & Loading rules 8, 9, 12 and 14).
9. **As Start's owner, this system does Hold's work in this order** (Scene Flow & Loading rules 3, 5 and 12): (a) asks Save/Load to set up a new game in memory, every registered section at its new-game values: day 1 at sunrise (Day, Night & Sleep rule 1) and the starting kit (Gear & Item Database); (b) has Player Controller `place` the player at **player slot 1's** wake point (the host or solo player, not a save slot) in the home shack, the same point the overnight's wake uses (Day, Night & Sleep rule 9; Player Controller rule 17); (c) has Save/Load write the first save into the chosen slot; (d) calls `release()`. If the first save fails, it still releases; Save/Load's "Couldn't save" notice shows after the fade up (Save/Load rule 10). If the new-game set-up or the placement fails (the home level has no new-game entry point), nothing is written: this system reports the failure instead of releasing (Scene Flow & Loading rule 14), discards the in-memory new game from (a) so that Save/Load is back in No Save Loaded, and the menu returns with "Couldn't load [area]. Your save is untouched." (rule 21).

**The intro**

10. **The intro is Start's Cover cutscene** (Scene Flow & Loading rule 4). It plays from black after Scene Flow's fade from the menu. It is an ordered list of **still cards** from a data file (owner decision), each with one picture and one caption, each held for `card_s` (Formula 1), with a cut of `card_cut_s` between cards. It ends on the last card's last frame; Scene Flow's fade begins then. **The intro data file** holds, once for the file, `card_base_s`, `read_s_per_word`, `card_min_s`, `card_max_s`, `card_cut_s` and `intro_target_s` (Formulas 1 and 2), and, for each card, a picture path, a caption key for `tr()` and `words`, the word count of the source (English) caption, **baked into the file by the content tool** (owner decision 2026-11-24, third design review; the bake and verify split, fourth design review). The **content check** is one tool run in two places, and has two parts (owner decision 2026-11-24, second design review). **Bake** (an author runs it with `--write`): it counts the words of each source (English) caption, splitting on whitespace, and writes each card's `words`; nothing in CI changes a file. **In CI** the same check runs verify-only and writes nothing: it refuses a file with a card count outside 3 to 10, a caption over `words_max`, or a stored `words` that is not a whole number of 0 or more or differs from the count; it warns when the intro is over `intro_target_s`. **At Start** only the structural part runs (the file exists, holds 3 to 10 cards, and every card has a picture path, a caption key and a `words` that is a whole number of 0 or more); a file that fails it means no intro (Edge Cases). The runtime never counts words: it reads each card's `words`. If a hand-edited file that skipped CI holds a `words` over `words_max`, Formula 1's clamp holds: the card shows for `card_max_s` and an error is logged. Translated captions keep the English timing; per-language timing is Open Question 4.
11. **Content: two parts, about 7 cards and about 40 s** (Formula 2). **Backstory** (2 to 3 cards): a guy whose dream is to be the top fisherman in the USA moves into a fishing shack on Lil' Puffin' Pond in the North East, with Unc's log to fill (game concept, Core Fantasy). **Mechanics** (one card each): cast, FISH ON and the needle; shade bites faster; smoking opens rarer fish, and the Munchies stop you; get the catch in The Drop Box before midnight. These are a reminder, not a tutorial: the game teaches by doing (game concept, Onboarding). The writer owns the words; this GDD fixes the beats and the timing.
12. **The intro is skippable** (owner decision; answers Scene Flow & Loading Open Question 7). Scene Flow's hold of `interact` for `skip_hold_s` jumps to the last card's last frame, with Scene Flow's prompt and ring (its rule 8 and UI Requirements). The prompt and ring show only while the cards play: not in the fade from the menu, not in Hold, and never when there is no intro (Edge Cases). *(Proposed: Scene Flow & Loading rule 8 says "a skippable Cover", read here as starting at the intro's first frame; owed edit 9.)* No other input is live: a press does not advance a card, and there is no pause. It plays at every New Sesh; there is no "seen once" flag (Scene Flow & Loading rule 8).

**Repack**

13. **Repack opens the slot list with the used slots only**, in slot order, each with its summary (Save/Load rules 3 and 8). The highlight starts on the most recently saved slot; a slot whose save time cannot be read counts as the oldest, and ties go to the lower slot number. A Damaged or newer-version slot is listed and marked; picking it loads nothing and posts a one-line reason on the notice line (Save/Load rule 11 and UI Requirements).
14. **Picking a loadable slot** asks Scene Flow for `transition(Repack, owner = Save/Load, target = the slot)`; Save/Load reads the slot and names the area (Scene Flow & Loading rules 3 and 4). The intro never plays (brief; Save/Load rule 3).
15. **Delete** is a button on each slot row of the Repack list, reached with `ui_right` or a click (Save/Load rule 4). It asks "Delete Day N at [area]? This can't be undone." with the highlight on Cancel. On Delete, Save/Load removes the backup first and then the save, so a failure part-way is never ambiguous: if the backup cannot be removed, nothing is removed; if the save cannot be removed after the backup went, the slot stays used and loadable with no backup. Either failure posts "Couldn't delete that save." (Edge Cases). If no used slot is left, the list closes to the title and Repack is hidden.

**The other items**

16. **Help** (owner decision) shows the same content as the phone's **Weather Report**: the current bindings for the active device (Settings & Input rule 18) and the tips list from one shared help data file. This GDD defines that file provisionally: an ordered list of tips, each a tip id and a caption key for `tr()`. The bindings are never stored in it; both screens build them from Settings & Input's action list and the active device. Flip Phone & FishMail's Weather Report reads the same file.
17. **Credits** (owner decision) is a scrollable list (`ui_up` / `ui_down`, or the mouse wheel) that includes the brief's three tribute names. Back returns to the title.
18. **Quit** (owner decision) exits the game at once, with no confirmation. Nothing is saved, because nothing is in memory (Save/Load: No Save Loaded).
19. **Join a friend** *(provisional, Alpha; owner decision)* is shown only once Multiplayer is built and a Steam user is signed in. It opens a small code-entry screen on the menu, where the player types a friend's session code, and hands off to Multiplayer's join flow (owner decision 2026-11-24, first design review; the phone's Jordan page keeps showing the host's own code only). The player's own slots are never touched (Save/Load rule 15).
20. **The settings icon** opens Settings on its Audio tab; leaving Settings returns to the title (Settings & Input rules 18 and 19).

**Coming back**

21. **Every return lands on the title.** After back to the menu (Turn & Burn), the highlight is on Repack, or on New Sesh if Repack is hidden (a co-op guest with no saves, provisional). After a failed Start or Repack, the highlight is on the item that was chosen, or on New Sesh if that item is now hidden (a failed Repack whose slot file was gone), and the message is on the notice line (Scene Flow & Loading rule 14).

### States and Transitions

| State | What shows | → Next |
|---|---|---|
| **Boot** | Black while the menu scene loads, then the fade up; the context is Cutscene / Loading and no action is live | → Title (the Main Menu context begins when the fade up completes, rule 1) |
| **Title** | The items, the notice line, the settings icon | → New Sesh list · Starting (New Sesh with every slot empty, rule 6) · Repack list · Help · Credits · Settings (Settings & Input) · Join (Alpha) · exit (Quit) |
| **New Sesh list** | The three slots | → Confirm Replace (a used, Damaged or newer-version slot) · Starting (an empty slot) · Title (back) |
| **Confirm Replace** | The replace dialog | → Starting (Replace) · New Sesh list (Cancel or back) |
| **Repack list** | The used slots, each with Delete | → Loading (a loadable slot) · Confirm Delete · Title (back) |
| **Confirm Delete** | The delete dialog | → Repack list, or Title when no used slot is left (Delete) · Repack list (Cancel or back) |
| **Help**, **Credits** | The screen | → Title (back) |
| **Join** *(Alpha, provisional)* | The code-entry screen (rule 19) | → Multiplayer's join flow · Title (back) |
| **Starting** | Start is running (Cutscene / Loading): the intro, then Hold (rules 8 to 12) | → leaves the menu (Gameplay) · Title with the notice (Failed) |
| **Loading** | Repack is running (Cutscene / Loading) | → leaves the menu (Gameplay) · Title with the notice (Failed, or Save/Load's notice) |
| *(from play)* | Back to the menu completes (Scene Flow & Loading rule 4) | → Title |

### Interactions with Other Systems

| System | Flows in | Flows out | Owner of the interface |
|---|---|---|---|
| Save/Load | The slot list, summaries, Damaged and newer-version states (its rules 8 and 11); the first save's result | New Sesh's slot, the new game set-up and the first save (rule 9); Repack's slot (rule 14); Delete (rule 15) | Save/Load owns the slots and what they show; this system owns the screens |
| Scene Flow & Loading | `transition_finished`; the Failed message (its rule 14); the skip hold, prompt and ring (its rule 8) | The Start and Repack requests; the intro as Start's cutscene; `release()` for Start; the menu scene it loads | Scene Flow owns the covers and the load; this system owns the intro and the menu |
| Settings & Input | The Main Menu context; `ui_*`, `menu`; the bindings Help lists; the "Some controls were reset" notice | Opens Settings from the icon | Settings & Input owns the contexts and Settings |
| Player Controller | — | `place` at player slot 1's wake point in Start's Hold (rule 9) | Player Controller owns placement |
| Day, Night & Sleep | — | A new game starts on day 1 at sunrise (through Save/Load's new-game values); the clock stops in Main Menu | Day, Night & Sleep owns the clock |
| Retro Rendering | Lights the diorama | `menu_pinned_hour` (rule 5) | Retro Rendering owns the light; this system picks the hour |
| Flip Phone & FishMail *(not designed)* | — | The shared help data the Weather Report reads (rule 16) | Provisional: this system defines the file until the phone is designed |
| Audio (`design/gdd/audio.md`, Designed 2026-11-24) | — | The menu's dusk-pond ambience; the intro's sound (Visual/Audio Requirements) | Audio owns the mix |
| Multiplayer *(Alpha)* | Whether co-op is available | Join a friend hands off to its join flow (rule 19) | Multiplayer owns the session |

## Formulas

*`systems-designer` lens applied for this section (Lean mode runs it for Formulas): every variable was worked at its minimum, its maximum and 0. It found two boundary problems, both fixed with the owner's approval (2026-11-24): a caption too long to read before `card_max_s` (now refused by the content check, `words_max`), and a fixed menu hour that would drift into Night if Day, Night & Sleep retunes `night_start_hour` (now pinned to that value, Formula 3). Review manually before production.*

All values are starting values for the Vertical Slice playtest. No formula here touches a cost, a reward or a value another system computes from, so there is no feedback loop.

### Formula 1: Card time

The card_time formula is defined as:

`card_s = clamp(card_base_s + words × read_s_per_word, card_min_s, card_max_s)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| words | int | 0 to `words_max` | data file: the card's `words`, the source (English) caption's word count baked in by the content tool and verified by CI (rule 10) | Words on this card; 0 is a picture-only card. Translated captions keep this count (Open Question 4) |
| card_base_s | float | 0.5–3.0 | data file, default 1.5 | Time to take in the picture before reading |
| read_s_per_word | float | 0.25–0.5 | data file, default 0.35 | Reading time per word. 0.35 is about 170 words a minute, slower than typical reading speed on purpose because nothing can pause or advance a card (rule 12) |
| card_min_s | float | 2.0–5.0 | data file, default 3.0 | Shortest card, so a picture never flashes |
| card_max_s | float | 6.0–12.0 | data file, default 8.0 | Longest card |
| words_max | int | calculated | `floor((card_max_s − card_base_s) / read_s_per_word)`, worked in whole milliseconds so an exact multiple never rounds down (in floats base 0.5, rate 0.4 and max 6.1 give 13.999…, not 14); 18 at the defaults | Longest caption CI's content check accepts, counted on the source (English) text (rule 10) |

**Output Range:** 3.0 to 8.0 s. At 0 words the sum is 1.5 s and the clamp raises it to `card_min_s`; at `words_max` (18) it is 7.8 s. A caption over `words_max` is refused by CI's content check; if one reaches a build anyway, the clamp holds: it shows for `card_max_s`, an error is logged and the intro still plays (rule 10).
**Example:** a 14-word caption: 1.5 + 14 × 0.35 = **6.4 s**.

### Formula 2: Intro length

The intro_length formula is defined as:

`intro_s = Σ card_s(i) + (n − 1) × card_cut_s`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| n | int | 3–10 | data file (the content check enforces the range) | Number of cards |
| card_s(i) | float | 3.0–8.0 | calculated: Formula 1 | Card i's hold |
| card_cut_s | float | 0–0.5 | data file, default 0.25 | The dip to black between cards; 0 is a hard cut |
| intro_target_s | float | 30–60 | data file, default 45 | The content check warns, and does not refuse, when `intro_s` is above it |

**Output Range:** 9.0 s (3 cards at 3.0 s, hard cuts) to 84.5 s (10 cards at 8.0 s, 0.5 s cuts). This is Scene Flow & Loading's `cutscene_s` for Start. It sits in Cover, so it never counts against `hold_cap_s` (Scene Flow & Loading Formula 1), and a skip ends it at `p + skip_hold_s` (the same formula's `lead_s`).
**Example:** seven cards of 12, 14, 10, 15, 12, 14 and 13 words: 5.7 + 6.4 + 5.0 + 6.75 + 5.7 + 6.4 + 6.05 = 42.0 s, plus 6 × 0.25 = **43.5 s**, under the 45 s target.

### Formula 3: Menu pinned hour

The menu_pinned_hour formula is defined as:

`menu_pinned_hour = night_start_hour`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| night_start_hour | float | 16.5–22.5 | Day, Night & Sleep Formula 2 (registry; 21.0 at the defaults) | The hour Retro Rendering's Sunset light key is fully in (its Formula 3, h3) |

**Output Range:** 16.5 to 22.5, always exactly North East's Sunset key, with the sun at `sun_elev_min_deg` (10°) and azimuth `270° + pond_north_deg`, the west unless the pond is rotated (Retro Rendering Formula 2 at p = 1): the art bible's "sun behind the treeline; amber band on cool slate". Pinning to the derived hour, not a number, keeps the menu on the Sunset key when the day is retuned. The hour is also the boundary where `phase` turns Night, and the Sunset key holds there only because `w_night` is 0; the diorama reads the weights, never `phase` (rule 5).
**Example:** at the defaults, **21.0**. With a day retuned so that Night starts at 20.0, the menu pins 20.0 and looks the same.

## Edge Cases

*`systems-designer` not consulted for this section — Lean mode. Review manually before production.*

**Slots and saves**

- **If the slot files change while the game sits on the menu** (deleted or copied outside the game): each slot list re-reads the summaries every time it opens and never caches them from Boot. The pick re-reads the slot too (rule 7): a save that appeared in a slot shown as empty gets the Replace dialog, never a silent start. A slot that is gone between opening the list and picking it is, for Repack, Save/Load's failed read: its notice replaces Scene Flow's message (Scene Flow & Loading Edge Cases).
- **If a Damaged or newer-version slot's summary cannot be read**: the row shows only "Damaged" or "Saved by a newer version", and its dialogs drop "Day N at [area]": "Replace this damaged save?", "Delete this damaged save? This can't be undone."
- **If a Damaged slot is picked in Repack**: nothing loads, and the notice line on the open list says "This save is damaged. Start a New Sesh in its slot or delete it." A newer-version slot gets Save/Load's "This save is from a newer version of the game" (Save/Load rule 11).
- **If Delete fails** (the file is locked, no permission): the list stays open and its notice line says "Couldn't delete that save." The backup goes first (rule 15), so if it cannot be removed the slot is exactly as it was; if it went and the save cannot be removed, the slot stays used and loadable with no backup.
- **If the last used slot is deleted**: the Repack list closes to the title, Repack is hidden and the highlight moves to New Sesh (rule 15).

**Start**

- **If a quit request arrives during Start before its first save begins writing**: the game exits at once and the replaced slot is untouched; if the write is running, it finishes and then the game exits (Scene Flow & Loading rule 12; Save/Load rule 6).
- **If the home level fails to load while the intro plays**: the intro plays out, or until it is skipped, and the menu comes back with "Couldn't load [area]. Your save is untouched.", the highlight on New Sesh and the slot byte for byte as it was (Scene Flow & Loading rule 14 and its Edge Cases).
- **If the first save fails**: the game still starts. Save/Load's "Couldn't save" notice shows after the fade up, and the slot being replaced keeps its old save until a first save succeeds (Save/Load rule 10).
- **If the new-game set-up or the placement fails** (no new-game entry point in the home level): nothing is written and `release()` is not called, and the in-memory new game is discarded (Save/Load is back in No Save Loaded, so a quit from the menu saves nothing, rule 18). This is found in Hold, so the intro has already played out or been skipped. The failure is reported (Scene Flow & Loading rule 14), and the menu returns with "Couldn't load [area]. Your save is untouched.", the highlight on New Sesh and the slot as it was (rules 9 and 21).
- **If the player is still holding A** (both `ui_accept` and `interact` on a gamepad) from picking the slot: the context change cancels the hold (Settings & Input rule 7), so holding through never skips the intro; a fresh hold does (Scene Flow & Loading rule 8).
- **If the intro data file is missing, empty or fails its structural check at Start** (fewer than 3 or more than 10 cards, or a card without a picture path or caption key, or without a `words` that is a whole number of 0 or more): Start runs with no intro, so there is no cutscene and no skip prompt. Scene Flow's fade from the menu is followed by Hold, with the loading card if the level is not loaded yet, and an error is logged. A caption over `words_max` does not do this: the intro plays and that card shows for `card_max_s` with an error logged (rule 10). A missing picture shows its caption on Plate and logs an error. A game never fails to start because of the intro.

**Repack**

- **If a Repack fails** (the load fails, or the save's area has no level in this build): the menu comes back with the message and the highlight on Repack (Scene Flow & Loading rule 14).
- **If Save/Load loads the backup**: "Loaded the backup from Day N" posts in Gameplay, not on the menu (Scene Flow & Loading Edge Cases).

**Menu and input**

- **If the diorama fails to load at Boot** (the diorama is a separate scene, rule 1, so its 3D part is what can fail): the title shows on Plate with no diorama, every item works, and an error is logged. The player is never left on black.
- **If mouse hover and keyboard or gamepad focus are on different items**: a click acts on the hovered item, `ui_accept` on the focused one. The highlight follows the device used last (Settings & Input rule 5).
- **If a third notice arrives while two show**: the lowest in rule 4's order is dropped, except a notice that answers the player's own action, which replaces this system's previous notice or the lowest external line (rule 4).
- **If a quit request arrives on the menu, or in Settings opened from it**: Settings & Input rule 20 runs and the game exits. There is nothing to save (Save/Load rule 5).
- **If the gamepad disconnects on the menu**: Settings & Input's notice shows, and keyboard and mouse keep working.
- **If no Steam user is signed in**: Join a friend is hidden (Save/Load Edge Cases: an offline profile has no co-op). In the Vertical Slice it is hidden anyway (rule 19).
- **If the UI scale makes the items too tall for the screen**: the list scrolls and keeps the highlight in view (Settings & Input Formula 5).
- **If a co-op guest leaves a session** *(provisional)*: they land on the title with their own slots unchanged (Save/Load rules 15 and 17).

## Dependencies

| System | Kind | What this system needs from it |
|---|---|---|
| Save/Load (Repack) (`design/gdd/save-load.md`, Approved) | Hard (upstream) | Slots, summaries, New Sesh, Repack and Delete (its rules 1–4 and 8); the Damaged and newer-version states (rule 11); setting up a new game in memory and the first save (rules 2, 6, 10 and 13); joining only from the menu (rule 15) |
| Scene Flow & Loading (`design/gdd/scene-flow-loading.md`, Approved) | Hard (upstream) | The Start and Repack kinds; `release()` as Start's owner; the intro as Start's Cover; the skip hold, prompt and ring; the Failed message; the menu scene's load (its rules 3, 4, 8, 12 and 14) |
| Settings & Input (`design/gdd/settings-input.md`, Approved) | Hard (upstream) | The Main Menu context and its `ui_*` and `menu` actions; rules 18 to 20 (ways in, back and close, forced exits); the Settings screen; the bindings Help lists |
| Day, Night & Sleep (`design/gdd/day-night-sleep.md`, Approved) | Hard (upstream) | Day 1 at sunrise (its rule 1); the clock stops in Main Menu (rule 2); player slot 1's wake point (rule 9); `night_start_hour` (Formula 2) for this GDD's Formula 3 |
| Player Controller (`design/gdd/player-controller.md`, Approved) | Hard (upstream) | `place` at player slot 1's wake point in Start's Hold (its rule 17) |
| Retro Rendering (`design/gdd/retro-rendering.md`, Approved) | Soft | Pinned light (its rule 14); the UI layer with no world effects (rule 1) |
| Flip Phone & FishMail *(not designed)* | Soft (downstream) | Reads the shared help data file this GDD defines provisionally (rule 16) |
| Audio (Designed 2026-11-24) | Soft (downstream) | The menu's ambience and the intro's sound (Visual/Audio Requirements) |
| Multiplayer *(Alpha, not designed)* | Soft, provisional | Whether co-op exists, and the join flow (rule 19) |

No system depends on this one in a hard way: it is a leaf (systems index, Dependency Map). Gear & Item Database is not a dependency: the starting kit arrives through Save/Load's new-game values (rule 9), so this system never calls it (dropped, fourth design review).

**Owed edits** (owner, 2026-11-24: make 1 to 7 in this session, ask before 8; wording and links only, no value changes; not re-reviewed. Items 9 to 12 are proposed by design reviews and not made):

1. **Scene Flow & Loading.** ✅ Made 2026-11-24. The Main Menu & Intro rows (Interactions, Dependencies) lose "not designed"; Open Question 7 closes (the intro is skippable); Formula 1's `cutscene_s` for Start points to this GDD's Formula 2 (9.0–84.5 s).
2. **Save/Load.** ✅ Made 2026-11-24. Two rows lose "not designed"; the edge case "backs out of New Sesh during the intro" reads "quits during the intro", because once Start is accepted there is no back-out (rule 8); UI Requirements' "empty slots first" reads "the slots in fixed order, the highlight on the first empty slot" (rule 6); rule 2's "New Sesh asks for a slot" gains "with every slot empty it uses slot 1 without asking" (rule 6; owner decision 2026-11-24, relayed from a parallel session and confirmed here).
3. **Retro Rendering.** ✅ Made 2026-11-24. Rule 14 and its Main Menu & Intro rows: the menu pins `night_start_hour`, the Sunset key (this GDD's Formula 3).
4. **Player Controller.** ✅ Made 2026-11-24. Rule 17's list of callers adds Start's placement at player slot 1's wake point (rule 9).
5. **Settings & Input.** ✅ Made 2026-11-24. Its Main Menu & Intro rows add Help listing the bindings; rule 18 notes the menu's Help shows the same bindings as the Weather Report (rule 16).
6. **Day, Night & Sleep.** ✅ Made 2026-11-24. Its Main Menu & Intro rows gain this file's path and Formula 3's read of `night_start_hour`.
7. **Systems index.** ✅ Made 2026-11-24 (with the registry's +2 formulas, Phase 5). Row 27 Designed; the Main Menu & Intro description; the Flip Phone & FishMail row gains a soft link to this system (the shared help data).
8. **Game brief and game concept.** ✅ Made 2026-11-24 with the owner's approval (the brief's First minute item 1; the game concept does not repeat the line, so it needed no edit). "First launch, no save: one option, New Sesh" widens to New Sesh, Help, Credits and Quit (owner decision 2026-11-24).
9. **Scene Flow & Loading.** ⏳ Proposed 2026-11-24 (third design review), not made; ask first. Rule 8's "during a skippable Cover, the live action is `interact`" reads "during the skippable part of a Cover (Start's intro cards, not its fade from the menu)", to match this GDD's rule 12. Wording only.
10. **Settings & Input.** ⏳ Proposed 2026-11-24 (fourth design review), not made; ask first. Its transitions table gains a **Launch → Cutscene / Loading** row (Boot, nothing live, cursor hidden) and Cutscene / Loading → Main Menu "the menu's Boot fade up completes" (this GDD's rule 1). Wording and a table row, no value changes.
11. **Save/Load.** ⏳ Proposed 2026-11-24 (fourth design review), not made; ask first. UI Requirements' parenthetical "(brief: first launch shows only New Sesh)" is stale: the brief's First minute now lists New Sesh, Help, Credits and Quit. Wording only.
12. **Systems index.** ⏳ Proposed 2026-11-24 (fourth design review), not made; ask first. Row 24's effort S reads M (3 formulas, about 10 dependencies).

## Visual/Audio Requirements

*`art-director` lens applied (Lean mode runs it for a UI system whose screens the player reads to act), from the art bible's Main menu row, Principles 1 and 2 and the UI palette; `audio-director` not consulted — Lean mode. Review manually before production.*

**Visual**

- **The diorama** follows the art bible's Main menu row: "Arriving at camp with the whole weekend ahead"; still, silhouetted, glassy; "Black spruce silhouette over an Ember band mirrored in flat water". The dock's end and the kayak sit in the lower third, spruce against the Sunset sky, the Ember band reflected in the water. The only motion is the water: vertex wobble, dither shimmer and an occasional loon's ripple. No vibrance or blur, because nobody is high yet (Principle 2, Muted Until Moved).
- **Title, subtitle and items** use the UI palette (Plate `#14171A`, Label Cream `#E4DCB8`) and the chunky pill-and-plate grammar (Principle 1, Budget Charm). The highlight is an Ember `#E08A3C` pill **plus** a small bobber marker, so it never relies on colour alone (art bible §4, colourblind backups). The UI layer receives no world effects (Retro Rendering rule 1).
- **Intro cards.** Pictures are authored at 480×270 (16:9; 270 lines is Retro Rendering `internal_height`) and scaled nearest-neighbour, so they match the world. On a window that is not 16:9 the whole card is scaled to fit and Plate fills the bars: nothing is cropped, and the caption bar sits inside the 16:9 frame (owner decision 2026-11-24, third design review). Backstory cards are illustrations (the guy, the shack, the pond); mechanics cards are framed in-game screenshots with the real HUD (the needle, FISH ON, the Chill Meter): accurate and cheap (Pillar 4). Captions are Label Cream on a Plate bar above Scene Flow's skip prompt. Between cards, a dip to black over `card_cut_s`. All placeholder; the final art is the art director's call.

**Audio** *(requirements for Audio; met by its rules 13 and 14, Designed 2026-11-24)*

- **Menu:** the brief's North-Eastern pond at dusk: loons, peepers, lapping water, wind in pines.
- **UI sounds** (brief: retro UI sounds): highlight move, accept, back, a dialog opening; confirming a Delete gets a lower thunk.
- **Intro:** a quiet music bed under the cards; no sting on a skip (Scene Flow & Loading Visual/Audio). The bed is Audio's intro soundtrack slot on the Music bus (Audio rule 13); the menu itself plays no music.
- **Start and Repack:** the menu's ambience ducks on Scene Flow's fade (Scene Flow & Loading Visual/Audio).

> 📌 **Asset Spec** — Visual/Audio requirements are defined. After the art bible is approved, run `/asset-spec system:main-menu-intro` to produce per-asset visual descriptions, dimensions and generation prompts from this section.

## Game Feel

- **Every press answers on its frame.** The highlight moves, and its sound plays, on the frame of the input. Held directions repeat at Settings & Input's Formula 4 rate.
- **The way back into play is short.** Launch, `ui_accept`, `ui_accept`, and a Repack is under way: the highlight starts on Repack (rule 2) and the list on the most recent slot (rule 13). On a first launch New Sesh is one press, because the slot list is skipped (rule 6); otherwise New Sesh into an empty slot is two.
- **Nothing irreversible happens on one press.** Replace and Delete always ask, and open on Cancel (rules 7 and 15).
- **The menu is live only when fully visible.** The Main Menu context begins when Boot's fade up completes (rule 1), as Scene Flow & Loading's Reveal does (its rule 6).
- **The intro can always be read.** Formula 1's slow reading rate and the `words_max` check.

## UI Requirements

- **Title:** title and subtitle, the items (rule 2), the notice line under them (rule 4; the same strip shows on both slot lists), the settings icon lower right. Inside the safe area; scaled as a full-screen screen by UI scale (Settings & Input Formula 5).
- **Slot rows:** slot number; "Empty", or Day N, area and pond, play time (h:mm) and the last-saved date (Save/Load rule 8); a "Damaged" or "Saved by a newer version" tag. Repack rows carry a Delete button (rule 15).
- **Dialogs:** modal, two buttons, Cancel highlighted first (rules 7 and 15).
- **Join:** a small code-entry screen, shown only when Join a friend is (rule 19). **Help:** the bindings for the active device and the tips list (rule 16). **Credits:** a scrolling list (rule 17).
- **Intro:** the caption bar never overlaps Scene Flow's skip prompt or ring (Scene Flow & Loading UI Requirements).
- **Every screen** works by mouse alone, keyboard alone and gamepad alone, and both focus paths are tested (Godot 4.6+ separates them; `docs/engine-reference/godot/modules/ui.md`). Every string goes through `tr()`.

> **📌 UX Flag — Main Menu & Intro**: This system has UI requirements. In Phase 4 (Pre-Production), run `/ux-design` to create a UX spec for the title, the slot lists, the dialogs, Help and Credits **before** writing epics. Stories that reference UI should cite `design/ux/[screen].md`, not the GDD directly.

## Cross-References

| Document | Sections used | What this GDD takes from it |
|---|---|---|
| Game brief (`design/game-brief.md`) | First minute (items 1 and 2, item 1 edited 2026-11-24); Menus; Audio reference | The title, subtitle and dusk-pond audio; New Sesh and Repack; the settings icon; the placeholder intro that tells the backstory and the mechanics and never plays on Repack; the menu items (owner decision 2026-11-24) |
| Game concept (`design/gdd/game-concept.md`) | Core Fantasy; Flow State Design (Onboarding); Pillars 2, 4 and 5 | The intro's backstory beats; the intro is a reminder, not a tutorial; the pillar tests |
| Art bible (`design/art/art-bible.md`) | §2 Main menu row; §1 Principles 1 and 2; UI palette; §4 colourblind backups | The diorama's mood and composition; the UI palette and grammar; the highlight's non-colour marker |
| Save/Load (`design/gdd/save-load.md`) | Rules 1–4, 6, 8, 10, 11, 13, 15, 17; UI Requirements; its Main Menu & Intro rows | Slots, summaries, Replace and Delete, Damaged and newer-version states, the new game and the first save, joining only from the menu |
| Scene Flow & Loading (`design/gdd/scene-flow-loading.md`) | Rules 3, 4, 6, 8, 9, 12, 14; Formula 1; Edge Cases; UI Requirements; Open Question 7 | Start and Repack, Start's owner and `release()`, the intro as Cover, the skip hold, the Failed message, the quit rules |
| Settings & Input (`design/gdd/settings-input.md`) | Rules 3, 5, 7, 18–20; States (Main Menu context); Formulas 4 and 5 | Live actions, back and close, the settings icon, forced exits, menu repeat, UI scale |
| Day, Night & Sleep (`design/gdd/day-night-sleep.md`) | Rules 1, 2 and 9; Formula 2 | Day 1 at sunrise; the clock stops in Main Menu; the wake point; `night_start_hour` |
| Player Controller (`design/gdd/player-controller.md`) | Rule 17 | `place` |
| Retro Rendering (`design/gdd/retro-rendering.md`) | Rules 1 and 14; Formulas 2 and 3; `internal_height` | The UI layer, the pinned light, the Sunset key and the sun's height, the cards' resolution |
| Godot UI reference (`docs/engine-reference/godot/modules/ui.md`) | 4.6 dual focus; 4.5 AccessKit | Both focus paths are tested; screen reader support is an Open Question |

## Acceptance Criteria

*`qa-lead` lens applied (Lean mode runs it for Acceptance Criteria): every core rule and formula has at least one criterion, formulas are tested at their boundaries, and the cross-system cases are covered. Gaps found and handled: rule 11's card count and beats are content, checked by a content review, not a test (AC-10 covers the timing); "the intro can always be read" is a feel question, moved to Open Question 8; the diorama's look needs a retained screenshot and the art director's sign-off (AC-5). Review manually before production.*

- **AC-1** (UI, rule 1) — **GIVEN** a launch, **THEN** the screen is black until the menu scene has loaded, then fades up over `cover_fade_s`; input during the fade does nothing and the context is Cutscene / Loading with the cursor hidden, and the context becomes Main Menu on the frame the fade completes.
- **AC-2** (Logic, rule 2) — **GIVEN** no used slot, **THEN** the items are New Sesh, Help, Credits and Quit, the highlight is on New Sesh, and Join a friend is hidden. **GIVEN** one used slot, **THEN** Repack is first and highlighted. **GIVEN** the only used slot is Damaged, **THEN** Repack still shows and is highlighted, and picking it loads nothing (AC-14).
- **AC-3** (Integration, rule 3; Settings & Input rule 19) — **GIVEN** the title's top level, **WHEN** `menu` or `ui_cancel` is pressed, **THEN** nothing changes. **GIVEN** Help open, **WHEN** `ui_cancel` is pressed, **THEN** the title shows. **GIVEN** each device alone (mouse, keyboard, gamepad), **THEN** from the title the player can open and leave every item's screen (both slot lists, Help, Credits, Settings), accept and cancel both dialogs, and press Delete. **GIVEN** the mouse hovering one item while keyboard focus is on another, **THEN** a click acts on the hovered item and `ui_accept` on the focused one.
- **AC-4** (Logic, rule 4) — **GIVEN** a failed Repack, **THEN** "Couldn't load [area]. Your save is untouched." is on the notice line on the first frame of Main Menu; **WHEN** an item is accepted, **THEN** it is gone. **GIVEN** a notice posted from the Repack list (AC-14), **THEN** it shows on that list and clears on leaving it. **GIVEN** a Save/Load notice, a Scene Flow notice and a Settings notice on the same frame, **THEN** two show, in that order from the top, and the Settings one is dropped. **GIVEN** two Damaged slots picked one after the other in the Repack list, **THEN** each pick shows its own notice (the second replaces the first), even with two external notices showing.
- **AC-5** (Visual, rule 5, Formula 3) — **GIVEN** the default config, **THEN** the pinned hour read by the light is 21.0, the light key is North East's Sunset key and the sun height is `sun_elev_min_deg` (asserted on the light's values, which are identical in two samples taken 60 s apart), `w_night` is 0, the sun's azimuth is `270° + pond_north_deg` and its direction is not the moon's (0, 1, 0), and a retained capture shows the diorama at that light. **GIVEN** Day, Night & Sleep's config gives `night_start_hour` 20.0, **THEN** the pinned hour is 20.0 and the capture matches the first. Screenshots retained in `production/qa/evidence/`, with the art director's sign-off.
- **AC-6** (Logic, rule 6) — **GIVEN** all three slots empty, **WHEN** New Sesh is accepted, **THEN** no slot list shows and Start is requested that frame for slot 1. **GIVEN** slots 1 and 3 used and 2 empty, **WHEN** New Sesh opens, **THEN** the rows are 1, 2, 3 and the highlight is on 2. **GIVEN** all three used, **THEN** the highlight is on the slot saved longest ago. **GIVEN** all three used, slot 1 readable and slots 2 and 3 with save times that cannot be read, **THEN** the highlight is on 2 (unreadable counts as oldest, and the tie goes to the lower number).
- **AC-7** (Logic, rule 7) — **GIVEN** slot 1 holding Day 5 at North East, **WHEN** it is picked, **THEN** "Replace Day 5 at North East?" shows with Cancel highlighted; **WHEN** Cancel is chosen, **THEN** the slot and backup files are byte for byte unchanged. **GIVEN** a Damaged slot or a newer-version slot, **THEN** the dialog reads "Replace this damaged save?" or "Replace a save from a newer version?".
- **AC-8** (Integration, rules 8 and 9; Scene Flow & Loading rules 3 and 12; Save/Load rule 2) — **GIVEN** empty slot 2, **WHEN** it is picked, **THEN** Start is requested that frame with this system as owner and the context is Cutscene / Loading; Hold runs, in order, the new game set-up, `place` at player slot 1's wake point, the first save, `release()`; **THEN** in Gameplay `day_number` is 1, `time_of_day` is 6.0, the player is at player slot 1's wake point and save slot 2 holds Day 1. **GIVEN** slot 1 replaced instead, **THEN** after the first save its old save and old backup are gone.
- **AC-9** (Logic, rule 9; Save/Load rule 10) — **GIVEN** the first save fails, **THEN** `release()` is still called, "Couldn't save" shows once after the fade up, and the replaced slot is unchanged.
- **AC-10** (Logic, rules 10 and 11, Formulas 1 and 2) — **GIVEN** seven cards whose stored `words` are 12, 14, 10, 15, 12, 14 and 13 at the defaults, **THEN** each card holds its `card_s` (±1 frame), each cut is 0.25 s, and the intro lasts 43.5 s (±0.05); it ends on the last card's last frame and Scene Flow's fade starts then.
- **AC-11** (Logic, rule 12) — **GIVEN** the intro at 10 s, **WHEN** `interact` is freshly held for 35 frames (0.583 s, on a stepped test clock at 60 fps), **THEN** nothing happens; **WHEN** it is held for 36 frames (0.6 s), **THEN** it jumps to the last card's last frame and the fade starts. **WHEN** `interact` or `ui_accept` is tapped, **THEN** no card advances. **GIVEN** A still held from picking the slot, **THEN** the intro is never skipped. **GIVEN** a second New Sesh, **THEN** the intro plays again. **WHEN** `menu` or `ui_cancel` is pressed at any point from the Start request to Gameplay, **THEN** nothing changes (rule 8).
- **AC-12** (Logic, Formula 1 boundaries) — **GIVEN** the defaults, **THEN** 0 words give 3.0 s and 18 words 7.8 s; a 19-word caption fails CI's content check; loaded at runtime anyway, it shows 8.0 s, logs an error and the intro still plays. **GIVEN** `card_base_s` 3.0, `read_s_per_word` 0.25 and `card_max_s` 6.0, **THEN** `words_max` is 12; **GIVEN** `card_base_s` 0.5, `read_s_per_word` 0.4 and `card_max_s` 6.1, **THEN** `words_max` is 14 (an exact multiple, not 13). **GIVEN** a card whose stored `words` differs from its English caption's count, **THEN** CI's content check refuses the file; at runtime the stored `words` is the one used.
- **AC-13** (Logic, Formula 2 boundaries) — **GIVEN** an intro file of 2 or 11 cards, **THEN** CI's content check refuses it, and at Start the intro is skipped with an error logged. **GIVEN** an intro of 50 s, **THEN** the check warns and does not refuse.
- **AC-14** (UI, rule 13) — **GIVEN** slots 1 and 3 used, 3 the most recent, **WHEN** Repack opens, **THEN** it lists 1 then 3 with the highlight on 3, each row with its summary. **GIVEN** slots 2 and 3 used with 2's save time unreadable, **THEN** the highlight is on 3; with both unreadable it is on 2. **GIVEN** a Damaged slot, **WHEN** it is picked, **THEN** no transition starts and the notice reads "This save is damaged. Start a New Sesh in its slot or delete it." Screenshot retained.
- **AC-15** (Integration, rule 14) — **GIVEN** slot 3 picked, **THEN** a Repack is requested with Save/Load as owner, no intro frame is drawn, and the loading card names slot 3's area.
- **AC-16** (Logic, rule 15) — **GIVEN** Delete on slot 1, **WHEN** Cancel is chosen, **THEN** its files are unchanged; **WHEN** Delete is chosen, **THEN** the save and its backup are gone. **GIVEN** that was the last used slot, **THEN** the title shows, Repack is hidden and the highlight is on New Sesh.
- **AC-17** (UI, rule 16) — **GIVEN** Help on keyboard and mouse, **THEN** it lists the current keyboard bindings; **WHEN** the gamepad is used, **THEN** it lists pad glyphs. **GIVEN** `interact` rebound to F, **THEN** Help shows F. **GIVEN** a shared help data file of 5 tips, **THEN** Help lists those 5 tips in file order, each with its `tr()` text and none with a binding stored in the file. *The Weather Report half waits on Flip Phone & FishMail.*
- **AC-18** (UI, rule 17) — **GIVEN** Credits, **THEN** the list scrolls with `ui_down` and the mouse wheel, all three tribute names appear, and back returns to the title.
- **AC-19** (Logic, rule 18) — **GIVEN** the title, **WHEN** Quit is accepted, **THEN** the game exits with no dialog, and no file in the save folder changes.
- **AC-20** (Logic, rule 19) — **GIVEN** a Vertical Slice build with Steam signed in, **THEN** Join a friend is hidden. *The shown case waits on Multiplayer.*
- **AC-21** (UI, rule 20) — **GIVEN** the title, **WHEN** the settings icon is chosen, **THEN** Settings opens on Audio; **WHEN** `menu` is pressed, **THEN** the title returns (Settings & Input AC-11).
- **AC-22** (Integration, rule 21) — **GIVEN** Turn & Burn from play, **THEN** the title shows with Repack highlighted and Repack's list starts on that slot. **GIVEN** a failed Start, **THEN** the highlight is on New Sesh and the message shows.
- **AC-23** (Logic, Edge Cases) — **GIVEN** the diorama fails to load at Boot, **THEN** the title shows on Plate with no diorama and every item works.
- **AC-24** (Logic, Edge Cases) — **GIVEN** the intro file is missing, **WHEN** New Sesh starts, **THEN** play begins with no intro, no skip prompt shows and an error is logged; the same holds for a file of 2 cards.
- **AC-25** (Integration, Edge Cases; Scene Flow & Loading rule 12) — **GIVEN** a New Sesh over slot 1 holding Day 5, **WHEN** a quit request arrives during the intro, **THEN** the game exits and slot 1 still holds Day 5.
- **AC-26** (Integration, Edge Cases; Scene Flow & Loading rule 14) — **GIVEN** a home level that fails 5 s into a 43.5 s intro, **THEN** the intro plays to its end, or to a skip, and the menu then shows the message with the slot unchanged.
- **AC-27** (Logic, Edge Cases) — **GIVEN** the Repack list open and slot 3's file deleted outside the game, **WHEN** slot 3 is picked, **THEN** Save/Load's notice shows on the title. **GIVEN** Delete where the backup is locked, **THEN** "Couldn't delete that save." shows and neither file is removed. **GIVEN** a removable backup and a locked save, **THEN** the same notice shows and the slot stays used and loadable with no backup (rule 15).
- **AC-28** (Visual/Feel, Game Feel) — **GIVEN** a frame capture, **WHEN** `ui_down` is pressed on frame N, **THEN** the highlight has moved on frame N. **GIVEN** the title on min-spec hardware (platform decision 2026-12-14, P2), **THEN** the 99th-percentile frame time stays at or under 16.67 ms over 60 s (project 60 fps target).
- **AC-29** (Logic, rules 6 and 7) — **GIVEN** the New Sesh list open with slot 2 empty, **WHEN** a save file is copied into slot 2 and slot 2 is picked, **THEN** the Replace dialog shows and nothing is written until Replace is chosen. **GIVEN** all three slots empty, **WHEN** a save file is copied into slot 1 and New Sesh is accepted, **THEN** the slot list opens instead of starting.
- **AC-30** (Integration, rule 9; Scene Flow & Loading rule 14) — **GIVEN** a home level with no new-game entry point, **WHEN** Start runs, **THEN** the intro has played to its end or been skipped, nothing is written, `release()` is not called, the in-memory new game is discarded (Save/Load reports No Save Loaded, and a quit request then exits with no save written), and the menu returns with "Couldn't load [area]. Your save is untouched.", the highlight on New Sesh and the slot unchanged.
- **AC-31** (Logic, rule 12) — **GIVEN** Start in the fade from the menu or in Hold, **THEN** no skip prompt shows and a held `interact` does nothing; **GIVEN** the intro cards playing, **THEN** the prompt shows.
- **AC-32** (Logic, rule 10, Formula 1) — **GIVEN** the content tool's bake run on an intro file, **THEN** each card's `words` equals its English caption's count split on whitespace, and a second run changes nothing. **GIVEN** a caption edited and the bake not re-run, **THEN** CI's verify-only run refuses the file and writes nothing to it. **GIVEN** a German caption longer than its English one, **THEN** the card holds for the English `card_s`. **GIVEN** a card with no `words`, or a `words` of -1 or 2.5, at Start, **THEN** the structural check fails, no intro plays and an error is logged.
- **AC-33** (UI, Edge Cases) — **GIVEN** the maximum UI scale (Settings & Input Formula 5) on a 1280×800 window, **WHEN** `ui_down` is pressed through every title item, **THEN** the list scrolls and the highlighted item is fully on screen each time.
- **AC-34** (Visual, Visual/Audio Requirements) — **GIVEN** windows of 1920×1080, 1280×800 and 3440×1440, **THEN** each intro card shows whole in its 16:9 frame with Plate bars where the window is not 16:9, and the caption bar sits inside the frame. Screenshots retained in `production/qa/evidence/`.
- **AC-35** (Logic, Edge Cases) — **GIVEN** a card whose picture path points to no file, **THEN** it shows its caption on Plate, an error is logged, and the intro lasts the same as with the picture present.
- **AC-36** (UI, UI Requirements) — **GIVEN** a build with one used slot, **THEN** screenshots are retained in `production/qa/evidence/` of the title (first launch and with a save), the New Sesh list, the Repack list, the Replace dialog, the Delete dialog, Help, Credits, the notice line with two notices, and one intro card (the UI evidence standard).

## Open Questions

| # | Question | Owner | Target |
|---|---|---|---|
| 1 | **Which area the menu shows.** Always North East (rule 5), or the area of the most recent save once there are more areas? Each area would need its own diorama | game-designer | Pond & Area Travel design |
| 2 | **Subtitle and logo.** The brief names a subtitle; its text and the title logo are not decided | writer with art-director | The Vertical Slice art pass |
| 3 | **The intro's words and pictures.** This GDD fixes the beats and timing (rules 10 and 11); the captions and art are placeholders (brief: the intro is a placeholder) | writer with narrative-director | Vertical Slice content |
| 4 | **Localisation of card timing.** `words` is the English count baked in by the content tool (rule 10), so a translated caption keeps the English timing; a longer language may need more time, and languages written without spaces need a character count and their own reading rate | localization-lead | Before localisation |
| 5 | **Screen reader and intro timing.** Should the menu expose its items to AccessKit (Godot 4.5+)? Should the intro get a reading-time scale in Settings, since its captions are timed and cannot be paused? | accessibility-specialist | The accessibility requirements pass |
| 6 | **Help data ownership.** This GDD defines the shared tips file provisionally (rule 16); the Weather Report may want to own it | game-designer | Flip Phone & FishMail design |
| 7 | **Join a friend.** The code-entry screen's layout (rule 19), what shows while connecting, and the failure messages | network-programmer with game-designer | Multiplayer design |
| 8 | **Intro playtest.** Does a ~43 s intro feel short, are the cards read or skipped, and is 0.35 s a word slow enough? | game-designer | The Vertical Slice playtest |
| 9 | **Boot screens.** Godot's boot splash, and whether an 18+ mature-content notice shows before the menu (game concept: drug use, 18+) | release-manager | Before release |
| 10 | **Quit without confirmation** (rule 18). Check for accidental quits on the Steam Deck; add a dialog if they happen | ux-designer | The Vertical Slice playtest |
