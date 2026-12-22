class_name HungerMunchiesDrunk
extends Node
## Hunger, Munchies & Drunk (Feature). Hunger drains; at 0 the Munchies climb; maxed Munchies stop
## fishing and smoking until you eat. Hits cost Hunger (or add Munchies). Beer from the fridge fills
## Drunk; the tenth is a blackout (rule 13, Formula 5).

var _session: Session
var _events: EventHub
var _input: SettingsInput
var _inv: InventoryStorage
var _gear: GearDB
var _k: Dictionary
var _p: Dictionary = {}   # player -> {phase, hunger, munchies, drunk, gap}
var _day: DayNightSleep
var _drink_contexts: Array[StringName] = [&"gameplay", &"dock_menu"]

## Drunk at which a blackout runs (constant: the brief's 10 beers).
const BLACKOUT_AT := 100.0


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("hunger_drain", 0.02, 1).knob("munchies_fill", 0.02, 1).knob("hit_hunger_per_chill", 0.1, 2) \
		.knob("hit_munchies_per_chill", 0.1, 3).knob("hit_cost_cap", 10, 100).knob("eat_gap_s", 0.1, 2) \
		.knob("overnight_hunger_cost", 0, 60).knob("overnight_hunger_floor", 1, 50).knob("overnight_munchies_cost", 0, 40) \
		.knob("fridge_topup_each", 1, 10)


## Formula 1's load check: the Munchies phase is never the cheaper one. Names the knob.
static func check(k: Dictionary, report: DataReport) -> void:
	if float(k.get("hit_munchies_per_chill", 1.0)) < float(k.get("hit_hunger_per_chill", 0.0)):
		report.add("hunger_munchies_drunk.json", "hit_munchies_per_chill", "must be at least hit_hunger_per_chill (Formula 1)")


## Formula 1: what one hit of [param gain] chill costs at rate [param k] per point, capped.
static func hit_cost(gain: float, k: float, cap: float) -> float:
	return minf(cap, k * gain)


## Formula 2: one step of the phase's bar over [param dt] seconds of running game time. Hunger
## drains toward 0 at hunger_drain; Munchies fills toward 100 at munchies_fill.
static func bar_step(phase_name: StringName, value: float, k: Dictionary, dt: float) -> float:
	if phase_name == &"hunger":
		return maxf(0.0, value - float(k["hunger_drain"]) * dt)
	return minf(100.0, value + float(k["munchies_fill"]) * dt)


## Formula 4: the night's cost to the phase's bar. Hunger falls by overnight_hunger_cost but never
## below overnight_hunger_floor and never rises; Munchies rises by overnight_munchies_cost to 100.
static func overnight(phase_name: StringName, value: float, k: Dictionary) -> float:
	if phase_name == &"hunger":
		return minf(value, maxf(float(k["overnight_hunger_floor"]), value - float(k["overnight_hunger_cost"])))
	return minf(100.0, value + float(k["overnight_munchies_cost"]))


func setup(session: Session, events: EventHub, input: SettingsInput, inv: InventoryStorage, gear: GearDB,
		save: SaveRegistry, knobs: Dictionary) -> void:
	_session = session
	_events = events
	_input = input
	_inv = inv
	_gear = gear
	_k = knobs
	events.smoked.connect(_on_smoked)
	events.day_started.connect(_on_day_started)
	inv.register_fridge_eat(eat_from_fridge)
	var def := SectionDef.new()
	def.name = &"hunger"
	def.to_plain = func(p: int) -> Dictionary: return {"phase": String(_p[p]["phase"]), "hunger": _p[p]["hunger"], "munchies": _p[p]["munchies"], "drunk": _p[p]["drunk"]}
	def.from_plain = _from_plain
	def.new_game = _new_game
	def.budget_bytes = 256
	save.register_section(def)


func _new_game(p: int) -> void:
	_p[p] = {"phase": &"hunger", "hunger": 100.0, "munchies": 0.0, "drunk": 0.0, "gap": 0.0}
	_top_up(p)


func _from_plain(p: int, d: Dictionary) -> Error:
	_new_game(p)
	_p[p]["phase"] = StringName(String(d.get("phase", "hunger")))
	_p[p]["hunger"] = clampf(float(d.get("hunger", 100.0)), 0.0, 100.0)
	_p[p]["munchies"] = clampf(float(d.get("munchies", 0.0)), 0.0, 100.0)
	_p[p]["drunk"] = clampf(float(d.get("drunk", 0.0)), 0.0, BLACKOUT_AT - 1.0)
	return OK


## Gives Hunger the wake-in-bed routine for the blackout (Day, Night & Sleep is built first).
func set_day(day: DayNightSleep) -> void:
	_day = day


func drunk(p: int) -> float:
	return _p[p]["drunk"]


## True when one more beer would black the player out (the fridge's warning quip).
func next_beer_blacks_out(p: int) -> bool:
	return float(_p[p]["drunk"]) + float(_gear.beer.get("drunk", 10)) >= BLACKOUT_AT


## Formula 5 as a pure step: the drunk value after one beer, and whether it blacks out.
static func drunk_after(drunk_now: float, beer_drunk: float) -> Dictionary:
	var d := drunk_now + beer_drunk
	if d >= BLACKOUT_AT:
		return {"drunk": 0.0, "blackout": true}
	return {"drunk": d, "blackout": false}


## Rule 12: drinks one beer from the fridge. Dropped outside Gameplay / Dock Menu or once a
## handover or wake has begun. Returns true when a beer was drunk.
func drink(p: int) -> bool:
	if not _drink_contexts.has(_input.context):
		return false
	if _day != null and _day.is_handover_running():
		return false
	if _inv.take_food_from(p, &"beer", "fridge") == 0:
		_events.announce_message_posted(p, "No beer in the fridge.")
		return false
	var step := drunk_after(float(_p[p]["drunk"]), float(_gear.beer.get("drunk", 10)))
	var first := float(_p[p]["drunk"]) <= 0.0
	_p[p]["drunk"] = float(step["drunk"]) if not bool(step["blackout"]) else BLACKOUT_AT
	_events.announce_drank(p, float(_p[p]["drunk"]))
	if bool(step["blackout"]):
		_blackout(p)
	elif first:
		_events.announce_message_posted(p, "Easy, there.")
	return true


## Rule 13: the blackout. Loses the stringer and the Cooler only; no new day.
func _blackout(p: int) -> void:
	_events.announce_blacked_out(p)
	_inv.blackout_clear(p)
	_p[p]["drunk"] = 0.0
	_events.announce_message_posted(p, "10 beers. Lights out. The Cooler and the catch are gone.")
	if _day != null:
		_day.wake_in_bed(p, &"blackout")


## Rule 11: eats one [param food] from [param source] ("fridge" or "cooler"). No eat gap at home.
func eat_food(p: int, food: StringName, source: String) -> bool:
	if _p[p]["phase"] == &"hunger" and float(_p[p]["hunger"]) >= 100.0:
		_events.announce_eat_refused(p, &"stuffed")
		_events.announce_message_posted(p, "Stuffed.")
		return false
	if _inv.take_food_from(p, food, source) == 0:
		_events.announce_eat_refused(p, &"no_food")
		return false
	_apply_food(p, food)
	return true


## The bar after eating [param food] now: {phase, hunger, munchies} (the fridge's preview).
func preview_eat(p: int, food: StringName) -> Dictionary:
	return eat_effect(_p[p]["phase"], float(_p[p]["hunger"]), float(_p[p]["munchies"]), _gear.food(food))


## Formula 3 as a pure step.
static func eat_effect(ph: StringName, h: float, m: float, f: Dictionary) -> Dictionary:
	if ph == &"hunger":
		return {"phase": &"hunger", "hunger": minf(100.0, h + float(f.get("hunger", 0))), "munchies": m}
	var left := m - float(f.get("munchies", 0))
	if left <= 0.0:
		return {"phase": &"hunger", "hunger": minf(100.0, float(f.get("hunger", 0))), "munchies": 0.0}
	return {"phase": &"munchies", "hunger": 0.0, "munchies": left}


func phase(p: int) -> StringName:
	return _p[p]["phase"]


func hunger(p: int) -> float:
	return _p[p]["hunger"]


func munchies(p: int) -> float:
	return _p[p]["munchies"]


func is_maxed(p: int) -> bool:
	return _p[p]["phase"] == &"munchies" and float(_p[p]["munchies"]) >= 100.0


func can_fish(p: int) -> bool:
	return not is_maxed(p)


func can_smoke(p: int) -> bool:
	return not is_maxed(p)


func tick(delta: float) -> void:
	for p: int in _p:
		var dt := _session.game_dt(delta, p)
		var s: Dictionary = _p[p]
		s["gap"] = maxf(0.0, float(s["gap"]) - delta)
		if dt > 0.0:
			if s["phase"] == &"hunger":
				s["hunger"] = bar_step(&"hunger", float(s["hunger"]), _k, dt)
				if float(s["hunger"]) <= 0.0:
					s["phase"] = &"munchies"
					_events.announce_munchies_started(p)
					_events.announce_message_posted(p, "Here come the Munchies.")
			else:
				_add_munchies(p, bar_step(&"munchies", float(s["munchies"]), _k, dt) - float(s["munchies"]))
		if _input.pressed(&"eat") and p == _session.local_player():
			eat(p)


func _add_munchies(p: int, amount: float) -> void:
	var s: Dictionary = _p[p]
	var was_max := float(s["munchies"]) >= 100.0
	s["munchies"] = minf(100.0, float(s["munchies"]) + amount)
	if not was_max and float(s["munchies"]) >= 100.0:
		_events.announce_munchies_maxed(p)
		_events.announce_message_posted(p, "Munchies maxed. Eat first." if _inv.cooler_food_count(p) > 0 else "Munchies maxed. No snacks: the fridge is at the shack.")


## Each hit costs Hunger in the Hunger phase, or adds Munchies in the Munchies phase (registry: hit_cost).
func _on_smoked(p: int, _strain: StringName, gain: float, _mg: int) -> void:
	var s: Dictionary = _p[p]
	if s["phase"] == &"hunger":
		var cost := hit_cost(gain, float(_k["hit_hunger_per_chill"]), float(_k["hit_cost_cap"]))
		s["hunger"] = float(s["hunger"]) - cost
		if float(s["hunger"]) <= 0.0:
			var over := -float(s["hunger"])
			s["hunger"] = 0.0
			s["phase"] = &"munchies"
			_events.announce_munchies_started(p)
			_add_munchies(p, over)
	else:
		_add_munchies(p, hit_cost(gain, float(_k["hit_munchies_per_chill"]), float(_k["hit_cost_cap"])))


## Eats the first food in the Cooler.
func eat(p: int) -> void:
	if float(_p[p]["gap"]) > 0.0:
		return
	if _p[p]["phase"] == &"hunger" and float(_p[p]["hunger"]) >= 100.0:
		_events.announce_eat_refused(p, &"stuffed")
		_events.announce_message_posted(p, "Stuffed.")
		return
	var food := _inv.take_food(p)
	if food == &"":
		_events.announce_eat_refused(p, &"no_food")
		_events.announce_message_posted(p, "No snacks. Pack some at the dock Cooler.")
		return
	_apply_food(p, food)


## Eats one food from the fridge (registered with Inventory for the fridge interactable).
func eat_from_fridge(p: int) -> void:
	if _p[p]["phase"] == &"hunger" and float(_p[p]["hunger"]) >= 100.0:
		_events.announce_message_posted(p, "Stuffed.")
		return
	var food := _inv.take_fridge_food(p)
	if food == &"":
		_events.announce_message_posted(p, "Fridge is empty. It restocks in the morning.")
		return
	_apply_food(p, food)


## Formula 3 (registry: eat_effect).
func _apply_food(p: int, food: StringName) -> void:
	var s: Dictionary = _p[p]
	var before := float(s["munchies"])
	var r := eat_effect(s["phase"], float(s["hunger"]), float(s["munchies"]), _gear.food(food))
	var cleared: bool = s["phase"] == &"munchies" and r["phase"] == &"hunger"
	s["phase"] = r["phase"]
	s["hunger"] = r["hunger"]
	s["munchies"] = r["munchies"]
	if cleared:
		_events.announce_munchies_cleared(p)
	s["gap"] = float(_k["eat_gap_s"])
	_events.announce_ate(p, food, before, float(s["munchies"]))
	_events.announce_message_posted(p, "Ate %s." % _gear.display_name(food))


func _on_day_started(_day: int) -> void:
	for p: int in _p:
		var s: Dictionary = _p[p]
		if s["phase"] == &"hunger":
			s["hunger"] = overnight(&"hunger", float(s["hunger"]), _k)
		else:
			s["munchies"] = overnight(&"munchies", float(s["munchies"]), _k)
		s["drunk"] = 0.0
		_top_up(p)


## Rule 15: the morning top-up, the MVP's only food source.
func _top_up(p: int) -> void:
	for id: StringName in _gear.foods():
		if String(_gear.food(id).get("rarity", "")) == "common":
			_inv.top_up_home(p, id, int(_k["fridge_topup_each"]))
