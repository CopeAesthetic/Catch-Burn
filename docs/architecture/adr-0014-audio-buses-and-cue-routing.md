# ADR-0014: Audio Buses and Cue Routing

## Status
Accepted

## Date
2026-12-16

## Last Verified
2026-12-16

## Decision Makers
Drafted by technical-director with `/architecture-decision` in a non-interactive run the owner pre-approved (2026-12-16). No owner choice has been taken on this ADR yet; every decision marked **Owner-confirmed default (2026-12-16):** was taken as the recommended option.

Accepted 2026-12-16 by the owner, as written: every default this ADR proposed for the owner to confirm is confirmed, and each is now marked *Owner-confirmed default (2026-12-16)*. Engine-specialist validation was not run (lean review mode).

## Summary
Audio (Designed) defines six player buses plus two internal Sound effects buses, ducks that never overwrite a slider, a 700 Hz YAK LOCKED muffle, phase beds, area music, the announcer, cover audio driven by Scene Flow, a 32-voice pool and seeded variant picks, but no ADR says how they map onto Godot's `AudioServer` and nodes. This ADR has Audio build its bus tree in code at setup, keep the slider in each bus's `volume_db` and put ducks in a per-bus `AudioEffectAmplify` and the muffle in an `AudioEffectLowPassFilter`, route every sound through one data-driven cue table into a fixed pool of pre-built players, drive cover audio from a new `transition_phase_changed` event, and pick variants and spot gaps from `Session.rng(&"audio")`.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (stable, official), GDScript |
| **Domain** | Audio |
| **Layer** | Presentation |
| **Knowledge Risk** | MEDIUM (architecture.md: 4.7 `area_mask` default 0; `tap_back_pos` removed). The rest of the audio API is unchanged 4.4–4.7 per `modules/audio.md` |
| **References Consulted** | `docs/engine-reference/godot/modules/audio.md` (buses via `AudioServer`, pooling, 4.7 changes), `breaking-changes.md` (4.7 `area_mask` default 0, `tap_back_pos` removed), `deprecated-apis.md`, `current-best-practices.md` ("Audio areas: `area_mask` defaults to 0"), `VERSION.md`; ADR-0001 (world SubViewport), ADR-0002 (`Session.rng`, game time), ADR-0003 (events), ADR-0004 (data), ADR-0005 (settings values, focus), ADR-0013 (load kinds, `target_area`) |
| **Post-Cutoff APIs Used** | The 4.7 `area_mask` default (0) on `AudioStreamPlayer3D`, which this ADR does not rely on. `AudioEffectSpectrumAnalyzer` is not used (its `tap_back_pos` was removed in 4.7) |
| **Verification Required** | Sourced in `modules/audio.md`: `AudioServer.get_bus_index`, `set_bus_volume_db`, `set_bus_mute`; pooled players. **NOT SOURCEABLE locally, verified in the first Audio story on 4.7.2 (M1, then Windows):** (1) `AudioServer.add_bus`, `set_bus_name`, `set_bus_send`, `add_bus_effect`, `set_bus_effect_enabled` build the tree at run time and nodes whose `bus` names a code-built bus route to it. (2) `AudioEffectAmplify.volume_db` and `AudioEffectLowPassFilter.cutoff_hz` changed every frame from the main thread give no audible zipper or click at the GDD's ramps (`duck_attack_s` 0.08 s; `muffle_ramp_s` 1.0 s). (3) 3D audio under ADR-0001's world SubViewport (`own_world_3d`): the SubViewport must have `audio_listener_enable_3d = true` for `AudioStreamPlayer3D` under it to be heard through its `Camera3D`; confirm the property and its default. (4) `AudioStreamPlayer.stream_paused` pauses and resumes a looping stream in place (rule 19). (5) Ogg Vorbis beds and music (`AudioStreamOggVorbis`, imported with loop) stream without a gap at the loop point and decode within budget for 7 concurrent streams. (6) `NOTIFICATION_APPLICATION_FOCUS_OUT` / `_IN` reach a non-input `Node` (shared with ADR-0005 item 5). (7) Audio mix-thread cost of 32 voices plus two low-pass filters on the M1 (profiled; Audio Open Question 5) |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001 (Accepted): the world SubViewport and its camera (3D listener). ADR-0002 (Accepted): build step 12, `Session.rng(&"audio")`, `game_dt`, real-time presentation. ADR-0003 (Accepted): every event cues come from (TR-audio-002), `phase_changed`, `yak_locked` / `yak_ended`. ADR-0004 (Accepted): data files and the data pass. ADR-0005 (Accepted): `value(setting)`, `setting_changed`, the `&"settings"` stop. ADR-0007 (Accepted): Scene Flow phases and kinds. ADR-0013 (Accepted): load kinds, `target_area`. ADR-0012 (Accepted): `Session.has_stop` |
| **Enables** | Audio stories; the push-off and climb-out cutscene sounds; the announcer pass; ADR-0015's remote positional sounds |
| **Blocks** | The Audio epic's stories (none created yet: `/create-stories audio` after acceptance) |
| **Ordering Note** | Audio is built at step 12 (Presentation), after HUD. It subscribes last, so every cue plays after the gameplay listeners of the same event, in the same frame (ADR-0003) |

## Context

### Problem Statement
Audio is the only system that plays sound (its rule 4). Its GDD fixes buses, a non-destructive mix (rule 2), additive floored ducks (Formula 2), the YAK LOCKED muffle (Formula 5), phase beds (Formula 4), area and intro music, the announcer, cover audio from Scene Flow (rule 14), a voice pool with tiers (rules 6–7), variants that never repeat (rule 5), seeded spot gaps (Formula 3), a pause rule (19) and focus mute (20). It also leaves the interior-walls mechanism (Open Question 8, which names 4.7's `area_mask` change) and a performance budget (Open Question 5) to the architecture. TR-audio-001, 003 and 004 have no ADR.

### Constraints
- No autoloads; Audio is a module built by `Main` (ADR-0002).
- Settings & Input owns the sliders and Formula 7; Audio owns the buses (both GDDs). Settings values are pulled with `value(setting)` and re-read on `setting_changed` (ADR-0005 point 9).
- Audio decides nothing about play; it reacts to events (architecture.md, Presentation).
- UI lives in root-viewport layers; 3D lives in the world SubViewport (ADR-0001).
- The audio random stream is seedable for tests (TR-audio-002, ADR-0002).
- Min-spec M1 8 GB and GTX 1060-class PC; the Deck later.

### Requirements
- Six player buses with Settings volumes; mute when unfocused (rules 1, 2, 20; TR-audio-001).
- Ambience by time of day; area music; the announcer; ducking for covers, voice and FISH ON; the YAK LOCKED muffle (rules 9–17; TR-audio-003).
- Cover audio from Scene Flow's transitions (rule 14; TR-audio-004).
- Cue routing, the voice pool and variant selection (rules 4–7; Formula 3; architecture.md "Audio variant selection details (Audio Formula 3)").

## Decision

**1. The bus tree is built in code at setup.** Audio's `setup` builds the tree with `AudioServer` (verification item 1), from a fixed list in code (bus names are structure, not tuning):

```
Master ── Ambient ─────── [Amplify: duck] [LowPass: muffle]
       ├─ Music ───────── [Amplify: duck] [LowPass: muffle]
       ├─ SFX ─────────── (slider only)
       │    ├─ SFX_World  [Amplify: duck]        (every Sound effects cue except cover cues)
       │    └─ SFX_Cover  [Amplify: duck]        (cover cues: sleep, wake, blackout; rule 14)
       ├─ Voice ───────── (slider only; never ducked)
       └─ PhoneUI ─────── (slider only; never ducked)
```
`SFX_World` and `SFX_Cover` send to `SFX` at unity and have no slider (rule 1). `project.godot`'s default bus layout is left empty; nothing depends on it. **Owner-confirmed default (2026-12-16):** code-built rather than a `default_bus_layout.tres`, so the tree is one reviewed list, testable headless, and cannot drift in the editor.

**2. Three gain stages that never touch each other (rule 2, Formula 1).**
- **Slider:** the bus's own `volume_db` = Settings & Input's Formula 7 of that slider, applied in `setup` and on `setting_changed`; slider 0 is `set_bus_mute(bus, true)`, not a very low number. The Music slider (default 60) is a new key in Settings & Input's file (owed edit to its rule 8 and ADR-0005's settings file).
- **Ducks:** the bus's `AudioEffectAmplify.volume_db` = `max(Σ active ducks on that bus, duck_floor_db)`, recomputed every frame in `Audio.tick` from Formula 2's envelopes on **real** time. Cover and voice ducks on `SFX_World`, voice only on `SFX_Cover`, none on `SFX`, `Voice`, `PhoneUI` (rules 1, 2, 14, 15). A bus whose slider is 0 applies no duck from a cue on it (edge cases: Voice at 0 → no voice duck; Sound effects at 0 → no critical duck).
- **Muffle:** `AudioEffectLowPassFilter.cutoff_hz` on Ambient and Music per Formula 5 (700 Hz at full), the effect disabled (`set_bus_effect_enabled` false) when `m` is 0.
- **Focus mute:** Master's mute = `focus_muted` (rule 20). Audio handles `NOTIFICATION_APPLICATION_FOCUS_OUT` / `_IN` itself (machine-local sound, not input; item 6) and reads the setting with `value(&"mute_unfocused")`.
No code outside Audio writes any bus property.

**3. One cue table routes every event.** `res://data/audio/cues.json` (ADR-0004 data pass, `refuse` policy for malformed structure) maps each event (by its Event Hub name and, where needed, a sub-key such as the needle result or item family) to a cue: `id`, `files` (one or more `uid://` variants), `bus` (`ambient`, `music`, `sfx`, `voice`, `phone_ui`), `tier` (`critical`, `high`, `normal`, `low`), `positional`, `cap`, `gap_s`, `loop`, `game_time`, `cover`, `soft_tag`, `pitch_spread`, `volume_spread_db`. A `sfx` cue with `cover` true routes to `SFX_Cover`, every other `sfx` cue to `SFX_World`. Audio subscribes at step 12 to every event the table names and plays per-player cues only for `session.local_player()` (remote players' are ADR-0015's positional cues). A missing file, an unknown bus or an event with no cue plays nothing and is listed by the content check (rule 21) and logged once at load; it never stops the game. Ambience sets (`data/audio/ambience.json`: four phase beds and spot sounds per set; the Vertical Slice's three), soundtrack slots (`music.json`: eight areas plus `intro`) and the announcer's line map (`announcer.json`: line id → file) are data in the same folder; tuning (every Formula value and `voice_pool_size`) is `data/tuning/audio.json` with `Audio.knob_schema()`.

**4. A fixed pool of pre-built players (rule 7).** At setup Audio creates **channel players** that are never stolen: three bed players (one per sounding phase bed, Formula 4 allows three), one loading/menu bed, two music players (crossfade), one announcer player; and **cue voices** for the rest of `voice_pool_size` (32 − 7 = 25 at the default). Each cue voice owns one `AudioStreamPlayer` (flat) and one `AudioStreamPlayer3D` (positional), both created once; a cue uses the one it needs. Positional players live under an `AudioEmitters` `Node3D` that Audio creates under `RetroFrame.get_world_viewport()` (as Scene Flow creates `AreaSlot`), so they share the camera's `World3D` (item 3). A cue plays if its per-cue `cap` and `gap_s` allow; if no voice is free it takes the oldest playing voice of a **lower** tier; a Critical cue (`fish_on`, cap 1) always finds one. Gaps are measured in real time. No player node is created or freed after setup. **Owner-confirmed default (2026-12-16):** the seven channel players count inside the 32 (the GDD's "peak fishing uses fewer than 12" counts beds), leaving 25 cue voices.

**5. Variants and spot gaps from the audio stream.** Every random choice uses `session.rng(&"audio")` (ADR-0002) and nothing else, so tests seed it:
- **Variant (rule 5):** with `n ≥ 2` variants and `last` the index played last for that cue, `i = rng.randi_range(0, n − 2)`; `if i >= last: i += 1`. One draw, uniform over the others, never the same twice in a row. With `n = 1` there is no draw.
- **Spread:** pitch and volume each take one `rng.randf_range(−spread, spread)` after the variant draw, in that order.
- **Spot sound (rule 10, Formula 3):** one timer per active set; `spot_gap_s = min + rng.randf() × (max − min)`; the spot picked among those allowed in the phase by the variant rule over that list; the emitter by `rng.randi_range` over the set's emitter markers. The timer runs on real time only while the base state is World (no spot sounds in Cover or Hold).
The draw order per event is fixed (variant, pitch, volume), so a seeded test reproduces exact choices. Architecture.md calls this "Audio Formula 3"; in the GDD it is rule 5 (variants) plus Formula 3 (spot gaps), both decided here.

**6. Ambience and the interior walls (rules 9–11; Open Question 8).** The bed for the scene's current set and phase starts directly (no crossfade) at Reveal or on a scene's first frame, reading the phase from Day, Night & Sleep by query; `phase_changed` starts Formula 4's equal-power crossfade, whose `t` advances on `session.game_dt(delta)` so it holds in a pause and never starts during Cover or Hold. **Owner-confirmed default (2026-12-16; answers Audio Open Question 8):** the shack interior is a **separate ambience set** (the outdoor beds pre-filtered at authoring time, plus room tone), switched when the local camera enters or leaves the Interior region that ADR-0010 defines, with a 0.5 s equal-power crossfade (`interior_xfade_s`, a new knob in `data/tuning/audio.json`, range 0.1–2.0). No `Area3D` `audio_bus_override` is used, so 4.7's `area_mask` default of 0 changes nothing; every `AudioStreamPlayer3D` Audio creates still sets `area_mask = 0` explicitly, and any later use of an area bus override must set `area_mask` to layer 1 on each player (4.7 migration guide).

**7. Music (rules 12–13).** The current area's slot plays on Music for the whole area and continues across push-offs, climb-outs and the overnight, ducked by the cover. A Travel to another area fades the old track with the cover and starts the new one at Reveal; a failed Travel restarts the old track at the origin's fade up; back to the menu fades it out and the menu plays ambience only. The intro slot starts with the first card and fades with the intro's fade (a skip shortens it; no sting). An empty slot plays nothing.

**8. Cover audio from Scene Flow (rule 14; TR-audio-004).** Scene Flow announces one new event, `transition_phase_changed(player: int, kind: StringName, phase: StringName)`, with `phase` one of `&"cutscene"` (Cover's cutscene starts), `&"fade_out"` (Cover's fade starts, including a forced cancel's fade), `&"hold"`, `&"reveal"` (Reveal's fade starts) and `&"idle"`. Audio, for the local player only:
- on `fade_out`: turns the **cover duck** on Ambient, Music and `SFX_World` on, with `attack_s` = `cover_fade_s` (read from Scene Flow's knobs by query); the cutscene's own cues fade with it (a skip only shortens what is heard);
- on `hold` of a kind with a loading card: plays the destination's set (`scene_flow.target_area(player)`, ADR-0013) at its current phase on the loading bed under the duck; for the overnight, crossfades to the shack interior's Night bed over `cover_fade_s`;
- on `reveal`: releases the cover duck over `cover_fade_s` and starts the scene's bed directly at the then-current phase (Dawn after the overnight);
- cover cues (sleep, wake, blackout) play on `SFX_Cover`, untouched by the cover duck.
Nothing is ducked by the cover during a cutscene (`cutscene` phase), as rule 14 says. A transition that ends Failed or Aborted reveals with the same release.

**9. Voice, FISH ON and YAK LOCKED (rules 15–17).** The HUD asks for a quip when a banner with one starts. Audio is built after the HUD within step 12, so the HUD cannot call it directly: Audio registers `play_quip` on the HUD in its own `setup` (`register_quip_player`, ADR-0003's registration pattern), and the HUD calls that Callable. The quip plays on the announcer player `quip_delay_s` later, ends any quip still playing, turns the voice duck on, and fades out over `cover_fade_s` when the local context becomes Cutscene / Loading (`input_context_changed`). `fish_on` (Critical) turns the critical duck on Ambient and Music for its length. `yak_locked(player)` / `yak_ended(player)` for the local player ramp the muffle's `m` over `muffle_ramp_s` on real time.

**10. Pause and focus (rules 19–20).** Each frame Audio reads `session.has_stop(&"settings")` (ADR-0012's addition; the solo `game_time_paused`) and sets `stream_paused` on every playing `game_time` loop when it changes (item 4); a transition's time stop does not pause them. One-shots finish, beds and music keep playing. Focus mute is point 2.

**11. Budgets.** **Owner-confirmed default (2026-12-16; Audio Open Question 5):** `Audio.tick` ≤ 0.2 ms main-thread per frame on the M1; beds and music are Ogg Vorbis **streamed** from disk (never preloaded into memory), one-shot cues are WAV or Ogg loaded at setup and held, total decoded cue memory ≤ 48 MB for the Vertical Slice; the mix thread's cost of 32 voices and two filters is profiled once (item 7). Ambience at scale (Open Question 6, 32 ponds) is revisited at Alpha.

### Architecture Diagram

```
Event Hub (steps 1–12 emit) ──► Audio (step 12, last subscriber)
   fish_on, fish_landed, …     │  cues.json: event → cue {files, bus, tier, cap, gap, loop, game_time, cover}
                               │  rng(&"audio"): variant → pitch → volume; spot gaps
                               ▼
   pool: 7 channel players (3 beds, loading bed, 2 music, announcer) + 25 cue voices (flat + 3D each)
         3D players under AudioEmitters in RetroFrame's world viewport (listener: its Camera3D)
                               ▼
Master ─ Ambient[duck][lowpass] ─ Music[duck][lowpass] ─ SFX ─┬ SFX_World[duck]  ─ Voice ─ PhoneUI
   ▲ focus mute                                               └ SFX_Cover[duck: voice only]
   bus volume_db = Formula 7(slider) (SettingsInput.value / setting_changed)
   duck stage   = max(Σ Formula 2 envelopes, duck_floor_db)   (real time, Audio.tick)
   muffle       = Formula 5 cutoff on yak_locked/yak_ended  (700 Hz at full)

Scene Flow ── transition_phase_changed(player, kind, phase) ──► cover duck on/off, loading bed, overnight bed
```

### Key Interfaces

```gdscript
## Audio (Presentation, Vertical Slice). Built at step 12, after HUD.
class_name Audio extends Node
static func knob_schema() -> KnobSchema
static func check_cues(parsed: Dictionary, events: Array[StringName], report: DataReport) -> void   # rule 21, CI and data pass
func setup(session: Session, events: EventHub, settings: SettingsInput, frame: RetroFrame,
		day: DayNightSleep, scene_flow: SceneFlow, hud: Hud, data: AudioData, knobs: Dictionary) -> void
		# builds buses and the pool; subscribes; registers play_quip on the HUD
func tick(delta: float) -> void                         # Main._process: real delta for ducks, muffle, gaps, crossfades
func play_quip(player: int, line_id: StringName) -> void   # registered on the HUD
static func pick_variant(n: int, last: int, rng: RandomNumberGenerator) -> int   # pure; rule 5
static func duck_db(d: float, start_db: float, t_on: float, attack_s: float) -> float        # Formula 2 (on)
static func release_db(off_db: float, t_off: float, release_s: float) -> float              # Formula 2 (off)
static func bus_duck_db(ducks: PackedFloat32Array, floor_db: float) -> float                # Formula 1's duck term
static func muffle_cutoff_hz(m: float, cutoff_hz: float) -> float                           # Formula 5
static func phase_gains(x: float) -> Vector2                                               # Formula 4

## Event Hub addition (Scene Flow raises it)
signal transition_phase_changed(player: int, kind: StringName, phase: StringName)   # &"cutscene", &"fade_out", &"hold", &"reveal", &"idle"

## HUD addition (registration, ADR-0003 pattern)
func register_quip_player(play: Callable) -> void       # (player: int, line_id: StringName) -> void
```

### Implementation Guidelines
- Only Audio may create audio players, play a stream or write an `AudioServer` bus property; other systems emit events.
- The slider must live only in the bus's `volume_db` (and mute at 0); ducks only in the bus's `AudioEffectAmplify`; the muffle only in its `AudioEffectLowPassFilter`; no stage may write another's value.
- Ducks must sum and be floored at `duck_floor_db`; the cover duck must never touch `SFX_Cover`, `Voice` or `PhoneUI`.
- Every random choice must come from `session.rng(&"audio")`, in the fixed order variant, pitch, volume.
- No player node may be created or freed after Audio's setup; the pool is fixed at `voice_pool_size`.
- A Critical cue must never be refused or stolen; a stolen voice must be the oldest of a strictly lower tier.
- Positional players must live under Audio's `AudioEmitters` in the world viewport, set `area_mask = 0` explicitly, and never rely on an `Area3D` bus override; if one is ever added, its players must set `area_mask` to layer 1.
- Cue, ambience, music and announcer data must be JSON under `res://data/audio/` with `uid://` file paths; a missing sound plays nothing and never stops the game.
- Per-player cues must play only for the local player.
- Beds and music must be streamed Ogg Vorbis; one-shots are loaded at setup.
- `AudioEffectSpectrumAnalyzer.tap_back_pos` must not be used (removed in 4.7).

## Alternatives Considered

### Alternative 1: Ducks by writing the bus `volume_db`
- **Description**: One number per bus: slider plus ducks.
- **Pros**: No effects.
- **Cons**: Every stage must recompute the others; a slider change during a duck is easy to get wrong; rule 2 forbids writing the slider back.
- **Rejection Reason**: Separate stages make rule 2 structural.

### Alternative 2: A `default_bus_layout.tres` edited in the editor
- **Description**: The usual Godot workflow.
- **Pros**: Visual; standard.
- **Cons**: Can drift from this ADR silently; harder to test headless.
- **Rejection Reason**: Owner-confirmed default; the editor layout is fine if the owner prefers it, with a CI check of names and sends.

### Alternative 3: An `Area3D` audio bus override for the shack
- **Description**: An interior bus with a low-pass, entered by an `Area3D`.
- **Pros**: Real-time filtering of the same beds.
- **Cons**: 4.7's `area_mask` default 0 breaks it unless every player is reconfigured; a second filter path to maintain; the interior also needs room tone (a separate set anyway).
- **Rejection Reason**: A separate set is simpler and immune to the 4.7 change.

### Alternative 4: `AudioStreamPolyphonic` for cues
- **Description**: One polyphonic player per bus.
- **Pros**: Fewer nodes.
- **Cons**: Per-voice stealing by tier and age, and positional sounds, are harder; behaviour on 4.7.2 not in the local reference.
- **Rejection Reason**: Pre-built players make rule 7 explicit.

## Consequences

### Positive
- Every rule in the GDD has one mechanism; formulas are pure static functions with unit tests.
- Seeded randomness makes cue choices testable.
- The 4.7 `area_mask` change cannot affect the game.
- Cover audio follows the picture exactly, from one event.

### Negative
- A new Event Hub event and a HUD registration (ADR-0003 and ADR-0011 wording).
- The Music slider and `interior_xfade_s` are new settings/knobs.
- 64 player nodes exist all the time (cheap, but constant).
- Interior sound is authored as a separate set rather than filtered live.

## Risks
- **Per-frame effect parameter changes click** (item 2). *Mitigation:* the GDD's attack floor (0.02 s) and a listening test; if needed, step the amplify only every audio block.
- **3D sounds are silent under the SubViewport** (item 3). *Mitigation:* tested in the first Audio story; RetroFrame sets `audio_listener_enable_3d` (an ADR-0001 note).
- **Mix cost on min-spec** (item 7). *Mitigation:* lower `voice_pool_size` (16–64 range) or the filter to one bus.
- **The stolen-voice rule cuts a loop that matters** (a game-time loop). *Mitigation:* loops are High tier or channel players.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| audio.md | Six buses with Settings volumes; mute when unfocused (rules 1, 2, 20; Formula 1; TR-audio-001, provisional ID) | Points 1, 2 |
| audio.md | Ambience by time of day; area music; announcer; ducking for covers, voice and FISH ON; YAK LOCKED muffle (rules 9–17; Formulas 2, 4, 5; TR-audio-003, provisional ID) | Points 2, 6, 7, 9 |
| audio.md | Cover audio from Scene Flow's transitions (rule 14; TR-audio-004, provisional ID) | Point 8 |
| audio.md | Cues from events; seedable stream (rules 4–5; TR-audio-002, registered to ADR-0003) | Points 3, 5 (routing detail; coverage stays ADR-0003's) |
| audio.md | Voice pool of 32, tiers (rules 6–7) | Point 4 |
| audio.md | Variants never repeat; spot gap (rule 5; Formula 3; architecture.md deferred item) | Point 5 |
| audio.md | Pause stops game-time loops only (rule 19) | Point 10 |
| audio.md | Open Questions 5 (budget) and 8 (interior walls, `area_mask`) | Points 6, 11 |
| scene-flow-loading.md | Cover audio and the loading ambience (Visual/Audio; Open Question 10, closed by Audio rule 14) | Point 8 |
| settings-input.md | Six volumes, Mute when unfocused (rule 8; Formula 7) | Point 2 (Music slider owed edit) |

## Performance Implications
- **CPU**: `Audio.tick` ≤ 0.2 ms per frame (envelopes, one filter parameter, a few timers). Mixing runs on the engine's audio thread (item 7).
- **Memory**: ≤ 48 MB of loaded cues for the Vertical Slice; beds and music streamed.
- **Load Time**: Cues load at setup (boot, behind the cover). Ogg streams open on demand.
- **Network**: None. Remote players' cues ride ADR-0015's events.

## Migration Plan
No audio code exists. When this ADR is Accepted, in the same changeset:
- ADR-0003: the Scene Flow signal block gains `transition_phase_changed`; the registration list gains the HUD's `register_quip_player`.
- ADR-0005 / settings-input.md rule 8: the Music volume (default 60) joins the settings file and the Audio tab.
- ADR-0001: RetroFrame's world SubViewport sets `audio_listener_enable_3d = true` (after item 3 confirms it).
- audio.md: Open Questions 5 and 8 answered (owner-confirmed defaults); `interior_xfade_s` added to Other values.
- architecture.md: Required ADRs row 13 written (Accepted); the deferred "Audio variant selection details" item points to point 5.

## Validation Criteria
- Unit (`tests/unit/audio/`): Formula 1 example (−27.88 dB at the floor); Formula 2 (−3.6 dB restart); Formula 4 equal power at x = 0.5 and the three-bed case; Formula 5 (≈ 3742 Hz at m 0.5); `pick_variant` never repeats over 10,000 seeded draws and is uniform within tolerance; seeded spot gaps reproduce; pool stealing (oldest lower tier; Critical never refused); slider 0 stays muted under every duck; the cover duck misses `SFX_Cover`.
- Integration: a push-off's events give the cover duck at `fade_out` and its release at `reveal`; the overnight bed switch; YAK LOCKED muffle closes and opens; a pause pauses the snore loop but not the beds; focus mute.
- Check: the content check lists every event with no cue, missing files, unknown buses and Formula 6 failures (rule 21).
- Measured: Audio tick and mix cost on the M1 with 32 voices (item 7).

## Related
- ADR-0001, ADR-0002, ADR-0003, ADR-0004, ADR-0005, ADR-0007, ADR-0010 (Interior region), ADR-0011 (HUD), ADR-0012 (`Session.has_stop`), ADR-0013 (load kinds, `target_area`), ADR-0015 (remote positional cues)
- GDDs: audio.md, settings-input.md, scene-flow-loading.md, hud-catch-banner.md, chill-meter-smoking.md, day-night-sleep.md, main-menu-intro.md
- architecture.md: Required ADRs row 13; Can defer to implementation (variant selection)
