# Multiplayer

> **Status**: Approved — second `/design-review` 2026-12-20 (lean, fresh context): APPROVED, 0 blocking; its 6 recommended and 7 nice-to-have items applied after approval with the owner's decision (2026-12-20: the fallback code is the lobby ID plus the pond's 6-symbol code), not re-reviewed. First review 2026-12-20: NEEDS REVISION, 3 blocking, 18 recommended, 9 nice-to-have; all applied the same day with the owner's decisions (public lobby with the code checked on join; Steam offline mode is no co-op) (`design/gdd/reviews/multiplayer-review-log.md`).
> **Author**: owner + design-system (guided, lean)
> **Last Updated**: 2026-12-20
> **Last Verified**: 2026-12-20
> **Implements Pillar**: Pillar 5 (Better With Friends, Whole Alone); Pillar 2 (Chill First, Never Punishing)

## Summary

Multiplayer lets 2–4 friends fish the host's pond together over Steam. The host opens the pond from Jordan on the Flip Phone, friends drop in with a Steam invite or a short code, and anyone but the host can leave at any time without breaking the game. The host's game runs the world and keeps everyone's progress in the host's save. Each player still casts, hooks, reels, smokes, eats and sleeps for themselves. On top of that it adds the friendslop moments: passing a joint between kayaks, bumping and tipping a friend, seeing them YAK LOCKED, and, if they ship, proximity voice and "FISH ON" shouts.

> **Quick reference** — Layer: `Feature` · Priority: `Alpha` · Key deps: `Player Controller; Save/Load (Repack); Scene Flow & Loading; Day, Night & Sleep; every gameplay system (ADR-0015)`

## Overview

Multiplayer is the session layer of the game's drop-in co-op. It decides:

- **who hosts:** a player opens their own pond from Jordan's page on the phone
- **how a friend gets in:** a Steam invite, or a short session code typed into Join a friend on the main menu
- **where a friend appears**
- **what happens when someone leaves or the host stops**

It also settles the co-op rules that other GDDs left provisional:

- whose transition stops the clock
- how a party travels
- where a joining guest stands
- how a guest's press is judged over the network

And it defines the friendslop interactions: passing a joint, kayak bumps and tips, seeing a friend's high, and the optional voice and shouts.

How players are connected is already decided by **ADR-0015 (Accepted)**, and this GDD builds on it rather than repeating it:

- The host's game is authoritative for the world, every roll and every player's saved state.
- Each player's own machine runs their body and their skill moments (cast, hook-set, needle), so co-op feels exactly like solo under lag.
- Every other system keeps its solo rules and its per-player state. Multiplayer adds the rules for when there is more than one player and leaves the code seam to ADR-0015.

Without this system the brief's pitch ("drop-in co-op", the friendslop hooks) has no rules. Every system that already wrote "provisional until Multiplayer" stays solo. It serves **Pillar 5, Better With Friends, Whole Alone** ("co-op adds moments, never requirements"): nothing here is needed to finish the game, and nothing a solo player does changes. It also serves **Pillar 2, Chill First, Never Punishing**: a guest leaving, a dropped connection or a tip into the pond is a comic setback, never lost progress for anyone except what the host had not yet saved.

## Player Fantasy

You and your friends drift together on one pond at dusk, lines out, nobody in a hurry. Someone passes a joint across the gap between two kayaks, someone else paddles in too hot and tips a friend into the water, and everyone laughs while the "YAK LOCKED" sign floats over the one who smoked too much. Then the whole party paddles home before midnight and turns in together. Co-op adds these moments and never asks for them: a friend is something extra on the water, never a requirement to finish anything (Pillar 5).

## Detailed Design

### Core Rules

> **Owner change 2026-12-22 (not re-reviewed):** every pond has the shack, so there are no put-in docks. A guest joins on foot at the `join_point` at every pond, and the host's Go brings guests into the shack on foot (Pond & Area Travel, change of the same date).


Player slots here are numbered 1–4 as the other GDDs number them (slot 1 is the host or the solo player). ADR-0002 numbers the same slots 0–3. Everything a rule below does not mention works exactly as in solo, through each system's own co-op rule.

**The session**

1. **Three roles.** A running game is **Solo**, **Host** or **Guest** (ADR-0015's `Role`). A session holds the host plus at most three guests: `max_players` is 4 (brief; more is out of scope for 1.0). The host is always slot 1. A guest takes the lowest free slot from 2 to 4, and a slot freed by a leave is reused by the next joiner. A slot decides that player's berth, `lie_point`, `bedside_point` and wake point (Player Controller rules 17 and 22; Day, Night & Sleep rule 9). Who a guest *is* comes from their Steam ID (Save/Load rule 12), never from the slot.

2. **Co-op needs Steam.** Opening a pond and joining one both need a signed-in Steam user, Steam online, and a build with co-op on. With no Steam user, or with Steam in offline mode (owner decision 2026-12-20), Jordan's page reads "No signal." with nothing offered (Flip Phone rule 13) and the menu's Join a friend is hidden (Main Menu & Intro Edge Cases; Save/Load: an offline profile has no co-op). Steam offline mode counts as no co-op, exactly as no Steam does; this answers the Multiplayer half of Save/Load Open Question 2 (owed edit 13). Development and test builds also connect over a direct address (ENet, ADR-0015 point 2). That path is never offered to players.

3. **Opening the pond** (owner decision 2026-12-18). A solo game becomes a session only when its player chooses **"Go Fishin'?"** on Jordan's page of the Flip Phone (Flip Phone & FishMail rule 13). This is offered in Gameplay with a save in play. It is not offered as a guest, or while a transition runs.
   - Opening creates the Steam lobby and a session code (rule 4), then opens Steam's invite overlay so the host can invite friends at once. The game carries on without a reload, and the player becomes the Host. Pressing "Go Fishin'?" again while the pond is open only reopens the invite overlay.
   - **The lobby is public** (owner decision 2026-12-20), so the code search can find it (Formula 1). Being listed lets no one in: the join handshake carries the code, and the host refuses a join without it unless the joiner came by a Steam invite or a friend's "Join Game" (rule 6, check 1). A stranger who finds the lobby in a list cannot join without the code.
   - Until then no one can join, so nobody drops into a solo game uninvited.
   - **Outcome events** (Flip Phone rule 5). Each host command from Jordan's page answers the phone with one event for that player and its `request_id`, applied or refused with a reason key:
     - "Go Fishin'?": `pond_opened(request_id, code)` or `pond_open_refused(request_id, reason)`; reasons `steam_failed` ("Couldn't open the pond. Try again?"), `not_host`, `in_transition`.
     - "Close the pond": `pond_closed(request_id)` or `pond_close_refused(request_id, reason)`; reason `not_host`.
     - "Send home": `guest_sent_home(request_id, player)` or `send_home_refused(request_id, reason)`; reasons `not_host`, `not_in_session` (the guest already left).
     - **Opening may take longer than Flip Phone's `request_timeout_s`** (5 s), because creating a Steam lobby and searching for a free code waits on Steam. "Go Fishin'?" is exempt from that timeout: the phone shows "Opening…" until `pond_opened` or `pond_open_refused` arrives (owed to Flip Phone, owed edit 15). Opening has its own bound, `open_timeout_s` (Formula 4): when it passes, the pond is not opened and `pond_open_refused(request_id, steam_failed)` is raised. A second "Go Fishin'?" while Hosting answers `pond_opened` at once with the same code.
   - Jordan's page then shows the code, the roster (each player's name and slot) and two host actions: **"Close the pond"** and **"Send home"** (rule 8).
   - "Close the pond" stops new joins and keeps the guests who are already in. With no guests, closing returns the game to Solo. While closed, the page offers "Go Fishin'?" again, with a new code.

4. **The session code** (owner decision 2026-12-18: Steam invite plus a short code).
   - The code is 6 characters from a 31-character alphabet with no 0/O or 1/I/L, shown as two groups of three, for example **K7P-4QX** (Formula 1).
   - It is made when the pond opens, kept in the Steam lobby's data, and stays the same until the pond closes.
   - Join a friend accepts the code in either case, with or without the dash or spaces. **A raw Steam lobby ID is not a way in** (owner decision 2026-12-20): a lobby ID alone never gets in. In Formula 1's fallback, when the pond could draw no unique-and-findable code, its code is **the lobby ID followed by its drawn 6-symbol code** (owner decision 2026-12-20, second design review). Join a friend finds the lobby by the ID and sends the 6 symbols in the handshake, where check 1 compares them like any code; a lobby list shows the ID but never the 6 symbols.
   - Steam's own invite and "Join Game" on a friend also work without the code, and reach the same join flow.

5. **Joining is from the main menu only** (Save/Load rule 15). A player joins from the title's **Join a friend** (Main Menu & Intro rule 19) or through a Steam invite or "Join Game". Where the player is when they accept an invite decides what happens first:
   - **at the title:** the join starts.
   - **in their own solo game:** a dialog asks "Turn & Burn and join [host]?". Yes runs Turn & Burn (their game is saved), then the join starts from the title. No changes nothing.
   - **a guest in someone's session:** "Leave [host]'s pond and join [new host]?". Yes leaves (rule 7), then joins.
   - **a host with guests:** "End your session and join [new host]?". Yes is the host's Turn & Burn (rule 8), then the join.
   - **a host with no guests:** as in their own solo game: "Turn & Burn and join [host]?". Yes runs Turn & Burn, and the pond closes with it; then the join starts from the title.
   - While connecting, the guest sees "Paddling over to [host]…" with **Cancel**. After `join_timeout_s` with no answer, the join fails with "Couldn't reach [host]. Try again?".

6. **The host decides every join.** The checks run in this order, and the first failure answers. Each refusal returns the guest to the title with that line:

   | # | Check | Line the guest sees |
   |---|---|---|
   | 1 | The code matches this pond's, or the joiner came by a Steam invite or a friend's "Join Game" (owner decision 2026-12-20). The host trusts an invite or Join Game only by a signal it can verify itself (the GodotSteam spike names it, Open Question 4(c)); until one is found, a join without the code is refused unless the joiner is the host's Steam friend. A typed code that finds no lobby gets the same line without reaching any host | "No pond with that code." |
   | 2 | The pond is open | "[host] closed the pond." |
   | 3 | Same game version as the host (ADR-0015 point 7) | "You and [host] are on different versions. Update and try again." |
   | 4 | Not the host's own Steam ID, nor one already in the session | "You're already in this game." (Save/Load Edge Cases) |
   | 5 | Fewer than `max_players` in the session | "[host]'s pond is full (4/4)." |

   Once the host accepts:
   1. The guest gets the lowest free slot.
   2. Their record is restored or created (Save/Load rules 13, 14 and 18; Formula 1 there).
      - The host then sends the guest's game `cosmetic_backfill(player, keys)` with every Cosmetics reward key their record already meets, and each `mount:` key's weight (Cosmetics rule 10). The guest's game adds what it lacks, marked seen, with no banner.
      - Each player's 5 look ids (hat, jacket, kayak, rod, smoke) go to everyone: the joiner's to the others, and everyone's to the joiner (Cosmetics rule 13).
   3. They load the host's current area through Scene Flow's **join** transition: a fade, then the loading screen of the host's area.
   4. They are placed at the join point (rule 9).

   A join that arrives while the host is in a transition, or during the overnight, is accepted and waits. The guest stays on "Paddling over to [host]…", or on the join's cover, until the host's transition finishes or until after the wake-up save (Save/Load rule 18).

7. **A guest can leave at any time.** **Bounce** on their phone (the guest's Turn & Burn item, Flip Phone rule 15), a quit request, a lost connection or being sent home all count as leaving. The guest's game writes no save and returns to the title, or closes for a quit (Save/Load rules 15 and 17). Its settings file and its Cosmetics wardrobe belong to the player, not to a save, and are written as those systems say (Settings & Input rule 15; Cosmetics rules 8–11).
   - The guest's own saves are untouched; they were never read or written (Save/Load rule 15).
   - On the host, their record is copied as they leave (Save/Load rule 16). A catch in progress is dropped. Their body and kayak are removed behind a small splash.
   - Everyone else sees "[name] paddled home." A connection that has sent nothing for `disconnect_timeout_s` counts as left (Formula 4).
   - **A leave the guest's game announces** (Bounce, a quit, a Send home) is applied the moment it reaches the host; only silence waits `disconnect_timeout_s`.
   - A guest who is sent home sees "[host] sent you home." on the title.

8. **The session ends only with the host.**
   - **Turn & Burn or a quit by the host** saves every record, the guests' included (Save/Load rule 17), then ends the session. Every guest returns to the title with "[host] called it a night."
     - Guests keep playing while the host's save notice shows. "Called it a night" is sent when the host's forced exit starts: after the save succeeds, or on Quit without saving, when the guests' unsaved records are lost as in a crash.
   - **If the host's game crashes or its connection drops**, each guest waits `disconnect_timeout_s`. Then they return to the title with "Lost [host]'s pond. Nothing of yours changed." Everything since the host's last save is lost for everyone (Save/Load Edge Cases).
   - **There is no host migration.** The clock, the world and the save all live on the host's machine. This answers Day, Night & Sleep Open Question 5: when the host leaves, the session, its clock and its overnight end for everyone.
   - **"Send home"** (host only, from Jordan's roster) removes one guest as a leave (rule 7). It is the host's answer to a code that reached the wrong person.

9. **Where a guest appears.** A guest who joins outside the overnight is placed On foot beside the current level's one **`join_point`** (ADR-0007), offset sideways by their slot (Formula 9), with their kayak at their own berth. This answers Player Controller Open Question 8, which asked for a join point; the offset is per slot, so two joiners never share a spot.
   - A pond level has a put-in dock and no shack (Pond & Area Travel rule 2). There the `join_point` is on the water and the guest starts in their kayak, placed by Formula 9 like a body on foot (owed to Player Controller, owed edit 4).
   - A guest who joins during the overnight wakes with everyone at their slot's wake point (Day, Night & Sleep rule 9).
   - **First join to this host's save** (this join created the guest's record, Save/Load rule 13; nothing extra is stored): the guest sees a one-time notice: "Fishing at [host]'s: what you catch here stays in [host]'s world. Your looks come home with you." Progress made here never reaches the guest's own saves (brief; Save/Load rule 15). The notice says so before they find out the hard way (Pillar 2).

**Time and the shared day**

10. **One clock, the host's** (Day, Night & Sleep rule 7). A guest's clock follows the host's and never runs backwards (Day, Night & Sleep Edge Cases; Formula 3). In co-op nothing pauses: not Settings, not the phone, not a dock menu, not a lost window focus (Settings & Input rule 17).
    - "Another player is connected" (Settings & Input rule 17) is true while any guest slot is not Free. A Host with the pond open and no guests pauses Settings like Solo.

11. **Transitions and game time in co-op** (owner decision 2026-12-18; answers Scene Flow & Loading Open Question 4 and Day, Night & Sleep Open Question 8). Two kinds of time stop separately:
    - **The world's time** stops only on frames where **every** connected player is in a transition (the Cutscene / Loading context): the clock, shade, the Drop Box and Deliveries, and every world timer. One player's push-off or climb-out never stops the day for the others. A party Travel (rule 13) or the overnight stops it, because everyone is in one.
    - **A player's own game time** stops for that player alone while they are in any transition. This is ADR-0002's per-player stop, named by slot: their Chill meter, Hunger and Munchies, YAK LOCKED and their hit hold. So a loading screen never drains a high or builds the munchies, in co-op as in solo (Chill Meter & Smoking Edge Cases). The cost of a co-op push-off is daylight, never the high.

12. **Sleep, joins and leaves around the overnight** are already decided: everyone sleeps together (Day, Night & Sleep rule 7), and joins and leaves wait for their moments (Save/Load rules 16 and 18). This system only carries them. A player who disconnects stops counting toward "everyone in bed" that frame (Day, Night & Sleep Formula 4).

**Travel**

13. **The host leads, the party follows** (owner decision 2026-12-18; answers Scene Flow & Loading Open Question 5). Everyone is always in the host's loaded level, because the host can only run the level it has loaded.
    - **Anyone can buy; only the host goes** (owner decision 2026-12-18, matching Pond & Area Travel). Any player may buy a pond picture or an area ticket with their own cash, and their own log must meet its rule. The purchase opens it for the host's save, for everyone (Pond & Area Travel; Economy rule 15). Only the host can start a trip: Go on the Map, Head home at a put-in, or Fly from Joe (Pond & Area Travel).
    - **Guests can look and buy, not go.** On a guest's Map or Joe page, Go reads "[host] picks the pond", dimmed (Pond & Area Travel's wording). At a put-in berth, a guest's Head home prompt reads the same, dimmed ("[host] picks the pond").
    - **Everyone goes.** When the host's Travel starts, each guest gets a **forced Travel** to the same destination on their own machine, covering their own screen (Scene Flow rule 16). A host's Map Go records "the usual" for every player it moves, each from their own Cooler if it is their day's first push-off (Home & Dock Menus, owner decision 2026-12-20).
    - **A trip waits for every catch, queued** (owner decisions 2026-12-19 and 2026-12-20, matching Pond & Area Travel). While any player has a catch in progress (from FISH ON until the fish is landed or lost, a tangle included: `catch_in_progress`), the host's Go, Head home or Fly is **queued**: the host sees "[name] has a fish on. Heading out after.", and the trip is held. The host can drop a held trip by pressing the same control again, and an overnight starting drops it (Pond & Area Travel, Edge Cases). While it is held, no player can start a new cast; a cast is refused with "[host]'s heading out". The host broadcasts `trip_held` (on/off) to every player, and a guest's `fish` is refused locally while it is on. A cast whose start reaches the host after the hold began is cancelled by the host, and that guest sees "[host]'s heading out". While held, no waiting line reaches FISH ON (Pond & Area Travel, owner decision 2026-12-20). The trip starts on the first frame no one has a fish on, with no second press. A trip never costs anyone a fish, the party is never split across two levels, and no one can hold a trip off by casting again.
    - **A guest already in a transition** finishes it first, like any forced kind (Scene Flow rule 15). A running push-off or climb-out cutscene is cancelled; a Hold or Reveal finishes, then the Travel runs.
    - **Arrival:** each guest arrives at the destination's entry point for their own slot.
    - **The clock** stops only while everyone is in the Travel (rule 11).

**Every player has the whole loop**

14. **Each player has every step, for themselves.** Every player has:
    - their own line, wait, FISH ON, hook-set window, needle and outcome (Bite Timing rule 17; the host rolls every catch, Fish Database Co-op)
    - their own Chill meter and strain (Chill Meter & Smoking rule 16)
    - their own Hunger, Munchies and Drunk (Hunger, Munchies & Drunk)
    - their own stringer, Cooler, Tackle Box and home storage (Inventory & Storage rule 1)
    - their own wallet (Economy rule 15)
    - their own Drop Box lines and orders (Deliveries & Drop Box rule 16)
    - their own log (Fishing Log & Unc rule 8)

    A friend's catch never fills your log and a friend's smoke never changes your odds.

15. **A guest's hook-set is timed on the guest's screen** (ADR-0015 point 5, owner-confirmed). The guest's 1.5 s window opens when their FISH ON reaches them, and their press is judged on their own screen. The host accepts it if it arrives within the window plus the measured round trip plus `hookset_allowance_s` (Formula 2). A guest on a laggy connection gets the same 1.5 s a solo player gets. Their needle fight and their cast also run on their own machine and send only results to the host (ADR-0015 point 3).

16. **Where Inventory's rules run** (answers Inventory & Storage Open Question 12, adopting its proposal):
    - **On the host, for every player in the session:** landings, keep-the-best, spoilage, the blackout, `take_mg` and `take_food`, and a returning guest's catch-up.
    - **On the player's own machine:** changes a player makes in their own Stash or Tackle Box (moving stacks, equipping gear). They are sent to the host as requests (ADR-0015 point 6) and are always applied before the next wake-up save.

17. **Progress belongs to the host's save** (Save/Load rules 12–18). A guest's log, unlocks, cash and gear in a host's save are theirs, in that save only. They never cross to the guest's own saves or to another host's save (cross-save is out of scope). **The one exception is the Cosmetics wardrobe** (owner decision 2026-12-18): it sits outside every save, so a reward key a guest meets in a host's save is sent to that guest's game and kept there (Cosmetics rules 8–10). It carries no advantage (Cosmetics rule 1).
    - **The messages** (Cosmetics rules 9, 10 and 13): the host sends the guest's game `cosmetic_earned(player, key, weight_lb)` when the guest meets a key (`weight_lb` set for a `mount:` key), `cosmetic_weight(player, entry, weight_lb)` for every trophy the guest lands, and `cosmetic_backfill(player, keys)` with mount weights when their record is restored (rule 6). A landing's `cosmetic_earned` goes in the same message as that landing's events (Cosmetics rule 14). Each player's 5 look ids go to everyone on join and on change.

**Friendslop moments**

18. **Passing a joint: offer, then take** (owner decision 2026-12-18; Chill Meter & Smoking rule 16 leaves who gives, who pays and what a refusal looks like to this system).
    - **Who can pass.** A player whose equipped smoking item is flagged *shareable in co-op* (Rolling Papers; Gear & Item Database) and whose state is On foot, Kayak or In Bed. They need another player within `pass_range_m` whose body is inside `pass_cone_deg` of their aim (Formula 6). For them that friend is a target, with the prompt **"Pass to [name]"** on `interact`. In the kayak this is the one target besides the dock, and "Get out" at a berth wins over it.
    - **Making the offer.** Pressing it sends an offer of the giver's chosen kind (Chill Meter & Smoking rule 4). Nothing is taken yet. The giver sees "Passing to [name]…". The receiver sees **"[giver]'s passing [strain]: E to hit it"** for `pass_offer_s`, whatever they are facing.
    - **One offer at a time.** A giver has one open offer. A receiver sees one; a second giver's offer waits until the first ends.
    - **Taking it.** The receiver presses `interact` while the offer shows. The host then checks the receiver against Chill Meter & Smoking's checks 2, 3, 4 and 7: state, YAK LOCKED, `can_smoke` and the hit gap. A shared hit needs no item and none of the receiver's weed, so checks 5 and 6 do not apply. It also checks that the giver still holds some of that kind.
    - **If every check passes, all of these happen:**
      - **The giver pays:** `take_mg` of the giver's own `grams_per_hit_mg` for their equipped item (Chill Meter & Smoking Formula 2).
      - **The receiver gets the hit:** `apply_shared_hit(receiver, strain, chill_gain, giver)`, where `chill_gain` is what that hit would have given the giver (Chill Meter & Smoking Formula 1 with the giver's strain and item). The receiver's meter rises. The strain takes effect only if the receiver has unlocked it (Chill rule 16), so a passed joint never opens a rarity (Pillar 1).
      - **The giver's own meter does not move.** Puff-puff-pass is the giver's own `smoke` first, then the pass.
      - **The shared hit counts toward the receiver's Munchies as their own hit would** (owed to Chill Meter & Smoking and Hunger, Munchies & Drunk). Otherwise passing back and forth would dodge the Munchies.
    - **If a check fails, nothing is paid and nothing changes.** The giver sees the reason: "[name]'s too baked" (YAK LOCKED), "[name]'s got the munchies", or "Out of [strain]".
    - **If the offer is ignored**, it ends after `pass_offer_s` with "[name] didn't take it."

19. **Giving snacks and weed** (owner decision 2026-12-18: snacks and weed only, never cash or gear; answers Economy Open Question 4 and Inventory & Storage Open Question 9).
    - **How.** From **Stash** (Home & Dock Menus rule 24), which opens only on the dock, a player can **Give** a Cooler stack's contents to a friend within `give_range_m`: food one item per press, weed `give_weed_mg` per press, or what is left if less. The gift goes straight into the friend's Cooler. No accept step is needed, because a gift only ever adds. On the water, sharing is the joint pass (rule 18).
    - **When it is refused**, nothing moves:
      - the friend is beyond `give_range_m`: "[name]'s too far"
      - the friend's Cooler has no room: "[name]'s Cooler is full"
      - the friend has not unlocked that strain: "[name] hasn't earned that one". This keeps Pillar 1: weed of a strain the receiver could not buy themselves never reaches them (Strains & Unlock Chain `unlocked`).
    - **Cash and gear never move between players.** Each player's wallet and gear stay their own (Economy rule 15; Gear: per-player loadouts).

20. **Kayak bumps and tips: bumps only** (owner decision 2026-12-18; answers Player Controller Open Question 6, first half).
    - **There is no tip action.** Only real contact between two kayaks pushes.
    - **The host finds every contact** from the poses it has and computes one push for each kayak (Formula 7). The host tests contacts on the newest state received from each body, not the `remote_interp_delay_s` image; its own body at its current pose. It sends each push to the machine that owns that body, which runs Player Controller's tip test with its own kayak (Formula 6 there; ADR-0015 point 4).
    - **A hard enough ram tips one or both.** A capsize costs what Player Controller rule 20 says (a catch in progress, nothing else), and its grace stops chain-tips.
    - **On foot, players pass through each other** (Player Controller AC-33).
    - **No pushes while boarding.** A kayak that is Boarding, Disembarking or at its berth during a cutscene is not pushed.

21. **Seeing your friends.** Every other player is drawn as a body in their kayak or on foot (art bible Section 5, deferred: a placeholder body). They are smoothed `remote_interp_delay_s` behind (ADR-0015).
    - **Above them:** a **name tag** (Steam name), with a small badge for their Chill state (the five states, Sober to Zonked; Chill Meter & Smoking). YAK LOCKED uses the sign below instead.
    - **While a friend is YAK LOCKED:** a large **"YAK LOCKED"** sign floats over their head and their smoke keeps rising (answers Chill Meter & Smoking Open Question 8 and HUD Open Question 5).
    - **A friend's FISH ON** pops "FISH ON!" over their head for `fish_on_pop_s`.
    - **A friend's line** shows their float where it landed, while their line is out.
    - **Data:** all of it comes from the plain states each system already publishes (Player Controller rule 21, Chill Meter & Smoking rule 17, Bite Timing's per-player events).
    - **Who draws it:** this system draws these world-space markers; the HUD still draws only the local player.

22. ***Should ship:* proximity voice chat.**
    - **Talking:** push-to-talk by default, on the new `push_to_talk` action (owed to Settings & Input rule 1: V on the keyboard, LB on the gamepad; owner decision 2026-12-19), with an open-mic option and a voice volume slider in the Audio tab (owed to Settings & Input).
    - **Distance:** a friend is at full volume within `voice_full_m` and silent beyond `voice_max_m`, fading in between (Formula 8), from where their body is.
    - **Mute:** each player can mute any friend on Jordan's roster.
    - **If it is cut**, friends use Discord and every mechanic still works (alpha milestone, Should Ship).

23. ***Should ship:* "FISH ON" shouts.**
    - **The action:** a new `emote` action (owed to Settings & Input rule 1: T on the keyboard, D-pad up on the gamepad; owner decision 2026-12-19, since D-pad left is `eat`).
    - **What it shouts:** "FISH ON!" while that player has a catch in progress, and "Ayyy!" otherwise. The shout is an audio line, plus a speech bubble over the player's head for `shout_bubble_s`.
    - **Who hears it:** everyone within `voice_max_m`.
    - **Spam guard:** a press within `emote_gap_s` of the last one does nothing.
    - **Where the two actions work:** `push_to_talk` works in every context except Main Menu; `emote` in Gameplay only (owed to Settings & Input, owed edit 11).

**What a guest cannot do**

24. **Guests cannot change the host's session or world beyond their own play.** They cannot:
    - open or close the pond, send anyone home, or see a code other than the host's
    - start a Travel (rule 13; they may buy pictures and tickets)
    - save, Repack or change the host's slot
    - pause anything

    They can do everything a player does for themselves. They fish, smoke, eat, use their own Cooler, Stash, Tackle Box and Drop Box lines, and order from The Guy and Jane with their own cash (host-run, Economy rule 15). They use the shared bed (Day, Night & Sleep rule 7) and use the Map to look and buy.

### States and Transitions

The session state lives on each machine. The host also keeps one state per guest slot.

**This machine's session state**

| State | What it means | Entered from → by | Leaves to → when |
|---|---|---|---|
| **Solo** | No session; one player | Start, Repack; Hosting with the last guest gone and the pond closed | → Opening on "Go Fishin'?"; → Joining from the title |
| **Opening** | Creating the lobby and code | Solo, on "Go Fishin'?" | → Hosting when the lobby exists; → Solo with "Couldn't open the pond. Try again?" if Steam fails or `open_timeout_s` passes (raising `pond_open_refused(request_id, steam_failed)`) |
| **Hosting (open)** | Host; joins allowed | Opening; Hosting (closed) on "Go Fishin'?" | → Hosting (closed) on "Close the pond"; → title when the host Turn & Burns or quits |
| **Hosting (closed)** | Host; no new joins | Hosting (open) | → Solo when no guest remains; → Hosting (open) on "Go Fishin'?" (new code); → title when the host Turn & Burns or quits |
| **Joining** | Guest connecting; "Paddling over to [host]…", then the join transition | Title (code, invite or Join Game) | → Guest after the join transition's Reveal; → title on refusal, Cancel, or `join_timeout_s` unless accepted and held (Formula 4) |
| **Guest** | In the host's session; writes no save | Joining, after the join transition's Reveal | → title on leaving (rule 7), on the host ending it (rule 8), or on host loss |

**The host's view of each guest slot**

| State | What it means | Next |
|---|---|---|
| **Free** | No one in the slot | → Connecting when a join is accepted |
| **Connecting** | Accepted; record not yet bound | → Waiting if the overnight or a host transition is running; → Present once the record is bound and the guest is placed |
| **Waiting** | Accepted during the overnight or a host transition | → Present after the wake-up save (overnight) or `transition_finished` (host) |
| **Present** | Playing | → Free on leave (record copied, Save/Load rule 16) |

A leave from Connecting or Waiting leaves the record untouched (Save/Load rule 16: a joiner who leaves before their restore).

### Interactions with Other Systems

| System | This system gives it | It gives this system | Who owns what |
|---|---|---|---|
| Save/Load (Repack) | Joins (slot, Steam ID) and leaves; the host's session end | Record restore, creation and eviction; the host's save of every record | Save/Load owns where progress lives; this system owns when a join or leave happens |
| Scene Flow & Loading | The **join** transition kind (owed: added to its kinds table); forced Travel for guests; whether every player is in a transition (rule 11) | `transition_finished`; per-player context | Scene Flow owns transitions; this system owns who is forced to travel |
| Day, Night & Sleep | `players_connected`; the per-player and all-player time stops (rule 11) | The host's clock, `catch_in_progress`, who is in bed | Day, Night & Sleep owns the day; this system carries it |
| Player Controller | `apply_push` (rule 20; ADR-0015 point 4); the join point (rule 9) | Rule 21's plain state at 20 Hz; the tip test's result | Player Controller owns the body; this system decides pushes |
| Bite Timing | The guest's FISH ON and the hook-set acceptance (rule 15) | Per-player FISH ON and outcomes | Bite Timing owns the window; ADR-0015 point 5 owns acceptance |
| Chill Meter & Smoking | The offer, take and refusal of a pass; `apply_shared_hit` (rule 18) | Checks 2, 3, 4 and 7; rule 17's plain state for name tags | Chill owns the meter; this system owns the pass |
| Hunger, Munchies & Drunk | A shared hit's Munchies charge (owed) | `can_smoke` | Hunger owns the bars |
| Inventory & Storage | `give` between Coolers (rule 19, owed); where its rules run (rule 16) | Space checks, `take_mg` for the giver | Inventory owns containers |
| Strains & Unlock Chain | — | `unlocked(player, strain)` for passes and gifts | Strains owns unlocks |
| Interaction (E) | The "Pass to [name]" target (owed: a friend as a target, also in the kayak) | Request routing (rule 15 there; ADR-0015 point 6) | Interaction owns prompts; this system owns the pass target |
| Economy; Deliveries & Drop Box; Fishing Log & Unc; Fish Database | — | Already per player and host-run (their co-op rules) | Each owns its rule; this system carries it |
| Main Menu & Intro | The join flow behind Join a friend; the refusal and leave lines on the title | The code the player typed | Main Menu owns the title; this system owns the join |
| Flip Phone & FishMail *(In Review)* | Jordan's "Go Fishin'?", code, roster, Close the pond, Send home, per-friend mute; the outcome events (rule 3); a guest's **Bounce** is the leave (rule 7) | Jordan's page; the commands with their `request_id` | Flip Phone owns the page; this system owns what it does |
| Pond & Area Travel *(In Review)* | Only the host may Go (anyone may buy); the queued trip and the cast refusal while it is held (rule 13); the forced guest Travel; the per-slot entry points | The host's Travel start and destination | Travel owns where and what it costs |
| Cosmetics *(In Review)* | Each player's 5 look ids (hat, jacket, kayak, rod, smoke) to everyone, on join and on change; to a guest's game: `cosmetic_earned(player, key, weight_lb)` (weight set for a `mount:` key), `cosmetic_weight(player, entry, weight_lb)` for every trophy they land, and `cosmetic_backfill(player, keys)` with mount weights on restore; a landing's `cosmetic_earned` in the same message as that landing's events (rule 17) | The look ids; the keys a guest meets | Cosmetics owns the wardrobe; this system carries it |
| Shop (Jane) *(Approved 2026-12-19)*; Lost Legends *(In Review)* | — | Already per player and host-run (their co-op rules); Legend flags are host-held plain state | Each owns its rule; this system carries it |
| Home & Dock Menus *(Approved)* | Give's range check and refusals (rule 19) | Give in Stash (its rule 24) | Menus own the screen |
| Settings & Input | `emote` and `push_to_talk` (owed rows, with their contexts); "another player is connected" (rule 10) | Bindings; the Audio tab's voice settings (owed) | Settings owns actions |
| HUD & Catch Banner | Names, bed state and `catch_in_progress` of other players; "[name] paddled home" | — | HUD draws the local player; this system draws world markers |
| Audio | Shout lines and voice positions | Buses | Audio owns routing |

## Formulas

Every value marked `data file` lives in `res://data/tuning/multiplayer.json` (ADR-0004 knob schema, policy **`fallback`**, declared here as that ADR requires; owner decision 2026-12-19: a value outside its range is reported by key, the knob takes the default listed here, and a debug build shows the warning on screen, as for HUD's knobs). Every range is per knob; no rule here compares two knobs. Transport budgets (bandwidth, CPU) and the 20 Hz state rate are ADR-0015's (points 3 and 9) and are not repeated here.

### Formula 1: Session code

The session_code formula is defined as:

`session_code = 6 symbols drawn uniformly from code_alphabet; shown as AAA-AAA`
`if a lobby with that code is already open, or the search fails: draw again; after code_retries draws in all, show the lobby ID followed by the last drawn 6-symbol code as the code (the 6 symbols are the pond's code for check 1)`

The lobby is public so this search can find it (rule 3). The code is checked again by the host on every join (rule 6, check 1), so finding the lobby is not enough to join it.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| code_alphabet | string | 31 symbols | constant | `23456789ABCDEFGHJKMNPQRSTUVWXYZ`: digits 2–9 and letters without I, L or O, so nothing reads as another symbol aloud or on screen |
| code_length | int | 6 | constant | Symbols per code |
| code_space | int | 31^6 = 887,503,681 | calculated | Possible codes |
| code_retries | int | 1–10 | data file, default 3 | Draws in all, the first included, before falling back to the raw lobby ID |
| open_lobbies | int | 0+ | calculated | Ponds open on Steam at that moment, worldwide |

**Output Range:** one of 887,503,681 codes. The chance that a freshly drawn code is already in use is `open_lobbies / code_space`: about 1 in 88,750 with 10,000 ponds open. The chance that all 3 draws collide is effectively 0, so the raw-ID fallback exists for a Steam failure, not for bad luck. Typing is case-insensitive, and `-` and spaces are ignored. Input of 17–20 digits followed by 6 code symbols (spaces and `-` ignored) is read as a fallback code: the digits find the lobby with that ID, and the 6 symbols go in the handshake, checked against the pond's code like any other (rule 6, check 1). Digits alone are refused before anything is sent ("Codes look like K7P-4QX.").
**Example:** the pond opens and draws `K7P4QX`. Jordan shows **K7P-4QX**. A friend types "k7p 4qx" and it matches.
**Boundaries:**
- Someone guessing at random hits a given open pond with probability 1 / 887,503,681 per try, so a code that was never shared is never found by chance. A shared code reaching the wrong person is handled by Close the pond and Send home (rules 3 and 8), not by a longer code.
- **If a code search returns two lobbies** (two ponds drew the same code in the same moment): the join goes to the one whose owner is a Steam friend of the joiner. If neither or both are, the joiner sees "No pond with that code." and nothing is sent.

### Formula 2: Guest hook-set acceptance

The hookset_accept formula is defined as (restating ADR-0015 point 5 with the window this player actually has):

`accept = (elapsed_s ≤ hookset_window) and (arrival_s ≤ hookset_window + min(rtt_s, rtt_cap_s) + hookset_allowance_s) and (first press for this bite_id)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| elapsed_s | float | 0+ | calculated (guest) | Time from FISH ON appearing on the guest's screen to their press, measured on the guest's machine |
| arrival_s | float | 0+ | calculated (host) | Time from the host sending `fish_on` to the press reaching the host |
| hookset_window | float | 1.5–2.0 s at shipped data (registry `bite_hookset_window`) | Bite Timing Formula 3 (`hookset_window_base` 1.5 + the guest's own gear) | The guest's own window, resolved from the guest's loadout |
| rtt_s | float | 0+ | calculated (NetSession, continuous) | Measured round trip to that guest |
| rtt_cap_s | float | 0.2–1.0 s | data file, default 0.5 | Most round trip the host allows for. Added here so a guest cannot stretch the window by slowing their own replies |
| hookset_allowance_s | float | 0–0.5 s | data file, default 0.25 (ADR-0015; set from the spike's verification item 7) | Slack for jitter on top of the round trip |

**Output Range:** accepted or dropped. The host's latest acceptable arrival is `hookset_window` + min(rtt, 0.5) + 0.25 s: at most 2.25 s for the base 1.5 s window, and 2.75 s for the longest 2.0 s window. The guest's own screen always gives exactly `hookset_window`, as solo does.
**Example:** a guest at 120 ms round trip presses 1.40 s after their FISH ON. The press arrives about 0.06 + 1.40 + 0.06 = 1.52 s after the host sent it, under 1.5 + 0.12 + 0.25 = 1.87 s, so it is accepted. The same guest at 900 ms round trip pressing at 1.40 s arrives at about 2.30 s, over the capped 2.25 s, so it is dropped. A guest with that much lag loses only their latest presses.
**Boundaries:**
- `hookset_allowance_s` 0 with a steady connection still accepts every honest press, because a steady round trip is already allowed for; jitter is what the allowance covers.
- `rtt_s` 0 (the host's own press, or ENet on one machine) reduces to solo plus the allowance.
- Without `rtt_cap_s` the limit would be unbounded: a guest who delays their replies could raise `rtt_s` and reach a FISH ON seconds late. The cap bounds how much a friend's client can stretch it, to 0.75 s past the window at the defaults (the accepted cost of trusting a friend's client, ADR-0015 Negative).

### Formula 3: Guest clock follow

The clock_follow formula is defined as, each frame on a guest. Clock values are Day, Night & Sleep's `time_of_day` in in-game hours (6.0–24.0); `error_s` and the two thresholds are in **running seconds**, real seconds of a running clock, the unit of `day_length_s` and `midnight_grace_s`:

`target_h = min(24, t_host + clock_rate × (rtt_s / 2 + since_sync_s))` (the bracket only while the last sync says the host's clock is running; otherwise `target_h = t_host`)
`error_s = (target_h − t_local) / clock_rate` (positive: the guest is behind)
`if error_s > clock_snap_s: t_local ← target_h`
`else: t_local ← min(24, t_local + clock_rate × dt × clamp(1 + error_s / clock_converge_s, 0, 2))`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| t_host | float | 6.0–24.0 h | received every `clock_sync_s` | The host's `time_of_day` when it sent the sync |
| t_local | float | 6.0–24.0 h | calculated (guest) | The guest's displayed clock |
| clock_rate | float | 0.0125–0.025 h/s | Day, Night & Sleep Formula 1 (same data on host and guest: join check 3) | In-game hours per running second; 1/60 at the default |
| rtt_s | float | 0+ s | calculated (NetSession) | Measured round trip to the host |
| since_sync_s | float | 0 to `clock_sync_s` + jitter (up to `disconnect_timeout_s` while the host is silent) | calculated (guest) | Real seconds since the last sync arrived, counted only while that sync says the host's clock is running. It keeps the target moving between syncs, so a guest running at 1× stays level instead of drifting ahead of a stale target |
| dt | float | 0–0.1 s | calculated | This frame's running time on the guest, on frames the last sync says the host's clock is running; the guest's own transitions do not stop it (rule 11). Day, Night & Sleep Formula 1's capped `dt` |
| error_s | float | running s | calculated | How far the guest's clock is behind the host's, in running seconds |
| clock_sync_s | float | 0.5–5 s | data file, default 1.0 | How often the host sends its clock (real seconds) |
| clock_converge_s | float | 1–30 running s | data file, default 5.0 | How gently the guest's clock closes a gap: an error of this size doubles the rate (behind) or stops the clock (ahead) |
| clock_snap_s | float | 2–60 running s | data file, default 10 | A guest this far behind (10 in-game minutes at the default rate) jumps forward instead of running fast |

**Output Range:** `t_local` stays within 6.0–24.0, and the rate multiplier stays between 0 and 2, so the guest's clock never runs backwards (Day, Night & Sleep Edge Cases) and never passes midnight. Ahead of the host, it slows to a stop and waits. Behind, it runs up to twice as fast. Past `clock_snap_s` behind, it jumps forward.
**Example:** at the default `clock_rate` 1/60 h/s, a guest 0.5 running s ahead (0.0083 h; Day, Night & Sleep AC-18) has `error_s` −0.5 and runs at 1 − 0.5 / 5 = **0.9** until the host catches up. A guest 2 running s behind runs at **1.4×**, easing toward 1× as the gap closes. A 3 s stall on the guest advances its clock only 0.1 s (the `dt` cap), while `since_sync_s` carries the target the full 3 s, leaving the guest 2.9 s behind. It starts at about 1.6× and eases off as it closes: nearly two-thirds (63 %) of the gap is gone after 5 s (`clock_converge_s`), and under 0.4 s is left after 10 s. Only a gap over 10 s snaps. With no hitch, the target moves at the host's rate between syncs, so `error_s` stays near 0 and the guest runs at 1×.
**Boundaries:**
- `error_s` of `−clock_converge_s` or below stops the clock; it never reverses.
- `clock_converge_s` near 0 would make the multiplier jump between 0 and 2, so its range starts at 1.
- `clock_snap_s` 2 snaps on any short hitch (a visible jump); 60 lets a guest run fast for a long time. Both are allowed; 10 is the start.
- A guest whose host goes silent keeps running at 1× from the last sync, until Formula 4 ends the session: `since_sync_s` grows past its usual range (up to `disconnect_timeout_s`), so the target keeps moving with it.
- Syncs every `clock_sync_s` 5 s (the top of its range) still hold the guest level, because `since_sync_s` moves the target between them; a slower sync only gives jitter more time to show.
- The overnight is the host's: the guest's clock is set to the new day's sunrise by the overnight itself, not by this formula.

### Formula 4: Connection timeouts

The connection_timeout formula is defined as:

`left = (now_real − last_message_real) ≥ disconnect_timeout_s`
`join_failed = (now_real − join_started_real) ≥ join_timeout_s, and the host has not accepted or refused`
`open_failed = (now_real − open_started_real) ≥ open_timeout_s, and the lobby and code are not both ready`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| last_message_real | float | 0+ | calculated | Real time the last message of any kind arrived from that peer (the 20 Hz state counts) |
| disconnect_timeout_s | float | 5–30 s | data file, default 10 | Silence after which a guest is treated as left (on the host) or the host as lost (on a guest) |
| join_timeout_s | float | 5–60 s | data file, default 20 | Longest "Paddling over to [host]…" waits for an answer, outside a held join (rule 6) |
| open_timeout_s | float | 10–60 s | data file, default 20 | Longest Opening waits on Steam for a lobby and a free code (rule 3); then `pond_open_refused(request_id, steam_failed)` |

**Output Range:** a lost connection is noticed between `disconnect_timeout_s` and `disconnect_timeout_s` + one frame. A join either succeeds, is refused, or fails at `join_timeout_s`. **A join held for the overnight or a host transition is not timed**, because the host has already accepted it. **NetSession keeps polling and sending during every transition** on both machines (ADR-0013 loads in the background), so a long Hold or loading screen never reads as silence and never drops a guest. **An announced leave** (Bounce, a quit, a Send home) is not timed at all: it is applied the moment it reaches the host (rule 7).
**Example:** a guest's router drops. 10 s later the host copies their record (Save/Load rule 16) and shows "[name] paddled home." If the guest's connection comes back at 12 s, they are already out and must rejoin.
**Boundaries:** at 5 s a short Steam relay hiccup could drop a guest. At 30 s a crashed guest's kayak floats empty for 30 s, and the overnight waits that long on a disconnected player who was the last one up (Day, Night & Sleep Formula 4 counts only connected players). Both timeouts run on real time, never game time.

### Formula 5: (removed 2026-12-19)

The travel grace (`travel_grace_s`) was dropped for Pond & Area Travel's rule (owner decision 2026-12-19): a host's trip is held while any player has a catch in progress (rule 13; revised 2026-12-20). The number is kept so the formula numbers other documents cite do not shift.

### Formula 6: Pass target

The pass_target formula is defined as:

`candidates = { friend f : |p_f − p_g| ≤ pass_range_m and angle(aim_g, p_f − p_g) ≤ pass_cone_deg / 2, on the horizontal plane }`
`pass_target = the nearest candidate, ties to the lower slot`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| p_g, p_f | Vector2 | world | calculated | Giver and friend positions (the friend's interpolated pose) |
| aim_g | Vector2 | unit | Player Controller `aim_direction`, flattened | Where the giver looks |
| pass_range_m | float | 1.5–5 m | data file, default 3.0 | Reach for passing. Longer than Interaction's `reach_m` (2.0) so two kayaks side by side can pass without touching |
| pass_cone_deg | float | 20–120° | data file, default 60 | Width of the cone the friend must be in |
| pass_offer_s | float | 3–15 s | data file, default 6 | How long an offer waits for the friend's press |

**Output Range:** zero or one friend. With nobody in range and cone, there is no prompt.
**Example:** Sam is 2.4 m away, 20° off the giver's aim. Alex is 1.8 m away, 50° off. With the 60° cone (30° each side), only Sam is a candidate, so "Pass to Sam" shows.
**Boundaries:** a cone of 120° picks friends nearly beside the giver, and 20° needs a deliberate look. A range below 1.5 m makes kayak-to-kayak passing need a bump, which can tip (Formula 7), so the range starts above it.

### Formula 7: Kayak bump

The bump_push formula is defined as, for a contact between kayaks A and B, with `n` the horizontal unit vector from A to B:

`closing = max(0, (v_A − v_B) · n)`
`if closing < bump_min_mps or the pair was pushed within bump_pair_gap_s: no push`
`else: impulse_B = n × closing × bump_impulse_scale; impulse_A = −n × closing × bump_impulse_scale`

Each impulse goes to its body's owner, which runs Player Controller Formula 6 (tip test against its own `tip_threshold`, else a velocity change capped at `bump_velocity_cap_mps`).

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| v_A, v_B | Vector2 | 0 to `v_max` per kayak | Player Controller rule 21 state (the host's view) | Kayak velocities at contact |
| closing | float | 0 to about 12 m/s with shipped kayaks | calculated | How fast they meet along the contact |
| bump_impulse_scale | float | 0–2 | data file, default 1.0 (Player Controller Formula 6's provisional "× 1.0") | Turns closing speed into a push |
| bump_min_mps | float | 0–1 m/s | data file, default 0.3 | Below this, kayaks just touch: no push and no message |
| bump_pair_gap_s | float | 0.1–2 s | data file, default 0.5 | One push per pair per contact, so a scrape is one bump, not one per physics step |

**Output Range:** each kayak gets the same size of push in opposite directions, from 0 to `closing × bump_impulse_scale`. Whether that tips is Player Controller's: above 5.0, 6.5 or 8.0 m/s for the Rental, Sit-on-Top or Pedal at the shipped data.
**Example:** a Rental at 4.5 m/s rams a stopped Rental. Closing is 4.5, so both get a 4.5 push: neither tips (≤ 5.0), and the stopped one is shoved 4.0 m/s (the bump cap). Two Rentals head-on at 4.5 each close at 9.0, and both tip. A Pedal at 6.0 into a stopped Sit-on-Top: 6.0 ≤ 6.5, no tip. The same numbers as Player Controller Formula 6's example, so its provisional rule becomes this one.
**Boundaries:**
- A scale of 0 turns bumps off entirely; there is no tipping, since tipping needs a push.
- A scale of 2 tips a Rental from a 2.5 m/s closing, which any paddle-in does.
- `closing` is 0 for kayaks drifting apart or moving side by side, so sliding along a friend never pushes.
- **Positive loop:** none. A tip zeroes velocity and `capsize_grace_s` blocks the next one, so there are no chain-tips.

### Formula 8: Voice falloff (should ship)

The voice_gain formula is defined as:

`voice_gain = voice_volume × friend_mute × (1 if d ≤ voice_full_m; 0 if d ≥ voice_max_m; else 1 − (d − voice_full_m) / (voice_max_m − voice_full_m))`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| d | float | 0+ m | calculated | Distance between the listener's camera and the speaker's head |
| voice_full_m | float | 1–20 m | data file, default 5 | Full volume within this |
| voice_max_m | float | 25–150 m | data file, default 40 | Silent beyond this. Its range starts 5 m above the top of `voice_full_m`'s, so the fade never divides by 0 |
| voice_volume | float | 0–1 | Settings & Input (owed: Audio tab) | The listener's voice slider |
| friend_mute | int | 0 or 1 | Jordan's roster | 0 when the listener muted that friend |

**Output Range:** 0 to 1, falling linearly with distance. Shouts (rule 23) use the distance term only, on the SFX world bus at the SFX volume (ADR-0014), and a muted friend's shouts are muted too.
**Example:** a friend 22.5 m away: 1 − 17.5 / 35 = **0.5**. A friend across a 60 m pond: silent. Shout across and paddle over.
**Boundaries:** the two ranges keep `voice_max_m` at least 5 m above `voice_full_m` for any legal pair, so the fade never divides by zero and a friend never jumps from full volume to silent in one step. ADR-0004 checks each knob on its own, so no cross-knob check is needed.

### Formula 9: Join placement

The join_place formula is defined as (one `join_point` per level, ADR-0007):

`join_position = join_point.origin + join_point.right × (slot − 3) × join_spacing_m`, facing as `join_point`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| slot | int | 2–4 | calculated (rule 1) | The guest's player slot. The host never joins |
| join_spacing_m | float | 1.2–3 m | data file, default 1.2 | Gap between joiners, so two never stand in one spot. Its minimum is 1.2 m because on a pond level the joiners start in their kayaks (rule 9), and kayaks closer than that would overlap |
| join_point | Marker3D | per level | level design (ADR-0007) | The level's one join marker |

**Output Range:** slots 2, 3 and 4 stand 1.2 m left of, on, and 1.2 m right of the marker. Level design keeps ±(`join_spacing_m` + 1) m of clear floor (or water) around each `join_point`, 4 m at the top of the range, (owed to level design with Player Controller Open Question 8).
**Example:** Alex joins as slot 2 and appears 1.2 m left of the shack's join marker, with their kayak at berth 2. On a pond level, Alex appears in their kayak 1.2 m left of the water's join marker.

### Reference values (no formula)

| Value | Default | Range | Source | Used by |
|---|---|---|---|---|
| `max_players` | 4 | constant | brief (more is out of scope) | Rule 1, join check 5 |
| `give_range_m` | 4.0 | 2–8 m | data file | Rule 19 |
| `give_weed_mg` | 1000 (1 g) | 100–5000 mg | data file | Rule 19: weed moved per Give press |
| `fish_on_pop_s` | 2.0 | 1–4 s | data file | Rule 21 |
| `shout_bubble_s` | 2.0 | 1–4 s | data file | Rule 23 |
| `emote_gap_s` | 2.0 | 0.5–10 s | data file | Rule 23 |
| `remote_interp_delay_s` | 0.10 | ADR-0015's knob | ADR-0015 point 4 | Rule 21 |

## Edge Cases

Edge cases already settled in other GDDs are only pointed to here: joins and leaves around the overnight (Save/Load Edge Cases, Day, Night & Sleep Edge Cases), a frozen guest's catch-up (Save/Load rule 14, Inventory & Storage Edge Cases), and an evicted guest's Drop Box lines (Deliveries & Drop Box Edge Cases).

**Joining**

- **If two joins reach the host in the same frame**: the host takes them one at a time, in arrival order. Each gets the lowest free slot at its turn, so a join that would make a fifth player is refused as full (check 5).
- **If the same Steam ID tries to join while it is already in the session** (one account on two machines): it is refused with "You're already in this game", as check 4 refuses the host's own ID. One Steam ID never holds two slots.
- **If the typed code is malformed** (wrong length, or a symbol outside the alphabet that is not all digits): Join a friend shows "Codes look like K7P-4QX." and sends nothing.
- **If a stranger finds the public lobby in a Steam lobby list and joins it by its lobby ID** without the code, and not from a Steam invite or a friend's "Join Game": check 1 refuses it with "No pond with that code." Being listed never lets anyone in (rule 3).
- **If a code search returns two lobbies**: the joiner's Steam friend's lobby is joined; otherwise "No pond with that code." (Formula 1).
- **If the host closes the pond while a join is in flight**: a join the host already accepted completes, and one not yet checked is refused by check 2.
- **If the host Turn & Burns or quits while a join is held** (Waiting, during the overnight or a host transition): the joiner goes back to the title with "[host] called it a night." The record is untouched, because the join never reached its restore (Save/Load rule 16).
- **If the guest cancels a held join**: the same, with no line shown; nothing was written.
- **If the host starts a Travel while a join is Connecting**: the join is held (rule 6) until the host's Travel finishes, then loads the host's new area.
- **If a guest joins mid-catch for another player** (FISH ON on someone else's line): nothing waits. The joiner is placed, and the other player's catch goes on.

**Leaving and the host**

- **If a guest leaves with a pass offer open** (as giver or receiver): the offer ends and nothing is paid. The other player sees "[name] paddled home."
- **If a guest leaves on the same frame a gift to them is applied**: the host applies requests one at a time. If the guest is already gone, the gift is refused and nothing moves; otherwise it lands and goes into their record copy.
- **If the last player still up leaves while everyone else is in bed**: they stop counting that frame, so the overnight starts (Day, Night & Sleep Formula 4).
- **If the host sends home a guest during the overnight**: it is an overnight leave. Their game leaves at once, and on the host they stay in the session until their copy is taken after step 4 (Save/Load rule 16).
- **If the last guest leaves**: "another player is connected" turns false that frame, whether or not the pond is open (rule 10). If the pond is closed, the game also becomes Solo that frame. Settings pauses again only the next time it is opened (Settings & Input Edge Cases).
- **If the host Quits without saving after a failed save**: the guests are told "[host] called it a night." when the forced exit starts, and their unsaved records are lost with the host's day, as in a crash (rule 8).
- **If the host's game crashes during the overnight**: the session ends for everyone, and everything since the host's last save is lost, the night included (Save/Load Edge Cases). Guests see "Lost [host]'s pond. Nothing of yours changed." after `disconnect_timeout_s`.
- **If the host loses window focus, opens Settings or opens the phone**: nothing pauses for anyone (rule 10). The host's body stands idle like any player's.

**Time and travel**

- **If every player happens to be in a transition at once** (everyone pushes off together): the world's time stops only for the frames they overlap (rule 11). The moment one player finishes, it runs again.
- **If a guest's clock falls more than `clock_snap_s` behind** (a long hitch): it jumps forward to the host's (Formula 3). The jump is the one visible time skip; a guest's clock never jumps back.
- **If the host starts a Travel while a guest lies In Bed waiting**: the guest's forced Travel places them at the destination's entry, so they leave In Bed and stop counting as in bed (Day, Night & Sleep rule 7: any `place`).
- **If the host starts a Travel while a guest is in the phone, a dock menu or Settings**: the forced Travel closes it as any forced transition does (Settings & Input rule 20 for Settings), then runs.
- **If the host starts a Travel while someone has a fish on**: the trip is queued (rule 13). No player can cast while it is held ("[host]'s heading out"). It starts on the first frame no one has a fish on, so the host never presses again.
- **If a guest keeps a fish on and will not reel in**: the queued trip waits, but no one can cast a new line, so a trip is never blocked by fresh casts. The fish ends by landing, a loss or a tangle; if the guest just holds it, Send home is the host's remedy (rule 8; Open Question 8).
- **If a guest is the last one to arrive after a Travel**: the world's time restarts when the first player finishes their Travel (rule 11), not when the last does, so a slow loader costs the party nothing.

**Hook-set over the network**

- **If a guest's FISH ON arrives when their line is no longer Waiting** (they reeled in, capsized, or the line was cancelled): their Bite Timing ignores it and sends nothing. On the host the bite ends as a miss when the Formula 2 limit passes (Bite Timing's miss rule).
- **If a guest presses twice for one bite**: the first press that reaches the host counts and the later one is dropped (Formula 2).
- **If the host's clock reaches 24:00 after a FISH ON was sent but before it arrives**: the FISH ON left before midnight, so it is a catch in progress and holds the midnight grace (Bite Timing rule 14 stops only a FISH ON that has not left the host).

**Passing a joint**

- **If the receiver is Capsized, Boarding or Disembarking when they press**: Chill check 2 refuses it. Nothing is paid, and the giver sees "[name]'s in the drink" (Capsized) or "[name]'s busy" (Boarding, Disembarking).
- **If the giver unequips the Rolling Papers, changes their chosen kind, or is capsized while the offer is open**: the offer is withdrawn and the receiver sees "[giver] pulled it back." Nothing is paid.
- **If the giver's stack runs out before the take** (they smoked it themselves): the take is refused with "Out of [strain]", shown to both.
- **If the giver paddles out of `pass_range_m` after offering**: the offer stands. Range is checked when the offer is made, not when it is taken, so a drifting kayak does not snatch the joint back.
- **If a second giver offers to a receiver who already has an offer showing**: the second offer waits and its `pass_offer_s` starts when it is shown. Meanwhile its giver sees "Passing to [name]…".
- **If the receiver has not unlocked the strain**: the take still succeeds, the giver pays, and the receiver's meter rises with no strain in effect (Chill Meter & Smoking rule 16). The giver's prompt does not warn; the receiver's banner names the strain, and the HUD's strain readout stays unchanged.
- **If the overnight starts while an offer is open**: the context change ends the offer and nothing is paid.

**Giving snacks and weed**

- **If a player tries to give beer**: beer never goes in the Cooler (Inventory & Storage rule 5), so there is no stack to give. Snacks means food.
- **If the gift's form is concentrate**: it moves as concentrate. Flower and concentrate are separate kinds (Inventory & Storage rule 5), and the receiver's unlock check is per strain, not per form.
- **If the friend moves out of `give_range_m` while Stash is open**: the next Give press is refused with "[name]'s too far" and nothing moves. Range is checked on every press.
- **If two friends play from one person** (a second Steam account as a guest to farm cash): the guest's cash and gear can never move (rule 19), and gifted weed is limited to strains the receiver has unlocked. So a second account adds at most a friend's ordinary fishing income spent on gifts, which is co-op working as intended. This is not a degenerate loop: every gift costs the giver what it gives.
- **If gifts go back and forth between two players**: nothing is created; each gift moves what one player had. There is no loop.

**Bumps and tips**

- **If the host sees no contact that a guest's screen showed** (latency): there is no push (ADR-0015 point 4). The guest's kayak passed through the friend's interpolated image, which looks like a near miss.
- **If the host sees a contact the guest's screen did not show** (the guest's pose is up to half a round trip old on the host): it pushes. Accepted as friendslop, like the missed case.
- **If three kayaks collide in one step**: each pair gives its push, and each body adds the pushes it got and runs the tip test once on the sum (Player Controller Edge Cases).
- **If a friend rams a player who is mid-needle**: a tip loses that catch (Player Controller rule 20). This is the one thing a friend can cost you, and it is bounded: it needs a closing speed above the tip threshold, and `capsize_grace_s` stops a repeat. Accepted as friendslop.
- **If a kayak is Boarding, Disembarking or in a push-off or climb-out cutscene**: it is never pushed (rule 20), and a contact with it pushes neither kayak.

**Seeing friends and voice**

- **If a friend's state stops arriving** (a hiccup under `disconnect_timeout_s`): their body holds its last interpolated pose and does not guess ahead. When data resumes it moves on from there.
- **If a Steam name has characters the game's font lacks**: those characters show as the font's fallback glyph. If nothing is left readable, the tag shows "Player [slot]". Names longer than 16 characters are cut with "…".
- **If a player has no microphone**: `push_to_talk` does nothing and shows nothing; they still hear the others.
- **If voice chat is cut** (Should Ship): the `push_to_talk` action, the voice settings and the mute buttons are not added. The shouts can still ship, since they are audio lines, not voice.

## Dependencies

Multiplayer sits on ADR-0015's `NetSession` (the transport, Foundation) and on every system's solo rules. **In solo, nothing here runs**: every system below works with one player, which is how all of them already treat Multiplayer (Pillar 5).

### Systems this one depends on

| System | Hard / Soft | What Multiplayer needs | If it were missing |
|---|---|---|---|
| ADR-0015 `NetSession` (architecture, not a GDD) | Hard | Roles, slots and Steam IDs, `rtt_s`, send and broadcast, join and leave handlers, the 20 Hz state | No co-op at all |
| Save/Load (Repack) (Approved) | Hard | Rules 12–18: guest records by Steam ID, restore, create, evict, copy on leave, the host's save of every record | A guest's play could not be kept |
| Scene Flow & Loading (Approved) | Hard | The **join** transition kind (owed); forced kinds and their queue (its rule 15); per-player transitions (its rule 16); `transition_finished` | A guest could not load the host's area |
| Day, Night & Sleep (Approved) | Hard | The host's clock; `catch_in_progress`; who is in bed; `players_connected` (its Formula 4) | No shared day |
| Player Controller (Approved) | Hard | Rule 21's plain state; `apply_push` and the tip test (Formula 6 there); per-slot berths, lie and bedside points | Friends could not be seen or bumped |
| Bite Timing (Approved) | Hard | Per-player FISH ON and outcomes; the guest's window from their gear (its Formula 3) | No co-op catch |
| Main Menu & Intro (Approved) | Hard | Join a friend and the title's notice line (its rules 4 and 19) | A guest could not join from a code |
| Flip Phone & FishMail (In Review, revised 2026-12-20) | Hard | Jordan's page: "Go Fishin'?", the code and Copy, the roster, Close the pond, Send home, per-friend mute; "No signal."; the guest's Bounce (its rules 5, 13 and 15) | No one could open a pond (rule 3) |
| Settings & Input (Approved) | Soft | New `emote` and `push_to_talk` actions; voice settings (owed); its co-op no-pause rule | No shouts or voice; everything else works |
| Chill Meter & Smoking (Approved) | Soft | Checks 2, 3, 4 and 7; `apply_shared_hit`; rule 17's plain state | No passing a joint; no state badges |
| Hunger, Munchies & Drunk (Approved) | Soft | `can_smoke`; a shared hit's Munchies charge (owed) | Passing would skip the Munchies |
| Inventory & Storage (Approved) | Soft | `take_mg`; a new give between Coolers (owed); space checks | No gifts |
| Strains & Unlock Chain (Approved) | Soft | `unlocked(player, strain)` | Passes and gifts could open a rarity (Pillar 1) |
| Interaction (E) (Approved) | Soft | A friend as a pass target, on foot and in the kayak (owed); request routing (its rule 15) | No pass prompt |
| Pond & Area Travel (In Review) | Soft | The host's Travel start and destination; the queued trip; per-slot entry points; pond-level `join_point`s | Co-op stays on one pond |
| Home & Dock Menus (Approved) | Soft | Give in Stash (its rule 24) | No gifts |
| Cosmetics (In Review) | Soft, both ways | Each player's look ids; a guest's earned keys, trophy weights and restore back-fill, sent to that guest's game (its rules 9, 10 and 13) | Friends look Stock; a guest's wardrobe misses keys earned in a friend's session until a later back-fill |
| Gear & Item Database (Approved) | Soft | The *shareable in co-op* flag on smoking items (rule 18) | No passing a joint |
| Casting & Tangle (Approved) | Soft | The float model, for a friend's float where it landed (rule 21); `fish` refused while a trip is held (rule 13; Pond & Area Travel owed item 13) | A friend's line is not drawn |
| HUD & Catch Banner (Approved) | Soft | Its co-op lines (bed, midnight waiting) and new ones (owed list below) | Co-op events go unannounced |
| Audio (Approved) | Soft | Shout lines; a route for positioned voice | Silent shouts; no voice |

### Systems that depend on this one

Every system with a co-op rule reads its "Multiplayer" row from here. That covers the rows already written provisionally in Player Controller, Day, Night & Sleep, Settings & Input, Scene Flow & Loading, Save/Load, Bite Timing, Chill Meter & Smoking, Hunger, Munchies & Drunk, Inventory & Storage, Economy, Deliveries & Drop Box, Fishing Log & Unc, Fish Database & Spawn Tables, Strains & Unlock Chain, Interaction, HUD & Catch Banner and Main Menu & Intro. The sibling GDDs in design on 2026-12-18 are covered too: Pond & Area Travel, Flip Phone & FishMail, Home & Dock Menus, Shop (Jane), Lost Legends and Cosmetics. Each of them works solo without it.

### Owed edits to other documents (not made here; for the owner to route)

1. **Systems index**, row 30: status Designed, path `design/gdd/multiplayer.md`. Its Depends On becomes: Save/Load; Scene Flow & Loading; Day, Night & Sleep; Player Controller; Bite Timing; Main Menu & Intro; Flip Phone & FishMail (provisional). Soft: Settings & Input; Chill Meter & Smoking; Hunger, Munchies & Drunk; Inventory & Storage; Strains & Unlock Chain; Interaction; Pond & Area Travel; Home & Dock Menus; Cosmetics; Gear & Item Database; Casting & Tangle; HUD; Audio. The same change goes on the Dependency Map's Multiplayer line.
2. **Scene Flow & Loading**:
   - add the **join** kind to rule 4's table (Cover: a fade from the title; Hold: the loading screen of the host's area, then placement per Formula 9)
   - add the guest's **forced Travel** (rule 13 here) to its forced kinds
   - close Open Questions 4 and 5 (rules 11 and 13 here)
   - mark rule 16 and AC-28 no longer provisional
3. **Day, Night & Sleep**: close Open Questions 5 and 8 (rules 8 and 11 here). Rule 2 and the States table: in co-op the world's time stops only when every connected player is in a transition, and a player's own timers stop for that player alone. AC-18 can run against Formula 3.
4. **Player Controller**:
   - Formula 6's `impulse_mps` source becomes this GDD's Formula 7, no longer provisional
   - close Open Questions 6 (bumps only, no tip action) and 8 (Formula 9 here)
   - the "guest joins mid-day" edge case cites rule 9 here
   - kayak placement at a pond level's `join_point`: a guest joining on a pond level starts in their kayak at Formula 9's position, spaced by `join_spacing_m` (rule 9)
5. **Bite Timing**: rule 17 is no longer provisional, and Open Question 2 points to Formula 2 here, including `rtt_cap_s`.
6. **Chill Meter & Smoking**:
   - rule 16: the offer-and-take flow and the giver pays one hit (rule 18 here)
   - a shared hit raises `smoked(receiver, strain, chill_gain, 0)`, so the receiver's Munchies charge applies
   - close Open Question 8 (rule 21 here)
7. **Hunger, Munchies & Drunk**: a shared hit charges Munchies as the receiver's own hit would (from `smoked` with 0 mg).
8. **Inventory & Storage**: add `give(from, to, kind, amount)`, refused if the receiver's Cooler has no room or the strain is not unlocked for them. Close Open Questions 9 (rule 19 here) and 12 (rule 16 here, its proposal adopted).
9. **Economy**: close Open Question 4: no cash moves between players (rule 19 here).
10. **Interaction (E)**: a friend becomes a target with "Pass to [name]" when the local player's smoking item is shareable. The target uses `pass_range_m` and `pass_cone_deg` (Formula 6 here). In the kayak it is the one target besides the dock, and "Get out" wins. Close Open Question 6.
11. **Settings & Input**: add the `emote` (T; D-pad up; Gameplay only) and `push_to_talk` (V; LB; every context except Main Menu) rows to rule 1 (rule 23 here). Add voice volume and open mic to the Audio tab. Rule 17's "another player is connected" is true while any guest slot is not Free (rule 10 here).
12. **Main Menu & Intro**: close Open Question 7. Rule 19's screen takes the code format (Formula 1; the lobby ID plus the 6-symbol code only as a fallback code, rule 4), "Paddling over to [host]…" with Cancel, and the refusal lines (rule 6). A Steam invite accepted at the title starts the join (rule 5). AC-20's shown case can be written. **Rule 4's notice line** gives the four new title lines ("[host] called it a night.", "Lost [host]'s pond. Nothing of yours changed.", "[host] sent you home." and the join refusal and failure lines of rule 6 and Formula 4) a place in its priority order. With Steam in offline mode, Join a friend is hidden as with no Steam user (rule 2).
13. **Save/Load**: its Multiplayer rows become Designed. Join check 4 also refuses a Steam ID already in the session (Edge Cases here). Add a note beside rule 15 that the Cosmetics wardrobe, outside every slot, is the one thing a guest takes home (rule 17 here). Rule 17's "without writing anything" reads "without writing any save" (the guest's settings file and wardrobe are still written). Close the Multiplayer half of Open Question 2: Steam offline mode counts as no co-op, as with no Steam user (rule 2 here; owner decision 2026-12-20).
14. **HUD & Catch Banner**: new lines: "[name] paddled home", the pass offer and its refusals, gift messages, and the first-join notice. Close Open Question 5: world-space markers are this system's (rule 21).
15. **Flip Phone & FishMail** (In Review): Jordan's page adds the roster, Close the pond, Send home and per-friend mute. "Go Fishin'?" opens the pond if it is closed, then the invite overlay (rule 3). The guest's Turn & Burn item reads **Bounce** (Flip Phone rule 15, owner decision 2026-12-19) and is the leave of rule 7. Close Flip Phone's Open Question 5 ("a solo game hosts only after 'Go Fishin'?'", rule 3). Take the outcome events of rule 3 (`pond_opened` / `pond_open_refused`, `pond_closed` / `pond_close_refused`, `guest_sent_home` / `send_home_refused`, each with `request_id` and a reason key), and exempt "Go Fishin'?" from `request_timeout_s`: the phone shows "Opening…" until its outcome arrives. With Steam in offline mode Jordan reads "No signal." (rule 2).
16. **Pond & Area Travel** (In Review): the guest's forced Travel; the queued trip (held while anyone has a fish on, no new casts while held, "[host]'s heading out") is Multiplayer's rule 13 too, so its owed edit 9 is done here; per-slot entry points; a `join_point` on every pond level; a guest's Head home at a put-in berth dimmed with "[host] picks the pond".
17. ✅ *Done (Home & Dock Menus rule 24).* **Home & Dock Menus**: Give, in Stash on the dock (rule 19).
18. **Shop (Jane)** (Approved 2026-12-19): close its "buying for a friend" question. No; a player buys for themselves, then gives a snack or weed (rule 19).
19. **Level design**: ±(`join_spacing_m` + 1) m clear around each `join_point`, 4 m at most (Formula 9).
20. **Fish Database, Deliveries & Drop Box, Economy, Fishing Log & Unc, Strains & Unlock Chain, Lost Legends, Cosmetics**: their Multiplayer rows change from provisional to this GDD, with no rule change.
21. **Cosmetics** (In Review): its provisional Multiplayer messages (rules 9, 10, 13 and 14) are confirmed by rules 6 and 17 here; close its take-home question (Open Question 1 here, closed 2026-12-18).
22. **ADR-0015** (amendment, for the technical director; see the tension list below): point 2's no-Steam ENet path is development and CI only; point 7 mentions the join hold; point 5 mentions `rtt_cap_s`; the spike adds public-lobby search by data key and a host-refusable lobby-ID join (Open Question 4).

### Tension with accepted ADRs (flagged, not edited)

- **ADR-0015, voice.** Proximity voice (rule 22) needs Steam's voice capture and playback through GodotSteam. ADR-0015 neither decides nor verifies that, so the voice channel would need its own verification item, and probably an ADR-0015 amendment, before voice is built. It is Should Ship, so cutting it removes the need.
- **ADR-0015, the code.** The short code (rule 4, Formula 1) needs the public lobby to be found by its code through a Steam lobby search by data key, and a join by lobby ID to be refusable by the host's handshake (rule 6, check 1). Verification item 4 covers only creating, inviting and joining by lobby id, so both items should be added to the spike (Open Question 4). If search fails, Formula 1 falls back to the raw lobby ID as the code, so a pond still opens.
- **ADR-0015 point 2, ENet.** Point 2 says the "no-Steam case" uses ENet, while rule 2 here and Save/Load AC-29 make no Steam mean no co-op, and Steam offline mode now counts the same (owner decision 2026-12-20). The ADR should say ENet is for development and CI only.
- **ADR-0015 point 7, join timing.** Point 7 binds a join outside the overnight "at once"; rule 6 holds a join while the host is in a transition. Point 7 should mention the hold.
- **ADR-0015, `rtt_cap_s`.** Formula 2 adds a cap that point 5 does not have. It narrows the acceptance and contradicts nothing, but point 5 should mention it.
- **ADR-0007, forced Travel.** The guest's forced Travel is a new use of the forced-kind rule, which ADR-0007 lists for the overnight and the blackout only.
- **ADR-0014, voice routing.** Positioned voice needs a place in the bus layout. The shouts fit the existing SFX world bus.

## Tuning Knobs

An index only: every knob is defined, with its rationale and boundaries, where the last column points. All live in `res://data/tuning/multiplayer.json` (policy `fallback`, Formulas intro) unless the column says otherwise.

| Knob | Default | Safe range | What it changes | Defined in |
|---|---|---|---|---|
| `code_retries` | 3 | 1–10 | Code draws before the lobby-ID-plus-code fallback | Formula 1 |
| `rtt_cap_s` | 0.5 s | 0.2–1.0 s | Most round trip a guest's hook-set is allowed | Formula 2 |
| `hookset_allowance_s` | 0.25 s | 0–0.5 s | Jitter slack on a guest's hook-set | Formula 2 (ADR-0015) |
| `clock_sync_s` | 1.0 s | 0.5–5 s | How often the host sends its clock | Formula 3 |
| `clock_converge_s` | 5.0 running s | 1–30 running s | How gently a guest's clock closes a gap | Formula 3 |
| `clock_snap_s` | 10 running s | 2–60 running s | Gap past which a guest's clock jumps | Formula 3 |
| `disconnect_timeout_s` | 10 s | 5–30 s | Silence before a guest is left or the host is lost | Formula 4 |
| `join_timeout_s` | 20 s | 5–60 s | Longest unanswered "Paddling over…" | Formula 4 |
| `open_timeout_s` | 20 s | 10–60 s | Longest "Opening…" before the pond gives up | Formula 4 |
| `pass_range_m` | 3.0 m | 1.5–5 m | Reach for passing a joint | Formula 6 |
| `pass_cone_deg` | 60° | 20–120° | How squarely the giver must face the friend | Formula 6 |
| `pass_offer_s` | 6 s | 3–15 s | How long an offer waits | Formula 6 |
| `bump_impulse_scale` | 1.0 | 0–2 | How hard a kayak bump pushes (0 turns bumps off) | Formula 7 |
| `bump_min_mps` | 0.3 m/s | 0–1 m/s | Closing speed below which kayaks only touch | Formula 7 |
| `bump_pair_gap_s` | 0.5 s | 0.1–2 s | One push per pair per contact | Formula 7 |
| `voice_full_m` | 5 m | 1–20 m | Full-volume voice distance | Formula 8 |
| `voice_max_m` | 40 m | 25–150 m | Voice and shout silence distance | Formula 8 |
| `join_spacing_m` | 1.2 m | 1.2–3 m | Gap between joiners at the `join_point` | Formula 9 |
| `give_range_m` | 4.0 m | 2–8 m | Reach for a Give | Reference values |
| `give_weed_mg` | 1000 mg | 100–5000 mg | Weed moved per Give press | Reference values |
| `fish_on_pop_s` | 2.0 s | 1–4 s | How long a friend's "FISH ON!" shows | Reference values |
| `shout_bubble_s` | 2.0 s | 1–4 s | How long a shout's bubble shows | Reference values |
| `emote_gap_s` | 2.0 s | 0.5–10 s | Shout spam guard | Reference values |
| `remote_interp_delay_s` | 0.10 s | ADR-0015's | How far behind friends are drawn | Reference values (ADR-0015 point 4) |

`max_players` (4) is a constant, not a knob (Reference values).

## Visual/Audio Requirements

Multiplayer adds very little art of its own: it shows friends with the bodies, kayaks and effects other systems already make. What it adds is a set of **world-space markers** above friends and a few audio cues. Bodies are placeholders until art bible Section 5 (Character Design Direction) is written.

**Visual**

| Event | What the player sees | Notes |
|---|---|---|
| A friend is in the world | Their body and kayak, a **name tag** (Steam name, max 16 characters) and a small **Chill badge** (one icon per Chill state) | Billboarded, readable over water at dusk; follows art bible Section 7 (UI/HUD) for type and colour. Readable distance is a UX number (UI Requirements) |
| A friend is YAK LOCKED | A large **"YAK LOCKED"** sign over their head; their smoke keeps rising | Same lettering as the local YAK LOCKED banner, so it reads as the same joke |
| A friend's FISH ON | **"FISH ON!"** pops over them for `fish_on_pop_s` | A short pop-in, not a slide: it has to catch the eye across the pond |
| A friend's line is out | Their float where it landed | The float model Casting already uses |
| A shout (rule 23) | A speech bubble with "FISH ON!" or "Ayyy!" for `shout_bubble_s` | Same bubble style as the pop |
| A guest leaves | A small splash where their body and kayak were, then nothing | No ragdoll, no fade; a splash is funnier and hides the pop-out |
| A guest joins | They fade in at their join spot (Formula 9) | The fade hides the pop-in; under 0.5 s |
| A bump | The kayak's own bump and capsize effects (Player Controller) | Nothing new here |
| A pass | The receiver's own smoke puff and meter rise (Chill Meter & Smoking) | Nothing new here |

**Audio** (routing is Audio's, ADR-0014)

- **Shouts:** two lines, "FISH ON!" and "Ayyy!", positional, with Formula 8's distance term only, on the SFX world bus at the SFX volume; a muted friend's shouts are muted too. Placeholder recordings are fine for alpha; a few variants each so a spam of shouts does not repeat exactly (Audio's variant rule).
- **Proximity voice** (should ship): positional from the speaker's head, Formula 8's falloff, on the bus the voice ADR amendment names (see Dependencies, ADR tension).
- **Leave splash:** the existing capsize splash, quieter.
- **Join:** no sound. A chime every time someone drops in gets old by the third.

## Game Feel

The feel target is simple: **co-op feels exactly like solo for your own body and your own catch, and friends look smooth, never twitchy.**

- **Your own controls add no network latency.** Your body, cast, hook-set and needle run on your own machine (ADR-0015 point 3), so input-to-motion is the same frame budget as solo, whatever the ping.
- **Your hook-set window is the solo window on your screen** (rule 15). A guest on 200 ms should never feel a bite was stolen (AC-29).
- **Friends are drawn `remote_interp_delay_s` (100 ms) behind, smoothly.** They never jitter or teleport under normal play. A dropped packet makes them hold still briefly, never jump ahead and snap back (Edge Cases).
- **A bump lands one round trip late on the guest who is hit**, because the host decides it (ADR-0015 point 4). At normal ping (under 150 ms) that reads as a physical shove; above that, it can look like a delayed shove. This is accepted as friendslop. The tip itself is instant on the tipped player's machine once the push arrives.
- **A pass is a little social ritual, not a menu:** look at your friend, press E, they press E. The 6 s offer gives the receiver time to notice and react; it should feel like a hand held out, not a timer.
- **Joining should feel fast:** from accepting an invite to standing at the shack in under 20 s on a normal connection, most of it the loading screen.
- **Leaving is never a punishment:** a friend's splash and "[name] paddled home." are the whole cost. No one else's fishing stops.

Feel questions that only a playtest can answer (is ramming fun or griefy, is 3 m the right pass reach) are in Open Questions.

## UI Requirements

Multiplayer owns no screen of its own; it adds content to screens other systems own. Each needs a UX spec (`/ux-design`) before it is built. Proposed spec names in brackets.

| Screen (owner) | What Multiplayer adds | UX spec |
|---|---|---|
| **Jordan's page** on the Flip Phone (Flip Phone & FishMail) | Host: "Go Fishin'?" ("Opening…" until its outcome), the code with **Copy**, the roster (name, slot, per-friend mute), "Close the pond", "Send home". Guest: the roster with mute, and no code but the host's. No Steam or Steam offline: "No signal." | `design/ux/jordan-page.md` |
| **Join a friend** on the title (Main Menu & Intro) | A 6-symbol code field that inserts the dash, accepts paste, and accepts a fallback code of the lobby ID plus 6 symbols (rule 4); "Paddling over to [host]…" with Cancel; refusal and failure lines (rule 6, Formula 4) | `design/ux/join-a-friend.md` |
| **Title messages** (Main Menu & Intro) | "[host] called it a night.", "Lost [host]'s pond. Nothing of yours changed.", "[host] sent you home." | in `join-a-friend.md` |
| **Invite dialogs** (Main Menu & Intro / in-game) | "Turn & Burn and join [host]?", "Leave [host]'s pond and join [new host]?", "End your session and join [new host]?" | in `join-a-friend.md` |
| **World markers** (this system) | Name tag, Chill badge, YAK LOCKED sign, FISH ON pop, shout bubble | `design/ux/world-markers.md`: needs the readable-distance number the QA lens flagged |
| **HUD lines** (HUD & Catch Banner) | "[name] paddled home.", pass offer and refusals, gift messages, first-join notice | covered by `design/ux/hud.md` |
| **Stash** (Home & Dock Menus rule 24) | **Give** to a friend in range, with its refusals | in that screen's spec |
| **Map, Joe and the put-in berth** (Pond & Area Travel) | Guest's Go and Head home dimmed, "[host] picks the pond"; the host's "[name] has a fish on" and a cast's "[host]'s heading out" while a trip is queued | in that screen's spec |
| **Settings → Audio and Controls** (Settings & Input) | Voice volume, open mic toggle; `emote` and `push_to_talk` rows | in Settings' spec |

**Accessibility:** every co-op message is text as well as sound; voice is optional and never needed for any mechanic; the pass prompt and the offer banner use the same `interact` glyph as every other prompt.

## Cross-References

| This GDD's rule or formula | Refers to | What is used |
|---|---|---|
| Rules 1, 9 | Player Controller rules 17, 20–22, Formula 6, AC-33, OQ 6, 8 | Berths, `lie_point`, wake points, the tip test, capsize cost, plain state, walking through each other |
| Rules 1, 9, 12 | Day, Night & Sleep rules 7, 9, Formula 3, 4, OQ 5, 8, Edge Cases, AC-18 | One clock, shared bed, wake points, `midnight_grace_s`, "everyone in bed", clock never backwards |
| Rules 2, 5, 6, 7, 8, 17 | Save/Load rules 12–18, Formula 1, Edge Cases | Records by Steam ID, restore and creation, leave copy, host-only writes, no offline co-op |
| Rules 5, 6 | Main Menu & Intro rules 4, 19, OQ 7, Edge Cases | Join a friend; the title's notice line |
| Rules 6, 7, 17 | Cosmetics rules 1, 8–11, 13, 14 | The wardrobe as the one take-home; `cosmetic_earned`, `cosmetic_weight`, `cosmetic_backfill`; look ids |
| Rules 7, 10 | Settings & Input rules 15, 17 | The settings file outside saves; "another player is connected" |
| Rules 6, 11, 13 | Scene Flow & Loading rules 15, 16, OQ 4, 5 | Forced kinds, Travel, the new join kind |
| Rule 10 | Settings & Input rules 1, 17, 20, Edge Cases | No pause in co-op; new actions |
| Rules 9, 13, 24 | Pond & Area Travel rule 2, Edge Cases | Anyone buys, only the host goes; the queued trip; entry points; pond levels and their `join_point` |
| Rule 14 | Bite Timing rule 17; Fish Database Co-op; Chill rule 16; Inventory rule 1; Economy rule 15; Deliveries rule 16; Fishing Log rule 8 | Per-player loop, host-run |
| Rule 15, Formula 2 | Bite Timing Formula 3, rule 14, OQ 2; ADR-0015 point 5 | `hookset_window_base`, midnight stop, acceptance |
| Rule 16 | Inventory & Storage rule 5, OQ 9, 12, Edge Cases | Where its rules run; beer not in the Cooler |
| Rule 18 | Chill Meter & Smoking rules 4, 16, 17, Formula 1, 2, OQ 7, 8; Gear & Item Database (shareable flag); Hunger, Munchies & Drunk | Checks, `apply_shared_hit`, `grams_per_hit_mg`, `can_smoke` |
| Rule 19 | Economy OQ 4; Strains & Unlock Chain `unlocked`; Home & Dock Menus rule 24; Shop (Jane) | Gifts, unlock check, Give in Stash |
| Rules 2, 3, 7 | Flip Phone & FishMail rules 5, 13, 15, OQ 5 | Jordan's page, outcome events, "No signal.", Bounce |
| Rule 21 | Casting & Tangle | The float model |
| Rule 18 | Interaction (E) `reach_m`, rule 15, OQ 6 | The friend target |
| Rule 21 | HUD & Catch Banner OQ 5 | World markers vs the HUD |
| Interactions table | Lost Legends | Legend flags |
| Formula 7 | Player Controller Formula 6 (`tip_threshold`, `bump_velocity_cap_mps`, `capsize_grace_s`) | Replaces its provisional "× 1.0" |
| Visual/Audio | Audio (buses, variants); ADR-0014 | Shout and voice routing |
| Whole document | ADR-0002, 0004, 0006, 0007, 0008, 0012, 0013, 0014, 0015 | Slots and game time, tuning data, `apply_push`, `join_point`, record map, profile folder, NetSession |

## Acceptance Criteria

Each criterion names its test type: **[Logic]** is an automated gdUnit4 unit test under `tests/unit/multiplayer/`. **[Integration]** is an automated test of two or more game instances, which ADR-0015 lets run on one machine over ENet (`tests/integration/multiplayer/`). **[Steam]** is a manual two-machine run on real Steam accounts, with a retained log or screenshot. **[UI]** and **[Visual]** need a retained screenshot in `production/qa/evidence/`. "Two instances" means a host and a guest; slots are numbered 1–4 as in rule 1.

### The session (rules 1–9)

- **AC-01 [Integration] (rule 1)** GIVEN a host with guests in slots 2 and 4, WHEN a new guest joins, THEN it gets slot 3. AND WHEN the slot-2 guest leaves and another joins, THEN the newcomer gets slot 2 and its record is chosen by Steam ID, not slot.
- **AC-02 [UI] (rule 2)** GIVEN a profile with no signed-in Steam user, WHEN the player opens the title and Jordan's page, THEN "Join a friend" is not shown, Jordan's page reads "No signal." with nothing offered, and no direct-address join is offered in a release build. AND GIVEN Steam signed in but in offline mode, THEN the same holds.
- **AC-03 [Steam] (rule 3)** GIVEN a solo game in Gameplay, WHEN the player picks "Go Fishin'?" on Jordan's page, THEN without a reload the role becomes Host, Steam's invite overlay opens, and the page shows a code, a one-line roster, "Close the pond" and "Send home". AND WHEN "Go Fishin'?" is pressed again, THEN only the overlay reopens and the code is unchanged. AND GIVEN a Steam lobby creation stubbed to take 8 s, THEN Jordan's page shows "Opening…" throughout, no "No answer. Try again." appears, and the page updates on `pond_opened`. AND GIVEN a lobby creation stubbed never to return, THEN at `open_timeout_s` (20 s) `pond_open_refused(steam_failed)` is raised, the role is Solo and "Couldn't open the pond. Try again?" shows.
- **AC-04 [Integration] (rule 3)** GIVEN a host with no guests, WHEN the host picks "Close the pond", THEN the role returns to Solo. GIVEN a host with one guest, WHEN they close the pond, THEN the guest stays and a new join is refused with "[host] closed the pond."
- **AC-05 [Logic] (rule 4, Formula 1)** GIVEN the code `K7P4QX`, WHEN Join a friend parses "k7p 4qx", "K7P-4QX" and "K7P4QX", THEN all three match. AND "109775241234567890-K7P4QX" is read as a fallback code: lobby ID 109775241234567890 with code `K7P4QX` in the handshake. AND an input of 18 digits alone shows "Codes look like K7P-4QX." with nothing sent. AND "K7P-4Q" or a code containing "O" shows "Codes look like K7P-4QX." with nothing sent.
- **AC-06 [Logic] (Formula 1)** GIVEN a seeded generator, WHEN 100,000 codes are drawn, THEN every code is 6 symbols, all from `23456789ABCDEFGHJKMNPQRSTUVWXYZ`. AND GIVEN a stub that reports every draw as taken, WHEN the pond opens, THEN exactly `code_retries` (3) draws in all are tried and the code shown is the lobby ID followed by the third draw; a join with the lobby ID and any other 6 symbols fails check 1. AND GIVEN a stub whose search fails every time, THEN the same 3 draws in all are tried before the fallback.
- **AC-06b [Integration] (rule 3, rule 6 check 1, owner decision 2026-12-20)** GIVEN an open pond with code K7P-4QX, WHEN a joiner sends a join by the lobby's ID with no code, not from a Steam invite or a friend's "Join Game", THEN the host refuses it with "No pond with that code." and no slot changes. AND the same join carrying K7P4QX is accepted. AND a join from a Steam invite with no code is accepted.
- **AC-07 [Integration] (rule 5)** GIVEN a player in their own solo game, WHEN they accept an invite and choose Yes, THEN their game is saved (the save file's timestamp changes) before the join starts. AND choosing No leaves the game and its save unchanged. AND GIVEN a guest in host A's session, WHEN they accept host B's invite, THEN "Leave [host]'s pond and join [new host]?" shows, and Yes leaves A (A shows "[name] paddled home.") before joining B. AND GIVEN a host with one guest, WHEN they accept an invite, THEN "End your session and join [new host]?" shows, and Yes saves every record, sends the guest "[host] called it a night.", then joins. AND GIVEN a host with no guests, THEN "Turn & Burn and join [host]?" shows, and Yes saves and closes the pond before the join.
- **AC-08 [Integration] (rule 5, Formula 4)** GIVEN a host that never answers (stubbed), WHEN a guest joins, THEN "Paddling over to [host]…" shows, and at `join_timeout_s` (20 s ± 1 frame) it fails with "Couldn't reach [host]. Try again?".
- **AC-09 [Integration] (rule 6)** For each of the five checks, GIVEN a join that fails only that check, WHEN it arrives, THEN the guest is back at the title with that check's exact line from rule 6's table. AND GIVEN a join that fails checks 2 and 5, THEN only check 2's line shows (first failure wins). AND GIVEN a Steam ID already in the session, WHEN it joins again, THEN check 4's line shows.
- **AC-10 [Integration] (rule 6)** GIVEN a host mid-push-off, WHEN a guest's join is accepted, THEN the guest's slot reads Waiting and the guest stays on "Paddling over…" until the host's `transition_finished`, then loads the host's area. No join timeout fires while held.
- **AC-11 [Integration] (rule 7)** GIVEN a guest with a fish on the needle, WHEN the guest's process is killed, THEN after `disconnect_timeout_s` the host shows "[name] paddled home.", their body and kayak are removed, the catch is dropped, and the host's copy of their record matches their state at the leave. AND none of the guest machine's three save-slot files changed during the session.
- **AC-11b [Integration] (rules 7 and 17, Cosmetics rules 9 and 10)** GIVEN a guest whose log raises `pond_completed(P)` in the host's save, THEN the guest's wardrobe holds `pond:P` and the guest's three slot files are byte-identical. AND GIVEN a guest whose record already meets `pond:P` when they rejoin, THEN the host sends `cosmetic_backfill` with `pond:P` and the key is added marked seen, with no banner.
- **AC-11c [Integration] (rule 7)** GIVEN a guest who picks Bounce, THEN the host shows "[name] paddled home." on the frame the leave arrives, without waiting `disconnect_timeout_s`.
- **AC-12 [Integration] (rule 8)** GIVEN a host with two guests, WHEN the host Turn & Burns, THEN the host's save holds all three records and both guests land on the title with "[host] called it a night."
- **AC-13 [Integration] (rule 8, Formula 4)** GIVEN a guest, WHEN the host's process is killed, THEN at `disconnect_timeout_s` (10 s ± 1 frame) the guest is at the title with "Lost [host]'s pond. Nothing of yours changed." and no role becomes Host (no migration).
- **AC-14 [Integration] (rule 8)** GIVEN a host and one guest, WHEN the host picks Send home on that guest, THEN the guest sees "[host] sent you home." on the title and the host's roster no longer lists them.
- **AC-15 [Logic] (rule 9, Formula 9)** GIVEN a `join_point` at the origin facing −Z with `join_spacing_m` 1.2, WHEN slots 2, 3 and 4 are placed, THEN they stand at x = −1.2, 0 and +1.2 m (along the marker's right) and face as the marker. AND each slot's kayak is at its own berth. AND a config with `join_spacing_m` 0.8 (below its 1.2–3 range) loads with 1.2 and one warning names the key.
- **AC-15b [Integration] (rule 9, Formula 9)** GIVEN a party on a pond level, WHEN a guest joins, THEN they appear in their kayak at the pond's `join_point` (Formula 9's position for their slot), and their kayak is at least `join_spacing_m` from every other joiner's kayak.
- **AC-16 [UI] (rule 9)** GIVEN a guest joining this host's save for the first time (this join created the guest's record, Save/Load rule 13; nothing extra is stored), WHEN they are placed, THEN the notice "Fishing at [host]'s: what you catch here stays in [host]'s world. Your looks come home with you." shows once. AND on their second join to the same host, whose save now holds their record, it does not show.

### Time (rules 10–12)

- **AC-17 [Integration] (rule 10)** GIVEN a host and a guest, WHEN the host opens Settings, the phone and a dock menu, and the window loses focus, THEN the host's `time_of_day` keeps advancing at the solo rate throughout. AND GIVEN a host with the pond open and no guests, WHEN they open Settings, THEN the game pauses as in Solo.
- **AC-18 [Logic] (Formula 3)** GIVEN `clock_rate` 1/60 h/s, `clock_converge_s` 5 and `clock_snap_s` 10: a guest 0.5 running s (0.5/60 h) ahead of `target_h` runs at rate 0.9; 2 s behind, 1.4; 5 s or more ahead, 0 (never negative); 11 s behind, `t_local` jumps to `target_h`. GIVEN `t_local` 23.999 h and 2 s behind, THEN after one frame `t_local` is at most 24.0. Across a 10-minute randomized sync trace, `t_local` never decreases. Across a steady 10-minute trace with `clock_sync_s` 5 and no jitter, the rate multiplier stays within 1 ± 0.05 and |error_s| ≤ 0.1 s after the first 10 s.
- **AC-19 [Integration] (rule 11)** GIVEN a host and a guest, WHEN only the guest pushes off, THEN the world clock keeps advancing on both while the guest's own Chill meter, Hunger and Munchies do not change during their transition.
- **AC-20 [Integration] (rule 11)** GIVEN two players who start push-offs 1.0 s apart, each lasting 3.0 s, WHEN both run, THEN the world clock stops for exactly the 2.0 s they overlap (± 1 frame) and restarts when the first one finishes.
- **AC-21 [Integration] (rule 12)** GIVEN the host in bed and a guest still up, WHEN the guest disconnects, THEN the overnight starts on the frame the host applies the leave (an announced leave, or Formula 4's timeout; Day, Night & Sleep Formula 4), not later than that frame.

### Travel (rule 13)

- **AC-22 [Integration] (rule 13)** GIVEN a guest at the shack Map, WHEN they open a pond page, THEN Buy works with their own cash (their wallet drops, the host's does not) and Go reads "[host] picks the pond", dimmed and unpressable. AND GIVEN a guest in their kayak at a put-in berth, THEN Head home reads "[host] picks the pond", dimmed.
- **AC-23 [Integration] (rule 13)** GIVEN a host and two idle guests, WHEN the host starts a Travel, THEN both guests start a forced Travel to the same destination within one network round trip and arrive at the entry point for their own slot.
- **AC-24 [Integration] (rule 13)** GIVEN a guest with a fish on the needle, WHEN the host presses Go, Head home or Fly, THEN the host sees "[guest] has a fish on. Heading out after.", the trip is queued, no request reaches Scene Flow, and no player changes level. AND while it is queued, a cast by any player (host or guest) is refused with "[host]'s heading out". AND GIVEN a guest cast sent on the same frame the hold starts, WHEN it reaches the host, THEN the host cancels it and the guest sees "[host]'s heading out". AND WHEN the host presses the control again, THEN the trip is dropped and `trip_held` off reaches every player; AND GIVEN a held trip, WHEN an overnight starts, THEN it is dropped.
- **AC-25 [Integration] (rule 13)** GIVEN the same queued trip, WHEN the guest lands the fish, THEN the trip starts on the first frame no one has a fish on, with no second press by the host, and every guest's forced Travel starts within one round trip.
- **AC-26 [Integration] (rule 13, Edge Cases)** GIVEN a guest In Bed, WHEN the host travels, THEN the guest leaves In Bed and no longer counts as in bed.

### The loop for every player (rules 14–17)

- **AC-27 [Integration] (rule 14)** GIVEN a host and a guest who each land a different fish, THEN each fish appears only in its catcher's log and stringer. AND the guest's smoke does not change the host's spawn odds (same seed, same table with and without it).
- **AC-28 [Logic] (rule 15, Formula 2)** GIVEN `hookset_window` 1.5, `hookset_allowance_s` 0.25, `rtt_cap_s` 0.5: a press at elapsed 1.40 s arriving at 1.52 s with rtt 0.12 is **accepted**; elapsed 1.40 arriving at 2.30 with rtt 0.9 is **dropped** (cap 2.25); elapsed 1.51 is **dropped** whatever the arrival; elapsed 1.50 arriving at exactly 2.25 with rtt 0.5 is **accepted**; a second press for the same `bite_id` is **dropped**. With `hookset_window` 2.0, elapsed 1.90 arriving at 2.75 with rtt 0.6 is **accepted** (limit 2.0 + 0.5 + 0.25).
- **AC-29 [Steam] (rule 15)** GIVEN a guest on a link with 200 ms added round trip, WHEN they hook 20 bites at their own 1.0–1.4 s presses, THEN at least 19 of 20 are accepted (only jitter may lose one), and the window they see is 1.5 s measured on their own screen.
- **AC-30 [Integration] (rule 16)** GIVEN a guest who moves a stack in their Tackle Box, WHEN the wake-up save runs, THEN the host's save holds the moved stack. AND spoilage on the guest's stringer is applied by the host (a stubbed host clock advances it; the guest's local clock does not).
- **AC-31 [Integration] (rule 17)** GIVEN a guest who earns $500 and a strain unlock in host A's save, WHEN they later join host B, THEN host B's copy of them has neither, and the guest's own solo save is byte-identical to before.

### Friendslop (rules 18–21)

- **AC-32 [Logic] (Formula 6)** GIVEN the giver aiming along +X, Sam at 2.4 m 20° off and Alex at 1.8 m 50° off, with `pass_range_m` 3.0 and `pass_cone_deg` 60, THEN the target is Sam. GIVEN Sam at exactly 3.0 m and 30°, THEN Sam is a candidate; at 3.01 m, not. GIVEN two friends at equal distance, THEN the lower slot wins.
- **AC-33 [Integration] (rule 18)** GIVEN a giver with Rolling Papers equipped and 2 g of an unlocked strain, and a receiver who can smoke, WHEN the giver offers and the receiver presses E within `pass_offer_s`, THEN the giver's stack drops by exactly one `grams_per_hit_mg`, the giver's meter does not move, the receiver's meter rises by the giver's Formula 1 gain, and the receiver's Munchies charge as for their own hit.
- **AC-34 [Integration] (rule 18)** GIVEN a receiver who is YAK LOCKED, WHEN they press E on an offer, THEN nothing is paid, the giver sees "[name]'s too baked", and both stacks and meters are unchanged. Repeat for `can_smoke` false ("[name]'s got the munchies") and the giver at 0 mg ("Out of [strain]").
- **AC-35 [Integration] (rule 18)** GIVEN an offer nobody takes, WHEN `pass_offer_s` (6 s) passes, THEN the giver sees "[name] didn't take it." and nothing is paid. AND a second giver's offer to the same receiver shows only after the first ends.
- **AC-36 [Integration] (rule 18, Pillar 1)** GIVEN a receiver who has not unlocked the giver's strain, WHEN they take the hit, THEN their meter rises and their strain readout and odds do not change.
- **AC-37 [Integration] (rule 19)** GIVEN a friend 3 m away with Cooler room, WHEN the player presses Give on a 2.5 g stack of a strain the friend has unlocked, THEN 1 g moves per press: 1, 1, then 0.5 g, and the stack is gone. AND for a strain the friend lacks, "[name] hasn't earned that one" and nothing moves. AND with the friend's Cooler full, "[name]'s Cooler is full" and nothing moves. AND at 4.1 m, "[name]'s too far". (Give is pressed in Stash, on the dock.)
- **AC-38 [Logic] (rule 19)** GIVEN any request to give cash, gear or beer between players, THEN the host refuses it and no container or wallet changes.
- **AC-39 [Logic] (Formula 7)** GIVEN two Rentals (tip 5.0 m/s), `bump_impulse_scale` 1.0, `bump_min_mps` 0.3: one at 4.5 m/s into a stopped one gives both a 4.5 push and neither tips; head-on at 4.5 each gives 9.0 and both tip; closing 0.29 gives no push; two kayaks sliding side by side (closing 0) get no push; a second contact of the same pair within `bump_pair_gap_s` gives no push.
- **AC-40 [Integration] (rule 20)** GIVEN a guest mid-needle, WHEN the host's kayak rams theirs head-on at a closing speed above the guest kayak's tip threshold, THEN the guest's own machine runs the tip, the catch is lost, and a second ram within `capsize_grace_s` does not tip them again.
- **AC-41 [Integration] (rule 20)** GIVEN a kayak that is Boarding, WHEN another kayak hits it at 6 m/s, THEN neither kayak is pushed. AND two players on foot walk through each other.
- **AC-42 [Visual] (rule 21)** GIVEN a host and a guest 10 m apart, THEN each sees the other's body with a name tag and Chill badge. WHEN the guest goes YAK LOCKED, THEN the host sees a "YAK LOCKED" sign over them. WHEN the guest gets FISH ON, THEN "FISH ON!" pops over them for 2 s and their float is drawn where it landed. The local player's HUD shows none of the friend's state.
- **AC-43 [Integration] (rule 21, Edge Cases)** GIVEN a friend whose state stops arriving for 3 s, THEN their body holds its last pose (no extrapolation) and resumes from there.
- **AC-44 [UI] (Edge Cases)** GIVEN a Steam name of 20 characters, THEN the tag shows the first 16 then "…". GIVEN a name with no glyph in the font, THEN the tag reads "Player [slot]".

### Should ship (rules 22–23, Formula 8)

- **AC-45 [Logic] (Formula 8)** GIVEN `voice_full_m` 5, `voice_max_m` 40, slider 1, not muted: gain is 1.0 at 5 m, 0.5 at 22.5 m, 0 at 40 m and 0 at 60 m. With the friend muted, 0 at any distance. A config with `voice_max_m` 9 (below its 25–150 range) loads with `voice_max_m` 40, and one warning names the key (policy `fallback`).
- **AC-46 [Steam] (rule 22)** GIVEN two players 10 m apart, WHEN one holds V and speaks, THEN the other hears them. WHEN they release V, THEN nothing is sent. WHEN the listener mutes them on Jordan's roster, THEN they are silent.
- **AC-47 [Integration] (rule 23)** GIVEN a player with a catch in progress, WHEN they press `emote`, THEN "FISH ON!" plays and a bubble shows for 2 s to players within `voice_max_m`. With no catch it is "Ayyy!". A second press within `emote_gap_s` does nothing. AND a listener who muted that player hears no shout. AND `emote` does nothing outside Gameplay; `push_to_talk` does nothing on the Main Menu.

### What a guest cannot do (rule 24)

- **AC-48 [Integration] (rule 24)** GIVEN a guest, WHEN they send each of these requests directly (bypassing the UI): close the pond, Send home, start a Travel, save, Repack, pause, THEN the host refuses each one and the host's state, save file and clock are unchanged.

### Budgets and cross-system

- **AC-49 [Steam] (ADR-0015 point 9)** GIVEN a 4-player session where every player is fishing and paddling for 10 minutes, THEN the average upload per guest is ≤ 64 kbit/s and Multiplayer's per-frame cost on the host is ≤ 0.3 ms (profiler capture retained).
- **AC-50 [Integration] (cross-system: Save/Load, Day/Night, Scene Flow)** GIVEN a host and a guest, WHEN they fish a full day, sleep together, wake, the guest leaves, and the host Turn & Burns, THEN reloading the host's save restores the guest's frozen record (cash, log, Cooler) as it was at the leave, and the next join of that Steam ID resumes from it.
- **AC-51 [Logic] (solo unchanged, Pillar 5)** GIVEN Role Solo, THEN no Multiplayer node sends or receives anything, `players_connected` is 1, and every per-system solo test passes unchanged with Multiplayer loaded.

### Coverage check (QA lens)

- **Rules covered:** 1–24 each have at least one criterion. **Formulas covered:** 1–4 and 6–9 (Formula 5 was removed), each with a boundary case (AC-05/06, 28, 18, 08/13, 32, 39, 45, 15).
- **Added at the first design review (2026-12-20):** AC-06b (a lobby-ID join without the code is refused), AC-11b (the wardrobe travels, slot files untouched), AC-11c (an announced leave is immediate), AC-15b (a kayak join on a pond level).
- **Edge cases promoted** because they could ship broken: held join (AC-10), host loss (AC-13), In Bed travel (AC-26), double press (AC-28), unlocked-strain pass (AC-36), Boarding no-push (AC-41), stale state (AC-43), long names (AC-44).
- **Not automatable:** AC-29, 46 and 49 need real Steam on two machines; they wait on ADR-0015's GodotSteam spike. AC-42 is a screenshot. Whether a bump or a pass *feels* fun is a playtest question, not a criterion (Open Questions).
- **Gap flagged, no design change made:** rule 21's name-tag readability at distance has no number. It belongs in the UX spec for the world markers.

## Open Questions

| # | Question | Owner | Needed by |
|---|---|---|---|
| 1 | ~~**Cosmetics take-home vs no cross-save.**~~ **Closed 2026-12-18 (owner): the wardrobe travels; it is the one thing a guest takes home** (rules 7 and 17; Save/Load's note is owed edit 13). | Owner | Closed |
| 2 | **Steam app ID.** Lobbies, invites and voice need the game's own Steamworks app ID; development can use the test ID (480). When is the real one registered? | Owner / producer | Before the first Steam test (AC-03, 29, 46, 49) |
| 3 | **Voice under ADR-0015.** Proximity voice is not in ADR-0015 or its verification items, and ADR-0014's Voice bus is for game voice lines. Amend ADR-0015 (Steam voice capture and playback through GodotSteam) and name a bus, or cut voice now and rely on Discord? | Technical director | Before voice is scheduled |
| 4 | **Code lookup and the public lobby** (owner decision 2026-12-20: the lobby is public, the code is checked on join). The GodotSteam spike must confirm: (a) a public lobby can be found by searching its data key for the code (Formula 1); (b) a join by lobby ID can be refused by the host's handshake, so a stranger who finds the lobby in a list cannot join without the code (rule 6, check 1); (c) how the host recognises a join that came by a Steam invite or a friend's "Join Game". (The fallback code's exposure is closed 2026-12-20: it is the lobby ID plus the 6-symbol code, Formula 1.) Until (c) is answered, a join without the code is refused unless the joiner is the host's Steam friend (rule 6, check 1). If search is unreliable, Steam invites still work. | Technical director | GodotSteam spike |
| 5 | ~~**"Head home" means two things.**~~ **Closed 2026-12-19:** the guest's item is **"Bounce"** (Flip Phone rule 15); "Head home" stays Pond & Area Travel's put-in prompt. | Owner | Closed |
| 6 | **Playtest: ramming.** Is tipping a friend fun or griefy at the shipped thresholds? Watch for players who avoid each other on the water. Knob: `bump_impulse_scale`. | Owner (playtest) | First co-op playtest |
| 7 | **Playtest: passing reach and offer time.** Do 3 m and 6 s feel natural between kayaks? Knobs: `pass_range_m`, `pass_offer_s`. | Owner (playtest) | First co-op playtest |
| 8 | **Guest asks to travel.** Guests cannot Go (rule 13). Should a guest be able to "ask [host] to go" from the Map, which pings the host? Out of alpha scope unless playtests show guests stuck. The queued trip (rule 13, owner decision 2026-12-20) now stops new casts while a trip is held, so a guest cannot block a trip forever by casting again; Send home remains the host's remedy for a guest who will not reel in. | Owner | After the first co-op playtest |
