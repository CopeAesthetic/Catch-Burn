class_name Interaction
extends Node
## Interaction (E) (Core). One focused object per local player along aim_ray, found by one sphere
## cast per physics step (ADR-0006 D8); routes query/use to the object's owner (ADR-0007 D5).
## Announces focus_changed for the HUD prompt (prompt layout waits for ADR-0011, Proposed).

var _session: Session
var _events: EventHub
var _input: SettingsInput
var _pc: PlayerController
var _k: Dictionary
var _objects: Dictionary = {}       # instance id -> Interactable
var _owners: Dictionary = {}        # owner_kind -> {query, use}
var _focused: Dictionary = {}       # player -> Interactable or null
var _last_prompt: Dictionary = {}   # player -> String
var _refused: Dictionary = {}       # player -> [refused, text], as last announced
var _shape := SphereShape3D.new()
var _last_use: Dictionary = {}      # "player:instance id" -> real seconds of the last use
## Rule 5: "Get out" is not an object. While Player Controller reports at_berth this stands in as
## the kayak's target, whatever the view; its owner kind is the area's berth_use.
var _berth_target: Interactable
## Day, Night & Sleep rule 7: a player lying in bed has one target, the bed ("Get up"), whatever the view.
var _bed_target: Interactable


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("reach_m", 1, 3).knob("target_radius_m", 0, 0.25) \
		.knob("reach_exit_factor", 1, 1.5).knob("use_lockout_s", 0, 1).knob("highlight_strength", 0.1, 0.5)


## Formula 1's constraint: target_radius_m <= reach_m / 4. Names the knob.
static func check(k: Dictionary, report: DataReport) -> void:
	if float(k.get("target_radius_m", 0.0)) > float(k.get("reach_m", 2.0)) / 4.0:
		report.add("interaction.json", "target_radius_m", "must be at most reach_m / 4")


## Formula 1: whether a first contact at centre distance [param t_hit] is the target. A fresh
## object must lie within [param reach] (leading edge t_hit + radius); a held one within the
## cast's own length (reach x exit factor).
static func accepts(t_hit: float, radius: float, reach: float, exit_factor: float, held: bool) -> bool:
	var limit := reach * exit_factor if held else reach
	return t_hit + radius <= limit + 0.000001


## Formula 2: a use is allowed once [param lockout] real seconds have passed since the last one
## by this player on this object ([param t_last] < 0: never used).
static func use_allowed(t_now: float, t_last: float, lockout: float) -> bool:
	return t_last < 0.0 or t_now - t_last >= lockout


func setup(session: Session, events: EventHub, input: SettingsInput, pc: PlayerController,
		day: DayNightSleep, knobs: Dictionary) -> void:
	_session = session
	_events = events
	_input = input
	_pc = pc
	_k = knobs
	_shape.radius = maxf(0.001, float(knobs["target_radius_m"]))
	# Owners built before Interaction are registered here from the references it is given.
	register_owner(&"bed", day.bed_query, day.bed_use)
	register_owner(&"kayak", pc.kayak_query, pc.kayak_use)
	register_owner(&"ladder", pc.ladder_query, pc.ladder_use)
	_berth_target = Interactable.new()
	_berth_target.id = &"kayak_get_out"
	_bed_target = Interactable.new()
	_bed_target.id = &"bed"
	_bed_target.owner_kind = &"bed"


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for t: Interactable in [_berth_target, _bed_target]:
			if is_instance_valid(t):
				t.free()


func add_interactable(obj: Interactable) -> void:
	_objects[obj.get_instance_id()] = obj


func remove_interactable(obj: Interactable) -> void:
	_objects.erase(obj.get_instance_id())
	for p: int in _focused.keys():
		if _focused[p] == obj:
			_focused.erase(p)


## Owners built after Interaction answer query(player, id) -> {usable, verb, label} and use(player, id).
func register_owner(owner_kind: StringName, query: Callable, use: Callable) -> void:
	_owners[owner_kind] = {"query": query, "use": use}


func focused(player: int) -> Interactable:
	var o: Variant = _focused.get(player)
	return o if is_instance_valid(o) else null


## One sphere cast per local player, in Gameplay only, after Player Controller's step.
func physics_tick(_delta: float) -> void:
	var p := _session.local_player()
	if _input.context != &"gameplay":
		_set_focus(p, null)
		return
	if _pc.in_bed(p):
		_set_focus(p, _bed_target)
		return
	if _pc.in_kayak(p):
		# Rule 5: no aiming in the kayak; the berth's use is the target while at_berth is true.
		var kind := _pc.berth_use_kind(p)
		if kind == &"":
			_set_focus(p, null)
		else:
			_berth_target.owner_kind = kind
			_set_focus(p, _berth_target)
		return
	var origin := _pc.aim_origin(p)
	var dir := _pc.aim_direction(p)
	var reach := float(_k["reach_m"])
	var held: Variant = _focused.get(p)
	var exit_factor := float(_k["reach_exit_factor"])
	var radius := _shape.radius
	var length := maxf(0.0, reach * exit_factor - radius)   # Formula 1: L = reach_eff - r
	var space := _pc.get_viewport().find_world_3d()
	var world := _frame_world()
	if world != null:
		space = world
	var params := PhysicsShapeQueryParameters3D.new()
	params.shape = _shape
	params.collision_mask = CollisionLayers.INTERACTABLE | CollisionLayers.CAST_BLOCKING
	params.exclude = _pc.own_rids(p)
	params.transform = Transform3D(Basis.IDENTITY, origin)
	params.motion = dir * length
	var state := space.direct_space_state
	var hit: Interactable = null
	var t_hit := 0.0
	var rest := state.get_rest_info(params)
	if rest.is_empty():
		var frac := state.cast_motion(params)
		if frac.size() == 2 and frac[1] < 1.0:
			t_hit = length * frac[1]
			params.transform = Transform3D(Basis.IDENTITY, origin + dir * t_hit)
			params.motion = Vector3.ZERO
			rest = state.get_rest_info(params)
	if not rest.is_empty():
		var obj := instance_from_id(int(rest["collider_id"]))
		if obj is Interactable and _objects.has(obj.get_instance_id()):
			# Rule 4: the held target keeps the extra reach; a fresh one must be within reach_m.
			if accepts(t_hit, radius, reach, exit_factor, is_instance_valid(held) and held == obj):
				hit = obj
	_set_focus(p, hit)


var _world_cache: World3D


func _frame_world() -> World3D:
	if _world_cache == null:
		_world_cache = _pc.get_viewport().find_world_3d()
	return _world_cache


## Sets the World3D to query (the world viewport's), given by Main after the frame is built.
func set_world(world: World3D) -> void:
	_world_cache = world


func _set_focus(p: int, obj: Interactable) -> void:
	# Untyped: a focused object can be freed under us (a level swap, a friend paddling home).
	var prev: Variant = _focused.get(p)
	if not is_instance_valid(prev):
		prev = null
		_focused.erase(p)
	if prev != obj:
		if is_instance_valid(prev) and prev != _berth_target and prev != _bed_target:
			RetroTint.set_tint(prev, Color.WHITE, 0.0)
		if obj != null and obj != _berth_target and obj != _bed_target:   # "Get out" and "Get up" have no object to tint
			RetroTint.set_tint(obj, Color("#ffe27a"), float(_k["highlight_strength"]))
		_focused[p] = obj
	var prompt := ""
	var verb := ""
	var label := ""
	var refused := false
	var text := ""
	if obj != null and _owners.has(obj.owner_kind):
		# Asked every step (rule 9), so a hold letting go turns the prompt Ready on the next one.
		var q: Dictionary = _owners[obj.owner_kind]["query"].call(p, obj.id)
		# Refused (rule 5): an owner that marks its answer refused keeps a dimmed prompt.
		refused = not bool(q.get("usable", false)) and bool(q.get("refused", false))
		if bool(q.get("usable", false)) or refused:
			verb = String(q.get("verb", "Use"))
			label = String(q.get("label", ""))
			text = String(q.get("text", "")) if refused else ""
			prompt = verb + label
	if prompt != _last_prompt.get(p, ""):
		_last_prompt[p] = prompt
		_events.announce_focus_changed(p, verb, label)
	var dim := [refused, text]
	if dim != _refused.get(p, [false, ""]):
		_refused[p] = dim
		_events.announce_prompt_refused(p, refused, text)


## _process time: an interact press uses the focused object if its owner says it is usable.
func tick(_delta: float) -> void:
	var p := _session.local_player()
	if not _input.pressed(&"interact"):
		return
	var obj: Interactable = _focused.get(p)
	if obj == null or not _owners.has(obj.owner_kind):
		return
	var o: Dictionary = _owners[obj.owner_kind]
	var q: Dictionary = o["query"].call(p, obj.id)
	if not bool(q.get("usable", false)):
		if bool(q.get("refused", false)):
			_events.announce_use_refused(p)   # rule 11: a press on a dimmed prompt sends no use
		return
	var key := "%d:%d" % [p, obj.get_instance_id()]
	var now := Time.get_ticks_msec() / 1000.0
	if not use_allowed(now, float(_last_use.get(key, -1.0)), float(_k["use_lockout_s"])):
		return   # Formula 2: dropped silently, no use_refused
	_last_use[key] = now
	o["use"].call(p, obj.id)
