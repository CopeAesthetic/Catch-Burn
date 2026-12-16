class_name Main
extends Node
## The composition root (ADR-0002 D1). Not an autoload. Builds every module once, in the order
## of architecture.md §6, injects references through setup(), ticks game-time modules in build
## order, and tears down in reverse on quit.

var session: Session
var events: EventHub
var fish_db: FishDB
var gear_db: GearDB
var strain_catalogue: StrainCatalogue
var input: SettingsInput
var save: SaveRegistry
var day: DayNightSleep
var frame: RetroFrame
var scene_flow: SceneFlow
var player_controller: PlayerController
var interaction: Interaction
var shade: ShadeSweetSpots
var inventory: InventoryStorage
var fishing_log: FishingLogUnc
var strains: StrainsUnlockChain
var economy: Economy
var deliveries: DeliveriesDropBox
var hunger: HungerMunchiesDrunk
var chill: ChillMeterSmoking
var casting: CastingTangle
var bite: BiteTiming
var needle: ReelInNeedle
var hud: HudCatchBanner
var dock_screen: DockScreen

## Each build step's name, in the order it ran (ADR-0002 Decision 1).
var build_order: Array[String] = []
## When false, [method _ready] builds nothing: tests run [method run_build_list] with stubs.
var build_on_ready: bool = true
## What [method shutdown] calls last; quits the tree. Tests replace it so the runner keeps going.
var quit_game: Callable

var _ticking: Array = []    # modules with tick(delta), in build order
var _physics: Array = []    # modules with physics_tick(delta), in build order
var _built: bool = false
var _modules: Dictionary[String, Object] = {}   # step name -> module, Nodes and RefCounted alike
var _data: Dictionary = {}                      # step 3's parsed files, read by later steps
var _knobs: Dictionary = {}                     # step 3's validated tuning, per module
var _shut_down: bool = false
var _quit_requested: bool = false


## One step of the build list: the step's name (also the module's node name) and
## [code]make[/code], which constructs the module and calls its [code]setup[/code], returning
## the module, or [code]null[/code] for a step that builds none (the data pass).
class BuildStep extends RefCounted:
	var name: String
	var make: Callable

	func _init(p_name: String, p_make: Callable) -> void:
		name = p_name
		make = p_make


func _init() -> void:
	quit_game = _quit_tree


func _ready() -> void:
	# Quit-time work runs in shutdown(), not in _exit_tree (ADR-0002 Decision 1).
	get_tree().auto_accept_quit = false
	if not build_on_ready:
		return
	var report := build(SessionConfig.new())
	if not report.ok():
		_fatal(report)
		return
	_built = true


## Builds the game from [method mvp_build_list], then runs the boot tail. Returns the data
## report; on any data error the build stops after step 3 and nothing later is built.
func build(config: SessionConfig) -> DataReport:
	var report := DataReport.new()
	if not run_build_list(mvp_build_list(config, report), report):
		return report
	# Tick order = build order.
	_ticking = [day, frame, scene_flow, player_controller, interaction, shade, hunger, chill, casting, bite, needle, hud, dock_screen]
	_physics = [player_controller, interaction]
	# The initial area, then close registration, new game, boot placement, reveal.
	if not scene_flow.load_initial_area(StringName(_data["areas"]["initial_area"]), make_services(), report):
		return report
	session.close_registration()
	save.close_registration()
	save.new_game()
	player_controller.place(session.local_player(), scene_flow.current_area().wake_point(session.local_player()))
	scene_flow.reveal_boot()
	events.announce_message_posted(session.local_player(), "Lil' Puffin' Pond. Walk out to the dock. (Tab: Unc's log and controls)")
	return report


## Runs [param steps] in order (ADR-0002 Decision 1). For each step the module is made and
## set up first; a [Node] module is then named and added as a child, so its [code]_ready[/code]
## runs after [code]setup[/code]; a pure [RefCounted] module is held, never added to the tree.
## Every step's name is appended to [member build_order]. Stops and returns [code]false[/code]
## as soon as [param report] holds an error.
func run_build_list(steps: Array[BuildStep], report: DataReport) -> bool:
	for step: BuildStep in steps:
		var module: Object = step.make.call()
		build_order.append(step.name)
		if module != null:
			_modules[step.name] = module
			if module is Node:
				(module as Node).name = step.name
				add_child(module as Node)
		if not report.ok():
			return false
	return true


## The bundle a scene root receives in [code]bind[/code] (ADR-0002 Decision 2, ADR-0007), filled
## from the modules built so far; a field whose module is not built yet stays null.
func make_services() -> Services:
	var services := Services.new()
	services.session = session
	services.events = events
	services.day = day
	services.frame = frame
	services.interaction = interaction
	return services


## The module built by the step named [param step_name], or [code]null[/code].
func module(step_name: String) -> Object:
	return _modules.get(step_name)


## The MVP build list, in the initialisation order of architecture.md §6. Each step's
## [code]make[/code] constructs one module and calls its [code]setup[/code] with exactly the
## references it needs, all from steps before it. Building the list runs nothing.
func mvp_build_list(config: SessionConfig, report: DataReport) -> Array[BuildStep]:
	return [
		# 1 Session & Composition
		BuildStep.new("Session", func() -> Object:
			session = Session.new()
			session.setup(config)
			return session),
		# 2 Event Hub
		BuildStep.new("EventHub", func() -> Object:
			events = EventHub.new()
			events.setup()
			return events),
		# 3 Content, tuning and the action table (ADR-0004): load and check everything first.
		BuildStep.new("DataPass", func() -> Object:
			_data_pass(report)
			return null),
		BuildStep.new("FishDB", func() -> Object:
			fish_db = FishDB.new()
			fish_db.setup(_data["fish"], _knobs["fish_db"])
			return fish_db),
		BuildStep.new("GearDB", func() -> Object:
			gear_db = GearDB.new()
			gear_db.setup(_data["gear"])
			return gear_db),
		BuildStep.new("StrainCatalogue", func() -> Object:
			strain_catalogue = StrainCatalogue.new()
			strain_catalogue.setup(_data["strains"])
			return strain_catalogue),
		# 4 Settings & Input
		BuildStep.new("SettingsInput", func() -> Object:
			input = SettingsInput.new()
			input.setup(session, events, _data["actions"])
			return input),
		# 5 Save registry (Session's rng section first)
		BuildStep.new("SaveRegistry", func() -> Object:
			save = SaveRegistry.new()
			var rng_def := SectionDef.new()
			rng_def.name = &"rng"
			rng_def.scope = SectionDef.Scope.WORLD
			rng_def.to_plain = _rng_to_plain
			rng_def.from_plain = _rng_from_plain
			rng_def.new_game = _rng_new_game
			rng_def.budget_bytes = 512
			save.register_section(rng_def)
			return save),
		# 6 Day, Night & Sleep
		BuildStep.new("DayNightSleep", func() -> Object:
			day = DayNightSleep.new()
			day.setup(session, events, save, _knobs["day_night_sleep"])
			return day),
		# 7 Retro Rendering
		BuildStep.new("RetroFrame", func() -> Object:
			frame = RetroFrame.new()
			frame.setup(day, _knobs["retro_rendering"])
			return frame),
		# 8 Scene Flow
		BuildStep.new("SceneFlow", func() -> Object:
			scene_flow = SceneFlow.new()
			scene_flow.setup(session, events, input, frame, day, _data["areas"], _knobs["scene_flow"])
			return scene_flow),
		# 10 Core
		BuildStep.new("PlayerController", func() -> Object:
			player_controller = PlayerController.new()
			player_controller.setup(session, events, input, frame, day, scene_flow, gear_db, _knobs["player_controller"])
			return player_controller),
		BuildStep.new("Interaction", func() -> Object:
			interaction = Interaction.new()
			interaction.setup(session, events, input, player_controller, day, _knobs["interaction"])
			interaction.set_world(frame.get_world_viewport().find_world_3d())
			return interaction),
		BuildStep.new("ShadeSweetSpots", func() -> Object:
			shade = ShadeSweetSpots.new()
			shade.setup(events, frame, day, scene_flow, _knobs["shade"])
			return shade),
		BuildStep.new("InventoryStorage", func() -> Object:
			inventory = InventoryStorage.new()
			inventory.setup(session, events, gear_db, fish_db, strain_catalogue, player_controller, interaction, day, save, _knobs["inventory_storage"])
			return inventory),
		BuildStep.new("FishingLogUnc", func() -> Object:
			fishing_log = FishingLogUnc.new()
			fishing_log.setup(events, fish_db, save)
			return fishing_log),
		# 11 Feature (Hunger before Chill)
		BuildStep.new("StrainsUnlockChain", func() -> Object:
			strains = StrainsUnlockChain.new()
			strains.setup(events, fish_db, fishing_log, strain_catalogue)
			return strains),
		BuildStep.new("Economy", func() -> Object:
			economy = Economy.new()
			economy.setup(events, fish_db, strain_catalogue, fishing_log, save, _knobs["economy"])
			return economy),
		BuildStep.new("DeliveriesDropBox", func() -> Object:
			deliveries = DeliveriesDropBox.new()
			deliveries.setup(session, events, inventory, economy, strain_catalogue, strains, interaction, day, save)
			return deliveries),
		BuildStep.new("HungerMunchiesDrunk", func() -> Object:
			hunger = HungerMunchiesDrunk.new()
			hunger.setup(session, events, input, inventory, gear_db, save, _knobs["hunger_munchies_drunk"])
			return hunger),
		BuildStep.new("ChillMeterSmoking", func() -> Object:
			chill = ChillMeterSmoking.new()
			chill.setup(session, events, input, frame, inventory, hunger, gear_db, strain_catalogue, shade, _knobs["chill_meter_smoking"])
			return chill),
		BuildStep.new("CastingTangle", func() -> Object:
			casting = CastingTangle.new()
			casting.setup(session, events, input, frame, day, player_controller, shade, gear_db, inventory, hunger, _knobs["casting"])
			return casting),
		BuildStep.new("BiteTiming", func() -> Object:
			bite = BiteTiming.new()
			bite.setup(session, events, input, day, shade, fish_db, gear_db, inventory, fishing_log, strains, chill, casting, _knobs["bite_timing"])
			return bite),
		BuildStep.new("ReelInNeedle", func() -> Object:
			needle = ReelInNeedle.new()
			needle.setup(session, events, input, gear_db, inventory, chill, bite, _knobs["reel_in_needle"])
			return needle),
		# 12 Presentation
		BuildStep.new("HudCatchBanner", func() -> Object:
			hud = HudCatchBanner.new()
			hud.setup(session, events, input, frame, day, player_controller, inventory, fishing_log, strains, economy, hunger, chill,
				casting, bite, needle, fish_db, gear_db, strain_catalogue, shade, _knobs["hud"])
			return hud),
		BuildStep.new("DockScreen", func() -> Object:
			dock_screen = DockScreen.new()
			dock_screen.setup(session, events, input, frame, deliveries, economy, inventory, strain_catalogue, shade, fish_db)
			return dock_screen),
	]


## Step 3's data pass: reads every content, input and tuning file, checks them, and keeps
## them for the module steps. Errors go to [param report], which stops the build.
func _data_pass(report: DataReport) -> void:
	_data["fish"] = DataReader.read("res://data/content/fish.json", report)
	_data["gear"] = DataReader.read("res://data/content/gear.json", report)
	_data["strains"] = DataReader.read("res://data/content/strains.json", report)
	_data["actions"] = DataReader.read("res://data/input/actions.json", report)
	_data["areas"] = DataReader.read("res://data/areas.json", report)
	if not report.ok():
		return
	FishDB.check(_data["fish"], report)
	GearDB.check(_data["gear"], report)
	StrainCatalogue.check(_data["strains"], _data["fish"], report)
	SettingsInput.check_actions(_data["actions"], report)
	_knobs = {
		"fish_db": DataReader.knobs("fish_db", FishDB.knob_schema(), report),
		"day_night_sleep": DataReader.knobs("day_night_sleep", DayNightSleep.knob_schema(), report),
		"retro_rendering": DataReader.knobs("retro_rendering", RetroFrame.knob_schema(), report),
		"scene_flow": DataReader.knobs("scene_flow", SceneFlow.knob_schema(), report),
		"player_controller": DataReader.knobs("player_controller", PlayerController.knob_schema(), report),
		"interaction": DataReader.knobs("interaction", Interaction.knob_schema(), report),
		"shade": DataReader.knobs("shade", ShadeSweetSpots.knob_schema(), report),
		"inventory_storage": DataReader.knobs("inventory_storage", InventoryStorage.knob_schema(), report),
		"economy": DataReader.knobs("economy", Economy.knob_schema(), report),
		"hunger_munchies_drunk": DataReader.knobs("hunger_munchies_drunk", HungerMunchiesDrunk.knob_schema(), report),
		"chill_meter_smoking": DataReader.knobs("chill_meter_smoking", ChillMeterSmoking.knob_schema(), report),
		"casting": DataReader.knobs("casting", CastingTangle.knob_schema(), report),
		"bite_timing": DataReader.knobs("bite_timing", BiteTiming.knob_schema(), report),
		"reel_in_needle": DataReader.knobs("reel_in_needle", ReelInNeedle.knob_schema(), report),
		"hud": DataReader.knobs("hud", HudCatchBanner.knob_schema(), report),
	}


func _rng_to_plain(_p: int) -> Dictionary:
	return session.rng_section()


func _rng_from_plain(_p: int, d: Dictionary) -> Error:
	return session.restore_rng(d)


func _rng_new_game(_p: int) -> void:
	pass


func _process(delta: float) -> void:
	if _quit_requested:
		shutdown()
		return
	if not _built:
		return
	session.drain_commands()
	for m: Node in _ticking:
		m.call(&"tick", delta)
	input.end_frame()


func _physics_process(delta: float) -> void:
	if not _built:
		return
	for m: Node in _physics:
		m.call(&"physics_tick", delta)


## A close request (the window, or the pause menu's Quit) only marks the quit: the next
## frame's [method _process] runs [method shutdown] first, outside any module's code, so no
## module is freed while one of its own methods is running (story SC-007).
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_quit_requested = true


## Quits the game (ADR-0002 Decision 1). Calls [code]teardown()[/code] once on every built
## module that has one, in reverse build order, so a module can still call the modules it was
## given in setup; then frees the Node modules, last built first; then calls
## [member quit_game]. Runs once: a second call does nothing. Only this method calls teardown.
func shutdown() -> void:
	if _shut_down:
		return
	_shut_down = true
	_built = false
	_ticking.clear()
	_physics.clear()
	var order := build_order.duplicate()
	order.reverse()
	for step_name: String in order:
		var m: Object = _modules.get(step_name)
		if m != null and m.has_method(&"teardown"):
			m.call(&"teardown")
	for step_name: String in order:
		var m: Object = _modules.get(step_name)
		if m is Node:
			(m as Node).free()
	_modules.clear()
	quit_game.call()


func _quit_tree() -> void:
	get_tree().quit()


func _fatal(report: DataReport) -> void:
	printerr("Catch n' Burn could not start. Data errors:\n" + report.text())
	if DisplayServer.get_name() == "headless":
		get_tree().quit(1)
		return
	var l := Label.new()
	l.text = "Catch n' Burn could not start. Data errors:\n\n" + report.text()
	l.add_theme_color_override("font_color", Color.RED)
	add_child(l)
