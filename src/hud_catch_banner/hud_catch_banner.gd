class_name HudCatchBanner
extends Node
## HUD & Catch Banner (Presentation). Meters, cash, clock, stringer, the prompt, fishing cues
## (cast power, FISH ON, needle gauge, tangle), one message line, and the TV-broadcast catch banner.
## Owns no game value: reads modules by query and buffers this frame's events (ADR-0003 D4).
## Also hosts the pre-alpha phone (Unc's log + controls, Tab) and pause (Esc) screens.
## Layout per ADR-0011 (Proposed): one root fitted to the world's rectangle.

const RARITY_COLOURS: Dictionary = {&"common": Color("#d8d8d0"), &"uncommon": Color("#5ad85a"), &"rare": Color("#4a9aff"),
	&"epic": Color("#c25aff"), &"legendary": Color("#ffb02a"), &"lost_legend": Color("#ff5a8a"), &"junk": Color("#9a8a6a")}

var _s: Session
var _ev: EventHub
var _in: SettingsInput
var _frame: RetroFrame
var _day: DayNightSleep
var _pc: PlayerController
var _inv: InventoryStorage
var _log: FishingLogUnc
var _strains: StrainsUnlockChain
var _eco: Economy
var _hunger: HungerMunchiesDrunk
var _chill: ChillMeterSmoking
var _cast: CastingTangle
var _bite: BiteTiming
var _needle: ReelInNeedle
var _fish: FishDB
var _gear: GearDB
var _cat: StrainCatalogue
var _shade: ShadeSweetSpots
var _k: Dictionary

var _root: Control
var _clock: Label
var _cash: Label
var _meters: Label
var _chill_bar: ProgressBar
var _hunger_bar: ProgressBar
var _carry: Label
var _prompt: Label
var _message: Label
var _center: Label
var _sub: Label
var _charge: ProgressBar
var _gauge: NeedleGauge
var _banner: PanelContainer
var _banner_title: Label
var _banner_sub: Label
var _crosshair: Label
var _phone: MenuScreen
var _pause: MenuScreen
var _menu_layer: CanvasLayer
var _scale: float = 1.0
var _msg_t: float = 0.0
var _banner_t: float = 0.0
var _banner_rarity: StringName = &"common"
var _flash_t: float = 0.0
var _frame_events: Array = []   # this frame's catch follow-ons
var _pending_landed: CatchResult
var _pending_player: int = 0
var _hud_layer: CanvasLayer
var _turn_and_burn: Callable
var _open_settings: Callable


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("banner_s", 0.5, 10).knob("message_s", 0.5, 10).knob("fish_on_flash_s", 0.02, 1)


func setup(session: Session, events: EventHub, input: SettingsInput, frame: RetroFrame, day: DayNightSleep,
		pc: PlayerController, inv: InventoryStorage, log: FishingLogUnc, strains: StrainsUnlockChain, eco: Economy,
		hunger: HungerMunchiesDrunk, chill: ChillMeterSmoking, cast: CastingTangle, bite: BiteTiming, needle: ReelInNeedle,
		fish: FishDB, gear: GearDB, catalogue: StrainCatalogue, shade: ShadeSweetSpots, knobs: Dictionary) -> void:
	_s = session; _ev = events; _in = input; _frame = frame; _day = day; _pc = pc; _inv = inv; _log = log
	_strains = strains; _eco = eco; _hunger = hunger; _chill = chill; _cast = cast; _bite = bite; _needle = needle
	_fish = fish; _gear = gear; _cat = catalogue; _shade = shade; _k = knobs
	_build()
	frame.grid_changed.connect(_on_grid_changed)
	_on_grid_changed(frame.get_grid())
	events.focus_changed.connect(_on_focus_changed)
	events.message_posted.connect(_on_message)
	events.fish_bit.connect(_on_fish_bit)
	events.fish_landed.connect(_on_fish_landed)
	events.fish_escaped.connect(func_escaped)
	events.entry_logged.connect(_on_follow_on.bind(&"new"))
	events.personal_best_set.connect(_on_pb)
	events.catch_let_go.connect(_on_let_go)
	events.strain_unlocked.connect(_on_strain_unlocked)
	events.warning_raised.connect(_on_warning)
	events.woke_in_bed.connect(_on_woke)
	events.yak_locked.connect(_on_yak_locked)
	events.line_shade_checked.connect(_on_shade_checked)
	events.rarity_completed.connect(_on_rarity_completed)
	events.pond_completed.connect(_on_pond_completed)


func is_shown() -> bool:
	return _hud_layer.visible


## Hides or shows the whole HUD (the main menu and intro hide it).
func set_shown(on: bool) -> void:
	_hud_layer.visible = on


## The pause menu's extra entries: Turn & Burn (save, back to the menu) and Settings.
func set_pause_actions(turn_and_burn: Callable, open_settings: Callable) -> void:
	_turn_and_burn = turn_and_burn
	_open_settings = open_settings


func _build() -> void:
	var layer := CanvasLayer.new()
	layer.layer = UILayers.HUD
	_hud_layer = layer
	add_child(layer)
	_root = Control.new()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_root)
	_clock = _label(22, Color(1, 0.95, 0.85))
	_cash = _label(26, Color("#8aff8a"))
	_meters = _label(18, Color(1, 1, 1))
	_carry = _label(18, Color(1, 1, 1))
	_prompt = _label(24, Color("#ffe27a"))
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message = _label(20, Color(1, 1, 1))
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_center = _label(64, Color("#ff4a3a"))
	_center.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub = _label(22, Color(1, 1, 1))
	_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_crosshair = _label(22, Color(1, 1, 1, 0.8))
	_crosshair.text = "+"
	_crosshair.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chill_bar = _bar(Color("#6ad86a"))
	_hunger_bar = _bar(Color("#d8a24a"))
	_charge = _bar(Color("#ffe27a"))
	_gauge = NeedleGauge.new()
	_gauge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_gauge)
	_banner = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.1, 0.3, 0.9)
	sb.border_color = Color("#ffe27a")
	sb.border_width_top = 4
	sb.border_width_bottom = 4
	sb.set_content_margin_all(12)
	_banner.add_theme_stylebox_override("panel", sb)
	var bv := VBoxContainer.new()
	_banner.add_child(bv)
	_banner_title = _label(36, Color.WHITE, bv)
	_banner_sub = _label(20, Color("#ffe27a"), bv)
	_banner.visible = false
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_banner)
	_menu_layer = CanvasLayer.new()
	_menu_layer.layer = UILayers.PAUSE
	add_child(_menu_layer)
	_phone = MenuScreen.new()
	_pause = MenuScreen.new()
	_menu_layer.add_child(_phone)
	_menu_layer.add_child(_pause)
	_phone.build(_in, 1.0)
	_pause.build(_in, 1.0)
	_phone.closed.connect(_close_phone)
	_pause.closed.connect(_close_pause)


func _label(sz: int, col: Color, parent: Node = null) -> Label:
	var l := Label.new()
	l.set_meta(&"base_size", sz)
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	(parent if parent != null else _root).add_child(l)
	return l


func _bar(col: Color) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.max_value = 100.0
	var fill := StyleBoxFlat.new()
	fill.bg_color = col
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0, 0, 0, 0.6)
	bg.border_color = Color(1, 1, 1, 0.7)
	bg.set_border_width_all(2)
	b.add_theme_stylebox_override("fill", fill)
	b.add_theme_stylebox_override("background", bg)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(b)
	return b


## Fits the root to the world's rectangle and scales by height (ADR-0011 Proposed; Formula 5 later).
func _on_grid_changed(grid: RetroGrid) -> void:
	_root.position = Vector2(grid.used_rect.position)
	_root.size = Vector2(grid.used_rect.size)
	_scale = clampf(grid.used_rect.size.y / 720.0, 0.75, 3.0)
	for c in _root.get_children():
		_rescale(c)
	_rescale(_banner_title)
	_rescale(_banner_sub)
	var w := _root.size.x
	var h := _root.size.y
	var m := 18.0 * _scale
	_clock.position = Vector2(m, m)
	_cash.position = Vector2(m, m + 30 * _scale)
	_meters.position = Vector2(w - 330 * _scale, m)
	_chill_bar.position = Vector2(w - 330 * _scale, m + 28 * _scale)
	_chill_bar.size = Vector2(310 * _scale, 16 * _scale)
	_hunger_bar.position = Vector2(w - 330 * _scale, m + 88 * _scale)
	_hunger_bar.size = Vector2(310 * _scale, 16 * _scale)
	_carry.position = Vector2(m, h - 90 * _scale)
	_prompt.position = Vector2(0, h * 0.56)
	_prompt.size = Vector2(w, 40 * _scale)
	_message.position = Vector2(0, h - 60 * _scale)
	_message.size = Vector2(w, 40 * _scale)
	_center.position = Vector2(0, h * 0.18)
	_center.size = Vector2(w, 90 * _scale)
	_sub.position = Vector2(0, h * 0.18 + 84 * _scale)
	_sub.size = Vector2(w, 40 * _scale)
	_crosshair.position = Vector2(0, h * 0.5 - 16 * _scale)
	_crosshair.size = Vector2(w, 30 * _scale)
	_charge.size = Vector2(220 * _scale, 14 * _scale)
	_charge.position = Vector2(w * 0.5 - 110 * _scale, h * 0.5 + 30 * _scale)
	_gauge.size = Vector2(minf(w * 0.6, 760 * _scale), 44 * _scale)
	_gauge.position = Vector2(w * 0.5 - _gauge.size.x * 0.5, h * 0.62)
	_banner.position = Vector2(0, h * 0.70)
	_banner.custom_minimum_size = Vector2(w * 0.62, 0)
	for menu: MenuScreen in [_phone, _pause]:
		menu.area = Rect2(grid.used_rect)
		if menu.visible:
			menu.show_menu.call_deferred(menu.get_title(), menu.get_body(), menu.get_options())


func _rescale(c: Node) -> void:
	if c is Label and c.has_meta(&"base_size"):
		(c as Label).add_theme_font_size_override("font_size", int(int(c.get_meta(&"base_size")) * _scale))


# --- events (buffered where the banner needs this frame's follow-ons) -----------------

func _on_focus_changed(_p: int, verb: String, label: String) -> void:
	_prompt.text = "" if verb.is_empty() else "[E] %s%s" % [verb if verb.ends_with(" ") else verb + " ", label]


func _on_message(_p: int, text: String) -> void:
	_message.text = text
	_msg_t = float(_k["message_s"])


func _on_fish_bit(_p: int) -> void:
	_flash_t = 0.0


func _on_fish_landed(p: int, r: CatchResult) -> void:
	_pending_landed = r
	_pending_player = p
	_frame_events.clear()


func func_escaped(p: int) -> void:
	_on_message(p, "It got away!")


func _on_follow_on(_p: int, _e: StringName, _w: float, _t: bool, tag: StringName) -> void:
	_frame_events.append(tag)


func _on_pb(_p: int, _e: StringName, _w: float, _t: bool, _prev: float) -> void:
	_frame_events.append(&"pb")


func _on_let_go(p: int, _c: CatchResult, reason: StringName) -> void:
	if reason == &"stringer_full":
		_on_message(p, "Stringer full! Let it go. (Drop or sell your catch at home.)")


func _on_strain_unlocked(p: int, strain: StringName) -> void:
	_on_message(p, "UNLOCKED: The Guy can now get you %s (%s)!" % [_cat.display_name(strain), StrainCatalogue.TIER_NAMES[_cat.tier(strain)]])


func _on_rarity_completed(p: int, _pond: StringName, rarity: StringName) -> void:
	if rarity == &"epic" or rarity == &"legendary":
		_on_message(p, "All %s fish logged here!" % String(rarity).capitalize())


func _on_pond_completed(p: int, pond: StringName) -> void:
	_on_message(p, "%s complete! Every species logged. The next pond's picture is on the Map." % _fish.pond_name(pond))


func _on_warning(p: int, which: StringName) -> void:
	_on_message(p, "Getting late... midnight is coming." if which == &"getting_late" else "Last call! Head home before midnight.")


func _on_woke(p: int, _reason: StringName) -> void:
	_on_message(p, "Rise and shine. Day %d. Check The Drop Box for cash and deliveries." % _day.day_number)


func _on_yak_locked(p: int) -> void:
	_on_message(p, "YAK LOCKED! Next cast: Epic or Legendary.")


func _on_shade_checked(p: int, shaded: bool) -> void:
	if shaded:
		_on_message(p, "Sweet spot! Bites come faster in the shade.")


# --- tick -------------------------------------------------------------------------------

func tick(delta: float) -> void:
	var p := _s.local_player()
	_update_status(p)
	_update_fishing(p, delta)
	_update_banner(delta)
	_msg_t -= delta
	_message.modulate.a = clampf(_msg_t, 0.0, 1.0)
	_handle_screens(p)


func _update_status(p: int) -> void:
	var h := int(_day.time_of_day) % 24
	var mins := int(fmod(_day.time_of_day, 1.0) * 60.0)
	var ampm := "AM" if h < 12 else "PM"
	var h12 := h % 12
	_clock.text = "Day %d   %d:%02d %s   %s" % [_day.day_number, 12 if h12 == 0 else h12, mins, ampm, String(_day.phase).capitalize()]
	_cash.text = Economy.format_cents(_eco.cash(p))
	var st := _chill.chill_state(p)
	var strain := _chill.strain_in_effect(p)
	var chill_txt := ChillMeterSmoking.STATE_NAMES[st] + ("  (%s)" % _cat.display_name(strain) if strain != &"" else "")
	var hp := _hunger.phase(p)
	var hunger_txt := "Hunger" if hp == &"hunger" else ("MUNCHIES MAXED" if _hunger.is_maxed(p) else "Munchies")
	var dr := _hunger.drunk(p)
	if dr > 0.0:
		# The Drunk pips (Hunger UI Requirements): ten cans, shown only while Drunk is above 0.
		var full := int(ceil(dr / 10.0))
		hunger_txt += "     Drunk " + "■".repeat(full) + "□".repeat(maxi(0, 10 - full))
	_meters.text = "Chill: %s\n\n%s" % [chill_txt, hunger_txt]
	_chill_bar.value = _chill.meter(p)
	_hunger_bar.value = _hunger.hunger(p) if hp == &"hunger" else _hunger.munchies(p)
	(_hunger_bar.get_theme_stylebox("fill") as StyleBoxFlat).bg_color = Color("#d8a24a") if hp == &"hunger" else Color("#ff6a2a")
	var weed := 0
	for slot: Dictionary in _inv.cooler(p):
		if slot["kind"] == "strain":
			weed += int(slot["amount"])
	var chosen := _chill.chosen_strain(p)
	_carry.text = "Stringer %d/%d    Cooler: %.1f g weed, %d snacks%s" % [_inv.stringer(p).size(), _inv.stringer_slots(p), weed / 1000.0,
		_inv.cooler_food_count(p), ("    [R] %s" % _cat.display_name(chosen)) if chosen != &"" else ""]


func _update_fishing(p: int, delta: float) -> void:
	_charge.visible = _cast.state(p) == &"charging"
	_charge.value = _cast.charge(p) * 100.0
	_crosshair.visible = _in.context == &"gameplay"
	var fight := _needle.fight(p)
	_gauge.fight = fight
	_gauge.visible = not fight.is_empty()
	_gauge.queue_redraw()
	if not fight.is_empty():
		var r: CatchResult = fight["result"]
		var frac := clampf(float(fight["pulls"]) / maxf(1.0, float(fight["needed"])), 0.0, 1.0)
		_center.text = "FISH ON"
		_center.add_theme_color_override("font_color", Color.from_hsv(frac * 0.33, 0.9, 1.0))
		_sub.text = "Stop the needle on green (+1) or blue (+3)!   %s" % ("" if fight["last"] == &"" else "Last: %s" % String(fight["last"]).to_upper())
		_center.visible = true
		_sub.visible = true
		if r.is_junk:
			_sub.text += "  (feels light...)"
	elif _bite.state(p) == &"biting":
		_flash_t += delta
		_center.text = "FISH ON"
		_center.add_theme_color_override("font_color", Color("#ff4a3a") if int(_flash_t / float(_k["fish_on_flash_s"])) % 2 == 0 else Color.WHITE)
		_sub.text = "Hit the fish button NOW!"
		_center.visible = true
		_sub.visible = true
	elif _cast.state(p) == &"tangled":
		var tp := _cast.tangle_progress(p)
		_center.text = "TANGLED"
		_center.add_theme_color_override("font_color", Color("#ffb02a"))
		_sub.text = "Mash the fish button! %d / %d" % [tp.x, tp.y]
		_center.visible = true
		_sub.visible = true
	elif _cast.state(p) == &"waiting":
		_center.visible = false
		_sub.text = "Waiting for a bite...%s   (fish button to reel in)" % ("  in the shade" if _bite.last_shaded(p) else "")
		_sub.visible = true
	elif _chill.hold_fraction(p) > 0.0:
		_center.visible = false
		_sub.text = "Hitting it... %d%%" % int(_chill.hold_fraction(p) * 100.0)
		_sub.visible = true
	else:
		_center.visible = false
		_sub.visible = false


func _update_banner(delta: float) -> void:
	if _pending_landed != null:
		var r := _pending_landed
		_pending_landed = null
		var tags := ""
		if _frame_events.has(&"new"):
			tags += "  NEW!"
		if _frame_events.has(&"pb"):
			tags += "  PERSONAL BEST!"
		if r.is_trophy:
			tags += "  TROPHY!"
		if r.is_lost_legend:
			tags = "  LOST LEGEND" + tags
		if r.is_junk:
			_banner_title.text = _fish.display_name(r.entry)
			_banner_sub.text = "Junk. Well... it's something."
		else:
			_banner_title.text = "%s%s" % [_fish.display_name(r.entry), tags]
			_banner_sub.text = "%.2f lb   %s%s" % [r.weight_lb, String(r.rarity).replace("_", " ").capitalize(),
				"   (photographed and released)" if r.is_lost_legend else ""]
		_banner_rarity = r.rarity
		_banner_t = float(_k["banner_s"])
		_banner.visible = true
	if _banner_t > 0.0:
		_banner_t -= delta
		var col: Color = RARITY_COLOURS.get(_banner_rarity, Color.WHITE)
		if _banner_t > float(_k["banner_s"]) - 1.0:
			col = Color.from_hsv(fmod(Time.get_ticks_msec() / 400.0, 1.0), 0.7, 1.0)   # the catch's rainbow flash
		_banner_title.add_theme_color_override("font_color", col)
		_banner.modulate.a = clampf(_banner_t * 2.0, 0.0, 1.0)
		if _banner_t <= 0.0:
			_banner.visible = false


# --- phone (Unc's log) and pause -------------------------------------------------------

func _handle_screens(p: int) -> void:
	if _phone.visible:
		_phone.poll()
		if _in.pressed(&"phone"):
			_close_phone()
		return
	if _pause.visible:
		_pause.poll()
		if _in.pressed(&"pause"):
			_close_pause()
		return
	if _in.context != &"gameplay":
		return
	if _in.pressed(&"pause"):
		_open_pause()


func _open_phone(p: int) -> void:
	_in.set_context(&"phone")
	_phone.reset_index()
	_phone.show_menu("Unc's Fishing Log", _log_text(p), [{"label": "Ask Unc", "action": _ask_unc.bind(p)}, {"label": "Close", "action": _close_phone}])


func _log_text(p: int) -> String:
	var pond := _shade.pond_id()
	var lines: PackedStringArray = ["%s" % _fish.pond_name(pond)]
	for ri in 6:
		var ids := _fish.entries_of(pond, ri)
		for id: StringName in ids:
			var row := _log.row(p, id)
			var rname := String(FishDB.RARITIES[ri]).replace("_", " ").capitalize()
			if row.is_empty():
				lines.append("  %-12s  ???" % rname)
			else:
				lines.append("  %-12s  %s  x%d   best %.2f lb   sold %d" % [rname, _fish.display_name(id), int(row["count"]), float(row["best_lb"]), int(row["sold"])])
	var tier := _strains.highest_unlocked_tier(p, pond)
	lines.append("")
	lines.append("The Guy sells you: %s" % ("nothing yet (log all 3 Commons)" if tier == 0 else ", ".join(range(1, tier + 1).map(func(t: int) -> String: return _cat.display_name(_cat.of_pond(pond, t))))))
	return "\n".join(lines)


func _ask_unc(p: int) -> void:
	var tips: Array[String] = ["Shade's where the fish hide. Watch the trees as the sun moves.",
		"Drop your catch in The Drop Box before bed or it spoils.",
		"Sober, you'll only hook Commons. Log all three and The Guy will hook you up.",
		"Blue on the needle's worth three greens. Greedy's fine, missing isn't.",
		"Keep snacks in the Cooler. The Munchies come for everybody.",
		"Top Shelf to the max and one more hit... that's how you go YAK LOCKED."]
	_phone.show_menu("Unc says", "\"%s\"" % tips[_s.rng(&"audio").randi_range(0, tips.size() - 1)],
		[{"label": "Back to the log", "action": _open_phone.bind(p)}, {"label": "Close", "action": _close_phone}])


func _close_phone() -> void:
	_phone.visible = false
	_in.set_context(&"gameplay")


func _open_pause() -> void:
	_in.set_context(&"settings")
	_s.stop_time(&"settings")
	_pause.reset_index()
	var opts: Array = [{"label": "Resume", "action": _close_pause}]
	if _open_settings.is_valid():
		opts.append({"label": "Settings", "action": func() -> void:
			_pause.visible = false
			_s.resume_time(&"settings")
			_in.set_context(&"gameplay")
			_open_settings.call()})
	if _turn_and_burn.is_valid():
		opts.append({"label": "Turn & Burn (save, back to the menu)", "action": func() -> void:
			_pause.visible = false
			_s.resume_time(&"settings")
			_turn_and_burn.call()})
	opts.append({"label": "Quit game (saves first)", "action": _quit})
	_pause.show_menu("Paused", "Saves happen when you wake up, at Turn & Burn and when you quit.\n\nWASD move/paddle · Mouse look · E use\nHold Space cast · Space hook & stop the needle\nHold F smoke · R next strain · Q eat · Tab phone · Esc pause", opts)


func _close_pause() -> void:
	_pause.visible = false
	_s.resume_time(&"settings")
	_in.set_context(&"gameplay")


func _quit() -> void:
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
