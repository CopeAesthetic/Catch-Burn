class_name HungerMunchiesDrunk
extends Node
## Hunger, Munchies & Drunk (Feature). Hunger drains; at 0 the Munchies climb; maxed Munchies stop
## fishing and smoking until you eat. Hits cost Hunger (or add Munchies). Pre-alpha: no beer/Drunk yet.

var _session: Session
var _events: EventHub
var _input: SettingsInput
var _inv: InventoryStorage
var _gear: GearDB
var _k: Dictionary
var _p: Dictionary = {}   # player -> {phase, hunger, munchies, gap}


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("hunger_drain", 0.01, 2).knob("munchies_fill", 0.01, 2).knob("hit_hunger_per_chill", 0, 5) \
		.knob("hit_munchies_per_chill", 0, 5).knob("hit_cost_cap", 1, 100).knob("eat_gap_s", 0, 5) \
		.knob("overnight_hunger_cost", 0, 100).knob("overnight_hunger_floor", 0, 100).knob("overnight_munchies_cost", 0, 100) \
		.knob("fridge_topup_each", 0, 10)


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
	def.to_plain = func(p: int) -> Dictionary: return {"phase": String(_p[p]["phase"]), "hunger": _p[p]["hunger"], "munchies": _p[p]["munchies"]}
	def.from_plain = _from_plain
	def.new_game = _new_game
	def.budget_bytes = 256
	save.register_section(def)


func _new_game(p: int) -> void:
	_p[p] = {"phase": &"hunger", "hunger": 100.0, "munchies": 0.0, "gap": 0.0}
	_top_up(p)


func _from_plain(p: int, d: Dictionary) -> Error:
	_new_game(p)
	_p[p]["phase"] = StringName(String(d.get("phase", "hunger")))
	_p[p]["hunger"] = clampf(float(d.get("hunger", 100.0)), 0.0, 100.0)
	_p[p]["munchies"] = clampf(float(d.get("munchies", 0.0)), 0.0, 100.0)
	return OK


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
				s["hunger"] = maxf(0.0, float(s["hunger"]) - float(_k["hunger_drain"]) * dt)
				if float(s["hunger"]) <= 0.0:
					s["phase"] = &"munchies"
					_events.announce_munchies_started(p)
					_events.announce_message_posted(p, "Here come the Munchies.")
			else:
				_add_munchies(p, float(_k["munchies_fill"]) * dt)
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
		var cost := minf(float(_k["hit_cost_cap"]), float(_k["hit_hunger_per_chill"]) * gain)
		s["hunger"] = float(s["hunger"]) - cost
		if float(s["hunger"]) <= 0.0:
			var over := -float(s["hunger"])
			s["hunger"] = 0.0
			s["phase"] = &"munchies"
			_events.announce_munchies_started(p)
			_add_munchies(p, over)
	else:
		_add_munchies(p, minf(float(_k["hit_cost_cap"]), float(_k["hit_munchies_per_chill"]) * gain))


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
	var f := _gear.food(food)
	var s: Dictionary = _p[p]
	var before := float(s["munchies"])
	if s["phase"] == &"hunger":
		s["hunger"] = minf(100.0, float(s["hunger"]) + float(f.get("hunger", 0)))
	else:
		var m := float(s["munchies"]) - float(f.get("munchies", 0))
		if m <= 0.0:
			s["phase"] = &"hunger"
			s["munchies"] = 0.0
			s["hunger"] = minf(100.0, float(f.get("hunger", 0)))
			_events.announce_munchies_cleared(p)
		else:
			s["munchies"] = m
	s["gap"] = float(_k["eat_gap_s"])
	_events.announce_ate(p, food, before, float(s["munchies"]))
	_events.announce_message_posted(p, "Ate %s." % _gear.display_name(food))


func _on_day_started(_day: int) -> void:
	for p: int in _p:
		var s: Dictionary = _p[p]
		if s["phase"] == &"hunger":
			s["hunger"] = minf(float(s["hunger"]), maxf(float(_k["overnight_hunger_floor"]), float(s["hunger"]) - float(_k["overnight_hunger_cost"])))
		else:
			s["munchies"] = minf(100.0, float(s["munchies"]) + float(_k["overnight_munchies_cost"]))
		_top_up(p)


## Rule 15: the morning top-up, the MVP's only food source.
func _top_up(p: int) -> void:
	for id: StringName in _gear.foods():
		if String(_gear.food(id).get("rarity", "")) == "common":
			_inv.top_up_home(p, id, int(_k["fridge_topup_each"]))
