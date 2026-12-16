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

var _ticking: Array = []    # modules with tick(delta), in build order
var _physics: Array = []    # modules with physics_tick(delta), in build order
var _built: bool = false


func _ready() -> void:
	var report := build(SessionConfig.new())
	if not report.ok():
		_fatal(report)
		return
	_built = true


## Builds the game. Returns the data report; on any error nothing after step 3 is built.
func build(config: SessionConfig) -> DataReport:
	var report := DataReport.new()
	# 1 Session & Composition
	session = Session.new()
	session.name = "Session"
	session.setup(config)
	add_child(session)
	# 2 Event Hub
	events = EventHub.new()
	events.name = "EventHub"
	add_child(events)
	# 3 Content, tuning and the action table (ADR-0004): load and check everything first.
	var fish_data := DataReader.read("res://data/content/fish.json", report)
	var gear_data := DataReader.read("res://data/content/gear.json", report)
	var strain_data := DataReader.read("res://data/content/strains.json", report)
	var actions := DataReader.read("res://data/input/actions.json", report)
	var areas := DataReader.read("res://data/areas.json", report)
	if not report.ok():
		return report
	FishDB.check(fish_data, report)
	GearDB.check(gear_data, report)
	StrainCatalogue.check(strain_data, fish_data, report)
	SettingsInput.check_actions(actions, report)
	var knobs := {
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
	if not report.ok():
		return report
	fish_db = FishDB.new()
	fish_db.setup(fish_data, knobs["fish_db"])
	gear_db = GearDB.new()
	gear_db.setup(gear_data)
	strain_catalogue = StrainCatalogue.new()
	strain_catalogue.setup(strain_data)
	# 4 Settings & Input
	input = _add(SettingsInput.new(), "SettingsInput")
	input.setup(session, events, actions)
	# 5 Save registry (Session's rng section first)
	save = SaveRegistry.new()
	var rng_def := SectionDef.new()
	rng_def.name = &"rng"
	rng_def.scope = SectionDef.Scope.WORLD
	rng_def.to_plain = _rng_to_plain
	rng_def.from_plain = _rng_from_plain
	rng_def.new_game = _rng_new_game
	rng_def.budget_bytes = 512
	save.register_section(rng_def)
	# 6 Day, Night & Sleep
	day = _add(DayNightSleep.new(), "DayNightSleep")
	day.setup(session, events, save, knobs["day_night_sleep"])
	# 7 Retro Rendering
	frame = _add(RetroFrame.new(), "RetroFrame")
	frame.setup(day, knobs["retro_rendering"])
	# 8 Scene Flow
	scene_flow = _add(SceneFlow.new(), "SceneFlow")
	scene_flow.setup(session, events, input, frame, day, areas, knobs["scene_flow"])
	# 10 Core
	player_controller = _add(PlayerController.new(), "PlayerController")
	player_controller.setup(session, events, input, frame, day, scene_flow, gear_db, knobs["player_controller"])
	interaction = _add(Interaction.new(), "Interaction")
	interaction.setup(session, events, input, player_controller, day, knobs["interaction"])
	interaction.set_world(frame.get_world_viewport().find_world_3d())
	shade = _add(ShadeSweetSpots.new(), "ShadeSweetSpots")
	shade.setup(events, frame, day, scene_flow, knobs["shade"])
	inventory = _add(InventoryStorage.new(), "InventoryStorage")
	inventory.setup(session, events, gear_db, fish_db, strain_catalogue, player_controller, interaction, day, save, knobs["inventory_storage"])
	fishing_log = _add(FishingLogUnc.new(), "FishingLogUnc")
	fishing_log.setup(events, fish_db, save)
	# 11 Feature (Hunger before Chill)
	strains = _add(StrainsUnlockChain.new(), "StrainsUnlockChain")
	strains.setup(events, fish_db, fishing_log, strain_catalogue)
	economy = _add(Economy.new(), "Economy")
	economy.setup(events, fish_db, strain_catalogue, fishing_log, save, knobs["economy"])
	deliveries = _add(DeliveriesDropBox.new(), "DeliveriesDropBox")
	deliveries.setup(session, events, inventory, economy, strain_catalogue, strains, interaction, day, save)
	hunger = _add(HungerMunchiesDrunk.new(), "HungerMunchiesDrunk")
	hunger.setup(session, events, input, inventory, gear_db, save, knobs["hunger_munchies_drunk"])
	chill = _add(ChillMeterSmoking.new(), "ChillMeterSmoking")
	chill.setup(session, events, input, frame, inventory, hunger, gear_db, strain_catalogue, shade, knobs["chill_meter_smoking"])
	casting = _add(CastingTangle.new(), "CastingTangle")
	casting.setup(session, events, input, frame, day, player_controller, shade, gear_db, inventory, hunger, knobs["casting"])
	bite = _add(BiteTiming.new(), "BiteTiming")
	bite.setup(session, events, input, day, shade, fish_db, gear_db, inventory, fishing_log, strains, chill, casting, knobs["bite_timing"])
	needle = _add(ReelInNeedle.new(), "ReelInNeedle")
	needle.setup(session, events, input, gear_db, inventory, chill, bite, knobs["reel_in_needle"])
	# 12 Presentation
	hud = _add(HudCatchBanner.new(), "HudCatchBanner")
	hud.setup(session, events, input, frame, day, player_controller, inventory, fishing_log, strains, economy, hunger, chill,
		casting, bite, needle, fish_db, gear_db, strain_catalogue, shade, knobs["hud"])
	dock_screen = _add(DockScreen.new(), "DockScreen")
	dock_screen.setup(session, events, input, frame, deliveries, economy, inventory, strain_catalogue, shade, fish_db)
	# Tick order = build order.
	_ticking = [day, frame, scene_flow, player_controller, interaction, shade, hunger, chill, casting, bite, needle, hud, dock_screen]
	_physics = [player_controller, interaction]
	# The initial area, then close registration, new game, boot placement, reveal.
	var services := Services.new()
	services.session = session
	services.events = events
	services.day = day
	services.frame = frame
	services.interaction = interaction
	if not scene_flow.load_initial_area(StringName(areas["initial_area"]), services, report):
		return report
	save.close_registration()
	save.new_game()
	player_controller.place(session.local_player(), scene_flow.current_area().wake_point(session.local_player()))
	scene_flow.reveal_boot()
	events.announce_message_posted(session.local_player(), "Lil' Puffin' Pond. Walk out to the dock. (Tab: Unc's log and controls)")
	return report


func _add(n: Node, n_name: String) -> Node:
	n.name = n_name
	add_child(n)
	return n


func _rng_to_plain(_p: int) -> Dictionary:
	return session.rng_section()


func _rng_from_plain(_p: int, d: Dictionary) -> Error:
	return session.restore_rng(d)


func _rng_new_game(_p: int) -> void:
	pass


func _process(delta: float) -> void:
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


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		shutdown()


## Tears down in reverse build order, then quits.
func shutdown() -> void:
	_built = false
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
