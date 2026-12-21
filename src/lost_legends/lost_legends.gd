class_name LostLegends
extends Node
## Lost Legends (Alpha; design/gdd/lost-legends.md). Owns only the route: per player, the "Lost
## Legend due" flag for their current pond. A hit of the pond's key strain (the next pond's Top
## Shelf, Formula 1) raises it once the area is logged (rule 2, Formula 2); the next bite is the
## Legend (Bite Timing reads due()); landing spends it; strain change, Sober, a pond change or a
## reset lapse it (rule 7). Gates nothing, saves nothing (rule 13).

var _ev: EventHub
var _fish: FishDB
var _log: FishingLogUnc
var _cat: StrainCatalogue
var _chill: ChillMeterSmoking
var _travel: PondAreaTravel
var _riddles: Dictionary = {}
var _due: Dictionary = {}     # player -> {pond, debug}


## Formula 1: the pond whose Top Shelf opens [param pond]'s Legend (the next pond, wrapping).
static func key_pond(order: Array[StringName], pond: StringName) -> StringName:
	var i := order.find(pond)
	if i < 0 or order.is_empty():
		return &""
	return order[(i + 1) % order.size()]


## Formula 2 (the hit having happened): at the pond, the Legend open, the key strain in effect,
## the flag down.
static func should_raise(at_pond: bool, open: bool, key_in_effect: bool, due_now: bool) -> bool:
	return at_pond and open and key_in_effect and not due_now


## [param riddles]: data/content/legend_riddles.json. Refuses a Lost Legend with no riddle.
func setup(session: Session, events: EventHub, fish: FishDB, log: FishingLogUnc, catalogue: StrainCatalogue,
		chill: ChillMeterSmoking, travel: PondAreaTravel, riddles: Dictionary, report: DataReport) -> void:
	_ev = events; _fish = fish; _log = log; _cat = catalogue; _chill = chill; _travel = travel
	_riddles = riddles.get("riddles", {})
	for pond: StringName in fish.pond_ids():
		for id: StringName in fish.entries_of(pond, 5):
			if not _riddles.has("legend_riddle:" + String(id)):
				report.add("res://data/content/legend_riddles.json", String(id), "no riddle for this Lost Legend")
	events.smoked.connect(func(p: int, _s: StringName, _g: float, _mg: int) -> void: _on_hit(p))
	events.sobered.connect(func(p: int) -> void: _lapse(p, &"sobered", false))
	events.pond_changed.connect(func(_o: StringName, _n: StringName) -> void:
		for p: int in _due.keys():
			_lapse(p, &"pond_changed", true))
	events.day_started.connect(func(_d: int) -> void:
		for p: int in _due.keys():
			_lapse(p, &"reset", true))
	events.blacked_out.connect(func(p: int) -> void: _lapse(p, &"reset", true))
	events.fish_landed.connect(func(p: int, r: CatchResult) -> void:
		if r.is_lost_legend:
			_due.erase(p))   # spent, silently (rule 6)
	if OS.is_debug_build():
		session.register_command(&"debug_lost_legend_due", func(c: GameCommand) -> void:
			_due[c.player] = {"pond": _travel.current_pond(), "debug": true}
			_ev.announce_lost_legend_raised(c.player, _travel.current_pond()))


## Bite Timing's query (rule 5).
func due(p: int) -> bool:
	return _due.has(p) and StringName(_due[p]["pond"]) == _travel.current_pond()


## The key strain of [param pond]: the key pond's Top Shelf (tier 3).
func key_strain(pond: StringName) -> StringName:
	var area := StringName(_fish.area_of_pond(pond))
	return _cat.of_pond(key_pond(_travel.pond_order(area), pond), 3)


## Rule 2: [param pond]'s Legend is open for [param p] once its area is logged.
func is_open(p: int, pond: StringName) -> bool:
	return _log.has_reached(p, "area:" + _fish.area_of_pond(pond))


func _legend(pond: StringName) -> StringName:
	var e := _fish.entries_of(pond, 5)
	return e[0] if not e.is_empty() else &""


## Rule 11: the key strain for Ask Unc when [param pond]'s Legend is open and not logged, else &"".
func legend_route(p: int, pond: StringName) -> StringName:
	if not is_open(p, pond) or _log.logged_set(p, pond).has(_legend(pond)):
		return &""
	return key_strain(pond)


## Rule 11: one riddle id per pond of [param area], in pond order.
func legend_riddle_ids(area: StringName) -> Array[String]:
	var out: Array[String] = []
	for pond: StringName in _travel.pond_order(area):
		out.append("legend_riddle:" + String(_legend(pond)))
	return out


func riddle_text(id: String) -> String:
	return String(_riddles.get(id, ""))


func _on_hit(p: int) -> void:
	var pond := _travel.current_pond()
	var in_effect := StrainCatalogue.strain_of(_chill.strain_in_effect(p))
	var key := key_strain(pond)
	if _due.has(p) and not bool(_due[p]["debug"]) and in_effect != key:
		_lapse(p, &"strain_changed", false)
	if should_raise(true, is_open(p, pond), in_effect == key and key != &"", _due.has(p)):
		_due[p] = {"pond": pond, "debug": false}
		_ev.announce_lost_legend_raised(p, pond)


func _lapse(p: int, reason: StringName, hits_debug: bool) -> void:
	if not _due.has(p):
		return
	if bool(_due[p]["debug"]) and not hits_debug:
		return
	_due.erase(p)
	_ev.announce_lost_legend_lapsed(p, reason)
