class_name ChillMeterSmoking
extends Node
## Chill Meter & Smoking (Feature). Hold `smoke` to take a hit of the chosen Cooler strain:
## the meter rises by the strain's tier (times the smoking item), drains over time, sets the Chill
## state and the frame's vibrance. At 100% one more Top Shelf hit of this pond goes YAK LOCKED
## and raises the bonus (next cast: Epic or Legendary). Registers no save section (ADR-0008).

const STATE_NAMES: Array[String] = ["Sober", "Chill", "High", "Stoned", "Zonked", "YAK LOCKED"]

var _session: Session
var _events: EventHub
var _input: SettingsInput
var _frame: RetroFrame
var _inv: InventoryStorage
var _hunger: HungerMunchiesDrunk
var _gear: GearDB
var _cat: StrainCatalogue
var _shade: ShadeSweetSpots
var _k: Dictionary
var _p: Dictionary = {}


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("chill_base_pct", 2, 60).knob("chill_drain_base", 0.1, 3).knob("grams_base_mg_flower", 10, 2000) \
		.knob("hit_hold_s", 0.1, 5).knob("hit_gap_s", 0, 5).knob("yak_s", 5, 600).knob("yak_rearm_pct", 0, 100).knob("vibrance_by_state", 0, 2)


func setup(session: Session, events: EventHub, input: SettingsInput, frame: RetroFrame, inv: InventoryStorage,
		hunger: HungerMunchiesDrunk, gear: GearDB, catalogue: StrainCatalogue, shade: ShadeSweetSpots, knobs: Dictionary) -> void:
	_session = session
	_events = events
	_input = input
	_frame = frame
	_inv = inv
	_hunger = hunger
	_gear = gear
	_cat = catalogue
	_shade = shade
	_k = knobs
	for p in session.players():
		_p[p] = {"meter": 0.0, "strain": &"", "chosen": 0, "hold": 0.0, "gap": 0.0, "yak": 0.0, "armed": true, "bonus": false, "state": 0}
	events.day_started.connect(_on_day_started)


func meter(p: int) -> float:
	return _p[p]["meter"]


## 0 Sober, 1 Chill, 2 High, 3 Stoned, 4 Zonked, 5 YAK LOCKED (registry: chill_state).
func chill_state(p: int) -> int:
	var s: Dictionary = _p[p]
	if float(s["yak"]) > 0.0:
		return 5
	var m := float(s["meter"])
	if m <= 0.0:
		return 0
	if m < 25.0:
		return 1
	if m < 50.0:
		return 2
	if m < 75.0:
		return 3
	return 4


func strain_in_effect(p: int) -> StringName:
	return _p[p]["strain"]


func is_yak_locked(p: int) -> bool:
	return float(_p[p]["yak"]) > 0.0


func bonus_ready(p: int) -> bool:
	return bool(_p[p]["bonus"])


## Bite Timing calls this when a cast spends the YAK LOCK bonus.
func yak_bonus_spent(p: int) -> void:
	_p[p]["bonus"] = false


func hold_fraction(p: int) -> float:
	return clampf(float(_p[p]["hold"]) / float(_k["hit_hold_s"]), 0.0, 1.0)


## The strain `smoke` will use: the chosen one among the Cooler's strains.
func chosen_strain(p: int) -> StringName:
	var list := _inv.cooler_strains(p)
	if list.is_empty():
		return &""
	return list[int(_p[p]["chosen"]) % list.size()]


func tick(delta: float) -> void:
	for p: int in _p:
		var s: Dictionary = _p[p]
		var dt := _session.game_dt(delta, p)
		s["gap"] = maxf(0.0, float(s["gap"]) - dt)
		if float(s["yak"]) > 0.0:
			s["yak"] = maxf(0.0, float(s["yak"]) - dt)
			if float(s["yak"]) <= 0.0:
				_frame.set_yak_blur(false)
				_events.announce_yak_ended(p)
		elif float(s["meter"]) > 0.0:
			s["meter"] = maxf(0.0, float(s["meter"]) - float(_k["chill_drain_base"]) * dt)
			if float(s["meter"]) < float(_k["yak_rearm_pct"]):
				s["armed"] = true
			if float(s["meter"]) <= 0.0:
				s["strain"] = &""
				_events.announce_sobered(p)
				if bool(s["bonus"]):
					s["bonus"] = false
					_events.announce_bonus_lapsed(p, &"sober")
		if p == _session.local_player():
			_handle_input(p, s, dt)
		var st := chill_state(p)
		if st != int(s["state"]):
			s["state"] = st
		if p == _session.local_player():
			_frame.set_vibrance_target(float(_k["vibrance_by_state"][st]))


func _handle_input(p: int, s: Dictionary, dt: float) -> void:
	if _input.pressed(&"strain_next"):
		var list := _inv.cooler_strains(p)
		if not list.is_empty():
			s["chosen"] = (int(s["chosen"]) + 1) % list.size()
			_events.announce_kind_chosen(p, chosen_strain(p), &"flower")
			_events.announce_message_posted(p, "Loaded: %s" % _cat.display_name(chosen_strain(p)))
	if _input.pressed(&"smoke"):
		var why := _refusal(p)
		if why != &"":
			_events.announce_smoke_refused(p, why)
			_events.announce_message_posted(p, _refusal_text(why))
	if _input.held(&"smoke") and _refusal(p) == &"" and float(s["gap"]) <= 0.0 and dt > 0.0:
		s["hold"] = float(s["hold"]) + dt
		if float(s["hold"]) >= float(_k["hit_hold_s"]):
			s["hold"] = 0.0
			s["gap"] = float(_k["hit_gap_s"])
			_take_hit(p, s)
	else:
		s["hold"] = 0.0


func _refusal(p: int) -> StringName:
	if is_yak_locked(p):
		return &"yak_locked"
	if not _inv.has_smoking_item(p):
		return &"no_item"
	if chosen_strain(p) == &"":
		return &"no_weed"
	if not _hunger.can_smoke(p):
		return &"munchies"
	return &""


func _refusal_text(why: StringName) -> String:
	match why:
		&"yak_locked":
			return "YAK LOCKED. Ride it out."
		&"no_weed":
			return "No weed in the Cooler. Order from The Guy, then pack the Cooler."
		&"no_item":
			return "No smoking item equipped."
		&"munchies":
			return "Munchies maxed. Eat first."
	return ""


## One hit (registry: chill_gain, grams_per_hit_mg).
func _take_hit(p: int, s: Dictionary) -> void:
	var strain := chosen_strain(p)
	var loadout := _inv.loadout(p)
	var mg := maxi(1, int(round(_gear.resolve(&"grams_per_hit", float(_k["grams_base_mg_flower"]), loadout))))
	var taken := _inv.take_mg(p, strain, mg)
	if taken <= 0:
		return
	var tier := _cat.tier(strain)
	var gain := _gear.resolve(&"chill_per_hit", float(_k["chill_base_pct"][tier - 1]), loadout)
	var at_max := float(s["meter"]) >= 100.0
	s["meter"] = minf(100.0, float(s["meter"]) + gain)
	s["strain"] = strain
	_events.announce_smoked(p, strain, gain, taken)
	if at_max and tier == 3 and _cat.pond(strain) == _shade.pond_id() and bool(s["armed"]):
		s["yak"] = float(_k["yak_s"])
		s["armed"] = false
		s["bonus"] = true
		_frame.set_yak_blur(true)
		_events.announce_yak_locked(p)
		_events.announce_bonus_raised(p)


func _on_day_started(_day: int) -> void:
	for p: int in _p:
		var s: Dictionary = _p[p]
		s["meter"] = 0.0
		s["yak"] = 0.0
		s["strain"] = &""
		s["bonus"] = false
		_frame.set_yak_blur(false)
