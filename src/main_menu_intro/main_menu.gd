class_name MainMenu
extends Node
## Main Menu & Intro (main-menu-intro.md). The title over the home-pond diorama at the pinned
## dusk hour, New Sesh / Repack slot lists with Delete, Help, Credits, Quit, the settings entry,
## the notice line, and the skippable intro cards played as Start's cover.
##
## Departure (logged in the build plan): the diorama is the live home area with the clock pinned,
## not a separate scene; Start and Repack fade with this module's own cover, not a Scene Flow kind.

signal gameplay_started(kind: StringName)
## Start's intro cards begin (Audio plays the intro slot, rule 13).
signal intro_started

var _session: Session
var _events: EventHub
var _input: SettingsInput
var _save: SaveLoad
var _day: DayNightSleep
var _k: Dictionary
var _content: Dictionary
var _begin_play: Callable       # (kind: StringName) -> bool: places the player; false = failed
var _open_settings: Callable    # () -> void
var _quit: Callable             # () -> void

var _layer: CanvasLayer
var _title_label: Label
var _tag_label: Label
var _menu: MenuScreen
var _notice: Label
var _cover_layer: CanvasLayer
var _cover: ColorRect
var _intro: IntroCards
var _active: bool = false
var _screen: StringName = &"title"
var _notices: Array[String] = []
var _pending: Callable
var _fade_dir: float = 0.0
var _fade_t: float = 0.0
var _after_fade: Callable
var _last_choice: String = ""


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("card_base_s", 0.5, 3.0).knob("read_s_per_word", 0.25, 0.5) \
		.knob("card_min_s", 2.0, 5.0).knob("card_max_s", 6.0, 12.0).knob("card_cut_s", 0.0, 0.5) \
		.knob("intro_target_s", 30, 60).knob("menu_fade_s", 0.05, 2.0)


## Checks the intro file's structure (rule 10's runtime part). Errors go to [param report].
static func check(content: Dictionary, report: DataReport) -> void:
	var path := "res://data/content/intro.json"
	var cards: Array = content.get("cards", [])
	if cards.size() < 3 or cards.size() > 10:
		report.add(path, "cards", "needs 3 to 10 cards")
	for c: Dictionary in cards:
		if not c.has("picture") or not c.has("caption") or not DataReader.is_integral(c.get("words", -1.0)) or int(c.get("words", -1)) < 0:
			report.add(path, "cards", "card missing picture, caption or words")


## Formula 1: one card's hold.
static func card_seconds(words: int, k: Dictionary) -> float:
	return clampf(float(k["card_base_s"]) + float(words) * float(k["read_s_per_word"]), float(k["card_min_s"]), float(k["card_max_s"]))


## Formula 2: the whole intro.
static func intro_seconds(cards: Array, k: Dictionary) -> float:
	var t := 0.0
	for c: Dictionary in cards:
		t += card_seconds(int(c["words"]), k)
	return t + maxf(0.0, cards.size() - 1) * float(k["card_cut_s"])


func setup(session: Session, events: EventHub, input: SettingsInput, save: SaveLoad, day: DayNightSleep,
		knobs: Dictionary, content: Dictionary, begin_play: Callable, open_settings: Callable, quit: Callable) -> void:
	_session = session
	_events = events
	_input = input
	_save = save
	_day = day
	_k = knobs
	_content = content
	_begin_play = begin_play
	_open_settings = open_settings
	_quit = quit


func _ready() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = UILayers.SCREENS + 5
	add_child(_layer)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(root)
	_title_label = _make_label(root, 72, Color("#ffe27a"))
	_title_label.text = "CATCH N' BURN"
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tag_label = _make_label(root, 22, Color(1, 0.9, 0.8))
	_tag_label.text = "calm water · a cooler · nowhere to be"
	_tag_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice = _make_label(root, 20, Color("#ff9a6a"))
	_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_menu = MenuScreen.new()
	root.add_child(_menu)
	_menu.build(_input, 1.0)
	_menu.closed.connect(_back)
	_cover_layer = CanvasLayer.new()
	_cover_layer.layer = UILayers.COVER + 2
	add_child(_cover_layer)
	_cover = ColorRect.new()
	_cover.color = Color.BLACK
	_cover.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cover.modulate.a = 0.0
	_cover_layer.add_child(_cover)
	_intro = IntroCards.new()
	_intro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_intro.visible = false
	_cover_layer.add_child(_intro)
	get_viewport().size_changed.connect(_relayout)
	_layer.visible = false


func _make_label(parent: Control, sz: int, col: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	l.add_theme_constant_override("outline_size", 8)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _relayout() -> void:
	var r := get_viewport().get_visible_rect()
	var f := clampf(r.size.y / 720.0, 0.75, 3.0)
	_title_label.add_theme_font_size_override("font_size", int(72 * f))
	_tag_label.add_theme_font_size_override("font_size", int(22 * f))
	_notice.add_theme_font_size_override("font_size", int(20 * f))
	_title_label.position = Vector2(0, r.size.y * 0.06)
	_title_label.size = Vector2(r.size.x, 100 * f)
	_tag_label.position = Vector2(0, r.size.y * 0.06 + 96 * f)
	_tag_label.size = Vector2(r.size.x, 30 * f)
	_notice.position = Vector2(0, r.size.y - 70 * f)
	_notice.size = Vector2(r.size.x, 60 * f)
	_menu.area = Rect2(r.position + Vector2(0, r.size.y * 0.30), Vector2(r.size.x, r.size.y * 0.62))
	if _menu.visible:
		_menu._recenter()


## Is the menu (or its intro) on screen?
func is_open() -> bool:
	return _active


## Opens the title. [param notice] posts on the notice line (a failed load, a reset).
func open(notice: String = "") -> void:
	_active = true
	_layer.visible = true
	_session.stop_time(&"menu")
	_input.set_context(&"main_menu")
	_notices.clear()
	if not notice.is_empty():
		_notices.append(notice)
	_relayout()
	_show_title()
	_fade(-1.0, Callable())


# --- screens -----------------------------------------------------------------------------------

func _show_title() -> void:
	_screen = &"title"
	var opts: Array = []
	if _save.any_slot_used():
		opts.append({"label": "Repack", "action": _open_repack})
	opts.append({"label": "New Sesh", "action": _new_sesh})
	opts.append({"label": "Help", "action": _show_help})
	opts.append({"label": "Credits", "action": _show_credits})
	opts.append({"label": "Settings", "action": _settings})
	opts.append({"label": "Quit", "action": _quit_now})
	var idx := 0
	for i in opts.size():
		if opts[i]["label"] == _last_choice:
			idx = i
	_menu.set_index(idx)
	_menu.show_menu("", "", opts)
	_title_label.visible = true
	_tag_label.visible = true
	_update_notice()


func _update_notice() -> void:
	var lines := _notices.slice(maxi(0, _notices.size() - 2))
	_notice.text = "\n".join(lines)


func _post(text: String) -> void:
	_notices.append(text)
	if _notices.size() > 2:
		_notices.pop_front()
	_update_notice()


func _summary_text(info: Dictionary) -> String:
	var n: int = info["slot"]
	match int(info["state"]):
		SaveLoad.SlotState.EMPTY:
			return "Slot %d — empty" % n
		SaveLoad.SlotState.DAMAGED:
			return "Slot %d — damaged" % n
		SaveLoad.SlotState.NEWER:
			return "Slot %d — newer version" % n
	var s: Dictionary = info["summary"]
	var pt := int(s.get("play_time_s", 0.0))
	return "Slot %d — Day %d at %s · %dh %02dm" % [n, int(s.get("day_number", 1)), _area_name(String(s.get("area_id", ""))), pt / 3600, (pt / 60) % 60]


func _area_name(id: String) -> String:
	return id.replace("_", " ").capitalize().replace("Lil Puffin Pond", "Lil' Puffin' Pond")


func _new_sesh() -> void:
	_last_choice = "New Sesh"
	var slots := _save.list_slots()
	var all_empty := true
	for info in slots:
		if info["state"] != SaveLoad.SlotState.EMPTY:
			all_empty = false
	if all_empty:
		_start(1)
		return
	_screen = &"new_list"
	var opts: Array = []
	var best := -1
	var oldest := INF
	for info in slots:
		opts.append({"label": _summary_text(info), "action": _pick_new.bind(int(info["slot"]))})
		if info["state"] == SaveLoad.SlotState.EMPTY and best < 0:
			best = opts.size() - 1
	if best < 0:
		for i in slots.size():
			var t := float(slots[i]["summary"].get("saved_unix", 0)) if not slots[i]["summary"].is_empty() else 0.0
			if t < oldest:
				oldest = t
				best = i
	opts.append({"label": "Back", "action": _back})
	_title_label.visible = false
	_tag_label.visible = false
	_menu.set_index(best)
	_menu.show_menu("New Sesh — pick a slot", "", opts)


func _pick_new(slot: int) -> void:
	var info := _save.slot_info(slot)
	match int(info["state"]):
		SaveLoad.SlotState.EMPTY:
			_start(slot)
		SaveLoad.SlotState.DAMAGED:
			_confirm("Replace this damaged save?", "Replace", _start.bind(slot))
		SaveLoad.SlotState.NEWER:
			_confirm("Replace a save from a newer version?", "Replace", _start.bind(slot))
		_:
			var s: Dictionary = info["summary"]
			_confirm("Replace Day %d at %s?" % [int(s.get("day_number", 1)), _area_name(String(s.get("area_id", "")))], "Replace", _start.bind(slot))


func _confirm(question: String, yes_label: String, on_yes: Callable) -> void:
	var back_screen := _screen
	_screen = &"confirm"
	_menu.set_index(1)
	_menu.show_menu(question, "", [
		{"label": yes_label, "action": on_yes},
		{"label": "Cancel", "action": func() -> void: _reopen(back_screen)},
	])


func _reopen(which: StringName) -> void:
	match which:
		&"new_list":
			_new_sesh()
		&"repack_list":
			_open_repack()
		_:
			_show_title()


func _open_repack() -> void:
	_last_choice = "Repack"
	var used: Array = []
	for info in _save.list_slots():
		if info["state"] != SaveLoad.SlotState.EMPTY:
			used.append(info)
	if used.is_empty():
		_show_title()
		return
	_screen = &"repack_list"
	var opts: Array = []
	var best := 0
	var newest := -1.0
	for i in used.size():
		var info: Dictionary = used[i]
		opts.append({"label": _summary_text(info), "action": _pick_repack.bind(int(info["slot"])),
			"alt": _ask_delete.bind(info), "alt_label": "Delete"})
		var t := float(info["summary"].get("saved_unix", -1)) if not info["summary"].is_empty() else -1.0
		if t > newest:
			newest = t
			best = i
	opts.append({"label": "Back", "action": _back})
	_title_label.visible = false
	_tag_label.visible = false
	_menu.set_index(best)
	_menu.show_menu("Repack — pick a save", "Right arrow / right-click: delete a save.", opts)


func _ask_delete(info: Dictionary) -> void:
	var s: Dictionary = info["summary"]
	var what := "this save" if s.is_empty() else "Day %d at %s" % [int(s.get("day_number", 1)), _area_name(String(s.get("area_id", "")))]
	_confirm("Delete %s? This can't be undone." % what, "Delete", func() -> void:
		if not _save.delete_slot(int(info["slot"])):
			_post("Couldn't delete that save.")
		_open_repack())


func _pick_repack(slot: int) -> void:
	var info := _save.slot_info(slot)
	match int(info["state"]):
		SaveLoad.SlotState.DAMAGED:
			_post("That save is damaged and can't be loaded.")
			return
		SaveLoad.SlotState.NEWER:
			_post("That save is from a newer version of the game.")
			return
		SaveLoad.SlotState.EMPTY:
			_post("That save is gone.")
			_open_repack()
			return
	_input.set_context(&"cutscene_loading")
	_fade(1.0, func() -> void:
		var r := _save.load_slot(slot)
		if not r["ok"]:
			_fade(-1.0, Callable())
			_input.set_context(&"main_menu")
			_post(String(r["reason"]))
			_show_title()
			return
		if not _begin_play.call(&"repack"):
			_save.discard()
			_fail_back("Couldn't load Lil' Puffin' Pond. Your save is untouched.")
			return
		_enter_gameplay(&"repack"))


func _start(slot: int) -> void:
	_input.set_context(&"cutscene_loading")
	_fade(1.0, func() -> void:
		_save.new_game(slot)
		if not _begin_play.call(&"start"):
			_save.discard()
			_fail_back("Couldn't load Lil' Puffin' Pond. Your save is untouched.")
			return
		_save.save_first()
		_layer.visible = false
		intro_started.emit()
		_intro.play(_content.get("cards", []), _k, _input, func() -> void:
			_intro.visible = false
			_enter_gameplay(&"start")))


func _fail_back(msg: String) -> void:
	_input.set_context(&"main_menu")
	_fade(-1.0, Callable())
	_post(msg)
	_show_title()


## Multiplayer rule 5: a join leaves the title for play with no save of this player's own.
func close_for_join() -> void:
	_enter_gameplay(&"join")


func _enter_gameplay(kind: StringName) -> void:
	_active = false
	_layer.visible = false
	_menu.visible = false
	_session.resume_time(&"menu")
	_input.set_context(&"gameplay")
	_cover.modulate.a = 1.0
	_fade(-1.0, Callable())
	gameplay_started.emit(kind)


func _show_help() -> void:
	_last_choice = "Help"
	_screen = &"help"
	var tips: Array = _content.get("help_tips", [])
	var body := "CONTROLS (keyboard / mouse)\nWASD move & paddle · Mouse look · E use · Hold Space cast · Space set the hook & stop the needle\nHold F smoke · R next strain · Q eat · Tab phone · Esc pause\n\nTIPS\n"
	for t: String in tips:
		body += "· " + t + "\n"
	_title_label.visible = false
	_tag_label.visible = false
	_menu.set_index(0)
	_menu.show_menu("Help", body, [{"label": "Back", "action": _back}])


func _show_credits() -> void:
	_last_choice = "Credits"
	_screen = &"credits"
	_title_label.visible = false
	_tag_label.visible = false
	_menu.set_index(0)
	_menu.show_menu("Credits", "\n".join(PackedStringArray(_content.get("credits", []))), [{"label": "Back", "action": _back}])


func _settings() -> void:
	_last_choice = "Settings"
	_menu.visible = false
	_open_settings.call()


## Settings closed: back to the title.
func settings_closed() -> void:
	if _active:
		_input.set_context(&"main_menu")
		_show_title()


func _quit_now() -> void:
	_quit.call()


func _back() -> void:
	if _screen == &"title":
		return
	_show_title()


# --- fades --------------------------------------------------------------------------------------

func _fade(direction: float, then: Callable) -> void:
	_fade_dir = direction
	_fade_t = 0.0
	_after_fade = then
	if direction > 0.0:
		_cover.modulate.a = maxf(_cover.modulate.a, 0.0)


func tick(delta: float) -> void:
	if _fade_dir != 0.0:
		var dur := float(_k.get("menu_fade_s", 0.4))
		_fade_t += delta
		var a := clampf(_fade_t / dur, 0.0, 1.0)
		_cover.modulate.a = a if _fade_dir > 0.0 else 1.0 - a
		if _fade_t >= dur:
			_fade_dir = 0.0
			var c := _after_fade
			_after_fade = Callable()
			if c.is_valid():
				c.call()
	if _intro.visible:
		_intro.tick(delta)
		return
	if _active and _layer.visible and _menu.visible and _fade_dir == 0.0 and _input.context == &"main_menu":
		_menu.poll()


## Test hook: finishes any running fade or intro at once.
func finish_now() -> void:
	while _fade_dir != 0.0 or _intro.visible:
		tick(10.0)
