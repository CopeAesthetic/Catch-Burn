# Flip Phone & FishMail

> **Status**: Approved — sixth `/design-review` 2026-12-20 (lean, fresh context): APPROVED, 0 blocking; its 4 recommended items and 1 nice-to-have applied after approval, not re-reviewed (owner decision 2026-12-20: Fly and Send home open a Confirm, focus on Not yet; Stay, "Go Fishin'?" and Close the pond do not). Fifth review 2026-12-20: NEEDS REVISION, 1 blocking (Stay had no outcome; Joe could not see a hold on reopen), 2 recommended; applied the same day. Fourth review 2026-12-20: NEEDS REVISION, 1 blocking (a held trip against Waiting and the timeout), 4 recommended; applied the same day. Third review 2026-12-20: NEEDS REVISION (Lost Legends' Ask Unc field and riddles); revised the same day (`design/gdd/reviews/flip-phone-fishmail-review-log.md`).
> **Creative Director Review (CD-GDD-ALIGN)**: skipped — Lean mode
> **Author**: owner + Claude (`/design-system`, lean, guided)
> **Last Updated**: 2026-12-20
> **Last Verified**: 2026-12-20
> **Implements Pillar**: Pillar 4 (Budget Charm); Pillar 2 (Chill First, Never Punishing); Pillar 5 (Better With Friends, Whole Alone)

## Summary

Flip Phone & FishMail is the game's whole in-play menu: a 2008 flip phone the player opens anywhere with Tab while the world keeps running. Its six speed-dial contacts front the systems that own the rules (The Guy for strains, Jimmy for Quick Sell and Appraise, Unc for the log, Joe for tickets, Jane for the shop, Jordan for the co-op code and invites); the shack Computer opens the same phone as FishMail; contacts text the player at milestones; and it is the game's only clock. It exists so the loop's middle (sell, buy, read the log) fits in the player's pocket, the brief's flip-phone hook.

> **Quick reference** — Layer: `Presentation` · Priority: `Vertical Slice` (Joe, Jane and Jordan: `Alpha`) · Key deps: `Settings & Input; Economy; Deliveries & Drop Box; Strains & Unlock Chain; Fishing Log & Unc; Inventory & Storage; Day, Night & Sleep; Save/Load; Shop (Jane); Pond & Area Travel, Multiplayer, Lost Legends (provisional)`

## Overview

Flip Phone & FishMail is the game's whole in-play menu system. It is a 2008 clamshell phone the player flips open anywhere, on foot, in the kayak or in bed, with `phone` (Tab), or with `menu` (Esc) to land straight on its Menu page, while the world keeps running. Its LCD home screen shows the time, the day number, the player's cash, unread texts and whether something is waiting in The Drop Box. Its **Speed Dial** holds six contacts, each the front end of a system that owns the rules: **The Guy** orders strains (Strains & Unlock Chain's catalogue, Economy's prices, Deliveries' order lines); **Jimmy** Quick Sells and Appraises the stringer (Economy); **Unc** reads back the Fishing Log, Ask Unc and Unc's stories (Fishing Log & Unc); **Joe** sells area tickets (Pond & Area Travel); **Jane** runs the shop (Shop (Jane)); and **Jordan (Homie)** shows the host's co-op code and sends Steam invites (Multiplayer; joining a friend stays on the main menu). Its **Menu** page holds Turn & Burn (save and quit), Tackle-box (Settings) and the Weather Report (current controls and tips).

Contacts also **text** the player: Unc when something is completed, The Guy when only junk is biting a sober player, and the box when something is waiting. A text buzzes and peeks from the phone's outer screen in a HUD corner; it never opens the phone or pauses anything. In the shack, the **Computer** opens the same phone as **FishMail**, a Gmail-style webmail skin with the same contacts and one shared inbox. The phone owns presentation, navigation, texts and the clock display; every price, charge, unlock and record belongs to the system behind the contact, so the phone decides nothing a stand-in screen could not.

In the Vertical Slice, The Guy, Jimmy, Unc, the Menu page, texts and FishMail work; Joe, Jane and Jordan ring out to an in-character voicemail line until Alpha gives them their pages. Without the phone, the loop's middle (sell, buy, read the log) is scattered over dock props; with it, the loop fits in the player's pocket and in the brief's "working 2008 flip phone" hook (Pillar 4, Budget Charm).

## Player Fantasy

*Advisory at the `standard` tier; added after the first design review.*

You are a guy on a lake with a cheap phone in his pocket, and the whole small economy of your life fits on its tiny screen: text your dealer, sell your fish to a guy who knows a guy, ask your uncle what you're missing. Flipping it open between casts should feel like 2008: a satisfying snap, a few fiddly beeps, and the water still moving beside it, so the menu is never a pause from the game but part of the joke (Pillar 4: Budget Charm; Pillar 2: Chill First, Never Punishing).

## Detailed Design

### Core Rules

*`game-designer`, `ux-designer`, `ui-programmer`, `art-director` and `technical-artist` lenses not applied for this section: Lean mode. Review manually before production.*

Owner decisions of 2026-12-18 are marked: joining stays on the main menu, so Jordan shows the code and invites; FishMail is the same phone in a desk skin; texts buzz and peek, and three milestone banners become Unc texts; Joe, Jane and Jordan are voicemail jokes in the Vertical Slice. The first design review's fixes (2026-12-18, applied 2026-12-19) are marked "design review".

**Opening, closing, navigating**

1. **One phone per player, a local view.** It opens from the Gameplay context: `phone` lands on Home, `menu` on the Menu page. The Phone context starts the same step (Settings & Input rule 7 cancels held actions). The world runs and the character stands idle. A hook-set window that closes while the phone is open is missed (Settings & Input edge case); a fight's needle keeps sweeping with no stop possible and nothing is lost (Reel-in Needle edge case).
2. **Closing.** `phone` closes from any depth; `menu` or `ui_cancel` goes back one level and closes at the first page the phone opened on (Settings & Input rule 19). A forced exit (Settings & Input rule 20: the overnight starting, a load, Turn & Burn, a quit request) closes it at once with no animation, cancels any open confirm and queues nothing. **Midnight itself is not a forced exit** (design review): while Day, Night & Sleep holds the clock at 24:00 for its midnight grace (its rule 6, up to `midnight_grace_s` while any player has a catch on), the phone stays open and working, and an order or cancel confirmed then counts for tonight. The phone closes when the overnight starts (the drift-off). With no catch in progress the overnight starts in the step the clock reaches 24:00, so the phone closes then.
3. **The page tree.** Home → **Speed Dial** → a contact page; Home → **Texts** → a thread; Home → **Menu** → Turn & Burn, Tackle-box, Weather Report. Nothing is deeper than three levels below Home. The phone always opens fresh: it never remembers the last page.
4. **Input and focus** (design review: follows ADR-0011). `ui_*` moves the keyboard and gamepad **focus** and `ui_accept` picks the focused item; the mouse **hover** highlights, and a click picks the hovered item and also takes the focus. Focus and hover are separate and drawn in different styles, as ADR-0011's `ScreenBase` focus contract requires (Godot 4.6 and later split them); `ui_*` always moves from the focus, never from the hovered item. The keypad on the art is clickable (owner decision 2026-12-20): a click on a key plays its key beep and, on Speed Dial, a click on 1–6 opens that contact (rule 7). Keypad clicks never type an amount; amounts use the stepper only (`ui_left` / `ui_right`, rule 12). Digit keys are not input actions and do nothing at the Vertical Slice (Settings & Input AC-1 forbids raw key reads; Open Questions).
   **Default focus** when a page opens: Home → Speed Dial; Speed Dial → 1 The Guy; The Guy → the current pond's first Unlocked strain, else its Teased row; Jimmy → Select all; Unc → Ask Unc; Joe → the current area; Jane → the first card of the first tab; Jordan → "Go Fishin'?" for a host or a solo player, Copy for a guest, Back on "No signal."; a voicemail page → Back; Texts → the newest thread; a thread → its newest text; Menu → Tackle-box; the Weather Report → the top of its list; FishMail → the newest thread of its inbox. A **Confirm** opens with the focus on **Confirm** for an order, a cancel, a sale, an appraisal or a purchase (each is already one deliberate confirm, and orders cancel for a full refund), and on **Not yet** for Turn & Burn, Fly (it moves the whole party) and Send home (it removes a friend) (owner decision 2026-12-20). Stay, "Go Fishin'?" and Close the pond send on pick, with no Confirm: Stay is itself the undo, and the other two change nothing a press cannot reverse. If the named item does not exist or is greyed (a newly reached pond not yet in The Guy's catalogue, an empty stringer at Jimmy), the focus goes to the first enabled item on the page, else Back.
5. **The phone only asks, then listens** (design review: ADR-0002 Decision 4). Opening, pages and the focus are never sent anywhere. Every operation that changes **shared state** is a `GameCommand` sent through `Session.request` to the owning system (host-authoritative; ADR-0002, ADR-0015); the two operations that are not shared state are local calls (below). `request` returns nothing, in solo as in co-op (and `session_defer_commands` makes even solo asynchronous), so the phone first records a per-player `request_id` and enters **Waiting**, and only then calls `Session.request` with the `request_id` in the command's args (second design review: in solo with defer off the handler raises its outcome inside the call, which a page not yet Waiting would miss). It leaves Waiting on the owning system's **outcome event** for that player and `request_id`: **applied**, with its result (the amount charged or paid, the line placed, the line Ask Unc chose), or **refused**, with a reason key the page shows through `tr()` ("Not enough cash", "Too late, it's on its way", Travel's "Head home first"). If no outcome arrives within `request_timeout_s` (Formula 6: a lost connection, a dropped command), the page returns to Open with "No answer. Try again."; a later outcome for that `request_id` is ignored by the page, and the data re-read below still shows its effect. An open page re-reads its data on the relevant events (`cash_changed`, a stringer change, `strain_unlocked`, `entry_logged`, an order change, `stock_opened`), so a value on screen is never more than one frame stale.

   | Operation | Command goes to | Outcome event from |
   |---|---|---|
   | Order a strain; cancel a strain line | Deliveries & Drop Box (rules 10, 11), which calls Economy | Deliveries & Drop Box |
   | Quick Sell; Appraise | Economy (rules 7, 10) | Economy |
   | Ask Unc | Fishing Log & Unc (rule 11) | Fishing Log & Unc (the chosen line) |
   | Buy a ticket; Fly | Pond & Area Travel (rules 6, 13) | Pond & Area Travel; Fly's applied outcome carries `held`, `departing` or `dropped` (Stay) and is sent when the press is accepted, so the timeout never runs on a Fly or a Stay. One request may get `held` and later `departing`: the page leaves Waiting on the first and ignores the rest |
   | Buy from Jane; cancel a Jane line | Shop (Jane) (rules 7, 10) | Shop (Jane) |
   | Go Fishin'?; Close the pond; Send home | Multiplayer (rules 3, 8) | Multiplayer: `pond_opened` / `pond_open_refused`, `pond_closed` / `pond_close_refused`, `guest_sent_home` / `send_home_refused`, each with its `request_id` and a reason key |

   **Local calls, with no Waiting and no timeout** (second design review): **Turn & Burn** calls `save_load.turn_and_burn()` directly (ADR-0012 point 7; Save/Load shows its own failure notice), and a guest's **Bounce** is Multiplayer's leave (its rule 7); **mute** sets that friend's `friend_mute` on the listener's own machine (Multiplayer Formula 8), which no other player needs to know.

   Each outcome is a per-player event in ADR-0003's shape, carrying the slot, the command kind, the `request_id`, and the result or the reason. The event names are each owner's; the owners whose GDDs today say an operation "returns" a result owe that wording (Dependencies).

**Home**

6. **Home screen.** The time and "Day N" (Formula 1), the player's cash in Economy's `$1,234.56` format, the unread count, and a **box icon** while the player has a waiting payout or arrived items (Deliveries & Drop Box's waiting signal; answers Deliveries & Drop Box Open Question 4 and HUD & Catch Banner Open Question 7). Three items: Speed Dial, Texts (n), Menu. Signal bars and the battery are decoration: they never change and there is no charging (Pillar 2).

**Speed Dial**

7. **Six keys, numbered as in the brief, laid out like a phone keypad** (three columns, two rows: 1 2 3 above 4 5 6): 1 The Guy, 2 Jimmy, 3 Joe, 4 Jane, 5 Unc, 6 Jordan. Each shows its unread badge. Picking one plays a short ring cue and opens the contact's page at once, with no wait.
8. **The Guy.** The player's cash at the top (Economy's format, as on every buying and selling page: Economy's UI table). Strains & Unlock Chain's `catalogue(player)`, current pond first, each strain in its display state (its rule 9): **Unlocked** shows the name, the tier word and the price per step for each form; **Teased** shows "???", the goal and `logged / n` (its rule 10); **Hidden** shows nothing. To order: pick an Unlocked strain, a form (Flower or Concentrate), and an amount of 1 to `order_max_steps` steps of `gram_step_mg` (Inventory & Storage); the price shown is Economy Formula 4; one confirm sends Deliveries & Drop Box rule 10 (Economy's `order_strain`). On ok the page says the order is on its way tonight; a refusal shows Economy's reason. Pending order lines are listed below, each with **Cancel** (one confirm; Deliveries & Drop Box rule 11, a full refund). Ordering and cancelling work wherever the phone opens, until the overnight starts.
9. **Jimmy.** The player's cash at the top, then the stringer: each catch's name (or "Junk: [name]"), weight, a spoiled mark and its quick price; an appraised fish also shows "Drop Box: $X" (Economy rules 9 and 10). **Quick Sell**: select catches (or **Select all**, the page's default focus), then "Quick Sell (n): $total" with one confirm (Economy rule 7, in stringer order). **Appraise**: on one focused fresh, unappraised fish, the page shows the fee (Economy Formula 3); one confirm sends Economy rule 10. A refusal shows as one line. The page also shows a read-only "In the box tonight: n" (Deliveries & Drop Box) and the standing line "The Drop Box pays full price overnight." It works anywhere.
10. **Unc.** Fishing Log & Unc rule 12's screen: the title, the totals, **Ask Unc**, and the rows by area and pond for the ponds the player can reach. Below it, a **Stories** list of the player's unlocked stories by title, each opening its text. Ask Unc assembles the request Fishing Log rule 11 defines, `{player, current pond, highest_unlocked_tier(player, pond), next picture bought or no next pond, is_night, reachable ponds, legend_route(player, current pond)}`, and shows the returned line as Unc talking. *Provisional (Pond & Area Travel):* the current pond, reachable ponds and picture-bought come from Travel; until it exists they are the home pond, the home pond only, and not bought. *Provisional (Lost Legends rule 11):* `legend_route` is the key strain's id while the current pond's Legend is open and not logged, otherwise none; until Lost Legends exists it is none.
11. **Joe** *(Alpha; provisional on Pond & Area Travel, Approved 2026-12-20)*. Pond & Area Travel's rule 13 list: every area in the data in one state, **current**, **owned** (Fly), **for sale** (the next area's ticket with its price, Economy Formula 6, and Buy) or **locked** (greyed, with its goal, "Log all 36 in [area]"). Buy and Fly are Travel's commands. Fly is allowed only while the player is On foot, which is only ever on a home level (shack, porch, path or dock; Pond & Area Travel rule 13), and in co-op only for the host. Joe checks this first against Travel's state and, where Fly is not allowed, shows Travel's line ("Head home first" on a pond level, "Get out first" in the kayak) and **sends nothing** (Pond & Area Travel Edge Cases and its AC-13); a refusal that still comes back from the host shows its reason. **A held trip** (Pond & Area Travel, Edge Cases; solo too, since the host's own catch holds a trip): Travel's applied outcome for Fly carries `held`, `departing` or `dropped`. Joe also reads Travel's trip state when it opens and whenever it changes (the host's own Travel; a guest's Joe ignores the hold, since a guest's Fly always reads "[host] picks the pond", dimmed, which takes precedence over the held line). [name] is the first player by slot with a catch in progress, from Travel's Held state, and updates when that catch ends. While the trip is Held by a Fly, Joe shows "[name] has a fish on. Heading out after." and that area's Fly item reads **Stay**; every other area's Fly is dimmed with the held line and sends nothing (only Stay sends). Picking Stay sends Fly again; Travel drops the hold and answers `dropped`, and the item reads Fly again. While a trip is Held by a Map Go, every Fly is dimmed with the same line and nothing is sent. A `departing` outcome is followed by the trip's forced exit (a scene load, Settings & Input rule 20). A guest's Fly is dimmed with "[host] picks the pond" (Pond & Area Travel rule 16) and sends nothing; Buy stays available. Ponds are never on Joe: they are on the shack Map (brief).
12. **Jane (Yo Puff Delivery)** *(Alpha; Shop (Jane) Approved 2026-12-19)*. The player's cash at the top, then three tabs, Fishing Items, Smoking Items and Food Items. Each item is a card in the shop's state (Shop (Jane) States: Locked, In stock, On order (gear), On order (food or beer), In the box, Owned, Outgrown, shown by its precedence) with its price (Economy Formula 5), and a "vs equipped" line where the shop supplies one. Buy (one confirm) is the shop's purchase, which places a Deliveries & Drop Box order line (its rule 12) that arrives overnight. Food and beer take an amount, from 1 up to the room left on that line (`max_line_qty`, Shop (Jane) rule 9), on the same stepper as The Guy's. Jane's pending lines ("On order") show below with Cancel, as on The Guy's page. The shop owns stock, card states and refusals; the phone owns the frame and input.
13. **Jordan (Homie)** *(Alpha; provisional on Multiplayer, Approved 2026-12-20)*. With no signed-in Steam user, Steam in offline mode, or a build without co-op, the page reads "No signal." and offers nothing else ("Go Fishin'?" is hidden; Multiplayer rule 2). Otherwise: **"Go Fishin'?"** asks Multiplayer to open the pond if it is not open (a lobby and a code), then Steam's invite overlay (Multiplayer rule 3); the session's code with **Copy** (to the clipboard; the code, which may be Multiplayer's lobby-ID fallback, is shown whole and may wrap only at its dash); while Multiplayer is Opening, Jordan shows "Opening…" in place of "Go Fishin'?", also on a reopened page; the **roster**, each player's name with a per-friend **mute**; and, for the host only, **Close the pond** and **Send home** beside each guest (Multiplayer rule 8). A guest sees the roster with mute and the host's code only. **There is no code entry** (owner decision 2026-12-18): joining stays on the main menu (Save/Load rule 15; Main Menu & Intro rule 19). Multiplayer owns what each action does.
14. **Vertical Slice voicemail** (owner decision 2026-12-18). Joe, Jane and Jordan show their keys; picking one plays a ringback and then a page with one in-character voicemail line (the writer's) and Back. Nothing else happens.

**Menu page**

15. **Turn & Burn.** Asks "Save and quit to the main menu?" with the focus on **Not yet**. On confirm, Save/Load's Turn & Burn save runs (a failure shows Save/Load's notice with Try again or Quit without saving), then the forced exit to the main menu. *Co-op (provisional, Multiplayer):* the host's Turn & Burn ends the session for everyone; a guest's item reads **Bounce** (owner decision 2026-12-19; "Head home" is Pond & Area Travel's put-in prompt) and leaves the session without saving (guests never save; Save/Load rule 15; Multiplayer rule 7).
16. **Tackle-box** opens Settings; backing out of Settings returns to the Menu page (Settings & Input rule 18).
17. **Weather Report.** The active device's current bindings, built live from Settings & Input's action list with that device's glyphs, then the shared help file's tips in file order (Main Menu & Intro rule 16). It scrolls. If the active device switches while it is open, the list redraws.

**Texts**

18. **An inbox per player.** A text is `{id, sender, line_id, vars, day, time, read}`. Its words come from the content file by `line_id` through `tr()`, with `vars` (a pond, a fish, an amount) taken from the event that caused it. An event for player P texts only P, and P's inbox lives on P's own machine, built from the per-player events sent to it, the wake texts included (ADR-0003's slot; ADR-0015 point 3); the host never holds a guest's inbox. The inbox is **not saved** (owner decision 2026-12-18): it lives until Turn & Burn or quit and is capped (Formula 4), so a Repack starts with an empty inbox. Nothing is lost that matters: stories, titles and records are on Unc's screen, and the box icon is derived.
19. **Arrival.** A text arrives unread and plays the buzz cue (Phone & UI bus). If the HUD is drawn and the phone is closed, it **peeks**: the phone's outer screen shows the sender and the first words for `peek_hold_s`, and peeks queue (Formula 3). If the phone is open, nothing peeks; the badge and the thread update. If the HUD is hidden (Cutscene / Loading), the peek waits for Gameplay, so a text from the overnight peeks after the wake.
20. **Reading.** Texts lists the threads by contact, newest first, with unread counts; opening a thread marks it read. Opening a contact from Speed Dial shows that contact's newest unread text at the top of the page and marks the contact read. A text may carry one **Open [contact]** link, which only navigates: a text never buys, sells or changes anything.
21. **What sends a text.** The phone owns the mapping; the lines are the writer's.

    | Event (owner) | Sender | Notes | From |
    |---|---|---|---|
    | `rarity_completed` (Fishing Log & Unc) | Unc | Replaces the HUD milestone banner | Vertical Slice |
    | `pond_completed`, `area_completed` (Fishing Log & Unc) | Unc | The HUD banner **stays**; the text adds Unc's voice. From Alpha, the `area_completed` text also carries Lost Legends' **"they're awake"** riddles, one per pond (`legend_riddle_ids(area)`, Lost Legends rule 11; owner decision 2026-12-20: one text, not two). Never on a load (Fishing Log emits no `area_completed` then) | Vertical Slice; `area_completed` reachable from Alpha |
    | `story_unlocked` (Fishing Log & Unc) | Unc | "Got a story for ya." Replaces the banner | Vertical Slice |
    | `title_raised` (Fishing Log & Unc) | Unc | Names the new title. Replaces the banner | Vertical Slice |
    | `strain_unlocked` (Strains & Unlock Chain) | The Guy | Names the strain. The HUD unlock banner stays | Vertical Slice |
    | The junk nudge (Formula 2) | The Guy | "go smoke somethin'" (brief) when P's Cooler holds any of this pond's strains; otherwise a "hit me up" line with an **Open The Guy** link (design review: on the unlock day there is nothing to smoke yet) | Vertical Slice |
    | The wake, with a waiting payout (Deliveries & Drop Box) | Jimmy | The night's total | Vertical Slice |
    | The wake, with arrived items (Deliveries & Drop Box) | The Guy for strains; Jane for gear, food and beer | "Your stuff's in the box." | Vertical Slice; Jane from Alpha |
    | A player joins or leaves the session (Multiplayer) | Jordan | Names the player | Alpha, provisional |
    | `stock_opened` (Shop (Jane) rule 14) | Jane | Names the new stock, with an **Open Jane** link | Alpha, provisional |

    When the title shown reaches the ladder's last step ("Top Fisherman in the USA", the game's goal; Fishing Log & Unc rule 9), Unc's `title_raised` text is a special line; any separate "log completed" event sends no second text. Day, Night & Sleep's warnings stay HUD banners with their chime: they never text and never peek.

**FishMail (the Computer)**

22. **The Computer** is a shack interactable from the Vertical Slice (Interaction rule 7's row: "Check FishMail"). It is usable on foot, by any number of players at once, each in their own view (it holds no shared state). Using it opens the Phone context in the **FishMail skin**, landing on the inbox (the Texts page; owner decision 2026-12-19, kept after the design review: the brief's "opens Speed Dial" owes an edit, Dependencies).
23. **Same phone, desk skin** (owner decision 2026-12-18). The same pages, operations and inbox; only the layout differs: a wide webmail panel with the contacts in a left rail and Menu in a top bar. `phone`, `menu` and `ui_cancel` close it as rule 2 says, leaving the player standing at the Computer. In FishMail the inbox stands in for Home: every rail contact and the Menu bar are children of the inbox, so `menu` or `ui_cancel` from a contact or Menu page returns to the inbox, and from the inbox closes FishMail. The top bar shows rule 6's time, day, cash, unread count and box icon. FishMail has no exclusive feature.

**Time**

24. **The phone is the game's clock** (HUD & Catch Banner rule 13; Day, Night & Sleep Open Question 7). Home shows Formula 1's time from `time_of_day` and "Day N" from `day_number`, updated each in-game minute. The peek shows no time.

**What ships when**

25. **Vertical Slice:** Home, Speed Dial (The Guy, Jimmy and Unc live; Joe, Jane and Jordan on voicemail), Texts with the Vertical Slice triggers, the Menu page, FishMail and the clock; the dock stand is removed (Deliveries & Drop Box rule 15). **Alpha:** Joe, Jane and Jordan's pages; Unc's reachable ponds and picture state from Travel; the Jordan and Jane texts.

### States and Transitions

| State | Meaning |
|---|---|
| **Closed** | The Gameplay context. Texts can still arrive and peek |
| **Open (page)** | The Phone context with one page showing |
| **Confirm** | A one-line modal over the page (an order, a sale, an appraisal, a cancel, Turn & Burn, a purchase, Fly, Send home) |
| **Saving** | Turn & Burn confirmed: `save_load.turn_and_burn()` runs (an async write, ADR-0012); all phone input, `phone` included, is ignored |
| **Waiting** | A command is sent with a `request_id`; page input is ignored until its outcome event arrives or `request_timeout_s` passes (rule 5; not for "Go Fishin'?", which is bounded by Multiplayer's `open_timeout_s`). A "…" shows whenever Waiting lasts past one frame |
| **Settings** | Settings & Input's own context, opened from Tackle-box |

| From | To | Trigger |
|---|---|---|
| Closed | Open (Home, or Menu) | `phone`, or `menu`, in Gameplay |
| Closed | Open (Inbox, FishMail skin) | `use` on the Computer |
| Open | Open (a child or the parent page) | `ui_accept` or a click; `menu` or `ui_cancel` |
| Open | Closed | `phone`; `menu` or `ui_cancel` at the first page |
| Open | Confirm | An operation that asks a Confirm is picked (the **Confirm** row's list; rule 4) |
| Confirm | Waiting | Confirmed, for a shared-state command (rule 5) |
| Confirm | Saving | Turn & Burn confirmed: `save_load.turn_and_burn()` runs (rule 15) |
| Saving | Closed | Save/Load's save succeeds; the forced exit follows (rule 15) |
| Saving | Open (Menu) | The save fails; Save/Load's notice shows (Try again re-enters Saving; Quit without saving goes to the forced exit) |
| Confirm | Closed | `phone` (rule 2), or a forced exit (nothing is sent) |
| Confirm | Open | `menu` or `ui_cancel` (nothing is sent) |
| Waiting | Open | The outcome event for its `request_id` arrives (applied or refused; shown on the page) |
| Waiting | Open | `request_timeout_s` passes with no outcome ("No answer. Try again."; Formula 6) |
| Waiting | Closed | `phone` (only `phone`: `menu` and `ui_cancel` are ignored while Waiting). The command stays sent; its late outcome is ignored, as at a forced exit, and its effect shows the next time the phone opens |
| Open (Menu) | Settings | Tackle-box |
| Settings | Open (Menu) | Backing out of Settings' first page |
| Any | Closed | A forced exit (rule 2: the overnight starting, a load (a trip's included), Turn & Burn, a quit request; not midnight itself). A command already sent completes or fails on the host as one step; its outcome event finds no page and is ignored, and the result is visible the next time the phone opens |

### Interactions with Other Systems

| System | In (to the phone) | Out (from the phone) | Who owns it |
|---|---|---|---|
| Settings & Input (Approved) | `phone`, `menu`, `ui_*`; the Phone context; the active device; the action list and bindings | Entering and leaving the Phone context; opening Settings | Settings & Input owns input and contexts (ADR-0005) |
| Day, Night & Sleep (Approved) | `time_of_day`, `day_number`, `is_night`; the midnight grace (the phone stays open); the overnight's forced exit | — | Day, Night & Sleep owns the clock |
| Economy (Approved) | `cash_changed`; quick and full prices; the appraise fee; strain prices; the Quick Sell and Appraise outcome events (rule 5) | Quick Sell and Appraise commands | Economy owns every price and charge |
| Deliveries & Drop Box (Approved) | Pending order lines; the waiting signal and payout total; the box count; the order and cancel outcome events (rule 5) | Order (its rule 10, which calls Economy's `order_strain`) and cancel (its rule 11) commands | Deliveries owns orders and the box |
| Strains & Unlock Chain (Approved) | `catalogue`, `can_buy`, `highest_unlocked_tier`, `strain_unlocked` | — | Strains owns what may be bought |
| Fishing Log & Unc (Approved) | Unc's screen data; the Ask Unc line; `rarity_completed`, `pond_completed`, `area_completed`, `story_unlocked`, `title_raised`; the stories | The Ask Unc request | The log owns the record and the lines |
| Inventory & Storage (Approved) | The stringer (catches and their flags); `gram_step_mg` | — (sales go through Economy) | Inventory owns what a player holds |
| Interaction (E) (Approved) | `query`, `use` for the Computer | `usable`, the text "Check FishMail" | Interaction owns targeting and the prompt |
| Save/Load (Approved) | — | Turn & Burn's save only. The phone registers **no save section** (the inbox and Formula 2's state are not saved; owner decision 2026-12-18, ADR-0008's 20 KB player record has no room) | Save/Load owns the file |
| Main Menu & Intro (Approved) | The shared help file | — | Main Menu & Intro keeps the file (proposed answer to its Open Question 6) |
| HUD & Catch Banner (Approved) | Where the peek may sit | The peek; three milestone banners handed over to Unc's texts | The HUD owns layout; the phone owns the peek's content |
| Audio (Designed) | — | Cues: open, close, key, ring, ringback, buzz, voicemail | Audio owns the mix (Phone & UI bus) |
| UI layer (ADR-0011) | The `SCREENS` layer; the `ScreenBase` focus contract | — | ADR-0011 |
| Pond & Area Travel *(Approved 2026-12-20; provisional)* | The current pond, reachable ponds, picture bought; the areas and their states (its rule 13); the trip state (Idle, or Held with its control, target and the players waited on); outcome events | Buy ticket; Fly | Travel |
| Shop (Jane) *(Approved 2026-12-19)* | Stock by tab, card states, `max_line_qty`, "vs equipped" lines; `stock_opened`; outcome events | Buy; cancel | The shop |
| Multiplayer *(Approved 2026-12-20; provisional)* | `session_code()`; the roster; join and leave events; outcome events | Go Fishin'?; Close the pond; Send home (commands); mute (set locally, Formula 8); a guest's Bounce (Multiplayer's leave) | Multiplayer |

## Formulas

*`systems-designer` lens applied: every variable worked at 0, its minimum and its maximum. The phone makes no money and no progress, so it has no feedback loop; Formula 2's only output is one text.*

### Formula 1: clock_text

The clock_text formula is defined as:

`m = floor(time_of_day × 60 + ε)`; `h24 = m div 60`; `mm = m mod 60`; `h12 = ((h24 + 11) mod 12) + 1`; `suffix = "AM" if (h24 mod 24) < 12 else "PM"`; `clock_text = h12 + ":" + mm (two digits) + " " + suffix`. The day line is `"Day " + day_number`, shown as `"Day 9,999+"` above 9,999.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| time_of_day | float | 6.0–24.0 | Day, Night & Sleep | In-game hours since 00:00 |
| ε | float | 1e-4 (minutes) | constant | Added to minutes, so it keeps float drift (7.0 stored as 7.0 − 1e-7 h, 419.999994 min) from showing 6:59, and is far below one minute so it never rounds a real 6:59 up |
| day_number | int | 1+ | Day, Night & Sleep | The current day |

**Output Range:** "6:00 AM" to "12:00 AM". 6.0 gives 6:00 AM; 12.5 gives 12:30 PM; 23.999 gives 11:59 PM; 24.0, the midnight instant, gives 12:00 AM. The text changes once per in-game minute.
**Example:** `time_of_day` 16.67 gives m = 1000, h24 = 16, mm = 40, h12 = 4: "4:40 PM".

### Formula 2: junk_nudge

The junk_nudge formula is defined as:

On each `fish_landed(P, c)` where `c` is junk, P's effective tier at the current pond is 0 (Sober; Strains & Unlock Chain) and `has_reached("rarity:<pond>:common")` is true for P (Fishing Log & Unc): and `nudged_day ≠ day_number` (counting stops once P is nudged today): `junk_count = junk_count + 1`. Then `nudge = (junk_count ≥ guy_nudge_junk_count) AND (nudged_day ≠ day_number)`. On a nudge, The Guy texts P (the line depends on whether P's Cooler holds any of this pond's strains; rule 21), `junk_count = 0` and `nudged_day = day_number`. `day_started` sets `junk_count = 0`. Both values are per player and not saved (rule 18).

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| guy_nudge_junk_count | int | 1–10 (start 3) | data file | Qualifying junk landings that trigger the nudge |
| junk_count | int | 0–guy_nudge_junk_count | calculated | Qualifying junk landings today before the day's nudge; it never passes the threshold because counting stops once nudged |
| nudged_day | int | 0+ | calculated | The last day this player was nudged; 0 means never |

**Output Range:** 0 or 1 nudge per player per day. Junk is 40% of sober casts once a pond's Commons are logged (Fish Database & Spawn Tables), so 3 junk takes about 3 / 0.4 ≈ 7.5 casts: at roughly 25 s a cast cycle, about 3 minutes, a sixth of an 18-minute day ("after a few of these", brief). At 1 it fires on the first junk and nags; at 10 it takes about 25 casts, around 10 minutes, too late to help. A reload resets both values, which can allow one extra nudge on a day: harmless.
**Example:** junk, a Common, junk, junk: The Guy texts on the third junk; a fourth junk that day sends nothing.

### Formula 3: peek_queue

The peek_queue formula is defined as:

`drain_s = queue_len × (peek_hold_s + 2 × peek_slide_s)`, with `queue_len ≤ peek_queue_max`. A text arriving when the queue is full adds no peek: the last queued peek becomes, or updates, a summary "+n more texts". Opening the phone clears the queue (everything is in the inbox). Peek timers run on HUD time and freeze with `game_time_paused`, like every HUD timer (HUD & Catch Banner).

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| peek_hold_s | float | 1.5–6.0 (start 3.0) | data file | How long a peek is readable |
| peek_slide_s | float | 0.1–0.5 (start 0.2) | data file | Slide in, and slide out |
| peek_queue_max | int | 2–5 (start 3) | data file | Peeks not yet finished (the one on screen and the summary included) |
| queue_len | int | 0–peek_queue_max | calculated | Peeks not yet finished, the one on screen included |

**Output Range:** the minimum is 2 because the summary needs a slot beside the peek on screen. 0 s with nothing queued; 3 × 3.4 = 10.2 s worst case at the defaults; 5 × 7.0 = 35 s at the maxima.
**Example:** landing a pond's last Legendary can fire `rarity_completed`, `pond_completed`, `title_raised` and `story_unlocked` together: four texts show as two peeks and "+2 more texts", 10.2 s in all, beside the HUD's pond banner in its own band.

### Formula 4: inbox_cap

The inbox_cap formula is defined as:

`inbox_len ≤ inbox_cap`. When a text arrives with `inbox_len = inbox_cap`, the oldest **read** text is removed; if none is read, the oldest text is removed. The inbox is in memory only (owner decision 2026-12-18) and empties on Turn & Burn, quit or Repack.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| inbox_cap | int | 10–100 (start 40) | data file | Texts kept per player |
| inbox_len | int | 0–inbox_cap | calculated | Texts held now |

**Output Range:** 0 to 40 texts at the default. A day sends at most about a dozen texts in normal play (four milestones, one unlock, one nudge, two wake texts and co-op joins), so 40 holds three or more days of play.
**Example:** a full inbox of 40 with 5 read: a new text removes the oldest of those 5.

### Formula 5: order_amount

The order_amount formula is defined as:

`amount_mg = steps × gram_step_mg`, `1 ≤ steps ≤ order_max_steps`; the price shown is Economy Formula 4 for that strain, form and amount.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| steps | int | 1–order_max_steps | player | The stepper's value |
| order_max_steps | int | 1–100 (start 20) | data file | The stepper's ceiling for one order; ordering again adds to the line (Deliveries & Drop Box rule 10) |
| gram_step_mg | int | 100 mg to the smaller gram cap (start 500) | Inventory & Storage (registry) | One step |

**Output Range:** 500 mg to 10 g per order at the defaults (Reggie flower at $10 a gram: $5 to $100). Zero steps cannot be chosen. Cash is the real ceiling: Economy refuses what the player cannot pay.
**Example:** 6 steps × 500 mg = 3 g of Reggie flower at $10 a gram = $30.00.

### Formula 6: request_timeout

The request_timeout formula is defined as:

`timed_out = (now_real − sent_at_real) ≥ request_timeout_s AND no outcome event for request_id`. The timer runs on real time, as every screen does (ADR-0011: screens and modals use real `delta`; only HUD timers use `Session.game_dt`), so it keeps counting where game time stops. In solo the outcome arrives the same step, or the next frame with `session_defer_commands` on, long before it.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| request_timeout_s | float | 2.0–15.0 (start 5.0) | data file | How long Waiting lasts before "No answer. Try again." **Exempt:** "Go Fishin'?" (Multiplayer rule 3), which shows "Opening…" until `pond_opened` or `pond_open_refused` |
| sent_at_real | float | — | calculated | Real time the command was sent |
| request_id | int | 1+ per player | calculated | Counts up per player per session; matches an outcome to its page |

**Output Range:** Waiting lasts 0 s (solo), about one round trip (co-op, under 0.3 s on a working connection), or at most 5.0 s at the default. "Go Fishin'?" waits at most Multiplayer's `open_timeout_s` (its Formula 4, 20 s default), then shows its `steam_failed` line, "Couldn't open the pond. Try again?". Below 2.0 a slow but working connection would time out an order that then goes through; above 15 a dropped connection leaves the page dead too long.
**Example:** a guest confirms a Quick Sell and the host's connection drops: after 5.0 s the page returns to Open with "No answer. Try again."; the stringer re-reads, so if the sale did go through on the host before the drop, the sold fish are already gone.

## Edge Cases

*`systems-designer` lens not applied for this section: Lean mode. Review manually before production.*

**Closing and forced exits**

- **If the phone is open when the clock reaches 24:00 and no player has a catch in progress**: the overnight starts that step and the phone closes at once (rule 2). An open Confirm is cancelled and nothing is sent.
- **If the phone is open at 24:00 while a player has a catch in progress** (Day, Night & Sleep's Midnight Grace): the phone stays open and works. An order or cancel confirmed during the grace is accepted for tonight. When the grace ends and the overnight starts, the phone closes as above.
- **If a load or Turn & Burn starts**: the phone closes at once (rule 2). An open Confirm is cancelled and nothing is sent.
- **If a request is in flight at a forced exit**: the host completes or refuses it as one step. Its outcome event finds no page and is ignored; the next time the phone opens, the page shows the new state (cash, order lines, stringer).
- **If no outcome arrives** (a lost connection, a command dropped in co-op): after `request_timeout_s` the page leaves Waiting with "No answer. Try again." (Formula 6). An outcome that arrives later is ignored by the page; its effect still shows through the re-read data. A guest whose connection is lost leaves the session (Multiplayer rule 7), which is a forced exit.
- **If a cancel or an order reaches the host after the overnight has started**: Deliveries & Drop Box refuses it and nothing changes. If the phone is still open, the result line reads "Too late, it's on its way."
- **If Turn & Burn is chosen while a fish is on the line**: the confirm adds "The fish on your line gets away." (Save/Load rule 7 drops a catch in progress.)
- **If Turn & Burn's save fails**: the phone stays on its Menu page under Save/Load's notice. Try again repeats the save; Quit without saving goes on to the forced exit. Save/Load owns the notice.

**Pages and data changing underneath**

- **If a price or the cash changes between Confirm and the answer**: the confirm shows the price as it was when it opened; Economy charges or pays the price at the moment of the sale, and the result line shows the amount actually charged or paid.
- **If a selected catch leaves the stringer while Jimmy's page is open**: it drops out of the selection and the Quick Sell total is recomputed. With nothing left selected, Quick Sell is greyed out.
- **If the focused catch is junk, spoiled or already appraised**: Appraise is greyed, with the reason ("Nothing to appraise").
- **If `strain_unlocked` arrives while The Guy's page is open**: the Teased row turns Unlocked in place, the next tier becomes Teased, and the focus stays on the same row.
- **If The Guy is opened in a new game**: nothing is unlocked, so the page shows only the Teased Reggie row ("Log all 3 Commons in Lil' Puffin' Pond: 0 / 3"). This is the Vertical Slice's first look at The Guy.
- **If Economy refuses for lack of cash**: the line reads "Not enough cash." Nothing changes and the stepper keeps its value.

**Texts**

- **If a text arrives while a Confirm, or Settings opened from the phone, is showing**: it counts as phone-open. No peek; the buzz plays and the badge updates.
- **If a text arrives In Bed or during the needle**: the HUD is drawn and the phone is closed, so it peeks.
- **If a text arrives during a Dock Menu**: HUD & Catch Banner rule 5 does not draw the HUD in the Dock Menu context, so the peek waits for Gameplay, as during Cutscene / Loading (the buzz still plays). If the HUD owner adds the Dock Menu context to its rule 5 (owed edit 1), it peeks there too.
- **If a text arrives during Cutscene / Loading or the overnight**: it is queued and peeks when Gameplay returns.
- **If an event names a player who is not in the session** (an absent guest's overnight sale): no text is made. Texts exist only for present players.
- **If the wake brings both a payout and arrivals**: one text per sender (Jimmy's first, then The Guy's for strains, then Jane's for gear, food and beer), so up to three; the peeks queue as Formula 3 says.
- **If the player wakes from a blackout**: there was no overnight (Hunger, Munchies & Drunk rule 13), so there are no wake texts.
- **If the player is under another pond's strain**: they count as Sober for the junk nudge (effective tier 0; Strains & Unlock Chain: a strain from another pond is fully sober). The nudge still fits: they need this pond's strain.
- **If the nudge fires the day this pond's strain unlocks** (the Commons were just logged and nothing of it is in the Cooler): The Guy's "hit me up" line with **Open The Guy** is sent instead of "go smoke somethin'" (rule 21), so the text never asks for something the player cannot do.
- **If the Day, Night & Sleep warnings fire**: they stay HUD banners with their chime and never peek or text; a peek already showing keeps its own band.

**Other surfaces**

- **If two players use the Computer at once**: each opens their own FishMail. Nothing is shared or locked.
- **If `phone` is pressed in FishMail**: FishMail closes. It never switches to the handheld skin.
- **If the phone is opened while Boarding, Disembarking or Capsized**: it opens (those states are in the Gameplay context). The body carries on, and the phone changes nothing about it.
- **If the active device changes while the Weather Report is open**: the list redraws in the same step and scrolls back to the top.
- **If Steam is not running, no user is signed in, Steam is in offline mode, or the build has co-op off, when Jordan is picked**: the page reads "No signal." and offers nothing ("Go Fishin'?" is hidden; Multiplayer rule 2).
- **If a guest opens Jordan's page**: the roster with mute and the host's code show; Close the pond, Send home and "Go Fishin'?" do not.
- **If Fly is picked on the water or at a put-in**: Joe shows "Head home first" (on a pond level) or "Get out first" (in the kayak on home water) and sends nothing (rule 11; Pond & Area Travel Edge Cases).
- **If Copy cannot reach the clipboard**: the code stays on screen and the line reads "Couldn't copy, read it out."
- **If `day_number` is above 9,999**: Home shows "Day 9,999+" (Formula 1).
- **If the UI scale is 150%**: the phone and FishMail panels stay within `ui_max_panel_width` × `ui_max_panel_height` (853 × 480 px), and long lines wrap rather than clip (`tr()` text varies by language).

## Dependencies

### What this system needs

| System | Type | What it uses |
|---|---|---|
| Settings & Input (`design/gdd/settings-input.md`, Approved) | Hard | `phone`, `menu`, `ui_*`; the Phone context; forced exits (rule 20); the active device; the action list and bindings for the Weather Report; Settings behind Tackle-box (rule 18) |
| Economy (`design/gdd/economy.md`, Approved) | Hard | `cash_changed`; the quick price, full price, appraise fee (Formula 3) and strain price (Formula 4); Quick Sell (rule 7) and Appraise (rule 10); Formulas 5 and 6 for Jane's and Joe's prices |
| Deliveries & Drop Box (`design/gdd/deliveries-drop-box.md`, Approved) | Hard | Rules 10 to 12 (order, cancel, Jane's lines); the pending order lines; the per-player waiting signal and payout total; the box count |
| Strains & Unlock Chain (`design/gdd/strains-unlock-chain.md`, Approved) | Hard | `catalogue` and its display states (rules 9, 10); `can_buy`; `highest_unlocked_tier`; `strain_unlocked`; the effective tier (Formula 2) |
| Fishing Log & Unc (`design/gdd/fishing-log-unc.md`, Approved) | Hard for Unc's contact | Rule 12's screen data; rule 11's Ask Unc line; the stories (rule 10); `rarity_completed`, `pond_completed`, `area_completed`, `story_unlocked`, `title_raised`; `has_reached` (Formula 2) |
| Inventory & Storage (`design/gdd/inventory-storage.md`, Approved) | Hard for Jimmy | The stringer and its catch flags; whether the Cooler holds any of a pond's strains (rule 21, Formula 2); `gram_step_mg` (Formula 5) |
| Chill Meter & Smoking (`design/gdd/chill-meter-smoking.md`, Approved) | Soft | The strain in effect, for the effective tier (Formula 2) |
| Lost Legends (`design/gdd/lost-legends.md`, Approved 2026-12-20, Alpha) | Soft. **Provisional** | `legend_route(player, pond)` for Ask Unc (rule 10); `legend_riddle_ids(area)` for Unc's `area_completed` text (rule 21) |
| Day, Night & Sleep (`design/gdd/day-night-sleep.md`, Approved) | Soft | `time_of_day`, `day_number`, `is_night`, `day_started`, the wake |
| Interaction (E) (`design/gdd/interaction.md`, Approved) | Soft | The Computer as an interactable |
| Main Menu & Intro (`design/gdd/main-menu-intro.md`, Approved) | Soft | The shared help data file (its rule 16) |
| Save/Load (Repack) (`design/gdd/save-load.md`, Approved) | Soft | Turn & Burn's save and its failure notice (its rules 5, 10). No section is registered (rule 18) |
| Reel-in Needle (`design/gdd/reel-in-needle.md`, Approved) | Soft | `fish_landed` for junk (Formula 2) |
| HUD & Catch Banner (`design/gdd/hud-catch-banner.md`, Approved) | Soft | A screen corner for the peek |
| Pond & Area Travel (`design/gdd/pond-area-travel.md`, Approved 2026-12-20, Alpha) | Hard for Joe; soft for Unc. **Provisional** | `current_pond(P)`, `reachable_ponds(P)`, whether the next pond's picture is bought or there is no next pond; its rule 13 area list and states; Buy ticket and Fly commands with outcome events and refusal reasons |
| Shop (Jane) (`design/gdd/shop-jane.md`, Approved 2026-12-19, Alpha) | Hard for Jane | Stock by tab with prices and card states (its States); `max_line_qty`; "vs equipped" lines; `stock_opened` (its rule 14); Buy and cancel commands with outcome events, which create and remove Deliveries & Drop Box rule 12 lines |
| Multiplayer (`design/gdd/multiplayer.md`, Approved 2026-12-20, Alpha) | Hard for Jordan. **Provisional** | `session_code()`; the roster; join and leave events; Go Fishin'? (open the pond, then the invite overlay), Close the pond and Send home, with outcome events; per-friend mute, set locally (its Formula 8); whether co-op is available (its rule 2); Turn & Burn's host meaning and a guest's Bounce (its rule 7) |
| ADR-0002 (`docs/architecture/`) | Hard | Decision 4: `Session.request` returns nothing; outcome events; `session_defer_commands` |

### What needs this system

| System | Type | What it uses |
|---|---|---|
| Deliveries & Drop Box | Hard from the Vertical Slice (its rule 15: the phone replaces the dock stand) | The phone calls the same operations as the stand |
| Fishing Log & Unc | Hard for Unc's presentation | Unc's screen, the Ask Unc request, the texts for its milestones |
| HUD & Catch Banner | Soft | Three milestone banners become Unc texts; the peek |
| Audio | Soft | The phone's cues on the Phone & UI bus |
| Main Menu & Intro | Soft | The Weather Report mirrors Help |

### Not dependencies

Casting & Tangle, Bite Timing, Shade Sweet Spots, Hunger, Munchies & Drunk (its blackout only means no wake texts), Player Controller, Fish Database & Spawn Tables (reached through the log and Economy), Gear & Item Database (through the shop), Retro Rendering (the phone draws on the UI layer, ADR-0011), Scene Flow & Loading (reached only through forced exits), Cosmetics.

### Bidirectional check and owed edits

Settings & Input, Day, Night & Sleep, Economy, Deliveries & Drop Box, Fishing Log & Unc, Strains & Unlock Chain, Interaction (E), Main Menu & Intro, HUD & Catch Banner, Save/Load and Audio already list this system, each as *not designed*. Inventory & Storage and Reel-in Needle do not list it. Systems index row 25 lacks Strains & Unlock Chain, Inventory & Storage, Save/Load, Reel-in Needle and HUD & Catch Banner. Owed edits, for each document's owner (none made by this GDD):

1. **HUD & Catch Banner**: rule 12, from the Vertical Slice `rarity_completed`, `story_unlocked` and `title_raised` are Unc texts, not banners; `pond_completed` and `area_completed` keep their banner. Reserve a corner for the peek. Optionally add the Dock Menu context to rule 5 so a peek can show there (Edge Cases). Its Open Question 7 is answered (rule 6, rule 21).
2. **Deliveries & Drop Box**: its Open Question 4 is answered (the box icon and the wake texts). Expose the per-player waiting signal and payout total; a "too late" refusal after the overnight starts.
3. **Fishing Log & Unc**: its Open Question 2's request shape is confirmed (rule 10 here), and rule 11's field list adds the reachable ponds, which its Interactions row already names; milestones are presented as Unc texts (rule 21).
4. **Strains & Unlock Chain**: its Open Question 1 is confirmed (the phone passes `highest_unlocked_tier`); `strain_unlocked` also sends The Guy's text.
5. **Main Menu & Intro**: its Open Question 6 is answered (Main Menu & Intro keeps the help file).
6. **Settings & Input** and **ADR-0005**: add the transition Gameplay → Phone on `use` of the Computer (FishMail).
7. **Day, Night & Sleep**: its Open Question 7 is confirmed (the phone is the clock).
8. **Interaction (E)**: the Computer row is confirmed, usable by several players at once.
9. **Save/Load**: the phone registers no section; Turn & Burn's guest meaning ("Bounce") goes to Multiplayer.
10. **Audio**: its Open Question 7 is answered (Visual/Audio Requirements lists the cues). Adopt `buzz_ok` (Visual/Audio Requirements) in its load check beside `soft_ok` and `warn_ok`, and name the cue ids `text_buzz`, `getting_late` and `last_call` in its cue table.
11. **Inventory & Storage**, **Reel-in Needle** and **Chill Meter & Smoking**: list this system as a soft reader.
12. **Pond & Area Travel and Multiplayer** (Approved 2026-12-20) **and Shop (Jane)** (Approved 2026-12-19): provide the provisional interfaces above, each with outcome events (rule 5), and list this system. **Multiplayer** also renames the guest's Turn & Burn item from "Head home" to **"Bounce"** (its rule 7 and owed edit 15), since "Head home" is Travel's put-in prompt; the hidden-versus-"No signal" wording is settled here as "No signal." with nothing offered. **Shop (Jane)** adds Jane's `stock_opened` text to its rule 14 (this GDD's rule 21).
13. **Economy** (rule 11) and **Deliveries & Drop Box** (rules 10, 11), and **Fishing Log & Unc** (rule 11): where they say an operation "returns" a result or refusal, reword it as an outcome event for the player with the command kind, `request_id` and result or reason (ADR-0002 Decision 4; rule 5 here).
14. **Game brief** (`design/game-brief.md`): Jordan has no code-entry field (joining stays on the main menu); the Computer's FishMail lands on the inbox, not Speed Dial (owner decision 2026-12-19); and its Multiplayer line ("Session code = the host's Steam lobby ID … 'Go Fishin'?' joins") becomes: the code is Multiplayer's short session code, and "Go Fishin'?" opens the player's own pond and the invite overlay (Multiplayer rule 3).
15. **Lost Legends**: its owed edit 11 is taken (rules 10 and 21); its Open Question 4's delivery part is answered (the riddles ride on Unc's `area_completed` text).
16. **Shop (Jane)**: UI Requirements' amount picker reads "with `ui_left` / `ui_right`" only (the keypad does not type amounts, rule 4; owner decision 2026-12-20). *(Applied to Shop (Jane) 2026-12-20.)*
17. ✅ *Taken 2026-12-20 (Travel's Flip Phone Interactions row).* **Pond & Area Travel**: Fly's applied outcome is sent when the press is accepted and carries `held`, `departing` or `dropped` (a press that cancels a held Fly); Travel exposes its trip state (Idle, or Held with its control and target) for Joe to read on open, *(still owed: the Held state also carries the players with a catch in progress, for the held line's [name])* so Joe can show the held line and Stay.

## Visual/Audio Requirements

*`art-director` lens applied against art bible sections 1 to 4 (`design/art/art-bible.md`). Its section 7 (UI/HUD Visual Direction) is not written yet, so typography and icon style wait for it.*

**Look**

- **The phone** follows the art bible's *UI shape grammar*: two stacked rounded rectangles and a hinge in Phone Silver `#A9B0B5`, a strict rectangular grid on screen, the LCD `#DCE8EE` with ink `#1B2A33`. It is self-lit, pixel-crisp and tiny (the Mood table: "cool LCD rectangle against the muted world still moving behind it"), and it never takes fog, tint, dither or vibrance (*UI palette*, Divergence; *Vibrance rule* 1).
- **Placement**: screen-space, rising from the lower right. The world stays visible and undimmed beside it, because the player watches the water while texting (*Principle 3: Read the Water First*); the phone never covers the centre of the screen, where FISH ON and the needle are: at UI scale 150% and 1280 × 720 the handheld's drawn rectangle does not contain the screen centre (640, 360). FishMail, used at the Computer, may.
- **Animation**: opening rises and flips the lid in about 0.2 s (a two- to three-frame hinge, *Principle 1: Budget Charm, Built to Show*); closing folds in about 0.15 s. Input never waits for either (Game Feel). A forced exit skips both.
- **The peek**: the closed phone's small outer screen in a HUD corner, showing the sender and about 18 characters in LCD ink, on a Plate so it reads over any sky.
- **Semantic marks**: rarities on Unc's and Jimmy's pages use the semantic colour chip plus pips and the printed word, and a Lost Legend its photo frame (*Colourblind backups*); money is Label Cream with `$`; unread is an envelope glyph with a number; the box icon is a mailbox with its flag up and the word "Box". Nothing is carried by colour alone.
- **FishMail**: a parody of an early-2000s webmail: grey frames, a blue header bar and its own fish logo. It is Gmail-style in layout only: no real company's logo, colours or name appear.
- **Voicemail pages**: a small cassette glyph and the contact's name.

**Sound** (all on the Phone & UI bus; Audio owns the mix; answers Audio Open Question 7)

| Event | Cue |
|---|---|
| Open, close | A plastic clamshell snap, open and shut |
| Focus move, pick | Keypad beeps, a different tone per key, like DTMF |
| Picking a live contact | A short ring, then a pickup click |
| Picking a voicemail contact | Ringback, then the voicemail beep |
| A text arrives | A two-pulse vibrate buzz and a short two-note text tone |
| A confirmed sale or payment | A small register "cha-ching" |
| A refusal | A soft blip, never a harsh buzzer (Audio: comic, never punishing) |

The buzz must be quieter than Day, Night & Sleep's warning chimes, so a midnight warning always wins over a text. Audio's `warn_ok` compares a chime with the night bed, not with another cue, so this GDD defines its own check for the load check to run: `buzz_ok = peak_db(text_buzz) < min(peak_db(getting_late), peak_db(last_call))`, using Audio's `peak_db` (file and cue volume, before any bus; both cues are on the Phone & UI bus, so the bus cancels). Audio owes the check and the cue ids (Dependencies, owed edit 10). Like everything on Phone & UI, the phone's cues are never ducked by a cover nor muffled by YAK LOCKED (Audio rules 14 and 17). A choice of ringtones is out of scope at Alpha (Open Questions).

## Game Feel

- **Instant in, instant out.** The Phone context starts the step `phone` is pressed, and the first page takes input that same step; the flip is decoration and never blocks.
- **Every input answers within one frame**: the focus moves and the key beeps (within Audio's latency budget). In solo an operation's outcome arrives the same step (the next frame with `session_defer_commands` on), so no spinner is seen; a "…" shows only while Waiting lasts past one frame, in practice in co-op.
- **Short paths, every press counted** (focus moves included; default focus as rule 4). The Guy: 3 (`phone`; `ui_accept` on Speed Dial; `ui_accept` on 1). Any contact: at most 6 on a keyboard or gamepad (Jordan, the farthest key on the 3 × 2 grid: `phone`, accept, right, right, down, accept), or `phone` and 2 clicks with the mouse. A full-stringer Quick Sell: 8 (`phone`, accept, right to Jimmy, accept, accept on Select all, down to Quick Sell, accept, accept on the confirm, whose default is Confirm). Jimmy's page has **Select all**.
- **Fiddly but fast**: it should feel like snapping a 2008 flip phone open between casts. One confirm per money action, never two.
- **A glanceable peek**: the sender is readable in under a second, and the peek never takes focus or input.
- **Playtest questions** (not automatable): does a peek during a bite distract enough to cost a hook-set, and is 3.0 s enough to read it; does the junk nudge read as a joke rather than nagging.

## Tuning Knobs

*Advisory at the `standard` tier; added after the first design review. All live in the phone's data file.*

| Knob | Default | Safe range | What it changes | Source |
|---|---|---|---|---|
| `guy_nudge_junk_count` | 3 | 1–10 | How soon The Guy nudges a sober player catching junk; lower nags, higher arrives too late | Formula 2 |
| `peek_hold_s` | 3.0 s | 1.5–6.0 | How long a peek is readable; shorter risks unread texts, longer keeps a corner busy | Formula 3 |
| `peek_slide_s` | 0.2 s | 0.1–0.5 | The peek's slide in and out; above 0.5 feels sluggish | Formula 3 |
| `peek_queue_max` | 3 | 2–5 | Peeks queued before a "+n more texts" summary; 2 is the minimum for a peek and its summary | Formula 3 |
| `inbox_cap` | 40 | 10–100 | Texts kept per player in memory | Formula 4 |
| `order_max_steps` | 20 | 1–100 | The order stepper's ceiling (20 × 500 mg = 10 g) | Formula 5 |
| `request_timeout_s` | 5.0 s | 2.0–15.0 | How long a page waits for an answer before "No answer. Try again." | Formula 6 |

## UI Requirements

- **Surfaces**: the handheld phone (Home, Speed Dial, six contact pages, Texts and its threads, Menu, Turn & Burn's confirm, the Weather Report, voicemail), the FishMail skin of the same pages, and the HUD peek.
- **Size**: the handheld and FishMail panels each fit within `ui_max_panel_width` × `ui_max_panel_height` (853 × 480 px at UI scale 150%; Settings & Input Formula 5). Text fields leave about 30% room for longer translations, and wrap rather than clip.
- **Input**: `ui_up`, `ui_down`, `ui_left`, `ui_right`, `ui_accept` and `ui_cancel` on keyboard and gamepad, plus mouse hover and click. Lists scroll with `ui_up` / `ui_down` and the wheel; the amount stepper uses `ui_left` / `ui_right` and repeats while held (Settings & Input's echo). Every action is reachable with each device alone.
- **Layer and focus**: ADR-0011's `SCREENS` layer and its `ScreenBase` focus contract, with its dual focus: keyboard focus and mouse hover are separate and drawn in different styles, `ui_*` moves from the focus, and a click takes the focus (rule 4). The peek is HUD-passive: it takes no click and no focus.
- **Accessibility floor**: nothing by colour alone (Visual/Audio); text readable from UI scale 80% to 150%, at the minimum size the art bible's section 7 sets; Unc's long list usable on a gamepad at 150% (Fishing Log & Unc UI Requirements). Screen-reader support through AccessKit (Godot 4.5 and later) is an Open Question.
- **A UX spec is needed before stories**: `/ux-design` for the Flip Phone (every handheld page, Unc's screen included, as Fishing Log & Unc asks), FishMail's layout, and the peek's corner and timing against the HUD's bands.

> **📌 UX Flag — Flip Phone & FishMail**: this system has UI requirements. In Pre-Production, run `/ux-design` for the phone, FishMail and the peek before writing epics. Stories that reference this UI should cite `design/ux/flip-phone.md`, not this GDD.

## Cross-References

| Document | Section | What this GDD takes from it |
|---|---|---|
| `design/game-brief.md` | Menus; Home (Computer); The Pond ("go smoke somethin'"); Multiplayer; Build order | The six contacts and their jobs, the Menu page's three items, FishMail on the Computer, the junk text, the session code and "Go Fishin'?", the slice needing The Guy, Jimmy and Unc |
| `design/gdd/settings-input.md` | Rules 1, 5, 7, 17 to 20; the contexts table; Formula 5 | The actions, the Phone context, forced exits, the active device, the panel size limits |
| `design/gdd/day-night-sleep.md` | Rules 1 to 4, 6 and 8; Formula 3; Open Question 7 | `time_of_day`, `day_number`, `is_night`, the midnight grace, the wake; the phone as the clock |
| `design/gdd/economy.md` | Rules 5 to 11; Formulas 3 to 6 | Quick and full prices, the appraise fee, strain, shop and ticket prices |
| `design/gdd/deliveries-drop-box.md` | Rules 8 to 15; Open Question 4 | Order, cancel, Jane's lines, the waiting signal, the stand being replaced |
| `design/gdd/strains-unlock-chain.md` | Rules 8 to 10 and 12; Open Question 1 | The `catalogue` display states, `highest_unlocked_tier`, `strain_unlocked`, the effective tier |
| `design/gdd/fishing-log-unc.md` | Rules 9 to 12; Visual/Audio; Open Questions 1 and 2 | Unc's screen, Ask Unc's request, the stories, the milestone events |
| `design/gdd/inventory-storage.md` | Rule 3; Formula 3 | The stringer; `gram_step_mg` |
| `design/gdd/reel-in-needle.md` | Rule 8; the phone edge case | `fish_landed` for junk; the needle sweeps on while the phone is open |
| `design/gdd/interaction.md` | Rules 2 and 7 | The Computer row, "Check FishMail" |
| `design/gdd/main-menu-intro.md` | Rules 16 and 19; Open Question 6 | The shared help file; joining from the main menu only |
| `design/gdd/save-load.md` | Rules 5, 7, 10 and 15 | Turn & Burn's save and its notice; guests never save; joining from the main menu only |
| `design/gdd/hud-catch-banner.md` | Rules 5, 12 and 13; Open Question 7 | Milestone and unlock banners, no HUD clock, the peek's place |
| `design/gdd/audio.md` | Rules 1, 14 and 17; `peak_db`; Open Question 7 | The Phone & UI bus, no duck or muffle, `peak_db` for `buzz_ok` |
| `design/gdd/pond-area-travel.md` (Approved 2026-12-20) | Rules 10 and 13; States | Joe's area states, Fly's limits and refusals, "Head home" as the put-in prompt |
| `design/gdd/shop-jane.md` (Approved 2026-12-19) | Rules 1, 7 to 10 and 14; States | Jane's card states, amounts and `max_line_qty`, `stock_opened` |
| `design/gdd/multiplayer.md` (Approved 2026-12-20) | Rules 2, 3, 7, 8 and the voice rule; States | Jordan's page: Go Fishin'?, the roster, Close the pond, Send home, mute; "No signal" without Steam; a guest's leave |
| `design/gdd/fish-database-spawn-tables.md` | Junk on 40% of sober casts | Formula 2's reasoning |
| `design/art/art-bible.md` | Sections 1 to 4 | The phone's shape, the LCD and UI palette, colourblind backups, no vibrance on UI |
| `design/gdd/lost-legends.md` | Rule 11 | `legend_route` for Ask Unc; the riddles in Unc's `area_completed` text |
| ADR-0002, ADR-0003, ADR-0005, ADR-0008, ADR-0011, ADR-0012, ADR-0015 (`docs/architecture/`) | ADR-0002 Decision 4 | `Session.request` returns nothing, outcome events, `session_defer_commands`, and game time; per-player event payloads; the contexts; the 20 KB player record; the `SCREENS` layer and `ScreenBase`; Steam lobby and invite behaviour NOT SOURCEABLE |

## Acceptance Criteria

*`qa-lead` lens applied. Story types: **Logic** and **Integration** need automated gdUnit4 tests (Integration against fakes where a dependency is not built); **UI** and **Visual** need a retained screenshot in `production/qa/evidence/` (Visual also a lead sign-off).*

**Opening and navigating**

- **AC-1** (Integration, rule 1) — **GIVEN** Gameplay with `fish` held for 0.5 s, **WHEN** `phone` is pressed, **THEN** the context is Phone that step, `fish` sends *cancelled* and not *released*, and Home shows; **WHEN** 10 s pass, **THEN** `time_of_day` has advanced 0.1667 h (± 0.01).
- **AC-2** (Integration, rules 1, 2) — **GIVEN** Gameplay, **WHEN** `menu` is pressed, **THEN** the phone opens on its Menu page; **WHEN** `menu` is pressed again, **THEN** Gameplay resumes.
- **AC-3** (Logic, rules 2, 3) — **GIVEN** the phone opened with `phone` and The Guy's page showing, **WHEN** `ui_cancel` is pressed twice, **THEN** Home shows, and a third press closes the phone; **WHEN** `phone` is pressed on The Guy's page instead, **THEN** the phone closes that step; **WHEN** it is opened again with `phone`, **THEN** Home shows, not The Guy.
- **AC-4a** (Integration, rule 2, edge case) — **GIVEN** no catch in progress and an order's Confirm showing, **WHEN** the clock reaches 24.0, **THEN** the overnight starts and the phone is closed that step, no order line exists and the cash is unchanged.
- **AC-4b** (Integration, rule 2, edge case) — **GIVEN** a catch in progress and The Guy's page open, **WHEN** the clock reaches 24.0, **THEN** the phone stays open; **WHEN** an order is confirmed during the grace, **THEN** its line exists and arrives at that overnight's wake; **WHEN** the catch ends (or `midnight_grace_s` passes), **THEN** the overnight starts and the phone closes that step.
- **AC-5** (UI, rule 4) — **GIVEN** Home with focus on Speed Dial, **WHEN** the mouse hovers Menu, **THEN** Menu shows the hover style and Speed Dial keeps the focus style; **WHEN** `ui_down` is pressed, **THEN** the focus moves from Speed Dial to Texts (not from Menu); **WHEN** Texts is clicked, **THEN** Texts opens; **GIVEN** each page of rule 4's default-focus list, **WHEN** it opens, **THEN** the focus is on the named item. Screenshot.
- **AC-6** (Logic, rule 4) — **GIVEN** the phone open, **WHEN** the digit keys 1 to 6 are pressed, **THEN** the page and the focus are unchanged.
- **AC-6b** (Logic, rule 4) — **GIVEN** Home, **WHEN** keypad key 5 is clicked, **THEN** its beep plays and the page and focus are unchanged; **GIVEN** Speed Dial, **WHEN** keypad key 2 is clicked, **THEN** Jimmy's page opens; **GIVEN** The Guy's stepper at 3, **WHEN** keypad key 9 is clicked, **THEN** it still reads 3.
- **AC-7** (Integration, rule 5) — **GIVEN** Jimmy's page with cash $0.00, **WHEN** `cash_changed` brings it to $5.00, **THEN** the page reads $5.00 within one frame.
- **AC-8** (Integration, rule 5, Formula 6) — **GIVEN** solo with `session_defer_commands` on, **WHEN** a Quick Sell is confirmed, **THEN** the page is Waiting after `request` returns and shows no result, and it shows the result only when Economy's applied outcome event for that `request_id` arrives the next frame; **GIVEN** solo with defer off, **THEN** the outcome raised inside the call is caught and the result shows that same step; **GIVEN** an outcome for a different `request_id`, **THEN** the page stays Waiting; **GIVEN** no outcome (a fake that drops the command), **WHEN** `request_timeout_s` passes, **THEN** the page reads "No answer. Try again." and takes input; **GIVEN** Waiting, **WHEN** `phone` is pressed, **THEN** the phone closes and the later outcome changes no page. *Alpha:* **GIVEN** co-op over a fake transport with 200 ms latency, **WHEN** a guest confirms a Quick Sell, **THEN** "…" shows, `ui_accept` is ignored until the outcome, the host's Economy has sold the selection exactly once, and the result line shows.

**Home and Speed Dial**

- **AC-9** (UI, rule 6, Formula 1) — **GIVEN** `time_of_day` 16.67, day 3, cash 123,456 cents, 2 unread texts and a waiting payout, **THEN** Home shows "4:40 PM", "Day 3", "$1,234.56", the envelope with 2 and the "Box" mailbox; **GIVEN** nothing waiting, **THEN** no box icon shows. Screenshot both.
- **AC-10** (UI, rule 7) — **GIVEN** Speed Dial, **THEN** it lists 1 The Guy, 2 Jimmy, 3 Joe, 4 Jane, 5 Unc and 6 Jordan with unread badges; **WHEN** a live contact is picked, **THEN** the ring cue plays and its page shows that same step. Screenshot.

**The Guy, Jimmy, Unc**

- **AC-11** (Integration, rule 8, edge case) — **GIVEN** a new game, **WHEN** The Guy's page opens, **THEN** only the Teased Reggie row shows, reading "0 / 3".
- **AC-12** (Integration, rule 8, Formula 5) — **GIVEN** Reggie unlocked and cash $100.00, **WHEN** 6 steps of flower are ordered and confirmed, **THEN** `order_strain` is called once with 3,000 mg, cash is $70.00 and a pending "3 g Reggie flower" line shows; **WHEN** its Cancel is confirmed, **THEN** cash is $100.00 and the line is gone.
- **AC-13** (Integration, rule 8, edge case) — **GIVEN** cash $5.00 and an order priced $30.00, **WHEN** it is confirmed, **THEN** the page reads "Not enough cash", no line exists and the stepper still reads 6.
- **AC-14** (Integration, rule 8, edge case) — **GIVEN** The Guy's page open with Reggie Teased, **WHEN** `strain_unlocked` for Reggie arrives, **THEN** Reggie shows Unlocked, Home Grown shows Teased and the focus is on the same row.
- **AC-15** (Integration, rule 9) — **GIVEN** a stringer of a fresh Common (quick $1.00), junk ($0.10) and a spoiled Uncommon (quick $3.00), **WHEN** Select all and Quick Sell are confirmed, **THEN** cash rises by $4.10, the stringer is empty, `fish_sold` is sent twice (not for the junk), and the result line reads $4.10.
- **AC-16** (Integration, rule 9, edge case) — **GIVEN** a fresh Rare focused and cash at least the fee, **WHEN** Appraise is confirmed, **THEN** the fee is taken and the row shows "Drop Box: $X" equal to Economy's full price; **GIVEN** junk, a spoiled fish or an appraised fish focused, **THEN** Appraise is greyed with "Nothing to appraise".
- **AC-17** (Integration, rule 10) — **GIVEN** the home pond, tier 1, the next picture not bought and night, **WHEN** Ask Unc is pressed, **THEN** the Fishing Log receives exactly `{P, home pond, 1, not bought, true, [home pond], none}` and the returned line shows; **GIVEN** a fake Lost Legends whose `legend_route(P, home pond)` is Ice Cream Cast, **THEN** the request's last field is Ice Cream Cast.
- **AC-18** (UI, rule 10) — **GIVEN** Unc's page, **THEN** it shows the title, the totals, Ask Unc, the rows, and a Stories list holding only the player's unlocked stories. Screenshot.

**Alpha contacts and voicemail**

- **AC-19** (Integration, rule 11; Alpha) — **GIVEN** a fake Travel with one area in each of current, owned, for sale and locked, **THEN** each shows its state, and the locked one reads "Log all 36 in [area]"; **WHEN** Buy is confirmed, **THEN** Travel receives exactly one command; **GIVEN** the player in the kayak on home water, **WHEN** Fly is picked on an owned area, **THEN** "Get out first" shows and no command is sent; **GIVEN** a fake host refusal, **THEN** its reason shows. **GIVEN** a fake Travel that holds the trip, **WHEN** Fly is confirmed, **THEN** the held line and Stay show and no "No answer" appears after `request_timeout_s`; **WHEN** Stay is picked, **THEN** Travel receives one more Fly, its `dropped` outcome returns the item to Fly within one frame, and no "No answer" appears. **GIVEN** a fake Travel already Held by a Fly when Joe opens, **THEN** the held line and Stay show. **GIVEN** it Held by a Map Go, **THEN** every Fly is dimmed with the held line and picking one sends nothing. **GIVEN** a guest On foot at home, **THEN** Fly reads "[host] picks the pond", dimmed, and picking it sends nothing, also while the host's trip is Held. **GIVEN** a Fly held to area A and area B owned, **THEN** B's Fly is dimmed and picking it sends nothing. **GIVEN** players in slots 2 and 3 with a catch in progress, **THEN** the held line names slot 2's player, and slot 3's after slot 2's catch ends. **WHEN** Fly is picked on an owned area, **THEN** a Confirm opens with the focus on **Not yet**; **WHEN** Stay is picked, **THEN** no Confirm opens and Fly is sent at once.
- **AC-20** (Integration, rule 12; Alpha) — **GIVEN** a fake Shop with an item in each of its seven card states across 3 tabs, **THEN** each card shows its state's text; **WHEN** an In stock item is bought, **THEN** a Deliveries & Drop Box line exists; **WHEN** it is cancelled, **THEN** its `paid` is refunded; **GIVEN** beer with 97 on order and `max_line_qty` 99, **THEN** the amount stepper stops at 2; **WHEN** the fake emits `stock_opened`, **THEN** Jane texts the player once.
- **AC-21** (Integration, rule 13; Alpha) — **GIVEN** a fake Steam signed in and a solo game, **WHEN** "Go Fishin'?" is picked, **THEN** Multiplayer receives exactly one command; **GIVEN** the fake now hosting with code C and one guest, **THEN** Jordan's page shows C, Copy puts C on the clipboard, the roster lists both players each with a mute, Close the pond and Send home show, and the page has no text-entry field; **GIVEN** the same page on the guest, **THEN** it shows C and the roster with mute, and no Close the pond, Send home or "Go Fishin'?"; **GIVEN** Steam signed out, **THEN** the page reads "No signal." and offers nothing. **GIVEN** a fake Steam signed in but in offline mode, **THEN** "No signal." shows. **WHEN** the host picks Send home beside a guest, **THEN** a Confirm opens with the focus on **Not yet**; **WHEN** "Go Fishin'?" or Close the pond is picked, **THEN** no Confirm opens and the command is sent at once.
- **AC-21b** (Integration, rule 13, Formula 6; Alpha) — **GIVEN** a stubbed lobby that takes 8 s to open, **WHEN** "Go Fishin'?" is picked, **THEN** "Opening…" shows until `pond_opened` and no "No answer" appears. **GIVEN** a stubbed lobby that never opens, **WHEN** `open_timeout_s` passes, **THEN** "Couldn't open the pond. Try again?" shows and the page takes input. **GIVEN** the phone closed and reopened while Opening, **THEN** Jordan shows "Opening…", not "Go Fishin'?".
- **AC-22** (Integration, rules 14, 25; Vertical Slice) — **GIVEN** the Vertical Slice build, **WHEN** Joe, Jane or Jordan is picked, **THEN** the ringback plays, the voicemail page shows with Back, and no request is sent; **AND** the home scene holds no dock stand (Deliveries & Drop Box rule 15).

**Menu page**

- **AC-23** (Integration, rule 15, edge cases) — **GIVEN** a guest in co-op (fake, Alpha), **THEN** the item reads "Bounce"; **GIVEN** Turn & Burn picked, **THEN** the confirm's focus is on Not yet, and Not yet changes nothing; **WHEN** it is confirmed, **THEN** `save_load.turn_and_burn()` is called once directly, no `GameCommand` is sent, and the main menu follows; **GIVEN** a catch in progress, **THEN** the confirm includes the fish line; **GIVEN** a failing save (fake), **THEN** the phone stays on its Menu page under the notice and Try again saves again; **GIVEN** a slow save (fake, 10 frames), **WHEN** `phone` is pressed while Saving, **THEN** nothing happens.
- **AC-24** (Integration, rule 16) — **GIVEN** the Menu page, **WHEN** Tackle-box is picked, **THEN** Settings opens; **WHEN** Settings is backed out of, **THEN** the Menu page shows.
- **AC-25** (UI, rule 17) — **GIVEN** `interact` rebound to F, **THEN** the Weather Report lists F; **WHEN** the gamepad is used, **THEN** pad glyphs show that same step; **GIVEN** a help file of 5 tips, **THEN** those 5 show in file order. Screenshot.

**Texts**

- **AC-26** (Logic, rules 18, 20) — **GIVEN** events for P1 and P2, **THEN** each inbox holds only that player's texts; **WHEN** a thread is opened, or its sender's contact page, **THEN** its texts are marked read; **WHEN** a text's link is picked, **THEN** only navigation happens and no request is sent.
- **AC-27** (Logic, rule 18, Formula 4) — **GIVEN** texts in the inbox, **WHEN** the player chooses Turn & Burn and then Repack, **THEN** the inbox is empty, and Save/Load holds no phone section.
- **AC-28** (Integration, rule 19, Formula 3) — **GIVEN** the phone closed and the HUD drawn, **WHEN** a text arrives, **THEN** the buzz plays once and the peek is readable for 3.0 s after a 0.2 s slide (± 1 frame); **GIVEN** the phone open, **THEN** no peek shows and the badge rises by 1; **GIVEN** Cutscene / Loading, **THEN** no peek shows until Gameplay returns, and then it peeks.
- **AC-29** (Integration, rule 21) — **GIVEN** each event in rule 21's table, **THEN** exactly one text from the named sender reaches that player; from the Vertical Slice `rarity_completed`, `story_unlocked` and `title_raised` raise no HUD milestone banner, `pond_completed` raises both the banner and the text, and `strain_unlocked` raises The Guy's text and the HUD unlock banner. **GIVEN** (Alpha) a live `area_completed(north_east)` with a fake Lost Legends, **THEN** exactly one Unc text arrives and it carries the 4 riddle ids of `legend_riddle_ids(north_east)`; **GIVEN** a load where the area is already complete, **THEN** no text is sent.
- **AC-30** (Integration, rule 21, edge cases) — **GIVEN** a waiting payout of $12.34 and an arrived strain, **WHEN** the player wakes, **THEN** Jimmy's text naming $12.34 arrives before The Guy's; **GIVEN** a blackout wake, **THEN** no wake text is made.

**FishMail and time**

- **AC-31** (Integration, rules 22, 23) — **GIVEN** the Computer, **THEN** its prompt reads "Check FishMail"; **WHEN** it is used, **THEN** the Phone context opens in the FishMail skin on the inbox, with the same texts as the handheld; **WHEN** `phone` is pressed, **THEN** Gameplay resumes with the player at the Computer; **GIVEN** two players using it at once, **THEN** each has their own view.
- **AC-32** (Logic, rule 24, Formula 1) — **GIVEN** `time_of_day` 6.0, 12.5, 16.67, 23.999 and 24.0, **THEN** the clock reads 6:00 AM, 12:30 PM, 4:40 PM, 11:59 PM and 12:00 AM; **GIVEN** 7.0 − 1e-7, **THEN** 7:00 AM; **GIVEN** day 10,000, **THEN** "Day 9,999+".

**Formulas**

- **AC-33** (Logic, Formula 2) — **GIVEN** Sober, the pond's Commons logged and `guy_nudge_junk_count` 3, **WHEN** junk, a Common, junk and junk land, **THEN** exactly one nudge is sent, on the third junk; **WHEN** a fourth junk lands that day, **THEN** none; **WHEN** `day_started` fires and three more junk land, **THEN** one more; **GIVEN** the Commons not logged, or under this pond's Reggie, **THEN** junk is not counted; **GIVEN** another pond's strain, **THEN** it is; **GIVEN** the nudge fires with none of this pond's strains in the Cooler, **THEN** the text is the "hit me up" line with an Open The Guy link; **GIVEN** a nudge already sent today, **THEN** `junk_count` stays 0 on further junk.
- **AC-34** (Logic, Formula 3) — **GIVEN** 4 texts in one step at the defaults, **THEN** the peeks are 2 singles and "+2 more texts", 10.2 s in all (± 1 frame); **GIVEN** `game_time_paused` true for 5 s mid-peek (a fake, or solo's gamepad-disconnect pause during Gameplay; Settings & Input Edge Cases), **THEN** the peek's timer is frozen for those 5 s; **WHEN** the phone opens, **THEN** the queue is empty.
- **AC-35** (Logic, Formula 4) — **GIVEN** `inbox_cap` 40 and 40 texts of which 5 are read, **WHEN** a text arrives, **THEN** the oldest read text is removed and the length is 40; **GIVEN** all 40 unread, **THEN** the oldest text is removed.
- **AC-36** (Logic, Formula 5) — **GIVEN** `gram_step_mg` 500, **THEN** 6 steps make 3,000 mg; **GIVEN** the stepper at 1, **WHEN** `ui_left` is pressed, **THEN** it stays 1; **GIVEN** it at 20, **WHEN** `ui_right` is pressed, **THEN** it stays 20.

**Look, feel and sound**

- **AC-37** (UI, UI Requirements) — **GIVEN** UI scale 150% at 1280 × 720, **THEN** the handheld and FishMail panels are each at most 853 × 480 px and fully on screen, **AND** the handheld's rectangle does not contain (640, 360); **GIVEN** a pseudo-locale 30% longer, **THEN** no text clips. Screenshots.
- **AC-38** (Visual, Visual/Audio) — **GIVEN** the player Zonked, **THEN** every pixel inside the phone panel's rectangle equals the Sober capture's (exact match: UI takes no vibrance, fog or tint), the world beside it has the same mean luminance as the same frame with the phone closed (± 1%), and rarity rows show pips and the word. Screenshot and lead sign-off.
- **AC-39** (Integration, Game Feel) — **GIVEN** Gameplay and the default focus of rule 4, **WHEN** scripted presses are counted, focus moves included, **THEN** The Guy's page is reached in 3, Jordan's in 6, and a full-stringer Quick Sell is done in 8.
- **AC-40** (Config/Data, Visual/Audio) — **GIVEN** the shipped cues, **WHEN** the load check runs, **THEN** `buzz_ok` holds: `peak_db(text_buzz)` is below both `peak_db(getting_late)` and `peak_db(last_call)`; **GIVEN** a buzz at the chimes' peak, **THEN** it fails.

**Gaps found by the `qa-lead` lens:** every rule and formula has a criterion. Not testable, and moved to Game Feel's playtest questions: whether a peek costs hook-sets, whether 3.0 s is enough to read, whether the nudge reads as a joke. Screen-reader support is not covered (Open Questions). The Alpha criteria (AC-8's co-op part, AC-19 to AC-21) run against fakes until Pond & Area Travel, Shop (Jane) and Multiplayer exist.

## Open Questions

| # | Question | Owner | Target |
|---|---|---|---|
| 1 | **Digit hotkeys.** Should 1 to 6 speed-dial on the keyboard? It needs new actions in Settings & Input (raw key reads are forbidden, its AC-1). | Settings & Input owner; UX spec | The Flip Phone UX spec |
| 2 | **The words.** Every text, voicemail and Unc milestone line; the nudge's wording; the Teased and refusal lines. | Writer | Vertical Slice |
| 3 | **The peek's corner.** Which corner, and how it sits beside the HUD's bands and the catch banner. | UX spec; HUD & Catch Banner owner | Vertical Slice |
| 4 | **Screen reader.** Should the phone expose its pages through AccessKit (Godot 4.5 and later)? | Accessibility requirements | Pre-Production |
| 5 | **Jordan's lobby.** Whether GodotSteam's invite overlay works on 4.7.2. NOT SOURCEABLE until ADR-0015's transport spike. (Who opens the lobby and whether a solo game always hosts are answered by Multiplayer rule 3: a solo game hosts only after "Go Fishin'?".) | Multiplayer; network-programmer | Alpha (spike first) |
| 6 | ~~**Joe's limits.**~~ Closed 2026-12-19, revised 2026-12-20: Fly only while On foot (any home-level space), host-only in co-op (Pond & Area Travel rule 13; rule 11 here). | — | — |
| 7 | ~~**Jane's stock.**~~ Closed 2026-12-19: Shop (Jane) rules 3, 8 and 9 and its card states (rule 12 here). | — | — |
| 8 | **Seen on the phone.** In co-op, do friends see a player's character holding the phone? | Multiplayer; art-director | Alpha |
| 9 | **FishMail's parody.** Check that the name, logo and layout stay a parody and imitate no real brand. | Art director | Vertical Slice |
| 10 | **Ringtones.** A choice of ringtone in Tackle-box (the brief mentions ringtones). | Owner | After Alpha |
| 11 | **Ask Unc and the next ticket.** A tip that points at the next area's ticket (left open by Fishing Log & Unc Open Question 2). | Writer; Fishing Log & Unc owner | Alpha |
| 12 | **Outcome event names.** Each owner names its applied and refused events and their payload (rule 5's table); a shared shape could go in an ADR-0002 note. *Partly closed 2026-12-20: Multiplayer's are named (rule 5's table).* | Each owner; technical-director | Before the phone's stories |
