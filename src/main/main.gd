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
var home_menus: HomeDockMenus
var phone: FlipPhone
var shop: ShopJane
var travel: PondAreaTravel
var legends: LostLegends
var net: NetSession
## GodotSteam, started once per process (Main is rebuilt by Turn & Burn; Steam is not).
static var steam: SteamPlatform
var cosmetics: Cosmetics
## Where the wardrobe file sits (Cosmetics rule 8: beside the settings file, outside the slots).
var wardrobe_dir: String = "user://"
## The Steam account id the wardrobe is kept under (no Steam yet: one local account).
var wardrobe_account: String = "local"
var save_load: SaveLoad
var settings_screen: SettingsScreen
var main_menu: MainMenu
var audio: Audio

## Each build step's name, in the order it ran (ADR-0002 Decision 1).
var build_order: Array[String] = []
## When false, [method _ready] builds nothing: tests run [method run_build_list] with stubs.
var build_on_ready: bool = true
## When true the boot skips the main menu and starts a new game in slot 1 (capture scripts).
var skip_menu: bool = false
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
## A line the title shows after a co-op session ended (Multiplayer rules 6-8); survives the rebuild.
static var title_line: String = ""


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
	_ticking = [day, frame, scene_flow, player_controller, interaction, shade, hunger, chill, casting, bite, needle, hud, dock_screen, home_menus, phone,
		net, cosmetics, audio, settings_screen, main_menu]
	_physics = [player_controller, interaction]
	# The initial area, then close registration. At the Vertical Slice Start (new_game) or Repack
	# (restore) runs from the main menu (ADR-0012 Ordering Note); the diorama shows new-game values.
	if not scene_flow.load_initial_area(StringName(_data["areas"]["initial_area"]), make_services(), report):
		return report
	session.close_registration()
	save.close_registration()
	save.new_game()
	_show_menu_diorama()
	scene_flow.reveal_boot()
	if skip_menu:
		save_load.new_game(1)
		_begin_play(&"start")
		audio.set_music_slot(_area_music())
		_coop_dev_flags()
		return report
	hud.set_shown(false)
	var notice := input.take_reset_notice()
	if not title_line.is_empty():
		notice = title_line
		title_line = ""
	main_menu.open(notice)
	_coop_dev_flags()
	return report


## The menu backdrop (Main Menu & Intro rule 5): the home pond from the dock's end at the pinned
## dusk hour (Formula 3: menu_pinned_hour = night_start_hour).
func _show_menu_diorama() -> void:
	day.time_of_day = day.night_start_hour() - 0.25
	var area := scene_flow.current_area()
	var t := area.disembark_point.global_transform
	player_controller.place(session.local_player(), t)


## The current area's soundtrack slot (Audio rule 12): the region the home pond is in.
func _area_music() -> String:
	var pond := String(shade.pond_id()) if shade != null else ""
	var a := fish_db.area_of_pond(StringName(pond)) if fish_db != null else ""
	return a if not a.is_empty() else "north_east"


## Start's (b) and Repack's placement: the player at their wake point, the HUD back.
func _begin_play(kind: StringName) -> bool:
	if travel != null:
		travel.ensure_level()   # Repack starts in the shack, the saved pond outside (Travel rule 15)
	var area := scene_flow.current_area()
	if area == null or area.bedside_points.is_empty():
		return false
	player_controller.place(session.local_player(), area.wake_point(session.local_player()))
	hud.set_shown(true)
	if cosmetics != null:
		cosmetics.backfill(session.local_player())   # Cosmetics rule 10: the loaded record's keys, seen
	if kind == &"start":
		events.announce_message_posted(session.local_player(), "Lil' Puffin' Pond. Take the door out to the dock. (Tab: phone · Esc: pause)")
	else:
		events.announce_message_posted(session.local_player(), "Day %d. Welcome back." % day.day_number)
	return true


## Multiplayer rules 6-8: a co-op session ended for this guest; back to the title with [param line].
func _net_to_title(line: String) -> void:
	title_line = line
	return_to_menu()


## Multiplayer rule 5, from the title: play starts with no save of ours (Save/Load rule 15), then
## the join. Dev builds only (ENet by address; no Steam).
func join_friend(address: String, typed_code: String, port: int = 0) -> Error:
	save_load.guest = true
	if main_menu != null and main_menu.is_open():
		main_menu.close_for_join()
	if not _begin_play(&"join"):
		return ERR_UNAVAILABLE
	audio.set_music_slot(_area_music())
	return net.join_session(address, typed_code, port)


## Debug-build launch flags (Multiplayer rule 2's dev path): `-- --coop-host` opens the pond once
## play starts; `-- --coop-join=ADDRESS:CODE` joins from the title.
func _coop_dev_flags() -> void:
	if not OS.is_debug_build() or net == null:
		return
	for a: String in OS.get_cmdline_user_args():
		if a == "--coop-host" and skip_menu:
			if net.host_session() == OK:
				events.announce_message_posted(session.local_player(), "Pond's open. Code %s" % NetRules.show_code(net.code()))
		elif a.begins_with("--coop-join="):
			var parts := a.trim_prefix("--coop-join=").split(":")
			if parts.size() == 2:
				join_friend.call_deferred(parts[0], parts[1])


## Turn & Burn (ADR-0012 point 7): save, then back to the menu by rebuilding the game.
func _turn_and_burn() -> void:
	if net != null and net.is_guest():
		net.leave_session()   # a guest's Turn & Burn is Bounce: nothing is written (Multiplayer rule 7)
		return
	input.set_context(&"cutscene_loading")
	save_load.turn_and_burn(func(ok: bool) -> void:
		if ok:
			if net != null:
				net.end_session()   # rule 8: after the save, "[host] called it a night."
			return_to_menu()
		else:
			input.set_context(&"gameplay"))


## Back to the menu: tears the game down and reloads the main scene (a clean Start or Repack).
func return_to_menu() -> void:
	quit_game = func() -> void: get_tree().reload_current_scene()
	_quit_requested = true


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
		BuildStep.new("SaveLoad", func() -> Object:
			save_load = SaveLoad.new()
			save_load.setup(session, events, save, day, _knobs["save_load"], _request_exit)
			return save_load),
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
			if not fishing_log.set_content(_data["unc"], _knobs["fishing_log_unc"], strain_catalogue.is_strain, report):
				return null
			return fishing_log),
		# 11 Feature (Hunger before Chill)
		BuildStep.new("StrainsUnlockChain", func() -> Object:
			strains = StrainsUnlockChain.new()
			strains.setup(events, fish_db, fishing_log, strain_catalogue)
			return strains),
		BuildStep.new("Economy", func() -> Object:
			economy = Economy.new()
			economy.setup(events, fish_db, strain_catalogue, fishing_log, save, _knobs["economy"])
			economy.set_gear(gear_db)
			return economy),
		BuildStep.new("DeliveriesDropBox", func() -> Object:
			deliveries = DeliveriesDropBox.new()
			deliveries.setup(session, events, inventory, economy, strain_catalogue, strains, interaction, day, save)
			return deliveries),
		BuildStep.new("HungerMunchiesDrunk", func() -> Object:
			hunger = HungerMunchiesDrunk.new()
			hunger.setup(session, events, input, inventory, gear_db, save, _knobs["hunger_munchies_drunk"])
			hunger.set_day(day)
			return hunger),
		BuildStep.new("ChillMeterSmoking", func() -> Object:
			chill = ChillMeterSmoking.new()
			chill.setup(session, events, input, frame, inventory, hunger, gear_db, strain_catalogue, shade, _knobs["chill_meter_smoking"])
			chill.set_kayak_query(player_controller.in_kayak)
			player_controller.register_paddle_hold(&"smoking", chill.paddle_held)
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
			hud.set_quips(_data["hud_quips"])
			return hud),
		BuildStep.new("DockScreen", func() -> Object:
			dock_screen = DockScreen.new()
			dock_screen.setup(session, events, input, frame, deliveries, economy, inventory, strain_catalogue, shade, fish_db)
			return dock_screen),
		BuildStep.new("HomeDockMenus", func() -> Object:
			home_menus = HomeDockMenus.new()
			home_menus.setup(session, events, input, frame, inventory, gear_db, fish_db, strain_catalogue, economy, deliveries,
				hunger, shade, interaction, _knobs["home_dock_menus"])
			return home_menus),
		BuildStep.new("FlipPhone", func() -> Object:
			phone = FlipPhone.new()
			phone.setup(session, events, input, frame, day, economy, inventory, deliveries, strains, strain_catalogue, fish_db,
				fishing_log, shade, interaction, _data["intro"].get("help_tips", []), _knobs["flip_phone"])
			return phone),
		BuildStep.new("ShopJane", func() -> Object:
			shop = ShopJane.new()
			shop.setup(session, events, gear_db, economy, inventory, deliveries, fishing_log, fish_db, phone, _knobs["shop_jane"])
			return shop),
		BuildStep.new("PondAreaTravel", func() -> Object:
			travel = PondAreaTravel.new()
			travel.setup(session, events, scene_flow, player_controller, economy, fishing_log, fish_db, casting, interaction, day, save,
				make_services, _data["travel"], {&"north_east": "res://src/areas/lil_puffin_pond/lil_puffin_pond.tscn"}, _knobs["pond_area_travel"])
			if not travel.check(float(_knobs["player_controller"]["paddle_max_base"]), float(_knobs["day_night_sleep"]["warn2_lead_s"]), report):
				return null
			travel.connect_screens(phone, home_menus)
			phone.set_picture_bought(func(pond: StringName) -> bool:
				var order := travel.pond_order(StringName(fish_db.area_of_pond(pond)))
				var i := order.find(pond)
				return i < 0 or i + 1 >= order.size() or travel.owns_pond(order[i + 1]))
			travel.set_menus_close(home_menus.close)
			shop.set_area_owned(travel.owns_area)
			events.pond_changed.connect(func(_o: StringName, _n: StringName) -> void: audio.set_music_slot(_area_music()))
			return travel),
		BuildStep.new("LostLegends", func() -> Object:
			legends = LostLegends.new()
			legends.setup(session, events, fish_db, fishing_log, strain_catalogue, chill, travel, _data["legend_riddles"], report)
			bite.set_legend_due(legends.due)
			phone.set_legends(legends)
			return legends),
		BuildStep.new("Cosmetics", func() -> Object:
			cosmetics = Cosmetics.new()
			cosmetics.setup(session, events, fish_db, fishing_log, _data["cosmetics"], _knobs["cosmetics"], report)
			if cosmetics.wardrobe() == null:
				return null
			cosmetics.bind(scene_flow, player_controller, chill, inventory, home_menus, hud)
			# A run with its own save root (a test) keeps its wardrobe beside it, never the player's.
			var dir := wardrobe_dir
			if dir == "user://" and SaveLoad.default_root != "user://saves":
				dir = SaveLoad.default_root + "_wardrobe"
			cosmetics.load_wardrobe(dir, wardrobe_account)
			return cosmetics),
		BuildStep.new("NetSession", func() -> Object:
			net = NetSession.new()
			net.setup(session, events, _knobs["multiplayer"], save)
			net.set_transport(NetTransport.make(_steam_platform(), OS.is_debug_build(), OS.get_process_id()))
			net.bind_world(player_controller, day, travel, scene_flow, inventory, chill, strains, strain_catalogue,
				save_load, input, interaction, casting, bite, phone, home_menus, _net_to_title)
			if cosmetics != null:
				net.set_cosmetics(cosmetics)
			return net),
		BuildStep.new("Audio", func() -> Object:
			audio = Audio.new()
			audio.setup(session, events, input, day, _data["audio"], _knobs["audio"])
			return audio),
		BuildStep.new("SettingsScreen", func() -> Object:
			input.load_settings()
			settings_screen = SettingsScreen.new()
			settings_screen.setup(session, events, input, frame, player_controller)
			return settings_screen),
		BuildStep.new("MainMenu", func() -> Object:
			main_menu = MainMenu.new()
			main_menu.setup(session, events, input, save_load, day, _knobs["main_menu_intro"], _data["intro"],
				_begin_play, settings_screen.open, _request_exit)
			settings_screen.closed.connect(main_menu.settings_closed)
			main_menu.intro_started.connect(func() -> void: audio.set_music_slot("intro"))
			main_menu.gameplay_started.connect(func(_k: StringName) -> void: audio.set_music_slot(_area_music()))
			hud.set_pause_actions(_turn_and_burn, settings_screen.open)
			phone.set_menu_actions(_turn_and_burn, settings_screen.open, hud.is_shown)
			events.day_started.connect(func(_d: int) -> void:
				if save_load.state == SaveLoad.State.IN_PLAY:
					save_load.save_wake_up())
			save_load.set_area_source(func() -> String:
				var a := scene_flow.current_area()
				return String(a.area_id) if a != null else "")
			return main_menu),
	]


## Step 3's data pass: reads every content, input and tuning file, checks them, and keeps
## them for the module steps. Errors go to [param report], which stops the build.
func _data_pass(report: DataReport) -> void:
	_data["fish"] = DataReader.read("res://data/content/fish.json", report)
	_data["gear"] = DataReader.read("res://data/content/gear.json", report)
	_data["strains"] = DataReader.read("res://data/content/strains.json", report)
	_data["actions"] = DataReader.read("res://data/input/actions.json", report)
	_data["areas"] = DataReader.read("res://data/areas.json", report)
	_data["intro"] = DataReader.read("res://data/content/intro.json", report)
	_data["travel"] = DataReader.read("res://data/content/travel.json", report)
	_data["legend_riddles"] = DataReader.read("res://data/content/legend_riddles.json", report)
	_data["cosmetics"] = DataReader.read("res://data/content/cosmetics.json", report)
	_data["unc"] = DataReader.read("res://data/content/unc.json", report)
	_data["hud_quips"] = DataReader.read("res://data/content/hud_quips.json", report)
	_data["audio"] = DataReader.read("res://data/audio/cues.json", report)
	if not report.ok():
		return
	FishDB.check(_data["fish"], report)
	GearDB.check(_data["gear"], report)
	StrainCatalogue.check(_data["strains"], _data["fish"], report)
	SettingsInput.check_actions(_data["actions"], report)
	MainMenu.check(_data["intro"], report)
	Audio.check(_data["audio"], report)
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
		"save_load": DataReader.knobs("save_load", SaveLoad.knob_schema(), report),
		"main_menu_intro": DataReader.knobs("main_menu_intro", MainMenu.knob_schema(), report),
		"audio": DataReader.knobs("audio", Audio.knob_schema(), report),
		"home_dock_menus": DataReader.knobs("home_dock_menus", HomeDockMenus.knob_schema(), report),
		"flip_phone": DataReader.knobs("flip_phone", FlipPhone.knob_schema(), report),
		"shop_jane": DataReader.knobs("shop_jane", ShopJane.knob_schema(), report),
		"pond_area_travel": DataReader.knobs("pond_area_travel", PondAreaTravel.knob_schema(), report),
		"multiplayer": DataReader.knobs("multiplayer", NetRules.knob_schema(), report),
		"cosmetics": DataReader.knobs("cosmetics", Cosmetics.knob_schema(), report),
		"fishing_log_unc": DataReader.knobs("fishing_log_unc", FishingLogUnc.knob_schema(), report),
	}
	var ssb: Dictionary = _data["gear"].get("stacking", {}).get("per_key", {}).get("sweet_spot_bonus", {})
	BiteTiming.check_knobs(_knobs["bite_timing"], float(ssb.get("pct_cap", 0.5)), report)
	var rr: Dictionary = _knobs.get("retro_rendering", {})
	if not _knobs["day_night_sleep"].is_empty():
		DayNightSleep.check_order(_knobs["day_night_sleep"], report)
	InventoryStorage.check_hits(_knobs["inventory_storage"], _knobs["chill_meter_smoking"], _data["gear"], report)
	HungerMunchiesDrunk.check(_knobs["hunger_munchies_drunk"], report)
	Interaction.check(_knobs["interaction"], report)
	ReelInNeedle.check(_knobs["reel_in_needle"], _data["gear"], report)
	CastingTangle.check(_knobs["casting"], _data["gear"], float(rr.get("fog_start_m", 32.0)), float(rr.get("fog_margin_m", 2.0)), report)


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
	if steam != null:
		steam.run_callbacks()
	session.drain_commands()
	save_load.tick(delta)
	for m: Node in _ticking:
		m.call(&"tick", delta)
		if m == player_controller:
			frame.set_view_origin(player_controller.aim_origin(session.local_player()))   # ADR-0010 point 4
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
		if _built and save_load != null:
			if settings_screen != null:
				settings_screen.force_close()
			save_load.on_quit_requested()
		else:
			_quit_requested = true


## SaveLoad's exit: the quit may proceed (ADR-0012 point 8).
func _request_exit() -> void:
	_quit_requested = true


## Quits the game (ADR-0002 Decision 1). Calls [code]teardown()[/code] once on every built
## module that has one, in reverse build order, so a module can still call the modules it was
## given in setup; then frees the Node modules, last built first; then calls
## [member quit_game]. Runs once: a second call does nothing. Only this method calls teardown.
## Starts Steam once per process (ADR-0015 point 2). A run with its own save root (a test) never
## starts it, so tests never depend on the Steam client; neither does solo play when Steam is off.
func _steam_platform() -> SteamPlatform:
	if steam == null:
		steam = SteamPlatform.from_engine()
		if SaveLoad.default_root == "user://saves" and not steam.start():
			print_verbose("Steam: %s" % steam.status_line())
	return steam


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
	if steam != null:
		steam.stop()   # the process is quitting (Turn & Burn rebuilds without coming here)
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
