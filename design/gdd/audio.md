# Audio

> **Status**: Approved 2026-11-25 (designed 2026-11-24, lean, guided, standard tier; first design review 2026-11-25, lean: NEEDS REVISION, 2 blocking and 9 recommended, all revised the same session; second design review 2026-11-25, lean: APPROVED, 0 blocking, 3 recommended applied after approval, not re-reviewed: AC-25 and AC-33 name the internal buses, rule 16's quip ends when the Cutscene / Loading context starts, rule 19's pause trigger is `game_time_paused` only)
> **Creative Director Review (CD-GDD-ALIGN)**: skipped — Lean mode
> **Author**: owner + Claude (design-system, lean, guided)
> **Last Updated**: 2026-11-25
> **Last Verified**: 2026-11-24
> **Implements Pillar**: Pillar 4 (Budget Charm), Pillar 2 (Chill First, Never Punishing), Pillar 3 (Real Fish, Real Places, Pun Names)

## Summary

Audio turns the events every other system already emits into sound, on six buses the player controls: Master, and under it Ambient, Music, Sound effects, Voice and Phone & UI. It plays a pond ambience that follows the time of day, a per-area soundtrack (placeholder tracks until the real ones are made), a TV-announcer voice for the catch banner's quips, and retro, comic effects in which no miss ever sounds like a failure. It ducks the world for covers, voice and FISH ON, and muffles it while YAK LOCKED.

> **Quick reference** — Layer: `Presentation` · Priority: `Vertical Slice` · Key deps: `Scene Flow & Loading; Day, Night & Sleep; Settings & Input`

## Overview

Audio is everything the player hears. It covers the pond's ambience for each area and time of day, the sound effects other systems' events ask for, the voiced catch-banner lines, the phone and UI sounds, and the mix that keeps all of them in their places. It owns the buses that Settings & Input's six volume sliders drive. It turns the events that fifteen other systems already emit (FISH ON, a needle stop, a hit, a sale, a footstep) into sounds; those systems never play sound themselves, and their GDDs' Visual/Audio tables are the requests this system fulfils. The player meets Audio passively. The place sounds like a North-Eastern pond at dusk (loons, peepers, lapping water, wind in pines), every action answers with a retro, slightly comic sound, and a miss or a lost fish never sounds like a failure (Pillar 2). Without Audio, the Budget Charm look (Pillar 4) has no voice, the "TV broadcast" catch banner loses its cheesy line, and the moment a fish bites is a picture with no chirp. Every cue that carries information also has a visual on the HUD, so a player with the sound off misses the charm but nothing they need to play.

## Detailed Design

### Core Rules

*`game-designer`, `audio-director` and `sound-designer` not consulted for this section — Lean mode. Review manually before production.*

Values named here (`duck_voice_db` and the rest) are in Formulas. Rules marked *owner decision* were chosen on 2026-11-24; the rest are proposed and open to review.

**Buses and the mix**

1. **Six player buses: Master and five under it.** Every sound plays on exactly one player bus, named in its cue's data (rule 4):

   | Bus | Slider (Settings & Input) | Carries |
   |---|---|---|
   | **Master** | Master | Everything below |
   | **Ambient** | Ambient | The ambience beds and spot sounds (rules 9 to 11), the menu's ambience, the loading screen's ambience |
   | **Music** | Music *(new; owed edit to Settings & Input rule 8)* | The area soundtracks and the intro's bed (rules 12 and 13) |
   | **Sound effects** | Sound effects | Every event sound from the gameplay systems, including the catch jingle, the log jingle and the banner stings |
   | **Voice** | Voice (banner lines) | The announcer's quips (rule 16) |
   | **Phone & UI** | Phone & UI | Menu and Settings sounds, the flip phone's keys and ringtones, the warning and head-home chimes |

   The Music bus and its slider are new (owner decision: the game has per-area soundtracks, rule 12). The slider joins Settings & Input's Audio tab with the same 0 to 100 range and Formula 7 curve; its proposed default is 60, so music sits under the ambience.

   **Two internal buses under Sound effects** (owner decision 2026-11-25, first design review). Sound effects is split into **SFX world**, which carries every Sound effects cue except the cover cues, and **SFX cover**, which carries the cover cues alone (rule 14). Both sit at unity under Sound effects, so the Sound effects slider sets both, and the player never sees them: there is no slider for either. A cue names its player bus; a Sound effects cue flagged as a cover cue (rule 4) is routed to SFX cover, every other one to SFX world. Ducks that rule 14 and rule 15 put on Sound effects are applied on these internal buses (rule 2), which is what lets the cover duck miss the cover cues.

2. **The player's slider is never overwritten.** Settings & Input's Formula 7 sets each bus's level. Everything this system does to the mix (ducks, the cover, the YAK LOCKED muffle, the focus mute) is applied as a separate gain or filter stage on top of that level, and is removed by restoring the stage, never by writing the slider's value back. A duck or the muffle sits on the bus it names, except that a duck on Sound effects sits on its internal buses: the cover duck on SFX world only, the voice duck on SFX world and SFX cover both (rule 1). A slider at 0 stays silent through every rule here.

3. **Ducks are dB offsets that add, with a floor** (Formula 2). A bus can be ducked by several causes at once (a voice line during a cover); their offsets add, and the total never goes below `duck_floor_db`, so a bus is quieted, never silenced by a duck.

**Cues: how a system's event becomes a sound**

4. **Systems emit events; Audio owns every sound.** No other system plays a sound. Each event named in another GDD's Visual/Audio table maps to a **cue** in this system's cue table (data, not code). A cue holds: its id, one or more audio file variants, its bus, its priority tier (rule 6), whether it is positional (rule 8), its per-cue instance cap, its minimum retrigger gap, whether it loops, whether it is a **game-time** sound (paused with game time, rule 19), whether it is a cover cue (rule 14; a Sound effects cover cue is routed to SFX cover, rule 1), its **soft tag** (miss, escape, refusal or "nope", or none; Formula 6 checks every tagged cue), and a small random pitch and volume spread. An event with no cue in the table plays nothing, and the load check (rule 21) lists it.

5. **Variants never repeat back to back.** A cue with two or more variants picks one at random, never the one it played last, as the HUD's quips never repeat a line twice in a row (HUD & Catch Banner rule 11). A cue with one variant gets its variety from the pitch and volume spread alone.

6. **Four priority tiers.** **Critical:** `fish_on` alone (Bite Timing: "the highest-priority cue in the fishing mix"). **High:** the needle's stop sounds, the catch jingle, banner stings, the announcer's quips and the two warning chimes. **Normal:** every other event sound. **Low:** footsteps, `target_gained`, spot sounds. Tiers decide who loses a voice when the pool is full (rule 7) and who ducks whom (rule 15).

7. **A fixed pool of voices.** The game plays at most `voice_pool_size` sounds at once. A cue that would exceed its own instance cap does not play. A cue that finds the pool full takes the voice of the oldest sound of a lower tier; if there is none, it does not play. A Critical cue is never refused and never has its voice taken. A cue retriggered inside its minimum gap does not play (Interaction asks for `target_gained` at most once per 0.1 s; that is its gap).

8. **The player's own sounds are not positional; the world's are.** Sounds from the local player's own actions (cast, needle, hit, footsteps, paddle, UI, voice) play flat, centred, at full level, because the camera is the player's head. Sounds that come from a place play in 3D at that place: the ambience spot sounds (rule 10), objects such as The Drop Box's lid when another player opens it, and, in co-op, every other player's action sounds at that player's position (provisional, Multiplayer).

**Ambience**

9. **Every scene has an ambience set.** A set has one looping **bed** for each of the four phases (Dawn, Day, Dusk, Night) and a list of **spot sounds** with their phases. The Vertical Slice needs three sets: the shack interior, the home dock and Lil' Puffin' Pond. The brief's references fix the phases' content: dawn birdsong, the daytime pond, dusk loons and peepers, night crickets and lapping water (Day, Night & Sleep Visual/Audio), with wind in pines under all four. The shack interior's set is the outdoor beds heard through walls (a low-pass and a lower level), plus its own room tone.

10. **Spot sounds are occasional, placed and random.** A loon call, a fish jumping, a woodpecker. Each ambience set runs **one** spot timer, not one per spot sound, with gaps between `spot_gap_min_s` and `spot_gap_max_s` (Formula 3). When it fires, one spot sound is picked at random from those allowed in the current phase, never the one the set played last when two or more are allowed (as rule 5), and it plays at a random emitter placed in the scene for it. If no spot sound is allowed in the current phase, nothing plays and the next gap is drawn. No spot sound plays during Cover or Hold.

11. **The bed follows the phase.** On Day, Night & Sleep's `phase_changed`, the old phase's bed crossfades to the new one over `phase_xfade_s` of real time (Formula 4). When a scene is shown (Reveal, or the first frame of a scene) the bed starts directly at the current phase with no crossfade, so Audio never needs `phase_changed` to fire on a load (this answers Audio's half of Day, Night & Sleep Open Question 10). The bed always plays the current phase: a load in the middle of Dusk plays the Dusk bed at once.

**Music**

12. **Every area has a soundtrack slot** (owner decision). There are eight slots, one per area in the brief's order (North East first), plus an **intro** slot (rule 13). Each slot names one looping track in data. Until the real soundtrack exists, every slot holds a **placeholder track**, and replacing it is a file swap with no code change. A slot with no file plays nothing and is listed by the load check (rule 21). The area's track plays on the Music bus, under the ambience, everywhere in that area: the shack, the dock and every pond. It does not change with the phase or the scene within the area, and it continues across a push-off, a climb-out and the overnight (all inside one area), ducked by the cover like the rest of the world (rule 14). A Travel to another area fades the old track out with the cover and starts the new area's track at Reveal (provisional, Pond & Area Travel).

13. **The intro plays the intro slot.** Main Menu & Intro's "quiet music bed under the cards" is the intro slot on the Music bus, starting with the first card and fading out with the intro's own fade (Scene Flow's Start Cover). A skip fades it with that fade; it never cuts or stings. The main menu plays its ambience (Main Menu & Intro Visual/Audio) and no music.

**Covers and the overnight** (answers Scene Flow & Loading Open Question 10)

14. **A cover ducks the world.** When Scene Flow & Loading's Cover reaches its fade (after any cutscene), the **cover duck** lowers Ambient, Music and Sound effects by `cover_duck_db` over the same `cover_fade_s`, so sound and picture go down together. Voice and Phone & UI are not ducked, so the menu's and the loading screen's UI sounds stay clear. The duck holds through Hold and lifts over `cover_fade_s` with Reveal's fade. During a cutscene (push-off, climb-out, the intro) nothing is ducked by the cover, because the cutscene's own sounds are the point; on a skip, the cutscene's sounds fade with the picture's fade, so a skip only shortens what is heard (Scene Flow & Loading Visual/Audio).
    - **Cover cues are not ducked.** A cue marked in the cue table as a cover cue plays on Sound effects through the internal SFX cover bus, which the cover duck does not touch (rules 1 and 2): Day, Night & Sleep's sleep and wake cues, and Hunger, Munchies & Drunk's blackout thud, snore loop and groan, which happen behind black and are the only thing to hear there.
    - **The loading screen** plays the destination's ambience set at its current phase (rule 11) on Ambient, under the cover duck, so the wait sounds like the place.
    - **The overnight is this system's.** When the overnight's fade starts, the bed crossfades to the shack interior's Night bed over `cover_fade_s` under the cover duck; at Reveal the bed starts directly at the morning's phase (Dawn at the defaults), so the player wakes to birdsong. Day, Night & Sleep's sleep and wake cues play on Sound effects at the start of the fade and the start of Reveal.

**Moments that change the mix**

15. **Ducking for what matters.** While a **voice line** plays, Ambient, Music and Sound effects duck by `duck_voice_db`, so the quip is heard over the reel. While the **Critical** cue (FISH ON) plays, Ambient and Music duck by `duck_critical_db`; Sound effects are not ducked by it, because it is only a short chirp. Both use attack `duck_attack_s` and release `duck_release_s` (Formula 2).

16. **The announcer** (owner decision: a TV fishing-show commentator, a nod to the brief's voiced broadcast). When HUD & Catch Banner shows a catch banner with a quip, it asks Audio to play that quip's line id. Audio plays the announcer's recording for that id on Voice, `quip_delay_s` after the banner starts, so the catch jingle's opening is heard first. One voice line plays at a time; a new banner's quip ends a quip still playing. A line id with no recording plays nothing, and the quip stays text only (HUD & Catch Banner's MVP behaviour). The quip is played only for the player whose banner it is. Subtitles are the HUD's (its rule 17). **A quip ends when the HUD hides** (HUD & Catch Banner rule 5: when the Cutscene / Loading context starts, which is the cutscene's start for a push-off or climb-out and the Cover's fade for a transition with no cutscene): it fades out over `cover_fade_s`, and the voice duck releases. A banner the HUD keeps over the overnight (its rule 15) plays its quip again from the start when it shows after the wake, with the line the HUD then gives it, so the announcer never talks over black.

17. **YAK LOCKED muffles the world.** While the local player is YAK LOCKED (Chill Meter & Smoking), a low-pass filter closes over `muffle_ramp_s` on Ambient and Music and opens again over `muffle_ramp_s` when it ends, as the Chill table asks ("the pond ambience goes underwater-muffled for the 60 s"). Sound effects, Voice and Phone & UI are not muffled, so FISH ON, the needle and the quip stay crisp while the world swims.

18. **Misses never sound like failure** (Pillar 2). Every cue for a miss, an escape, a refusal or a "nope" is short, comic and soft: its peak sits at least `soft_headroom_db` below FISH ON's (Formula 6). Day, Night & Sleep's two warnings are chimes no louder than the Night ambience bed at the default sliders ("never startle"; Formula 6 checks it on the content, and a player who moves the sliders sets that balance themselves), and a banner always shows with them, so a warning never depends on hearing it.

**Pause, focus and settings**

19. **Pausing stops game-time sounds, not the place.** When game time stops for Settings in solo, or for a lost focus in solo (Settings & Input rule 17 and its focus edge case), every **game-time loop** (a looping cue flagged game-time in the cue table, rule 4: the reel-tick loop, the full window's heartbeat, the blackout's snore) pauses where it is and resumes where it stopped. The trigger is Settings & Input's `game_time_paused` alone: Scene Flow & Loading's stop of game time for a whole transition (its rule 7) does not pause game-time loops, so the blackout's snore loop plays on behind the black (rule 14). One-shots already playing finish. The ambience and the music keep playing. Phone & UI sounds play as normal, so the Settings screen answers.

20. **Mute when the window loses focus** (Settings & Input's setting, default On). With it on, Master is muted on the frame focus is lost and unmuted on the frame it returns, in solo and in co-op alike: the setting is about sound, not about the pause. While muted nothing is heard, and the game-time rule above still decides what keeps running.
    - **Slider samples:** while the player moves a volume slider, a short sample cue for that bus plays on that bus (Settings & Input Visual/Audio), at most once per `slider_sample_gap_s`, so the player hears the level being chosen.

**Data and checks**

21. **Everything is data, and a load check guards it.** The cue table, the ambience sets, the soundtrack slots and the announcer's line map are data files. A check run with the content tool and in CI lists: an event named by another GDD with no cue, a cue whose file is missing, a soundtrack slot with no file (expected while the soundtrack is placeholder, listed as a warning, not an error), a cue on an unknown bus, and a miss or refusal cue louder than rule 18 allows. The game never crashes on a missing sound: it plays nothing for that cue.

### States and Transitions

The mix is described as one **base state** plus **overlays** that stack on it.

| Base state | Entered when | Ambient | Music | Exits to |
|---|---|---|---|---|
| **Boot** | The game starts | Silent | Silent | Menu, when Boot's fade up begins (Main Menu & Intro rule 1) |
| **Menu** | The main menu is shown | The menu's dusk-pond ambience | None | Covered, at Start's or Repack's fade from the menu |
| **Intro** | Start's intro cutscene starts (after the fade from the menu) | Silent | The intro slot, not ducked (a cutscene, rule 14) | Covered, at the intro's fade |
| **World** | Reveal into a scene | The scene's ambience set at the current phase | The area's slot | Covered, at any Cover's fade |
| **Covered** | A Cover's fade starts | Ducked by `cover_duck_db`; the menu's ambience fading out (Start, Repack), the loading screen's bed, or the overnight's bed | The current area's slot, ducked (a Travel or back to the menu fades it out) | Intro (Start, once its fade from the menu is black); World or Menu, at Reveal |

| Overlay | On when | Off when | Effect |
|---|---|---|---|
| **Voice duck** | A voice line starts | It ends, then `duck_release_s` | Ambient, Music, Sound effects (SFX world and SFX cover) down `duck_voice_db` |
| **Critical duck** | `fish_on` plays | It ends, then `duck_release_s` | Ambient and Music down `duck_critical_db` |
| **YAK muffle** | The local player becomes YAK LOCKED | It ends | Low-pass on Ambient and Music over `muffle_ramp_s` |
| **Game paused** | `game_time_paused` turns true (Settings or a lost focus in solo, rule 19; never a transition's time stop) | It turns false | Game-time loops paused |
| **Focus muted** | Focus lost with the setting on | Focus returns | Master muted |

Overlays stack: a FISH ON inside YAK LOCKED during a voice line takes both ducks (added, floored by `duck_floor_db`) and the muffle.

### Interactions with Other Systems

| System | Flows in | Flows out | Owner of the interface |
|---|---|---|---|
| Settings & Input | The six volumes through Formula 7 (Music's slider is an owed edit); "Mute when the window loses focus"; slider movement for samples; `game_time_paused` | The bus list it sets; the slider sample cues | Settings & Input owns the sliders and the curve; Audio owns the buses |
| Scene Flow & Loading | Each transition's Cover fade start, Hold, Reveal start and end, its kind and its destination scene and area; a skip | Nothing back | Scene Flow owns the covers' timing; Audio owns the cover duck, the loading ambience and the overnight's bed (rule 14) |
| Day, Night & Sleep | `phase_changed`; the current phase on a scene's first frame; the two warnings; the sleep and wake moments | Nothing back | DNS owns time; Audio owns the beds and chimes |
| Main Menu & Intro | Menu shown; intro start and its fade; UI navigation events | Nothing back | Main Menu owns the screens; Audio owns their sounds |
| HUD & Catch Banner | A quip's line id when its banner starts, and the player; banner kinds for their stings | Nothing back | HUD owns which line and when; Audio owns the recording and its playback |
| Chill Meter & Smoking | A hit (with item family), band crossings, the full window, YAK LOCKED start and end, sober, refusals, the bonus | Nothing back | Chill owns the events; Audio owns the sounds and the muffle |
| Bite Timing | `fish_bit`, the hook set, `hook_missed`, `catch_finished` | Nothing back | Audio |
| Reel-in Needle | Fight start, sweeping (and needle speed), `needle_stopped` by result, `fish_landed`, `fish_escaped` | Nothing back | Audio |
| Casting & Tangle | Charge start, level and full; throw; landing on water or land; counted presses; freed; reeled in early; `cast_refused` | Nothing back | Audio |
| Player Controller | `footstep` (surface), `paddle_stroke`, `hull_contact`, `bumped`, `capsized`, `righted`, `boarded`, `got_out` | Nothing back | Player Controller owns the events (its Visual/Audio table) |
| Interaction (E) | `target_gained`, `use_sent`, `use_refused` | Nothing back | Interaction owns the events; Audio holds `target_gained` to one per 0.1 s |
| Hunger, Munchies & Drunk | The flip to Munchies, Maxed, refusals, `eat` (by size), clear, a beer, the blackout | Nothing back | Audio |
| Economy; Deliveries & Drop Box | Sales, appraisals, payouts, purchases, refusals; box drops, take-backs, Collect all, orders | Nothing back | Audio |
| Fishing Log & Unc; Strains & Unlock Chain | `entry_logged` (log jingle); `strain_unlocked` and milestones (via the HUD's stings) | Nothing back | Audio |
| Flip Phone & FishMail *(not designed)* | Key presses, open and close, ringtones, texts | Nothing back | Provisional: Phone & UI bus |
| Pond & Area Travel *(not designed)* | The destination area of a Travel | Nothing back | Provisional: rule 12's area change |
| Multiplayer *(Alpha)* | Other players' events and positions; proximity voice chat | Nothing back | Provisional: rule 8; voice chat's bus is an Open Question |

## Formulas

*`systems-designer` lens applied (Lean mode runs it for Formulas): every variable worked at its minimum, maximum and 0; three boundary problems found and resolved with the owner (2026-11-24), noted under each formula.*

All `data file` values live in the audio config resource, not in code. Every default is a starting value for the Vertical Slice playtest (Open Questions).

### Formula 1: Bus output level

The bus_out_db formula is defined as:

`bus_out_db = −∞ (muted) if slider_db = −∞, or if the bus is Master and focus_muted; else slider_db + max(duck_sum_db, duck_floor_db)`
`duck_sum_db = Σ duck_i_db over every duck active on that bus (Formula 2)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| slider_db | float | −∞, or −80 to 0 dB at the default `volume_curve` 2.0 (−40 dB at slider 10, −80 at slider 1; down to −120 at slider 1 with `volume_curve` 3.0) | calculated (Settings & Input Formula 7) | The player's level for this bus. For the internal SFX world and SFX cover buses it is the Sound effects slider's level (rule 1) |
| duck_i_db | float | `duck_floor_db` to 0 | calculated (Formula 2) | One active duck's current offset on this bus (cover, voice, critical). On Sound effects the ducks are counted per internal bus: SFX world takes cover and voice, SFX cover takes voice only (rule 2) |
| duck_sum_db | float | ≤ 0 | calculated | All of this bus's active ducks added |
| duck_floor_db | float | −40 to −12 dB | data file, default −24 | The lowest the ducks together may take a bus. The load check refuses a value above `cover_duck_db` (Formula 2), which would stop the cover from reaching its level |
| focus_muted | bool | true / false | calculated (rule 20) | Window unfocused with "Mute when the window loses focus" on |

**Output Range:** from `slider_db` (no duck) down to `slider_db + duck_floor_db`; muted at slider 0 and when focus-muted. A duck never raises a bus, and never takes it below the floor, so a ducked bus is quieter, never silent.

**Example:** Ambient at slider 80 is −3.88 dB (Settings & Input AC-38). During a cover (−18) with a voice line (−6): −24, at the floor, so Ambient is **−27.88 dB**. Add a FISH ON (−4): −28, held at the floor −24, still −27.88 dB.

### Formula 2: Duck envelope

The duck_db formula is defined as:

`while on: duck_db = start_db + (d − start_db) × min(1, t_on / attack_s)`
`after off: duck_db = off_db × max(0, 1 − t_off / release_s)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| d | float | per duck below | data file | The duck's target offset |
| `cover_duck_db` | float | −30 to −6 dB | data file, default −18 | The cover duck on Ambient, Music and Sound effects (rule 14): a quiet bed under black, still audible on the loading screen |
| `duck_voice_db` | float | −12 to 0 dB | data file, default −6 | The voice-line duck on Ambient, Music and Sound effects (rule 15) |
| `duck_critical_db` | float | −12 to 0 dB | data file, default −4 | The FISH ON duck on Ambient and Music (rule 15); small, because the chirp is short and a big duck would make the pond gulp on every bite |
| attack_s | float | 0.02–0.5 s | data file: `duck_attack_s`, default 0.08; the cover uses `cover_fade_s` (0.4, Scene Flow & Loading) | Time to reach `d` |
| release_s | float | 0.1–2.0 s | data file: `duck_release_s`, default 0.5; the cover uses `cover_fade_s` | Time to return to 0 after the duck ends |
| start_db | float | `d` to 0 | calculated | The duck's offset when it turned on: 0 normally, or its current value if it turns on again while releasing |
| off_db | float | `d` to 0 | calculated | The duck's offset at the moment it turned off |
| t_on, t_off | float | ≥ 0 s | calculated | Real seconds since the duck turned on, or off |

**Output Range:** `d` to 0, linear in dB. A value of 0 for a duck's `d` turns that duck off (inert, allowed). The attack and release floors (0.02 s, 0.1 s) exist because a step change in level clicks (boundary fix 3).

**Example:** a quip starts: Ambient goes 0 → −6 dB over 0.08 s. It ends 2.4 s later: −6 → 0 over 0.5 s. A second quip 0.2 s into that release starts from −3.6 dB and reaches −6 in 0.08 s.

### Formula 3: Spot sound gap

The spot_gap_s formula is defined as:

`spot_gap_s = spot_gap_min_s + u × (spot_gap_max_s − spot_gap_min_s)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| spot_gap_min_s | float | 3–60 s | data file, per ambience set, default 10 | Shortest real time between two spot sounds of the set (one timer per set, rule 10) |
| spot_gap_max_s | float | `spot_gap_min_s`–180 s | data file, per ambience set, default 35 | Longest real time |
| u | float | 0 ≤ u < 1 | calculated | Uniform draw from the audio random stream (seedable, so tests are deterministic) |

**Output Range:** `spot_gap_min_s` to `spot_gap_max_s`. Min equal to max is allowed and gives a regular beat (a check for tests, not for play). The timer runs only while the set is the World state's set (no spot sounds in Cover or Hold, rule 10).

**Example:** at the defaults the mean gap is 22.5 s, about **2.7 spot sounds a real minute**: a loon call, a jump, a woodpecker, never a busy pond.

### Formula 4: Phase crossfade

The bed_gain formula is defined as:

`x = clamp(t / phase_xfade_s, 0, 1)`
`gain_old = cos(x × π / 2)`, `gain_new = sin(x × π / 2)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| phase_xfade_s | float | 5–60 s | data file, default 20 | Real seconds for the bed to move to the new phase |
| t | float | ≥ 0 s | calculated | Real seconds since `phase_changed`; it does not advance while game time is stopped (the bed holds its mix in a pause) |

**Output Range:** each gain 0 to 1. Equal power: `gain_old² + gain_new² = 1` throughout, so the bed never dips at the midpoint (both at 0.707, −3 dB). A `phase_changed` that arrives before the last crossfade finished starts the new one from the current mix, never jumping (boundary fix 2: Day, Night & Sleep allows a Dusk of any length above zero). Then up to three beds sound at once, so the rule generalises: at the new `phase_changed` each bed still sounding keeps its current gain `g0_i` and fades as `g_i = g0_i × cos(x × π / 2)`, and the new phase's bed rises as `gain_new = max(g0_new, sin(x × π / 2))` (`g0_new` is 0, since phases only move forward and the new bed is not yet playing). The old gains' squares summed to 1, so the sum stays equal power throughout.

**Example:** at the defaults Dusk lasts 120 real seconds; the Day bed is gone 20 s after 19:00 and the Dusk bed's loons and peepers carry the remaining 100 s.

### Formula 5: YAK LOCKED muffle

The muffle_cutoff_hz formula is defined as:

`cutoff_hz = open_hz × (muffle_cutoff_hz / open_hz) ^ m`, with `m` rising 0 → 1 over `muffle_ramp_s` when YAK LOCKED starts and falling 1 → 0 over `muffle_ramp_s` when it ends

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| open_hz | float | 20000 Hz | constant | The filter fully open: inaudible |
| muffle_cutoff_hz | float | 300–3000 Hz | data file, default 700 | The cutoff while fully muffled: "underwater", still recognisably the pond |
| muffle_ramp_s | float | 0.2–3.0 s | data file, default 1.0 | Time to close or open |
| m | float | 0–1 | calculated | How far the muffle has closed |

**Output Range:** 20000 Hz (open) down to `muffle_cutoff_hz`. The exponent makes the sweep even to the ear (each step the same fraction of the frequency). At `m` 0 the filter is bypassed.

**Example:** halfway through the ramp, `cutoff_hz` = 20000 × (700 / 20000)^0.5 ≈ **3742 Hz**; at the end, 700 Hz for the rest of the 60 s (`yak_s`, Chill Meter & Smoking).

### Formula 6: Soft sounds and warnings (content check)

The soft_ok formula is defined as:

`soft_ok(c) = peak_db(c) ≤ peak_db(fish_on) − soft_headroom_db` for every cue `c` tagged miss, escape, refusal or "nope"
`warn_ok(w) = peak_db(w) + default_db(Phone & UI) ≤ peak_db(night_bed) + default_db(Ambient)` for each warning chime `w`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| peak_db | float | −∞ to 0 dBFS | calculated by the load check | A cue's peak, file and cue volume together, before any bus |
| soft_headroom_db | float | 0–18 dB | data file, default 6 | How far below FISH ON a soft sound must peak (rule 18) |
| default_db | float | dB | calculated (Settings & Input Formula 7 at the slider defaults: Phone & UI 70 → −6.20, Ambient 80 → −3.88) | The bus level at the default sliders |
| night_bed | — | — | data | The Night bed of the scene set the warning can play in; the quietest such set is used |

**Output Range:** true or false per cue. The load check (rule 21) lists each false as an error. Peak level is the content check's stand-in for loudness: it holds the line on the files at the default sliders, and the Vertical Slice playtest (Open Question 1) confirms by ear that the chimes never startle.

**Example:** FISH ON peaks at −3 dBFS, so every "nope" must peak at −9 dBFS or lower. A night bed peaking at −20 dBFS lets a warning chime peak at −20 − 3.88 + 6.20 = **−17.7 dBFS**.

### Other values

| Value | Default | Range | Source | Why |
|---|---|---|---|---|
| `voice_pool_size` | 32 | 16–64 | data file | Steam Deck safe; peak fishing uses fewer than 12 (two beds, a spot sound, the reel loop, a stop, the jingle, a quip, UI) |
| `quip_delay_s` | 0.6 s | 0–1.5 | data file | The catch jingle's opening is heard first; must be less than the HUD's catch banner hold (4 s) |
| `slider_sample_gap_s` | 0.15 s | 0.05–0.5 | data file | A dragged slider sounds a few samples a second, not a buzz |
| Music slider default | 60 | 0–100 | Settings & Input rule 8 | Music sits under the ambience (rule 1) |
| `interior_xfade_s` | 0.5 s | 0.1–2.0 | data file | Interior/outdoor ambience crossfade at the shack door (ADR-0014 point 6) |
| `target_gained` retrigger gap | 0.1 s | — | Interaction (E) | Its request; not this system's knob |

**Feedback loops:** none. No output of this system feeds any input of its own or of another system.

## Edge Cases

*`systems-designer` not consulted for this section — Lean mode. Review manually before production.*

**The mix**

- **If a bus's slider is 0 while a duck or the muffle is active**: the bus stays muted (rule 2, Formula 1); nothing here raises it.
- **If the Voice slider is 0 when a quip plays**: the quip plays silently and the voice duck is not applied, so the world never dips for a line nobody hears. Likewise, with Sound effects at 0, FISH ON does not apply the critical duck.
- **If a slider moves while a duck is active**: the new `slider_db` applies at once under the duck (Formula 1 is recomputed every frame), and the duck keeps its own timing.
- **If ducks stack past the floor** (a cover, a quip and FISH ON at once): their sum is held at `duck_floor_db` (Formula 1); each duck still releases on its own timing, so the level rises as soon as the sum is back above the floor.
- **If a duck turns on again while releasing**: it ramps from its current offset, never jumping back to 0 first (Formula 2, `start_db`).

**Cues and the pool**

- **If the voice pool is full and a cue arrives**: it takes the oldest lower-tier voice; with none, it does not play (rule 7). FISH ON is never refused: its instance cap is 1 per player and it is the only Critical cue, so a lower-tier voice always exists for it to take.
- **If an event has no cue, a cue's file is missing or fails to decode, or a cue names an unknown bus**: that cue plays nothing and the game carries on; the load check lists it (rule 21).
- **If the same cue fires inside its retrigger gap**: it does not play (rule 7). `target_gained` at 0.1 s is the case Interaction asked for; a cast's counted presses (Casting & Tangle) have a gap shorter than the fastest press rate, so every counted press is heard.
- **If two variants exist and the same event fires twice**: the second plays the other variant (rule 5).

**Ambience and phases**

- **If `phase_changed` arrives during Cover or Hold** (the overnight's new day, or a load that crosses a boundary): no crossfade starts; at Reveal the bed starts directly at the phase then current (rule 11).
- **If a second `phase_changed` arrives during a crossfade** (a very short Dusk): the new crossfade starts from the current mix (Formula 4).
- **If game time stops in the middle of a crossfade** (solo Settings): `t` stops, the bed holds its mix, and the crossfade continues when time resumes (Formula 4).
- **If a save loads mid-phase**: the bed for that phase plays from Reveal; Audio does not need `phase_changed` to fire (rule 11).

**Music**

- **If an area's slot has no file**: that area is silent on the Music bus, the ambience carries it, and the load check warns (rule 12).
- **If a Travel fails** (Scene Flow & Loading's Failed): the old area's track, faded out with the cover, starts again from its beginning at the old scene's fade up.
- **If Back to the menu runs**: the area's track fades out with the cover; the menu has no music (rule 13).
- **If the intro is skipped before its music has played a bar**: the intro slot fades with the skip's fade, as always; nothing stings.
- **If Repack loads a save in a different area from the last one played**: the loading screen plays that area's ambience, and the saved area's track starts at Reveal.

**Covers, sleep and the blackout**

- **If the blackout happens** (Hunger, Munchies & Drunk): its thud, snore loop and groan are cover cues (rule 14) and are heard behind the black at full level; the bed is the shack interior's at the current phase when the player wakes.
- **If a midnight-grace catch is landed and the overnight starts in the landing frame**: the catch jingle plays under the starting cover duck; the banner and its quip are held by the HUD and the quip plays when that banner shows after the wake (HUD & Catch Banner's Edge Cases), not at the landing.
- **If the HUD hides while a quip is playing** (in co-op the overnight can start with a banner part-way through its hold; any transition hides the HUD when its Cutscene / Loading context starts, at a push-off's or climb-out's cutscene start or else at the Cover's fade): the quip fades out over `cover_fade_s` and the voice duck releases (rule 16). When the HUD shows the kept banner after the wake, its quip starts again from the beginning, as the replaced line "Didn't keep till morning." where HUD & Catch Banner rule 15 says so.
- **If a box chime or other morning event fires during Hold**: it plays under the cover duck, so it is quiet behind black; Deliveries & Drop Box's waking chime fires after the wake, when the cover has lifted.

**YAK LOCKED, pause and focus**

- **If Settings opens in solo while YAK LOCKED**: the muffle stays closed (the 60 s stops with game time), the ambience keeps playing muffled, and Settings' UI sounds are not muffled.
- **If YAK LOCKED ends for any reason** (the timer, the overnight, a reset): the muffle opens over `muffle_ramp_s`.
- **If the window loses focus with Mute off in solo**: the game pauses, game-time loops pause (rule 19), and the ambience and music keep playing.
- **If the window loses focus during a cover**: with Mute on, Master mutes; the cover and its duck carry on underneath, so the mix is correct when focus returns.

**Co-op (provisional, Multiplayer)**

- **If another player gets FISH ON**: their chirp plays in 3D at their kayak at the Normal tier, with no duck: only the local player's FISH ON is Critical.
- **If another player is YAK LOCKED, in a cover, or sees a banner**: nothing changes in this player's mix; muffles, covers, ducks and quips are per player.

## Dependencies

**Upstream (this system depends on them)**

| System | Hard / Soft | What Audio needs |
|---|---|---|
| Scene Flow & Loading (Approved) | Hard | Each transition's Cover fade start, Hold, Reveal start and end, kind, destination scene and area, and a skip (rule 14). Without it nothing knows when to duck or which ambience to load |
| Day, Night & Sleep (Approved) | Hard | `phase_changed`, the current phase when a scene is shown, the two warnings, the sleep and wake moments (rules 11, 14, 18) |
| Settings & Input (Approved) | Soft | The six volumes through Formula 7, Mute when unfocused, slider movement, `game_time_paused` (rules 2, 19, 20). With defaults, Audio still plays |

**Downstream (they depend on this system; all Soft: each works silently without Audio)**

| System | What it sends Audio |
|---|---|
| Main Menu & Intro (Approved) | Menu shown, intro start and fade, UI navigation (rule 13) |
| HUD & Catch Banner (Approved) | Quip line ids and banner kinds (rule 16) |
| Chill Meter & Smoking (Approved) | Hit, bands, full window, YAK LOCKED start and end, sober, refusals, bonus (rules 4, 17) |
| Bite Timing (Approved) | `fish_bit`, hook set, `hook_missed`, `catch_finished` (rule 6) |
| Reel-in Needle (Approved) | Fight start, sweeping, `needle_stopped`, `fish_landed`, `fish_escaped` |
| Casting & Tangle (Approved) | Charge, throw, landings, presses, freed, reeled in, `cast_refused` |
| Player Controller (Approved) | `footstep`, `paddle_stroke`, `hull_contact`, `bumped`, `capsized`, `righted`, `boarded`, `got_out` |
| Interaction (E) (Approved) | `target_gained`, `use_sent`, `use_refused` |
| Hunger, Munchies & Drunk (Approved) | Its signals, including the blackout's cover cues (rule 14) |
| Economy; Deliveries & Drop Box (Approved) | Sales, appraisals, payouts, purchases, refusals; box and order events |
| Fishing Log & Unc; Strains & Unlock Chain (Approved) | `entry_logged`; `strain_unlocked` and milestones |
| Save/Load (Approved) | Nothing: the wake-up save is silent by its own Visual/Audio |
| Shade Sweet Spots (Approved) | Nothing: "a shaded bite is Bite Timing's and Audio's to voice" |
| Flip Phone & FishMail *(not designed)* | Provisional: keys, open and close, ringtones, texts on Phone & UI |
| Pond & Area Travel *(not designed)* | Provisional: a Travel's destination area (rule 12) |
| Multiplayer *(Alpha, not designed)* | Provisional: other players' events and positions (rule 8); proximity voice chat |

**Owed edits to other documents** (all 9 made 2026-11-24 with the owner's approval; NOT re-reviewed):

| # | Document | Edit |
|---|---|---|
| 1 | Settings & Input | Rule 8 table: a **Music** row (0–100, default 60, Audio); "the five volumes" → six in its Interactions and Dependencies rows and Formula 7's Output Range text; the settings file gains the key (owner decision, rule 1) |
| 2 | Scene Flow & Loading | Open Question 10 closed (rule 14: the cover duck on Ambient, Music and Sound effects; the loading ambience on Ambient; the overnight's bed is Audio's); its Audio rows → Designed |
| 3 | Day, Night & Sleep | Open Question 10: Audio's half answered (rule 11: Audio reads the phase when a scene is shown); its Audio rows → Designed |
| 4 | Main Menu & Intro | Visual/Audio: the intro's music bed is the intro slot on the Music bus (rule 13); its Audio rows → Designed |
| 5 | HUD & Catch Banner | The quip's voice is the TV announcer (rule 16), starting `quip_delay_s` after the banner; its Audio rows → Designed |
| 6 | Chill Meter & Smoking, Bite Timing, Casting & Tangle, Reel-in Needle, Player Controller, Interaction (E), Hunger, Munchies & Drunk, Economy, Deliveries & Drop Box, Fishing Log & Unc, Strains & Unlock Chain | Their "Audio *(not designed)*" rows → Designed, and the "Not designed yet … Audio" lists in Player Controller, Interaction and Strains |
| 7 | Hunger, Munchies & Drunk | Note that its blackout cues are cover cues (rule 14) |
| 8 | Game brief | Audio reference: per-area soundtracks, placeholder until made (owner decision); needs the owner's approval as a brief edit |
| 9 | Systems index | Row 29 → Designed with this file; tracker counts |

## Visual/Audio Requirements

*`audio-director` and `sound-designer` not consulted — Lean mode (the `art-director` step runs in lean only for a Gameplay or UI system the player reads). Review manually before production.*

**Visual:** none of its own. Every cue that carries information already has a visual in its source system's table, and the quip's subtitle is HUD & Catch Banner's.

**Sound direction**

- **Budget Charm in sound** (Pillar 4). Short, sample-based, slightly lo-fi sounds in the spirit of the PS1–PS2 look: chunky and characterful over realistic and layered. One memorable feature per sound (the needle's blue "pull" is brighter than green, as the art bible asks for distinct hit sounds), never a stack of layers.
- **The place is real** (Pillar 3). The North-Eastern pond is loons, spring peepers, lapping water and wind in white pines; each later area gets its own real regional wildlife and weather in its set.
- **Comic, never punishing** (Pillar 2). Misses are boings, bloops and soft splashes, checked by Formula 6. Nothing in the library is a fail sting, an alarm or a buzzer louder than FISH ON.
- **The announcer** is a cheesy TV fishing-show commentator: warm, over-excited, a little hammy, recorded dry (no reverb), so the quip sits on top of the mix like a broadcast voice-over.

**Vertical Slice asset list** (requests gathered from the other GDDs' Visual/Audio tables; the cue table names each)

| Group | Cues | Bus |
|---|---|---|
| Ambience | 3 sets (shack interior, home dock, Lil' Puffin' Pond) × 4 phase beds; spot sounds (loon, fish jump, woodpecker, frog, wind gust); the menu's dusk-pond bed | Ambient |
| Music | 8 area placeholder tracks, 1 intro placeholder | Music |
| Fishing | Casting & Tangle (10), Bite Timing (4), Reel-in Needle (7), the catch jingle | Sound effects |
| Smoking and food | Chill Meter & Smoking (8, hits by item family), Hunger, Munchies & Drunk (10, crunch by size) | Sound effects |
| Body and world | Player Controller (footsteps by 3 surfaces, paddle, hull, bump, capsize, board), Interaction (3), the push-off and climb-out sounds (Scene Flow & Loading) | Sound effects |
| Money and log | Economy (5), Deliveries & Drop Box (7), Fishing Log's log jingle, the unlock and milestone stings | Sound effects |
| Voice | Announcer quips by line id, from HUD & Catch Banner's string table | Voice |
| UI | Highlight move, accept, back, dialog open, Delete thunk (Main Menu & Intro), binding tick and conflict buzz (Settings & Input), slider samples, the warning and head-home chimes | Phone & UI |

> 📌 **Asset Spec** — Visual/Audio requirements are defined. After the art bible is approved, run `/asset-spec system:audio` to produce per-asset descriptions and generation prompts from this section.

## Game Feel

- **Every action answers on its frame.** From an event to its sound starting is at most 1 frame at 60 fps, plus the platform's output latency; the `smoke` press and the hit sound start together (Chill Meter & Smoking Game Feel).
- **FISH ON is unmissable and never startling.** It is the only Critical cue, ducks the world by only 4 dB, and is short.
- **The world breathes, never pumps.** Ducks swell back over 0.5 s; phases cross over 20 s; spot sounds come every 10 to 35 s.
- **A trip sounds like a trip.** Sound goes down with the picture and comes up with it (the same `cover_fade_s`), and the loading screen sounds like the destination.

## UI Requirements

Audio has no screen of its own. Its one UI need is the new **Music** slider on Settings & Input's Audio tab (owed edit 1), which follows that tab's existing rules (live preview, the slider sample, the saved settings file). No UX spec is needed beyond Settings & Input's.

## Cross-References

| Document | Sections used | What this GDD takes from it |
|---|---|---|
| Game brief (`design/game-brief.md`) | Look and feel; Audio reference; First minute item 1 | Voiced broadcast lines; the North-Eastern dusk pond; regional ambience; retro UI sounds; ringtones; the menu's dusk-pond audio |
| Game concept (`design/gdd/game-concept.md`) | Pillars 2, 3, 4; Technical Considerations (Audio Needs); Inspiration (Rapala) | The pillar tests; "Moderate" audio needs; the broadcast commentary the announcer nods to |
| Settings & Input (`design/gdd/settings-input.md`) | Rule 8 (Audio tab); rule 17; Formula 7; Edge Cases (focus); Visual/Audio (sounds); AC-31, AC-38 | The buses' sliders and defaults; the solo pause; the volume curve; focus mute; the slider sample |
| Scene Flow & Loading (`design/gdd/scene-flow-loading.md`) | Rules 2, 4, 8, 10, 14; States; Visual/Audio; Open Question 10 | Cover, Hold and Reveal; the kinds; the skip; the loading screen; the failure return; `cover_fade_s` |
| Day, Night & Sleep (`design/gdd/day-night-sleep.md`) | Rule 3; Formula 2; Visual/Audio; Game Feel; Open Question 10 | The phases and their lengths; `phase_changed`; the warnings never startle; the ambience per phase |
| Main Menu & Intro (`design/gdd/main-menu-intro.md`) | Visual/Audio | The menu's ambience, UI sounds, the intro's music bed |
| HUD & Catch Banner (`design/gdd/hud-catch-banner.md`) | Rules 11, 12, 17; Edge Cases (midnight grace); Visual/Audio | Quips by line id, one banner at a time, subtitles, the held banner, the stings |
| Chill Meter & Smoking (`design/gdd/chill-meter-smoking.md`) | Visual/Audio; `yak_s` | Its cues, the YAK LOCKED muffle, the 60 s |
| Bite Timing, Reel-in Needle, Casting & Tangle | Visual/Audio tables; Interactions | Their cues; FISH ON as the top fishing cue |
| Player Controller, Interaction (E) | Visual/Audio ("Events this system exposes for Audio") | Event names and what they carry; `target_gained`'s 0.1 s limit |
| Hunger, Munchies & Drunk; Economy; Deliveries & Drop Box; Fishing Log & Unc; Strains & Unlock Chain | Visual/Audio tables; Interactions | Their cues; the blackout's sounds; the log jingle |
| Art bible (`design/art/art-bible.md`) | Gauge green / blue row | Distinct sounds for blue and green stops |
| Godot audio reference (`docs/engine-reference/godot/modules/audio.md`) | 4.7 changes; buses; pooling | Buses with per-bus volume and effects; pooled players; the 4.7 `area_mask` default |

## Acceptance Criteria

*`qa-lead` lens applied (Lean mode runs it for Acceptance Criteria): one criterion or more per core rule and per formula, boundaries tested, cross-system criteria included. Story types: Logic = automated unit test; Integration = automated integration test or documented playtest; Config/Data = load check. Levels are read from the AudioServer bus stages; ± values are the test tolerance.*

**The mix (rules 1–3, Formulas 1–2)**

- **AC-1** (Logic, rule 1) — **GIVEN** the default bus layout, **THEN** exactly five player buses sit under Master (Ambient, Music, Sound effects, Voice, Phone & UI; six with Master), Sound effects has exactly two internal buses under it (SFX world and SFX cover, each at 0 dB), every cue in the cue table names one of the five player buses, and every Sound effects cue flagged as a cover cue is routed to SFX cover and every other one to SFX world.
- **AC-2** (Logic, rule 2, Formula 1) — **GIVEN** Ambient at slider 80, **WHEN** the cover duck turns on and then off, **THEN** Ambient's output reads −3.88, then −21.88, then −3.88 dB (each ± 0.05), and the stored slider value reads 80 throughout.
- **AC-3** (Logic, Formula 1 boundaries) — **GIVEN** Ambient at slider 0, **WHEN** any duck or the muffle turns on, **THEN** Ambient stays muted. **GIVEN** Ambient at slider 100, **WHEN** the cover, voice and critical ducks are all on, **THEN** Ambient reads −24.0 dB ± 0.05 (the floor, not −28).
- **AC-4** (Config/Data, Formula 1) — **GIVEN** a config with `duck_floor_db` −12 and `cover_duck_db` −18, **WHEN** it loads, **THEN** the load check refuses it and names the rule.
- **AC-5** (Logic, Formula 2) — **GIVEN** the defaults, **WHEN** a voice duck turns on, **THEN** its offset is −3.0 dB at 0.04 s and −6.0 dB at 0.08 s (± 0.1); **WHEN** it turns off, **THEN** it is −3.0 at 0.25 s and 0 at 0.5 s; **WHEN** it turns on again 0.2 s into the release, **THEN** it starts at −3.6 dB and reaches −6.0 dB 0.08 s later, with no frame at 0.

**Cues and the pool (rules 4–8)**

- **AC-6** (Logic, rule 4) — **GIVEN** an event with no cue in the cue table, **WHEN** it is emitted, **THEN** no sound plays, no runtime error is raised, and the load check lists the event.
- **AC-7** (Logic, rule 5) — **GIVEN** a cue with three variants and a fixed random seed, **WHEN** it plays 100 times, **THEN** no two consecutive plays use the same variant and all three variants are used.
- **AC-8** (Logic, rules 6–7) — **GIVEN** `voice_pool_size` set to 4 and four Low cues playing, **WHEN** `fish_on` plays, **THEN** it plays and the oldest Low cue stops. **GIVEN** four Normal cues playing, **WHEN** a Low cue is requested, **THEN** it does not play and the four continue.
- **AC-9** (Logic, rule 7) — **GIVEN** `target_gained`'s 0.1 s gap, **WHEN** it fires at 0, 0.05 and 0.12 s, **THEN** it plays at 0 and 0.12 s only.
- **AC-10** (Logic, rule 7) — **GIVEN** any test scene, **WHEN** it runs, **THEN** the number of playing voices never exceeds `voice_pool_size`.
- **AC-11** (Integration, rule 8) — **GIVEN** solo on the pond, **WHEN** the player casts and a loon spot sound plays, **THEN** the cast cues are centred (equal left and right) and the loon's left-right balance reverses when the player turns 180°.

**Ambience (rules 9–11, Formulas 3–4)**

- **AC-12** (Config/Data, rule 9) — **GIVEN** the Vertical Slice content, **THEN** ambience sets exist for the shack interior, the home dock and Lil' Puffin' Pond, each with a bed for Dawn, Day, Dusk and Night.
- **AC-13** (Logic, Formula 3) — **GIVEN** a fixed seed and the defaults, **WHEN** 1000 gaps are drawn, **THEN** every gap is in [10, 35) s and their mean is 22.5 ± 1.0 s. **GIVEN** `spot_gap_min_s` = `spot_gap_max_s` = 10, **THEN** every gap is 10 s.
- **AC-14** (Integration, rule 10) — **GIVEN** a spot sound due in 1 s, **WHEN** a Cover's fade begins, **THEN** no spot sound plays until Reveal.
- **AC-15** (Logic, Formula 4) — **GIVEN** `phase_xfade_s` 20, **WHEN** `phase_changed` goes Day to Dusk, **THEN** at 10 s both gains are 0.707 ± 0.01, at 20 s the old is 0 and the new 1, and `gain_old² + gain_new²` is 1 ± 0.01 at every sampled frame. **WHEN** game time stops at 10 s for 5 s, **THEN** both gains stay at 0.707 for those 5 s.
- **AC-16** (Logic, Formula 4 edge case) — **GIVEN** a crossfade at 10 s, **WHEN** a second `phase_changed` arrives, **THEN** no bed's gain changes by more than 0.01 between consecutive frames, the sum of all three beds' squared gains is 1 ± 0.01 at every sampled frame, and 20 s later only the newest bed is playing, at gain 1.
- **AC-17** (Integration, rule 11) — **GIVEN** a save made at 19:30 (Dusk), **WHEN** Repack's Reveal starts, **THEN** the Dusk bed is at full gain on Reveal's first frame and no other bed is playing.

**Music (rules 12–13)**

- **AC-18** (Integration, rule 12) — **GIVEN** the North East slot holding its placeholder, **WHEN** the player pushes off, climbs out and sleeps through an overnight, **THEN** the track's playback position keeps rising throughout (it never restarts). **WHEN** the placeholder file is replaced by another file at the same path, with no code change, **THEN** the new file plays.
- **AC-19** (Config/Data, rules 12 and 21) — **GIVEN** an area slot with no file, **WHEN** the load check runs, **THEN** it reports a warning, not an error; **WHEN** the player is in that area, **THEN** the Music bus plays nothing and the ambience plays as normal.
- **AC-20** (Integration, rule 13) — **GIVEN** the main menu, **THEN** the Music bus is silent and the menu ambience plays. **WHEN** New Sesh starts the intro, **THEN** the intro slot plays on Music from the first card; **WHEN** the intro is skipped, **THEN** the intro music fades over `cover_fade_s` and no other cue plays.

**Covers and the overnight (rule 14)**

- **AC-21** (Integration, rule 14) — **GIVEN** the World state, **WHEN** a push-off's cutscene plays, **THEN** no bus is ducked by the cover; **WHEN** its fade begins, **THEN** Ambient, Music and SFX world each reach 18 dB below their slider levels (a −18 dB duck offset) within 0.4 s (± 1 frame) while SFX cover, Voice and Phone & UI are unchanged; **WHEN** Reveal's fade ends, **THEN** all three are back at their slider levels.
- **AC-22** (Integration, rule 14) — **GIVEN** a Repack of a save at Lil' Puffin' Pond in Day, **WHEN** the loading screen shows, **THEN** that set's Day bed plays on Ambient under the cover duck.
- **AC-23** (Integration, rule 14) — **GIVEN** the player sleeps at 22:00, **WHEN** the overnight runs, **THEN** the shack interior's Night bed plays during Hold, the Dawn bed is at full gain on Reveal's first frame, and the sleep and wake cues play with no cover duck on them.
- **AC-24** (Integration, rule 14 cover cues) — **GIVEN** the 10th beer, **WHEN** the blackout runs, **THEN** its thud, snore loop and groan play on SFX cover at their cue level with no cover duck applied, while SFX world reads the −18 dB cover duck; **GIVEN** the Sound effects slider at 0, **THEN** they are silent.

**Moments (rules 15–18, Formulas 5–6)**

- **AC-25** (Integration, rule 15) — **GIVEN** the default sliders, **WHEN** a quip plays, **THEN** Ambient, Music, SFX world and SFX cover each drop 6 dB (± 0.1); **WHEN** `fish_on` plays, **THEN** Ambient and Music drop 4 dB and SFX world and SFX cover are unchanged.
- **AC-26** (Integration, rule 16) — **GIVEN** a catch banner whose line id has a recording, **WHEN** the banner starts, **THEN** the recording starts on Voice 0.6 s later (± 1 frame). **GIVEN** a line id with no recording, **THEN** nothing plays on Voice and the banner shows its quip as text. **WHEN** a second banner's quip starts while the first is playing, **THEN** the first stops.
- **AC-27** (Integration, rule 17, Formula 5) — **GIVEN** the defaults, **WHEN** the local player becomes YAK LOCKED, **THEN** the low-pass on Ambient and Music reads 3742 Hz (± 5 %) at 0.5 s and 700 Hz at 1.0 s, and Sound effects, Voice and Phone & UI have no filter; **WHEN** YAK LOCKED ends, **THEN** the filter is bypassed 1.0 s later.
- **AC-28** (Config/Data, rule 18, Formula 6) — **GIVEN** `fish_on` peaking at −3 dBFS, **WHEN** the load check runs, **THEN** a refusal cue peaking at −8 dBFS fails and one at −9 dBFS passes; every shipped miss, escape, refusal and "nope" cue passes, and each warning chime passes `warn_ok`.

**Pause, focus and settings (rules 19–20)**

- **AC-29** (Integration, rule 19) — **GIVEN** solo in a fight with the reel-tick loop playing, **WHEN** Settings opens, **THEN** the reel-tick loop pauses and the ambience and music keep playing; **WHEN** Settings closes, **THEN** the loop resumes from the position it paused at.
- **AC-30** (Integration, rule 20) — **GIVEN** "Mute when the window loses focus" on, in solo and again in co-op, **WHEN** focus is lost, **THEN** Master is muted on that frame and unmuted on the frame focus returns. **GIVEN** it off, **THEN** Master is never muted by focus.
- **AC-31** (Integration, rule 20) — **GIVEN** Settings open, **WHEN** the Ambient slider is dragged continuously for 1 s, **THEN** the Ambient sample plays on the Ambient bus no more than 7 times.

**Data and checks (rule 21), edge cases**

- **AC-32** (Config/Data, rule 21) — **GIVEN** a cue table with a missing file, a cue on an unknown bus and an event named in another GDD's Visual/Audio table with no cue, **WHEN** the load check runs, **THEN** it lists all three; **WHEN** the game runs and those events fire, **THEN** nothing plays and nothing crashes.
- **AC-33** (Integration, edge case) — **GIVEN** the Voice slider at 0, **WHEN** a quip plays, **THEN** Ambient, Music, SFX world and SFX cover are not ducked.
- **AC-34** (Integration, edge case) — **GIVEN** a Travel that fails (Scene Flow & Loading's Failed), **WHEN** the old scene fades up, **THEN** the old area's track plays from its beginning. *Waits on Pond & Area Travel.*
- **AC-35** (Integration, edge case, provisional) — **GIVEN** co-op, **WHEN** another player gets FISH ON, **THEN** their chirp plays positioned at their kayak and no duck applies to this player's mix. *Waits on Multiplayer.*
- **AC-36** (Integration, rule 16, edge case) — **GIVEN** a quip playing, **WHEN** the Cutscene / Loading context starts (the HUD hides: at a climb-out's cutscene start, and again in a separate run at an overnight's Cover fade), **THEN** the quip's level falls to silence over `cover_fade_s` (0.4 s ± 1 frame) and the voice duck releases. **GIVEN** a banner the HUD kept over the overnight, **WHEN** it shows after the wake, **THEN** its quip starts from the beginning `quip_delay_s` after the banner starts.
- **AC-37** (Logic, rule 10) — **GIVEN** a set with spot sounds A (all phases), B (all phases) and C (Night only), a fixed seed and the Day phase, **WHEN** the spot timer fires 100 times, **THEN** only A and B play, never the same one twice in a row, and exactly one spot timer exists for the set. **GIVEN** a phase in which no spot sound is allowed, **WHEN** the timer fires, **THEN** nothing plays and a new gap is drawn.
- **AC-38** (Logic, Game Feel) — **GIVEN** any event that has a cue, **WHEN** it is emitted on frame N, **THEN** the cue's player is started on frame N (the platform's output latency is not measured here).

## Open Questions

| # | Question | Owner | Target |
|---|---|---|---|
| 1 | **Starting values.** The ducks (−18, −6, −4, floor −24), the 20 s phase crossfade, the 10–35 s spot gap, the 700 Hz muffle and the Music default of 60 are reasoned, not heard. Do they sound right in the build? | audio-director | The Vertical Slice playtest |
| 2 | **The announcer's lines.** Who records them (the owner, a friend, a hired voice), how many quips each set needs, and whether a placeholder voice ships in the Vertical Slice. Until a line is recorded, its quip stays text (rule 16) | owner, with writer | Before the Vertical Slice voice pass |
| 3 | **The soundtrack.** Composed, commissioned or licensed; the style per area; loop points. The placeholders can be silence or temp tracks; which? (Owner decision: real tracks are added later by file swap.) | owner, with audio-director | Before the Vertical Slice is called finished |
| 4 | **Proximity voice chat.** Which bus carries it, and whether Settings & Input needs a seventh slider. Voice (banner lines) is the announcer only | network-programmer, with ux-designer | Multiplayer design (Alpha) |
| 5 | ~~**Performance budget.**~~ **Answered 2026-12-16 by ADR-0014 (Accepted) point 11:** `Audio.tick` ≤ 0.2 ms per frame on the M1, beds and music streamed, decoded cues ≤ 48 MB; scale revisited at Alpha. Original question: No CPU or memory budget for audio exists to test against: the cost of 32 voices and the filters on the Steam Deck, and whether beds and music stream from disk or sit in memory | technical-director | The architecture pass, then a Steam Deck profile |
| 6 | **Ambience at scale.** 32 ponds × 4 phase beds is 128 beds. Do ponds in one area share beds and differ by spot sounds only (Pillar 4)? | audio-director | Pond & Area Travel design (Alpha) |
| 7 | **The phone's sounds.** Ringtones, key presses and text alerts are Flip Phone & FishMail's to list; provisional here on Phone & UI | ux-designer | Flip Phone & FishMail design |
| 8 | ~~**The shack's walls.**~~ **Answered 2026-12-16 by ADR-0014 (Accepted) point 6:** a separate interior ambience set switched at ADR-0010's Interior region with a 0.5 s crossfade (`interior_xfade_s`); no area bus override. Original question: The interior set is the outdoor beds filtered; whether that is done by a separate set or by an area-based bus override (Godot 4.7: `area_mask` now defaults to 0 and must be set to layer 1) is an implementation choice → becomes an ADR | technical-director, with godot-specialist | The architecture pass |
| 9 | **Menu music.** The menu plays ambience only (Main Menu & Intro). Should it have a slot like the areas? | owner | The Vertical Slice art and audio pass |
