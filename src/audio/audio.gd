class_name Audio
extends Node
## Audio (audio.md, ADR-0014). Owns every sound: the six player buses (+ SFX world / SFX cover),
## the cue table, the voice pool with priority tiers, ambience beds per phase with spot sounds,
## per-area music slots, ducks (cover, voice, critical), the YAK LOCKED muffle and focus mute.
## Systems never play sounds: Audio listens to the Event Hub and maps events to cues (rule 4).
## All sound is synthesized placeholder (AudioSynth) until real files replace the recipes.

const TIERS := {&"low": 0, &"normal": 1, &"high": 2, &"critical": 3}
const BUS_NAMES := {&"ambient": "Ambient", &"music": "Music", &"sfx": "SFX", &"voice": "Voice", &"ui": "PhoneUI"}
const SLIDERS := {"Master": &"vol_master", "Ambient": &"vol_ambient", "Music": &"vol_music", "SFX": &"vol_sfx",
	"Voice": &"vol_voice", "PhoneUI": &"vol_ui"}

var _session: Session
var _events: EventHub
var _input: SettingsInput
var _day: DayNightSleep
var _k: Dictionary
var _table: Dictionary
var _rng := RandomNumberGenerator.new()

var _streams: Dictionary = {}        # cue id -> Array[AudioStreamWAV]
var _beds: Dictionary = {}           # phase -> AudioStreamWAV
var _spots: Array = []               # {id, phases, stream}
var _music: Dictionary = {}          # slot -> AudioStreamWAV
var _ready_sounds: bool = false
var _thread: Thread
var _pool: Array[AudioStreamPlayer] = []
var _pool_info: Array[Dictionary] = []
var _last_variant: Dictionary = {}
var _last_play_ms: Dictionary = {}
var _bed_a: AudioStreamPlayer
var _bed_b: AudioStreamPlayer
var _bed_xfade: float = 1.0
var _bed_phase: StringName = &""
var _music_player: AudioStreamPlayer
var _music_slot: String = ""
var _want_music: String = ""
var _spot_t: float = 15.0
var _last_spot: String = ""
var _ducks: Dictionary = {}          # bus -> {cause -> current_db}
var _duck_targets: Dictionary = {}   # cause -> {bus -> target_db}
var _muffle: float = 0.0
var _muffle_target: float = 0.0
var _focus_muted: bool = false
var _pending: Array = []             # [time_left, cue]
var _last_slider_ms: int = 0


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("cover_duck_db", -40, 0).knob("duck_voice_db", -24, 0).knob("duck_critical_db", -24, 0) \
		.knob("duck_floor_db", -48, -6).knob("duck_attack_s", 0.0, 1.0).knob("duck_release_s", 0.0, 3.0) \
		.knob("phase_xfade_s", 0.0, 60.0).knob("spot_gap_min_s", 1, 120).knob("spot_gap_max_s", 2, 240) \
		.knob("muffle_hz", 200, 4000).knob("muffle_ramp_s", 0.1, 5.0).knob("voice_pool_size", 8, 64) \
		.knob("quip_delay_s", 0.0, 2.0).knob("volume_curve", 1.0, 3.0).knob("slider_sample_gap_s", 0.05, 1.0) \
		.knob("cover_fade_s", 0.05, 2.0)


## The load check (rule 21): unknown buses, missing events, soft cues present.
static func check(table: Dictionary, report: DataReport) -> void:
	var path := "res://data/audio/cues.json"
	var cues: Dictionary = table.get("cues", {})
	for id: String in cues:
		var c: Dictionary = cues[id]
		if not BUS_NAMES.has(StringName(String(c.get("bus", "")))):
			report.add(path, "cues.%s.bus" % id, "unknown bus")
		if not TIERS.has(StringName(String(c.get("tier", "")))):
			report.add(path, "cues.%s.tier" % id, "unknown tier")
	for ev: String in table.get("events", {}):
		if not cues.has(String(table["events"][ev])):
			report.add(path, "events.%s" % ev, "names a cue that is not in the table")


## Formula 7 (Settings & Input): slider 0..100 -> dB; 0 is muted (-80).
static func slider_db(slider: float, curve: float) -> float:
	if slider <= 0.0:
		return -80.0
	return 20.0 * log(pow(slider / 100.0, curve)) / log(10.0)


## Formula 2's sum: ducks add, never below the floor.
static func duck_total(offsets: Array, floor_db: float) -> float:
	var t := 0.0
	for o: float in offsets:
		t += o
	return maxf(t, floor_db)


func setup(session: Session, events: EventHub, input: SettingsInput, day: DayNightSleep, table: Dictionary, knobs: Dictionary) -> void:
	_session = session
	_events = events
	_input = input
	_day = day
	_table = table
	_k = knobs
	_rng.seed = 7


func _ready() -> void:
	_make_buses()
	for i in int(_k.get("voice_pool_size", 32)):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
		_pool_info.append({"cue": "", "tier": -1, "t": 0})
	_bed_a = _player("Ambient")
	_bed_b = _player("Ambient")
	_music_player = _player("Music")
	_connect_events()
	for s: StringName in SLIDERS.values():
		_apply_volume(s)
	_events.setting_changed.connect(_on_setting)
	MenuScreen.sound_hook = play
	# Synthesize everything off the main thread (placeholder sounds).
	var job := {"cues": _table.get("cues", {}), "ambience": _table.get("ambience", {}).get("outdoor", {}),
		"music": {"intro": _table.get("music", {}).get("intro", {}), "north_east": _table.get("music", {}).get("north_east", {})}}
	_thread = Thread.new()
	_thread.start(Audio._synth_all.bind(job))


func _player(bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	add_child(p)
	return p


func _make_buses() -> void:
	for name: String in ["Ambient", "Music", "SFX", "Voice", "PhoneUI", "SFXWorld", "SFXCover"]:
		if AudioServer.get_bus_index(name) >= 0:
			continue
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, name)
		AudioServer.set_bus_send(i, "SFX" if name.begins_with("SFX") and name != "SFX" else "Master")
	for name: String in ["Ambient", "Music"]:
		var i := AudioServer.get_bus_index(name)
		if AudioServer.get_bus_effect_count(i) == 0:
			var lp := AudioEffectLowPassFilter.new()
			lp.cutoff_hz = 20000.0
			AudioServer.add_bus_effect(i, lp)


static func _synth_all(job: Dictionary) -> Dictionary:
	var out := {"cues": {}, "beds": {}, "spots": [], "music": {}}
	var seed := 11
	for id: String in job["cues"]:
		var c: Dictionary = job["cues"][id]
		var list: Array = []
		list.append(AudioSynth.build(c["recipe"], bool(c.get("loop", false)), seed))
		for v: Dictionary in c.get("variants", []):
			seed += 1
			list.append(AudioSynth.build(v, false, seed))
		out["cues"][id] = list
		seed += 1
	for ph: String in ["dawn", "day", "dusk", "night"]:
		if job["ambience"].has(ph):
			out["beds"][ph] = AudioSynth.build(job["ambience"][ph], true, seed)
			seed += 1
	for s: Dictionary in job["ambience"].get("spots", []):
		out["spots"].append({"id": s["id"], "phases": s["phases"], "stream": AudioSynth.build(s["recipe"], false, seed)})
		seed += 1
	for slot: String in job["music"]:
		if not (job["music"][slot] as Dictionary).is_empty():
			out["music"][slot] = AudioSynth.build(job["music"][slot], true, seed)
			seed += 1
	return out


## True once the placeholder sounds are synthesized.
func sounds_ready() -> bool:
	return _ready_sounds


## Blocks until synthesis is done (tests).
func wait_ready() -> void:
	if _thread != null:
		_take(_thread.wait_to_finish())
		_thread = null


func _take(r: Dictionary) -> void:
	_streams = r["cues"]
	_beds = r["beds"]
	_spots = r["spots"]
	for k: String in r["music"]:
		_music[k] = r["music"][k]
	_ready_sounds = true


# --- events -> cues -----------------------------------------------------------------------------------

func _connect_events() -> void:
	var counts := {}
	for s: Dictionary in _events.get_signal_list():
		counts[s["name"]] = (s["args"] as Array).size()
	var map: Dictionary = _table.get("events", {})
	for ev: String in map:
		if counts.has(ev):
			_events.connect(ev, play.bind(String(map[ev])).unbind(int(counts[ev])))
	_events.needle_stopped.connect(func(_p: int, res: StringName, _a: int, _b: int) -> void:
		play("needle_blue" if res == &"blue" else ("needle_green" if res == &"green" else "needle_miss")))
	_events.cash_changed.connect(func(_p: int, _c: int, delta: int, _r: StringName) -> void:
		if delta > 0:
			play("cash_register"))
	_events.focus_changed.connect(func(_p: int, _verb: String, label: String) -> void:
		if not label.is_empty():
			play("target_gained"))
	_events.fish_landed.connect(func(_p: int, _r: CatchResult) -> void:
		_pending.append([float(_k.get("quip_delay_s", 0.6)), "announcer"])
		_pending.append([0.5, "banner_sting"]))
	_events.load_started.connect(func(_kind: StringName) -> void:
		_set_duck(&"cover", {"Ambient": float(_k["cover_duck_db"]), "Music": float(_k["cover_duck_db"]), "SFXWorld": float(_k["cover_duck_db"])}))
	_events.transition_finished.connect(func(_p: int, _kind: StringName, _ok: bool) -> void:
		_set_duck(&"cover", {}))
	_events.yak_locked.connect(func(_p: int) -> void: _muffle_target = 1.0)
	_events.yak_ended.connect(func(_p: int) -> void: _muffle_target = 0.0)
	_events.phase_changed.connect(func(ph: StringName) -> void: _set_bed(ph, false))


## Plays cue [param id] under the pool and tier rules (rules 5-7). Returns false when refused.
func play(id: String) -> bool:
	if not _ready_sounds or not _streams.has(id):
		return false
	var c: Dictionary = _table["cues"][id]
	var now := Time.get_ticks_msec()
	if now - int(_last_play_ms.get(id, -100000)) < int(float(c.get("gap_s", 0.05)) * 1000.0):
		return false
	var tier: int = TIERS[StringName(String(c["tier"]))]
	var running := 0
	for info in _pool_info:
		if info["cue"] == id:
			running += 1
	if running >= int(c.get("cap", 2)) and tier < 3:
		return false
	var slot := -1
	for i in _pool.size():
		if not _pool[i].playing:
			slot = i
			break
	if slot < 0:
		var oldest := now + 1
		for i in _pool.size():
			if int(_pool_info[i]["tier"]) < tier and int(_pool_info[i]["t"]) < oldest:
				oldest = int(_pool_info[i]["t"])
				slot = i
	if slot < 0:
		return false
	var variants: Array = _streams[id]
	var vi := 0
	if variants.size() > 1:
		vi = _rng.randi_range(0, variants.size() - 2)
		if vi >= int(_last_variant.get(id, -1)):
			vi += 1
	_last_variant[id] = vi
	var p := _pool[slot]
	p.stop()
	p.stream = variants[vi]
	var bus := BUS_NAMES[StringName(String(c["bus"]))] as String
	if bus == "SFX":
		bus = "SFXCover" if bool(c.get("cover", false)) else "SFXWorld"
	p.bus = bus
	var spread := float(c.get("pitch_spread", 0.05))
	p.pitch_scale = 1.0 + _rng.randf_range(-spread, spread)
	p.volume_db = float(c.get("vol_db", 0.0)) + _rng.randf_range(-1.0, 1.0)
	p.play()
	_pool_info[slot] = {"cue": id, "tier": tier, "t": now}
	_last_play_ms[id] = now
	if tier == 3:
		_pulse_duck(&"critical", {"Ambient": float(_k["duck_critical_db"]), "Music": float(_k["duck_critical_db"])}, (variants[vi] as AudioStreamWAV).get_length())
	elif bus == "Voice":
		_pulse_duck(&"voice", {"Ambient": float(_k["duck_voice_db"]), "Music": float(_k["duck_voice_db"]), "SFXWorld": float(_k["duck_voice_db"]), "SFXCover": float(_k["duck_voice_db"])}, (variants[vi] as AudioStreamWAV).get_length())
	return true


# --- ducks, volumes, muffle, focus ---------------------------------------------------------------------

var _pulses: Dictionary = {}   # cause -> seconds left


func _pulse_duck(cause: StringName, targets: Dictionary, seconds: float) -> void:
	_set_duck(cause, targets)
	_pulses[cause] = seconds


func _set_duck(cause: StringName, targets: Dictionary) -> void:
	_duck_targets[cause] = targets


func _on_setting(key: StringName) -> void:
	if SLIDERS.values().has(key):
		_apply_volume(key)
		if Time.get_ticks_msec() - _last_slider_ms > int(float(_k.get("slider_sample_gap_s", 0.15)) * 1000.0) and _input.context == &"settings":
			_last_slider_ms = Time.get_ticks_msec()
			play("slider_sample")


func _apply_volume(_key: StringName) -> void:
	for bus: String in SLIDERS:
		var i := AudioServer.get_bus_index(bus)
		if i < 0:
			continue
		var base := slider_db(float(_input.value(SLIDERS[bus])), float(_k.get("volume_curve", 2.0)))
		AudioServer.set_bus_volume_db(i, base + _duck_db(bus))
		AudioServer.set_bus_mute(i, bus == "Master" and _focus_muted)
	for bus: String in ["SFXWorld", "SFXCover"]:
		var j := AudioServer.get_bus_index(bus)
		if j >= 0:
			AudioServer.set_bus_volume_db(j, _duck_db(bus))


func _duck_db(bus: String) -> float:
	var offs: Array = []
	var cur: Dictionary = _ducks.get(bus, {})
	for cause: StringName in cur:
		offs.append(float(cur[cause]))
	return duck_total(offs, float(_k.get("duck_floor_db", -24)))


func _notification(what: int) -> void:
	if _input == null:
		return
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and bool(_input.value(&"mute_unfocused")):
		_focus_muted = true
		_apply_volume(&"vol_master")
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_focus_muted = false
		_apply_volume(&"vol_master")


# --- ambience and music -----------------------------------------------------------------------------------

func _set_bed(phase: StringName, direct: bool) -> void:
	if not _beds.has(String(phase)) or phase == _bed_phase:
		return
	_bed_phase = phase
	var tmp := _bed_a
	_bed_a = _bed_b
	_bed_b = tmp
	_bed_a.stream = _beds[String(phase)]
	_bed_a.play()
	_bed_xfade = 1.0 if direct else 0.0


## Which music slot should play: "intro", an area id, or "" for none (the menu).
func set_music_slot(slot: String) -> void:
	_want_music = slot


func tick(delta: float) -> void:
	if not _ready_sounds:
		if _thread != null and not _thread.is_alive():
			_take(_thread.wait_to_finish())
			_thread = null
			_set_bed(_day.phase if _day != null and _day.phase != &"" else &"dusk", true)
		return
	# Pending (delayed) cues.
	for i in range(_pending.size() - 1, -1, -1):
		_pending[i][0] -= delta
		if _pending[i][0] <= 0.0:
			play(String(_pending[i][1]))
			_pending.remove_at(i)
	# Duck pulses end.
	for cause: StringName in _pulses.keys():
		_pulses[cause] -= delta
		if _pulses[cause] <= 0.0:
			_pulses.erase(cause)
			_set_duck(cause, {})
	# Ease each duck toward its target (Formula 2: attack / release).
	var att := maxf(0.001, float(_k.get("duck_attack_s", 0.05)))
	var rel := maxf(0.001, float(_k.get("duck_release_s", 0.4)))
	for bus: String in ["Ambient", "Music", "SFXWorld", "SFXCover"]:
		var cur: Dictionary = _ducks.get(bus, {})
		for cause: StringName in _duck_targets:
			var target := float((_duck_targets[cause] as Dictionary).get(bus, 0.0))
			var now := float(cur.get(cause, 0.0))
			var rate := absf(float(_k["duck_floor_db"])) / (att if target < now else rel)
			cur[cause] = move_toward(now, target, rate * delta)
		_ducks[bus] = cur
	_apply_volume(&"")
	# Muffle.
	_muffle = move_toward(_muffle, _muffle_target, delta / float(_k.get("muffle_ramp_s", 1.5)))
	var hz := lerpf(20000.0, float(_k.get("muffle_hz", 700)), _muffle)
	for bus: String in ["Ambient", "Music"]:
		var i := AudioServer.get_bus_index(bus)
		if i >= 0 and AudioServer.get_bus_effect_count(i) > 0:
			(AudioServer.get_bus_effect(i, 0) as AudioEffectLowPassFilter).cutoff_hz = hz
	# Bed crossfade (real time, Formula 4).
	if _bed_xfade < 1.0:
		_bed_xfade = minf(1.0, _bed_xfade + delta / maxf(0.01, float(_k.get("phase_xfade_s", 20.0))))
	_bed_a.volume_db = linear_to_db(maxf(0.0001, _bed_xfade))
	_bed_b.volume_db = linear_to_db(maxf(0.0001, 1.0 - _bed_xfade))
	if _bed_xfade >= 1.0 and _bed_b.playing:
		_bed_b.stop()
	# Spot sounds (Formula 3): one timer, a random allowed spot, never the same twice.
	_spot_t -= delta
	if _spot_t <= 0.0:
		_spot_t = _rng.randf_range(float(_k["spot_gap_min_s"]), float(_k["spot_gap_max_s"]))
		var allowed: Array = _spots.filter(func(s: Dictionary) -> bool: return (s["phases"] as Array).has(String(_bed_phase)) and s["id"] != _last_spot)
		if not allowed.is_empty() and _session != null and not _session.has_stop(&"overnight"):
			var s: Dictionary = allowed[_rng.randi_range(0, allowed.size() - 1)]
			_last_spot = s["id"]
			for i in _pool.size():
				if not _pool[i].playing:
					_pool[i].stream = s["stream"]
					_pool[i].bus = "Ambient"
					_pool[i].volume_db = -4.0
					_pool[i].pitch_scale = 1.0
					_pool[i].play()
					_pool_info[i] = {"cue": "spot", "tier": 0, "t": Time.get_ticks_msec()}
					break
	# Music slot.
	if _want_music != _music_slot:
		_music_slot = _want_music
		if _music_slot.is_empty() or not _music.has(_music_slot):
			_music_player.stop()
		else:
			_music_player.stream = _music[_music_slot]
			_music_player.play()


func teardown() -> void:
	if _thread != null:
		_thread.wait_to_finish()
		_thread = null
	MenuScreen.sound_hook = Callable()
