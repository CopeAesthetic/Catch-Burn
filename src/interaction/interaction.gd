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
var _shape := SphereShape3D.new()


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("reach_m", 0.5, 6).knob("kayak_reach_m", 0.5, 8).knob("sphere_radius_m", 0.02, 1).knob("tint_w", 0, 1)


func setup(session: Session, events: EventHub, input: SettingsInput, pc: PlayerController,
		day: DayNightSleep, knobs: Dictionary) -> void:
	_session = session
	_events = events
	_input = input
	_pc = pc
	_k = knobs
	_shape.radius = float(knobs["sphere_radius_m"])
	# Owners built before Interaction are registered here from the references it is given.
	register_owner(&"bed", day.bed_query, day.bed_use)
	register_owner(&"kayak", pc.kayak_query, pc.kayak_use)
	register_owner(&"ladder", pc.ladder_query, pc.ladder_use)


func add_interactable(obj: Interactable) -> void:
	_objects[obj.get_instance_id()] = obj


func remove_interactable(obj: Interactable) -> void:
	_objects.erase(obj.get_instance_id())


## Owners built after Interaction answer query(player, id) -> {usable, verb, label} and use(player, id).
func register_owner(owner_kind: StringName, query: Callable, use: Callable) -> void:
	_owners[owner_kind] = {"query": query, "use": use}


func focused(player: int) -> Interactable:
	return _focused.get(player)


## One sphere cast per local player, in Gameplay only, after Player Controller's step.
func physics_tick(_delta: float) -> void:
	var p := _session.local_player()
	if _input.context != &"gameplay":
		_set_focus(p, null)
		return
	var origin := _pc.aim_origin(p)
	var dir := _pc.aim_direction(p)
	var reach := float(_k["kayak_reach_m"]) if _pc.in_kayak(p) else float(_k["reach_m"])
	var space := _pc.get_viewport().find_world_3d()
	var world := _frame_world()
	if world != null:
		space = world
	var params := PhysicsShapeQueryParameters3D.new()
	params.shape = _shape
	params.collision_mask = CollisionLayers.INTERACTABLE | CollisionLayers.CAST_BLOCKING
	params.exclude = _pc.own_rids(p)
	params.transform = Transform3D(Basis.IDENTITY, origin)
	params.motion = dir * reach
	var state := space.direct_space_state
	var hit: Interactable = null
	var rest := state.get_rest_info(params)
	if rest.is_empty():
		var frac := state.cast_motion(params)
		if frac.size() == 2 and frac[1] < 1.0:
			params.transform = Transform3D(Basis.IDENTITY, origin + dir * reach * frac[1])
			params.motion = Vector3.ZERO
			rest = state.get_rest_info(params)
	if not rest.is_empty():
		var obj := instance_from_id(int(rest["collider_id"]))
		if obj is Interactable and _objects.has(obj.get_instance_id()):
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
	var prev: Interactable = _focused.get(p)
	if prev != obj:
		if is_instance_valid(prev):
			RetroTint.set_tint(prev, Color.WHITE, 0.0)
		if obj != null:
			RetroTint.set_tint(obj, Color("#ffe27a"), float(_k["tint_w"]))
		_focused[p] = obj
	var prompt := ""
	var verb := ""
	var label := ""
	if obj != null and _owners.has(obj.owner_kind):
		var q: Dictionary = _owners[obj.owner_kind]["query"].call(p, obj.id)
		if bool(q.get("usable", false)):
			verb = String(q.get("verb", "Use"))
			label = String(q.get("label", ""))
			prompt = verb + label
	if prompt != _last_prompt.get(p, ""):
		_last_prompt[p] = prompt
		_events.announce_focus_changed(p, verb, label)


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
	if bool(q.get("usable", false)):
		o["use"].call(p, obj.id)
