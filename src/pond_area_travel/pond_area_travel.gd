class_name PondAreaTravel
extends Node
## Pond & Area Travel (Alpha; design/gdd/pond-area-travel.md). Owns the ponds and areas the party
## owns, where the party is, what is for sale (Formula 2), and the trips: Go (Map, rule 8),
## the shack door (rule 10) and Fly (Joe, rule 13). Levels are [PondLevel]s built from data/content/travel.json;
## Lil' Puffin' Pond keeps its own scene. One world save section, "travel" (rule 15).

const LEVEL_SCRIPT := preload("res://src/areas/pond_level/pond_level.gd")

var _host_picks: Callable
var _party_busy: Callable
var _on_trip: Callable
var _s: Session
var _ev: EventHub
var _flow: SceneFlow
var _pc: PlayerController
var _eco: Economy
var _log: FishingLogUnc
var _fish: FishDB
var _casting: CastingTangle
var _phone: FlipPhone
var _make_services: Callable
var _k: Dictionary
var _areas: Array[StringName] = []        # area ids in difficulty order
var _area_def: Dictionary = {}            # area -> {palette, dock_to_box_s, ponds: [...]}
var _pond_def: Dictionary = {}            # pond -> {area, order, water_w, water_d, seed, reach_m}
var _home_scene: Dictionary = {}          # area -> scene path for a hand-built home level
var _owned_ponds: Dictionary = {}
var _owned_areas: Dictionary = {}
var _area: StringName = &"north_east"
var _pond: StringName = &"lil_puffin_pond"
var _trip: StringName = &"idle"           # idle, travelling


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("trip_home_budget_s", 20, 110).knob("last_call_margin_s", 3, 20)


# --- Formulas (static, unit-tested) -------------------------------------------------------

## Formula 1: the farthest a pond level may reach from its put-in.
static func reach_max_m(budget_s: float, dock_to_box_s: float, v_min: float) -> float:
	return maxf(0.0, (budget_s - dock_to_box_s) * v_min)


## Formula 2: is [param pond] (in [param order], the area's ponds 1..4) for sale to a player whose
## log answers [param reached]? Only the next unowned pond after an owned one, its predecessor logged.
static func picture_for_sale(order: Array[StringName], owned: Dictionary, area_owned: bool, pond: StringName, reached: Callable) -> bool:
	var k := order.find(pond)
	if k <= 0 or not area_owned or owned.has(pond) or not owned.has(order[k - 1]):
		return false
	return bool(reached.call("pond:" + String(order[k - 1])))


## Formula 2: is [param area] (in [param areas], difficulty order) the ticket for sale?
static func ticket_for_sale(areas: Array[StringName], owned_areas: Dictionary, area: StringName, reached: Callable) -> bool:
	var i := areas.find(area)
	if i <= 0 or owned_areas.has(area) or not owned_areas.has(areas[i - 1]):
		return false
	return bool(reached.call("area:" + String(areas[i - 1])))


# --- Setup -------------------------------------------------------------------------------

## [param data]: data/content/travel.json; [param home_scenes]: area -> scene path for hand-built
## home levels (Lil' Puffin' Pond).
func setup(session: Session, events: EventHub, flow: SceneFlow, pc: PlayerController, eco: Economy,
		log: FishingLogUnc, fish: FishDB, casting: CastingTangle, interaction: Interaction, day: DayNightSleep,
		save: SaveRegistry, make_services: Callable, data: Dictionary, home_scenes: Dictionary, knobs: Dictionary) -> void:
	_s = session; _ev = events; _flow = flow; _pc = pc; _eco = eco; _log = log; _fish = fish; _casting = casting
	_make_services = make_services; _k = knobs; _home_scene = home_scenes
	for a: Dictionary in data["areas"]:
		var id := StringName(String(a["id"]))
		_areas.append(id)
		_area_def[id] = a
		for pd: Dictionary in a["ponds"]:
			var rec := pd.duplicate()
			rec["area"] = id
			_pond_def[StringName(String(pd["id"]))] = rec
	session.register_command(&"buy_picture", _on_buy_picture)
	session.register_command(&"buy_ticket", _on_buy_ticket)
	interaction.register_owner(&"shack_door", _door_query, _door_use)
	day.register_wake_level(ensure_level)
	var def := SectionDef.new()
	def.name = &"travel"
	def.scope = SectionDef.Scope.WORLD
	def.to_plain = func(_p: int) -> Dictionary:
		return {"ponds": _owned_ponds.keys().map(func(k: StringName) -> String: return String(k)),
			"areas": _owned_areas.keys().map(func(k: StringName) -> String: return String(k)),
			"area": String(_area), "pond": String(_pond)}
	def.from_plain = _from_plain
	def.new_game = func(_p: int) -> void:
		_owned_ponds = {home_pond(_areas[0]): true}
		_owned_areas = {_areas[0]: true}
		_area = _areas[0]
		_pond = home_pond(_area)
	def.budget_bytes = 2048
	save.register_section(def)


## The load check (Formula 1): every level's reach_m within reach_max_m, and the budget above the
## walk. Returns false and reports when broken.
func check(v_min: float, warn2_lead_s: float, report: DataReport) -> bool:
	var ok := true
	var budget := float(_k["trip_home_budget_s"])
	if warn2_lead_s < budget + float(_k["last_call_margin_s"]):
		report.add("res://data/tuning/pond_area_travel.json", "trip_home_budget_s", "warn2_lead_s %.0f is below the trip-home budget plus margin" % warn2_lead_s)
		ok = false
	for a: StringName in _areas:
		var walk := float(_area_def[a].get("dock_to_box_s", 0.0))
		if budget <= walk:
			report.add("res://data/content/travel.json", String(a), "trip_home_budget_s is not above dock_to_box_s")
			ok = false
		var limit := reach_max_m(budget, walk, v_min)
		for pd: Dictionary in _area_def[a]["ponds"]:
			if float(pd.get("reach_m", 0.0)) > limit:
				report.add("res://data/content/travel.json", String(pd["id"]), "reach_m %.0f is past reach_max_m %.0f" % [float(pd["reach_m"]), limit])
				ok = false
	return ok


## Flip Phone and Home & Dock Menus hook-ups (built after this module).
func connect_screens(phone: FlipPhone, menus: HomeDockMenus) -> void:
	_phone = phone
	phone.register_contact_page(&"joe", joe_page)
	menus.register_map_provider(map_page)


func _from_plain(_p: int, d: Dictionary) -> Error:
	_owned_ponds = {}
	_owned_areas = {}
	for id: String in d.get("ponds", []):
		_owned_ponds[StringName(id)] = true
	for id2: String in d.get("areas", []):
		_owned_areas[StringName(id2)] = true
	_area = StringName(String(d.get("area", String(_areas[0]))))
	if not _area_def.has(_area):
		_area = _areas[0]
	# A Repack starts in the shack with the saved pond outside (rule 15).
	_pond = StringName(String(d.get("pond", "")))
	if not _owned_ponds.has(_pond) or not pond_order(_area).has(_pond):
		_pond = home_pond(_area)
	return OK


# --- Queries ------------------------------------------------------------------------------

func area_ids() -> Array[StringName]:
	return _areas


func current_area() -> StringName:
	return _area


func current_pond() -> StringName:
	return _pond


func home_pond(area: StringName) -> StringName:
	return StringName(String(_area_def[area]["ponds"][0]["id"]))


func pond_order(area: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	for pd: Dictionary in _area_def[area]["ponds"]:
		out.append(StringName(String(pd["id"])))
	return out


func owns_pond(pond: StringName) -> bool:
	return _owned_ponds.has(pond)


func owns_area(area: StringName) -> bool:
	return _owned_areas.has(area)


func area_name(area: StringName) -> String:
	return String(area).replace("_", " ").capitalize().replace("Us ", "US ")


func _area_index(area: StringName) -> int:
	return _areas.find(area)


func _reached(p: int) -> Callable:
	return func(key: String) -> bool: return _log.has_reached(p, key)


func picture_on_sale(p: int, pond: StringName) -> bool:
	var area := StringName(String(_pond_def.get(pond, {}).get("area", "")))
	if area == &"":
		return false
	return picture_for_sale(pond_order(area), _owned_ponds, owns_area(area), pond, _reached(p))


func ticket_on_sale(p: int, area: StringName) -> bool:
	return ticket_for_sale(_areas, _owned_areas, area, _reached(p))


## The Map state of [param pond] for [param p] (States table): here, pinned, for_sale, locked.
func map_state(p: int, pond: StringName) -> StringName:
	if pond == _pond:
		return &"here"
	if owns_pond(pond):
		return &"pinned"
	if picture_on_sale(p, pond):
		return &"for_sale"
	return &"locked"


# --- Buying (rule 6) ------------------------------------------------------------------------

func _on_buy_picture(c: GameCommand) -> void:
	var p := c.player
	var pond := StringName(String(c.args["pond"]))
	if _trip != &"idle":
		return
	if not picture_on_sale(p, pond):
		var order := pond_order(StringName(String(_pond_def.get(pond, {}).get("area", _area))))
		var k := order.find(pond)
		_ev.announce_message_posted(p, "Log all 9 at %s first." % _fish.pond_name(order[maxi(0, k - 1)]))
		return
	var price := _eco.picture_price(_area_index(StringName(String(_pond_def[pond]["area"]))))
	if not _eco.spend(p, price, &"picture"):
		_ev.announce_message_posted(p, "Not enough cash: %s." % Economy.format_cents(price))
		return
	_owned_ponds[pond] = true
	_ev.announce_pond_bought(p, pond)
	_ev.announce_message_posted(p, "%s is pinned on the Map." % _fish.pond_name(pond))


func _on_buy_ticket(c: GameCommand) -> void:
	var p := c.player
	var area := StringName(String(c.args["area"]))
	if _trip != &"idle":
		return
	if not ticket_on_sale(p, area):
		var i := _area_index(area)
		_ev.announce_message_posted(p, "Log all 36 in %s first." % area_name(_areas[maxi(0, i - 1)]))
		return
	var price := _eco.ticket_price(_area_index(area))
	if not _eco.spend(p, price, &"ticket"):
		_ev.announce_message_posted(p, "Not enough cash: %s." % Economy.format_cents(price))
		return
	_owned_areas[area] = true
	_owned_ponds[home_pond(area)] = true
	_ev.announce_area_bought(p, area)
	_ev.announce_message_posted(p, "Joe: \"Ticket to %s, booked. Fly when you're ready.\"" % area_name(area))


# --- Levels ---------------------------------------------------------------------------------

## A fresh level for [param pond]: the shared shack and dock with that pond outside (rule 2).
func make_level(pond: StringName) -> AreaRoot:
	var pd: Dictionary = _pond_def[pond]
	var area := StringName(String(pd["area"]))
	if int(pd["order"]) == 1 and _home_scene.has(area):
		return (load(String(_home_scene[area])) as PackedScene).instantiate() as AreaRoot
	var level: PondLevel = LEVEL_SCRIPT.new()
	level.build({"level_id": String(pond), "pond": String(pond), "palette": _area_def[area]["palette"],
		"water_w": pd["water_w"], "water_d": pd["water_d"], "seed": pd["seed"]})
	return level


func _swap_to(pond: StringName) -> bool:
	var loaded := _flow.current_area()
	if loaded != null and loaded.pond_id == pond:
		return true
	var report := DataReport.new()
	if not _flow.swap_level(make_level(pond), _make_services.call(), report):
		push_error("Travel: level %s failed its check: %s" % [pond, report.text()])
		return false
	return true


func _set_where(area: StringName, pond: StringName) -> void:
	var old := _pond
	_area = area
	_pond = pond
	if old != pond:
		_ev.announce_pond_changed(old, pond)


## Rule 12 and a Repack: the current pond's level is loaded, so everyone wakes in the shack with
## that pond outside. Called by Day, Night & Sleep first in the overnight's Hold, and by Main before placing.
func ensure_level() -> void:
	_swap_to(_pond)


# --- Trips ------------------------------------------------------------------------------------

## Multiplayer rule 13: [param host_picks] (p) -> the guest's refusal line or ""; [param party_busy]
## () -> "[name] has a fish on..." or ""; [param on_trip] (kind, area, pond) tells the guests.
func set_party(host_picks: Callable, party_busy: Callable, on_trip: Callable) -> void:
	_host_picks = host_picks
	_party_busy = party_busy
	_on_trip = on_trip


func _busy_reason(p: int) -> String:
	if _host_picks.is_valid() and not String(_host_picks.call(p)).is_empty():
		return String(_host_picks.call(p))
	if _party_busy.is_valid() and not String(_party_busy.call()).is_empty():
		return String(_party_busy.call())
	if _trip != &"idle" or _flow.busy():
		return "Hang on."
	if _casting != null and _casting.state(p) != &"idle":
		return "Reel in first."
	return ""


## Rule 8: Go to a pinned pond from the Map: a fade while the pond outside the shack changes. The
## player stays where they stand (every level has the same shack) and takes the door out.
func go(p: int, pond: StringName) -> bool:
	if not owns_pond(pond) or pond == _pond or _pc.state(p) != &"on_foot":
		return false
	var why := _busy_reason(p)
	if not why.is_empty():
		_ev.announce_message_posted(p, why)
		return false
	var req := TransitionRequest.new()
	req.kind = &"pond_change"
	req.player = p
	req.on_hold = func(pl: int) -> void:
		if _swap_to(pond):
			_set_where(StringName(String(_pond_def[pond]["area"])), pond)
			_tell_party(&"pond_change")
		_flow.release(pl)
	req.on_ended = func(pl: int, _o: StringName) -> void:
		_trip = &"idle"
		if _pond == pond:
			_ev.announce_message_posted(pl, "%s is right outside the door." % _fish.pond_name(pond))
	if _flow.transition(req):
		_trip = &"travelling"
		return true
	return false


## Is [param pos] on the room side of the shack door? The nearer of the door's two markers decides.
static func is_inside(pos: Vector3, inside: Vector3, outside: Vector3) -> bool:
	return pos.distance_squared_to(inside) < pos.distance_squared_to(outside)


func _door_query(p: int, _id: StringName) -> Dictionary:
	var area := _flow.current_area()
	var inside := is_inside(_pc.position(p), area.door_inside.global_position, area.door_outside.global_position)
	return {"usable": _pc.state(p) == &"on_foot" and not _flow.busy(), "verb": "Go outside" if inside else "Go inside", "label": ""}


## Rule 10: the shack door. A fade out, the player on its other side, a fade in. Each player uses it
## for themselves, so it is no party trip.
func _door_use(p: int, _id: StringName) -> void:
	if _pc.state(p) != &"on_foot":
		return
	var req := TransitionRequest.new()
	req.kind = &"door"
	req.player = p
	req.on_hold = func(pl: int) -> void:
		var area := _flow.current_area()
		var inside := is_inside(_pc.position(pl), area.door_inside.global_position, area.door_outside.global_position)
		_pc.place(pl, (area.door_outside if inside else area.door_inside).global_transform)
		_flow.release(pl)
	_flow.transition(req)


## Rule 13: Fly to an owned area's shack (on foot only).
func fly(p: int, area: StringName) -> bool:
	if not owns_area(area) or area == _area:
		return false
	if _pc.state(p) != &"on_foot":
		_ev.announce_message_posted(p, "Joe: \"Get your feet on dry land first.\"")
		return false
	var why := _busy_reason(p)
	if not why.is_empty():
		_ev.announce_message_posted(p, why)
		return false
	var home := home_pond(area)
	var req := TransitionRequest.new()
	req.kind = &"flight"
	req.player = p
	req.on_hold = func(pl: int) -> void:
		if _swap_to(home):
			var lvl := _flow.current_area()
			_pc.place(pl, lvl.wake_point(pl))   # arrives in the shack (rule 13)
			_set_where(area, home)
			_tell_party(&"flight")
		_flow.release(pl)
	req.on_ended = func(_pl: int, _o: StringName) -> void: _trip = &"idle"
	if _flow.transition(req):
		_trip = &"travelling"
		if _phone != null:
			_phone.force_close()
		return true
	return false


func _tell_party(kind: StringName) -> void:
	if _on_trip.is_valid():
		_on_trip.call(kind, _area, _pond)


## Multiplayer rule 13: a guest's forced Travel to where the host went, covering their own
## screen. [param kind] is the host's kind, or &"join" (rule 9). [param place] (player, level) places
## them; without it they arrive on foot in the shack.
func follow(p: int, kind: StringName, area: StringName, pond: StringName, place: Callable = Callable()) -> bool:
	var req := TransitionRequest.new()
	req.kind = kind
	req.player = p
	req.on_hold = func(pl: int) -> void:
		if _swap_to(pond):
			var lvl := _flow.current_area()
			_pc.set_travel_state(pl, &"on_foot")
			if place.is_valid():
				place.call(pl, lvl)
			else:
				_pc.place(pl, lvl.wake_point(pl))
			_set_where(area, pond)
		_flow.release(pl)
	req.on_ended = func(_pl: int, _o: StringName) -> void: _trip = &"idle"
	if _flow.transition(req):
		_trip = &"travelling"
		return true
	return false


# --- Screens --------------------------------------------------------------------------------

## The Map (rule 7) for Home & Dock Menus: {title, body, options}.
func map_page(p: int) -> Dictionary:
	var opts: Array = []
	var order := pond_order(_area)
	for k in order.size():
		var pond := order[k]
		var name := _fish.pond_name(pond)
		match map_state(p, pond):
			&"here":
				opts.append({"label": "%d. %s — You're here" % [k + 1, name], "enabled": false, "action": func() -> void: pass})
			&"pinned":
				opts.append({"label": "%d. %s — Go" % [k + 1, name], "action": func() -> void:
					_close_menus()
					go(p, pond)})
			&"for_sale":
				var price := _eco.picture_price(_area_index(_area))
				opts.append({"label": "%d. %s — Buy picture %s%s" % [k + 1, name, Economy.format_cents(price), "" if _eco.can_afford(p, price) else " (short)"],
					"action": func() -> void: _s.request(GameCommand.make(&"buy_picture", p, {"pond": String(pond)}))})
			_:
				opts.append({"label": "%d. %s — Log all 9 at %s" % [k + 1, name, _fish.pond_name(order[k - 1])], "enabled": false, "action": func() -> void: pass})
	return {"title": "The Map · %s" % area_name(_area), "body": "Go puts a pinned pond outside the door. The next pond's picture sells once you log all 9 before it.", "options": opts}


var _menus_close: Callable


## Lets the Map's Go close the screen it was pressed on (Home & Dock Menus).
func set_menus_close(close: Callable) -> void:
	_menus_close = close


func _close_menus() -> void:
	if _menus_close.is_valid():
		_menus_close.call()


## Joe (rule 13) for the Flip Phone: every area with its state.
func joe_page(p: int) -> Dictionary:
	var opts: Array = []
	for a: StringName in _areas:
		var label := area_name(a)
		if a == _area:
			opts.append({"label": "%s — You're here" % label, "enabled": false, "action": func() -> void: pass})
		elif owns_area(a):
			opts.append({"label": "%s — Fly" % label, "action": func() -> void: fly(p, a)})
		elif ticket_on_sale(p, a):
			var price := _eco.ticket_price(_area_index(a))
			opts.append({"label": "%s — Buy ticket %s" % [label, Economy.format_cents(price)],
				"action": func() -> void: _phone.confirm("Buy the ticket to %s for %s?" % [label, Economy.format_cents(price)],
					func() -> void: _s.request(GameCommand.make(&"buy_ticket", p, {"area": String(a)})))})
		else:
			var i := _areas.find(a)
			opts.append({"label": "%s — Log all 36 in %s" % [label, area_name(_areas[i - 1])], "enabled": false, "action": func() -> void: pass})
	return {"title": "Joe (Puff-Puff Air)", "body": "Fly to any area you own. Buying a ticket never flies you.", "options": opts}
