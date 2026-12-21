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
var _in_kayak: Callable   # (player) -> bool; Player Controller's Kayak state (rule 6)


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("chill_base_pct", 2, 60).knob("chill_drain_base", 0.1, 3).knob("grams_base_mg_flower", 50, 700).knob("grams_base_mg_concentrate", 20, 100) \
		.knob("hit_hold_s", 0.3, 3).knob("hit_gap_s", 0.2, 2).knob("yak_s", 15, 90).knob("yak_rearm_pct", 5, 95).knob("vibrance_by_state", 0, 2) \
		.knob("full_hold_s", 1, 20)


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
		_p[p] = {"meter": 0.0, "strain": &"", "chosen": 0, "hold": 0.0, "gap": 0.0, "yak": 0.0, "armed": true, "bonus": false, "state": 0, "paddle_hold": 0.0, "window": 0.0}
	events.day_started.connect(_on_day_started)
	events.blacked_out.connect(_reset_player)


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


## Player Controller's Kayak state, for the paddle hold (rule 6).
func set_kayak_query(in_kayak: Callable) -> void:
	_in_kayak = in_kayak


## Rule 6: in the Kayak state a hit holds the paddle (thrust ignored) for hit_hold_s, and while
## `smoke` is being held; an item flagged usable_paddling (the Puff-Go) takes no hold.
func paddle_held(p: int) -> bool:
	if not _p.has(p):
		return false
	return float(_p[p]["paddle_hold"]) > 0.0 or (float(_p[p]["hold"]) > 0.0 and bool(_p[p].get("paddling", false)))


## Rule 4: the usable kinds among [param kinds] (Cooler slot order), each once: concentrate kinds
## for an item that needs concentrate, flower kinds for every other item.
static func usable_kinds(kinds: Array[StringName], needs_concentrate: bool) -> Array[StringName]:
	var out: Array[StringName] = []
	for k: StringName in kinds:
		if StrainCatalogue.is_concentrate(k) == needs_concentrate and not out.has(k):
			out.append(k)
	return out


func _needs_conc(p: int) -> bool:
	return _gear.has_flag(_inv.loadout(p), "needs_concentrate")


## The kind `smoke` will use: the chosen one among the Cooler's usable kinds (rule 4).
func chosen_strain(p: int) -> StringName:
	var list := usable_kinds(_inv.cooler_strains(p), _needs_conc(p))
	if list.is_empty():
		return &""
	return list[int(_p[p]["chosen"]) % list.size()]


func tick(delta: float) -> void:
	for p: int in _p:
		var s: Dictionary = _p[p]
		var dt := _session.game_dt(delta, p)
		s["gap"] = maxf(0.0, float(s["gap"]) - dt)
		s["paddle_hold"] = maxf(0.0, float(s["paddle_hold"]) - dt)
		var had_chill := float(s["meter"]) > 0.0
		var drain := _gear.resolve(&"chill_drain", float(_k["chill_drain_base"]), _inv.loadout(p)) if had_chill or float(s["yak"]) > 0.0 else 0.0
		if step_meter(s, dt, drain):
			_frame.set_yak_blur(false)
			_events.announce_yak_ended(p)
		if had_chill:
			if float(s["meter"]) < float(_k["yak_rearm_pct"]):
				s["armed"] = true
			if float(s["meter"]) <= 0.0 and float(s["yak"]) <= 0.0:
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
		var list := usable_kinds(_inv.cooler_strains(p), _needs_conc(p))
		if list.size() >= 2:
			s["chosen"] = (int(s["chosen"]) + 1) % list.size()
			_events.announce_kind_chosen(p, StrainCatalogue.strain_of(chosen_strain(p)),
				&"concentrate" if StrainCatalogue.is_concentrate(chosen_strain(p)) else &"flower")
			_events.announce_message_posted(p, "Loaded: %s" % _cat.display_name(chosen_strain(p)))
	if _input.pressed(&"smoke"):
		var why := _refusal(p)
		if why != &"":
			_events.announce_smoke_refused(p, why)
			_events.announce_message_posted(p, _refusal_text(why))
	var paddling := _in_kayak.is_valid() and bool(_in_kayak.call(p)) and not _gear.has_flag(_inv.loadout(p), "usable_paddling")
	if _input.held(&"smoke") and _refusal(p) == &"" and float(s["gap"]) <= 0.0 and dt > 0.0:
		s["hold"] = float(s["hold"]) + dt
		s["paddling"] = paddling
		if float(s["hold"]) >= float(_k["hit_hold_s"]):
			s["hold"] = 0.0
			s["gap"] = float(_k["hit_gap_s"])
			_take_hit(p, s)
			if paddling:
				s["paddle_hold"] = float(_k["hit_hold_s"])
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


## Multiplayer rule 18, the giver's side: what a pass of the chosen kind would cost and give,
## {strain, mg, gain}, or {} when the equipped item is not shareable or nothing is loaded.
func pass_offer(p: int) -> Dictionary:
	var loadout := _inv.loadout(p)
	if not _gear.has_flag(loadout, "shareable") or chosen_strain(p) == &"":
		return {}
	var strain := chosen_strain(p)
	var base_mg := float(_k["grams_base_mg_concentrate"]) if StrainCatalogue.is_concentrate(strain) else float(_k["grams_base_mg_flower"])
	var mg := maxi(1, int(round(_gear.resolve(&"grams_per_hit", base_mg, loadout))))
	var gain := _gear.resolve(&"chill_per_hit", float(_k["chill_base_pct"][_cat.tier(strain) - 1]), loadout)
	return {"strain": String(strain), "mg": mg, "gain": gain}


## Multiplayer rule 18, the receiver's checks 2, 3, 4 and 7 (state is the caller's). "" passes;
## else the refusal key: yak_locked, munchies, gap.
func shared_hit_refusal(p: int) -> StringName:
	if is_yak_locked(p):
		return &"yak_locked"
	if not _hunger.can_smoke(p):
		return &"munchies"
	if _p.has(p) and float(_p[p]["gap"]) > 0.0:
		return &"gap"
	return &""


## Multiplayer rule 18: a friend's hit. The meter rises; the strain takes effect only when
## [param unlocked] (a passed joint never opens a rarity). Counts toward the Munchies as an own hit.
func apply_shared_hit(p: int, strain: StringName, gain: float, unlocked: bool) -> void:
	if not _p.has(p):
		return
	var s: Dictionary = _p[p]
	s["meter"] = minf(100.0, float(s["meter"]) + gain)
	s["gap"] = float(_k["hit_gap_s"])
	if unlocked:
		s["strain"] = StrainCatalogue.strain_of(strain)
	_events.announce_smoked(p, StrainCatalogue.strain_of(strain) if unlocked else &"", gain, 0)


## One hit (registry: chill_gain, grams_per_hit_mg).
func _take_hit(p: int, s: Dictionary) -> void:
	var strain := chosen_strain(p)
	var loadout := _inv.loadout(p)
	var base_mg := float(_k["grams_base_mg_concentrate"]) if StrainCatalogue.is_concentrate(strain) else float(_k["grams_base_mg_flower"])
	var mg := maxi(1, int(round(_gear.resolve(&"grams_per_hit", base_mg, loadout))))
	var taken := _inv.take_mg(p, strain, mg)
	if taken <= 0:
		return
	var tier := _cat.tier(strain)
	var gain := _gear.resolve(&"chill_per_hit", float(_k["chill_base_pct"][tier - 1]), loadout)
	var extra := apply_hit(s, gain, float(_k["full_hold_s"]))
	s["strain"] = StrainCatalogue.strain_of(strain)
	_events.announce_smoked(p, StrainCatalogue.strain_of(strain), gain, taken)
	if extra:
		_start_yak(p, s, tier if _cat.pond(strain) == _shade.pond_id() else 0)


## Formula 3 on a player's state [param s] (keys meter, yak, window): YAK LOCKED, then the full
## window, then the drain, each consuming what is left of [param dt]. True when YAK LOCKED ended.
static func step_meter(s: Dictionary, dt: float, drain: float) -> bool:
	var t := dt
	var ended := false
	if float(s["yak"]) > 0.0:
		s["yak"] = float(s["yak"]) - t
		if float(s["yak"]) > 0.0:
			return false
		t = -float(s["yak"])
		s["yak"] = 0.0
		s["window"] = 0.0
		ended = true
	elif float(s["window"]) > 0.0:
		s["window"] = float(s["window"]) - t
		if float(s["window"]) > 0.0:
			return false
		t = -float(s["window"])
		s["window"] = 0.0
	if t > 0.0 and float(s["meter"]) > 0.0:
		s["meter"] = maxf(0.0, float(s["meter"]) - drain * t)
	return ended


## Rules 3 and 9: a hit of [param gain] on state [param s]. True when it is the extra hit (the
## full window was running), which does not raise the meter. A hit that fills the meter opens the
## window of [param full_hold_s].
static func apply_hit(s: Dictionary, gain: float, full_hold_s: float) -> bool:
	if float(s["window"]) > 0.0:
		return true
	s["meter"] = minf(100.0, float(s["meter"]) + gain)
	if float(s["meter"]) >= 100.0:
		s["window"] = full_hold_s
	return false


## Rules 10-11: the extra hit in the full window starts YAK LOCKED, whatever the strain. The bonus is
## raised only at tier 3 or 4 in this pond and only when armed; every YAK LOCKED disarms it.
func _start_yak(p: int, s: Dictionary, effective_tier: int) -> void:
	s["window"] = 0.0
	s["meter"] = 100.0
	s["yak"] = float(_k["yak_s"])
	var armed := bool(s["armed"])
	s["armed"] = false
	_frame.set_yak_blur(true)
	_events.announce_yak_locked(p)
	if effective_tier >= 3 and armed:
		s["bonus"] = true
		_events.announce_bonus_raised(p)
	elif not armed:
		_events.announce_bonus_withheld(p)


func _on_day_started(_day: int) -> void:
	for p: int in _p:
		_reset_player(p)


## The wake routine's reset (rule 13): the overnight and a blackout both sober the player up.
func _reset_player(p: int) -> void:
	if not _p.has(p):
		return
	var s: Dictionary = _p[p]
	s["meter"] = 0.0
	s["yak"] = 0.0
	s["window"] = 0.0
	s["armed"] = true
	s["strain"] = &""
	s["bonus"] = false
	_frame.set_yak_blur(false)
