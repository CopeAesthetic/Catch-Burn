class_name HudCatchBanner
extends Node
## HUD & Catch Banner (Presentation). Meters, cash, clock, stringer, the prompt, fishing cues
## (cast power, FISH ON, needle gauge, tangle), one message line, and the TV-broadcast catch banner.
## Owns no game value: reads modules by query and buffers this frame's events (ADR-0003 D4).
## Also hosts the pre-alpha phone (Unc's log + controls, Tab) and pause (Esc) screens.
## Layout per ADR-0011 (Proposed): one root fitted to the world's rectangle.

const RARITY_COLOURS: Dictionary = {&"common": Color("#d8d8d0"), &"uncommon": Color("#5ad85a"), &"rare": Color("#4a9aff"),
	&"epic": Color("#c25aff"), &"legendary": Color("#ffb02a"), &"lost_legend": Color("#ff5a8a"), &"junk": Color("#9a8a6a")}

var _banner_bottom: float = 500.0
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
var _chill_label: Label
var _hunger_label: Label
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
## Rule 13's co-op bed line, top centre under the warning place (Day, Night & Sleep AC-23).
var _bed: Label
## Rule 13: the latest warning raised while this player lay in bed, shown once on getting up in Night.
var _missed_warning: StringName = &""
var _phone: MenuScreen
var _pause: MenuScreen
var _menu_layer: CanvasLayer
var _scale: float = 1.0
var _line := MessageLine.new()
var _queue := BannerQueue.new()
var _showing: Dictionary = {}          # the banner on screen (rule 12); empty when the band is idle
var _show_t: float = 0.0               # seconds since it started (Formula 4's timeline)
var _frame_minor: Array = []           # this frame's unlock and milestone banners (held for the catch)
var _quips: Dictionary = {}
var _prev_quip: String = ""
## The fish a bump let go, until the catch_kept that follows it names what was kept.
var _bumped_name := ""
var _stringer_line: String = ""
var _strings: Dictionary = {}          # message ids by text, for rule 10's same-message check
## Every banner shown, oldest first: {kind, title, sub} (for tests and evidence).
var banner_log: Array = []
var _banner_rarity: StringName = &"common"
var _flash_t: float = 0.0
var _frame_events: Array = []   # this frame's catch follow-ons
var _pending_landed: CatchResult
var _frame_looks: PackedStringArray = []   # this landing's "New look:" lines (Cosmetics rule 14)
var _look_name: Callable = func(k: String) -> String: return k
var _pending_player: int = 0
var _hud_layer: CanvasLayer
var _turn_and_burn: Callable
var _open_settings: Callable


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("banner_hold_s", 2, 8).knob("minor_banner_hold_s", 1.5, 5).knob("banner_in_s", 0.1, 0.6) \
		.knob("banner_out_s", 0.1, 0.6).knob("banner_queue_max", 1, 6).knob("message_hold_s", 1.5, 5) \
		.knob("message_queue_max", 0, 4).knob("warning_hold_s", 2, 8).knob("fish_on_flash_s", 0.02, 1) \
		.knob("banner_max_width_frac", 0.30, 0.45).knob("prompt_dim_alpha", 0.3, 0.7)


## The prompt line: "[E] verb label", or while Refused with the owner's text "[E] label: text"
## (Interaction rule 9's states table). Empty when nothing is in focus.
static func prompt_text(verb: String, label: String, refused: bool, text: String) -> String:
	if verb.is_empty():
		return ""
	if refused and not text.is_empty():
		return "[E] %s" % (text if label.is_empty() else "%s: %s" % [label, text])
	return "[E] %s%s" % [verb if verb.ends_with(" ") else verb + " ", label]


func setup(session: Session, events: EventHub, input: SettingsInput, frame: RetroFrame, day: DayNightSleep,
		pc: PlayerController, inv: InventoryStorage, log: FishingLogUnc, strains: StrainsUnlockChain, eco: Economy,
		hunger: HungerMunchiesDrunk, chill: ChillMeterSmoking, cast: CastingTangle, bite: BiteTiming, needle: ReelInNeedle,
		fish: FishDB, gear: GearDB, catalogue: StrainCatalogue, shade: ShadeSweetSpots, knobs: Dictionary) -> void:
	_s = session; _ev = events; _in = input; _frame = frame; _day = day; _pc = pc; _inv = inv; _log = log
	_strains = strains; _eco = eco; _hunger = hunger; _chill = chill; _cast = cast; _bite = bite; _needle = needle
	_fish = fish; _gear = gear; _cat = catalogue; _shade = shade; _k = knobs
	_queue.max_waiting = int(knobs["banner_queue_max"])
	_line.max_queue = int(knobs["message_queue_max"])
	_build()
	frame.grid_changed.connect(_on_grid_changed)
	_on_grid_changed(frame.get_grid())
	events.focus_changed.connect(_on_focus_changed)
	events.prompt_refused.connect(_on_prompt_refused)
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
	events.player_state_changed.connect(_on_player_state)
	events.day_started.connect(func(_d: int) -> void: _missed_warning = &"")
	events.yak_locked.connect(_on_yak_locked)
	events.line_shade_checked.connect(_on_shade_checked)
	events.rarity_completed.connect(_on_rarity_completed)
	events.pond_completed.connect(_on_pond_completed)
	events.cosmetic_earned.connect(_on_cosmetic_earned)
	events.area_completed.connect(_on_area_completed)
	events.title_raised.connect(_on_title_raised)
	events.story_unlocked.connect(_on_story_unlocked)
	events.catch_kept.connect(func(p: int, c: CatchResult) -> void:
		if p != _s.local_player():
			return
		if _bumped_name != "":
			_stringer_line = "Let the %s go: kept your %s" % [_bumped_name, String(c.rarity).replace("_", " ").capitalize()]
			_bumped_name = ""
		else:
			_stringer_line = "On the stringer %d/%d" % [_inv.stringer(p).size(), _inv.stringer_slots(p)])
	events.capsized.connect(func(p: int) -> void: _post(p, "Over you go! Kayak's flipped.", 3))
	events.load_started.connect(func(_k2: StringName) -> void: _clear_queues())
	# Lost Legends UI Requirements: a result line on the raise; a hint line when a strain change or
	# sobering lapses it (none for reset or pond_changed: the overnight or the trip covers those).
	events.lost_legend_raised.connect(func(p: int, _pond: StringName) -> void:
		if p == _s.local_player():
			_post(p, "Something old just woke up down there...", 3))
	events.lost_legend_lapsed.connect(func(p: int, reason: StringName) -> void:
		if p == _s.local_player() and reason in [&"strain_changed", &"sobered"]:
			_post(p, "...and it's gone back to sleep.", 4))


## Rule 11's quips by set ("common" .. "legendary", "junk", "lost_legend"): [{id, text}].
func set_quips(quips: Dictionary) -> void:
	_quips = quips


## Rule 5: hiding the HUD empties both queues.
func _clear_queues() -> void:
	_line.clear()
	_queue.clear()
	_frame_minor.clear()
	_showing = {}
	if _banner != null:
		_banner.visible = false


func is_shown() -> bool:
	return _hud_layer.visible


## Hides or shows the whole HUD (the main menu and intro hide it).
func set_shown(on: bool) -> void:
	_hud_layer.visible = on
	if not on:
		_clear_queues()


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
	_chill_label = _label(18, Color(1, 1, 1))
	_hunger_label = _label(18, Color(1, 1, 1))
	_carry = _label(18, Color(1, 1, 1))
	_prompt = _label(24, Color("#ffe27a"))
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message = _label(20, Color(1, 1, 1))
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_center = _label(64, Color("#ff4a3a"))
	_center.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub = _label(22, Color(1, 1, 1))
	_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_bed = _label(20, Color("#ffe27a"))
	_bed.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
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
	_chill_bar.position = Vector2(w - 330 * _scale, m + 28 * _scale)
	_chill_bar.size = Vector2(310 * _scale, 16 * _scale)
	_hunger_bar.position = Vector2(w - 330 * _scale, m + 88 * _scale)
	_hunger_bar.size = Vector2(310 * _scale, 16 * _scale)
	_chill_label.position.y = m
	_hunger_label.position.y = m + 58 * _scale
	_place_meter_label(_chill_label, _chill_bar)
	_place_meter_label(_hunger_label, _hunger_bar)
	_carry.position = Vector2(m, h - 90 * _scale)
	_prompt.position = Vector2(0, h * 0.56)
	_prompt.size = Vector2(w, 40 * _scale)
	_message.position = Vector2(0, h - 60 * _scale)
	_message.size = Vector2(w, 40 * _scale)
	_center.position = Vector2(0, h * 0.18)
	_center.size = Vector2(w, 90 * _scale)
	_sub.position = Vector2(0, h * 0.18 + 84 * _scale)
	_sub.size = Vector2(w, 40 * _scale)
	_bed.position = Vector2(0, m + 64 * _scale)
	_bed.size = Vector2(w, 30 * _scale)
	_crosshair.position = Vector2(0, h * 0.5 - 16 * _scale)
	_crosshair.size = Vector2(w, 30 * _scale)
	_charge.size = Vector2(220 * _scale, 14 * _scale)
	_charge.position = Vector2(w * 0.5 - 110 * _scale, h * 0.5 + 30 * _scale)
	_gauge.size = Vector2(minf(w * 0.6, 760 * _scale), 44 * _scale)
	_gauge.position = Vector2(w * 0.5 - _gauge.size.x * 0.5, h * 0.62)
	# Rule 11: anchored left, capped at banner_max_width_frac of the width; it grows upward from
	# above the stringer line, never over the cues below it.
	var bw := w * float(_k.get("banner_max_width_frac", 0.40))
	for l: Label in [_banner_title, _banner_sub]:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(bw - 24 * _scale, 0)
	_banner.custom_minimum_size = Vector2(bw, 0)
	_banner.size = Vector2(bw, 0)
	_banner_bottom = h - 100 * _scale
	_place_banner()
	for menu: MenuScreen in [_phone, _pause]:
		menu.area = Rect2(grid.used_rect)
		if menu.visible:
			menu.show_menu.call_deferred(menu.get_title(), menu.get_body(), menu.get_options())


func _rescale(c: Node) -> void:
	if c is Label and c.has_meta(&"base_size"):
		(c as Label).add_theme_font_size_override("font_size", int(int(c.get_meta(&"base_size")) * _scale))


# --- events (buffered where the banner needs this frame's follow-ons) -----------------

var _focus := ["", "", false, ""]   # verb, label, refused, text


func _on_focus_changed(_p: int, verb: String, label: String) -> void:
	_focus[0] = verb
	_focus[1] = label
	_show_prompt()


func _on_prompt_refused(_p: int, refused: bool, text: String) -> void:
	_focus[2] = refused
	_focus[3] = text
	_show_prompt()


func _show_prompt() -> void:
	_prompt.text = prompt_text(_focus[0], _focus[1], _focus[2], _focus[3])
	_prompt.modulate.a = float(_k["prompt_dim_alpha"]) if bool(_focus[2]) else 1.0


func _on_message(p: int, text: String) -> void:
	_post(p, text, 3)


## Rules 9-10: posts a line at [param priority] (1 Warning .. 4 Hint). [param hold] below 0 uses
## message_hold_s. The text is its id, so the same line from two systems is one message.
func _post(_p: int, text: String, priority: int, hold: float = -1.0) -> void:
	_line.post(text, text, priority, float(_k["message_hold_s"]) if hold < 0.0 else hold)
	_message.text = _line.tick(0.0)


func _on_fish_bit(_p: int) -> void:
	_flash_t = 0.0


func _on_fish_landed(p: int, r: CatchResult) -> void:
	# The Fishing Log hears fish_landed first and has already raised this landing's follow-ons
	# (entry_logged, personal_best_set, cosmetic_earned); they are cleared once the banner uses them.
	_pending_landed = r
	_pending_player = p


func func_escaped(p: int) -> void:
	_post(p, "It got away.", 3, 1.5)


func _on_follow_on(_p: int, _e: StringName, _w: float, _t: bool, tag: StringName) -> void:
	_frame_events.append(tag)


func _on_pb(_p: int, _e: StringName, _w: float, _t: bool, _prev: float) -> void:
	_frame_events.append(&"pb")


func _on_let_go(p: int, _c: CatchResult, reason: StringName) -> void:
	if p != _s.local_player():
		return
	if reason == &"stringer_full":
		_stringer_line = "Stringer full: let it go"
	elif reason == &"bumped":
		_bumped_name = _fish.display_name(_c.entry)   # rule 11: catch_kept follows with the kept catch


func _on_strain_unlocked(p: int, strain: StringName) -> void:
	_minor(p, &"unlock", "New at The Guy: %s" % _cat.display_name(strain), StrainCatalogue.TIER_NAMES[_cat.tier(strain)])


## Rule 12: an unlock or milestone banner, held with this frame's landing so the catch goes first.
func _minor(p: int, kind: StringName, title: String, sub_text: String, key: String = "") -> void:
	if p != _s.local_player():
		return
	_frame_minor.append({"kind": kind, "title": title, "sub": sub_text, "key": key})


func _on_area_completed(p: int, area: StringName) -> void:
	_minor(p, &"milestone", "%s complete!" % _fish.area_name(area), "Every fish in the area logged.", "area:" + String(area))


func _on_title_raised(p: int, _step: int) -> void:
	_minor(p, &"milestone", "Unc calls you %s now" % _log.title_name(p), "")


func _on_story_unlocked(p: int, story: StringName) -> void:
	var title := String(story)
	for st: Dictionary in _log.stories(p):
		if String(st["id"]) == String(story):
			title = String(st["title"])
	_minor(p, &"milestone", "Unc has a story: %s" % title, "Ask him on the phone.")


func _on_rarity_completed(p: int, _pond: StringName, rarity: StringName) -> void:
	_minor(p, &"milestone", "All %ss logged" % String(rarity).capitalize(), _fish.pond_name(_pond))


func _on_pond_completed(p: int, pond: StringName) -> void:
	_minor(p, &"milestone", "%s complete!" % _fish.pond_name(pond), "Every species logged. The next pond's picture is on the Map.", "pond:" + String(pond))


## Cosmetics: how a look's name is read ("New look: [name]").
func set_look_names(names: Callable) -> void:
	_look_name = names


## Cosmetics rule 14: a new look rides on the banner of the event that earned it, never one of its
## own: a landing's mount, photo or set piece on the catch banner, a pond's or area's piece on that
## milestone's line.
func _on_cosmetic_earned(p: int, key: StringName) -> void:
	var name := String(_look_name.call(String(key)))
	var k := String(key)
	if not (k.begins_with("pond:") or k.begins_with("area:")):
		_frame_looks.append(name)   # mounts, photos and set pieces are only ever earned by a landing
		return
	# The pond's or area's own milestone banner carries it, and then ranks as an unlock.
	for b: Dictionary in _frame_minor:
		if String(b.get("key", "")) == k:
			b["sub"] = String(b["sub"]) + ("\n" if not String(b["sub"]).is_empty() else "") + "New look: " + name
			b["look"] = true
			return
	_minor(p, &"milestone", "New look: " + name, "", k)
	_frame_minor[-1]["look"] = true


func _on_warning(p: int, which: StringName) -> void:
	if _pc.in_bed(p):
		_missed_warning = which   # rule 13: not shown in bed; the latest is kept for getting up
		return
	_show_warning(p, which)


## Rule 13: getting up out of bed during Night shows the latest missed warning once.
func _on_player_state(p: int, st: StringName) -> void:
	if p != _s.local_player() or st == &"in_bed" or _missed_warning == &"":
		return
	if _day.is_night():
		_show_warning(p, _missed_warning)
	_missed_warning = &""


func _show_warning(p: int, which: StringName) -> void:
	_post(p, "Getting late... midnight is coming." if which == &"getting_late" else "Last call! Back to the shack before midnight.", 1, float(_k["warning_hold_s"]))


func _on_woke(p: int, _reason: StringName) -> void:
	_on_message(p, "Rise and shine. Day %d. Check The Drop Box for cash and deliveries." % _day.day_number)


func _on_yak_locked(p: int) -> void:
	_on_message(p, "YAK LOCKED! Next cast: Epic or Legendary.")


func _on_shade_checked(p: int, shaded: bool) -> void:
	if shaded:
		_post(p, "Sweet spot! Bites come faster in the shade.", 4)


# --- tick -------------------------------------------------------------------------------

func tick(delta: float) -> void:
	var p := _s.local_player()
	_update_status(p)
	_bed.text = HudText.bed_line(_day.bed_party())
	_update_fishing(p, delta)
	_update_banner(delta)
	_message.text = _line.tick(delta)
	_message.modulate.a = clampf(_line.time_left() / 0.4, 0.0, 1.0)
	_handle_screens(p)


func _place_meter_label(label: Label, bar: ProgressBar) -> void:
	label.position.x = HudText.meter_label_x(label.get_minimum_size().x, bar.position.x, bar.size.x)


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
	_chill_label.text = "Chill: " + chill_txt
	_hunger_label.text = hunger_txt
	_place_meter_label(_chill_label, _chill_bar)
	_place_meter_label(_hunger_label, _hunger_bar)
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
	# End of the frame: the landing's catch banner first, then its unlock and milestone banners in
	# arrival order (rule 12). A catch that starts at once on an idle band takes no queue slot.
	if _pending_landed != null:
		var cb := _catch_banner(_pending_landed)
		_pending_landed = null
		_frame_looks.clear()
		_frame_events.clear()
		_stringer_line = ""
		if _showing.is_empty() and _queue.waiting.is_empty():
			_start(cb)
		else:
			_queue.push(cb)
	for m: Dictionary in _frame_minor:
		_queue.push(m)
	_frame_minor.clear()
	if _showing.is_empty() and not _queue.waiting.is_empty():
		_start(_queue.pop())
	if _showing.is_empty():
		return
	_show_t += delta
	var total := BannerQueue.total_s(_showing, _k)
	var t_in := float(_k["banner_in_s"])
	var t_out := float(_k["banner_out_s"])
	var a := 1.0
	if _show_t < t_in:
		a = _show_t / t_in
	elif _show_t > total - t_out:
		a = (total - _show_t) / t_out
	_banner.modulate.a = clampf(a, 0.0, 1.0)
	var col: Color = RARITY_COLOURS.get(_showing.get("rarity", &""), Color.WHITE)
	if _showing.get("kind", &"") == &"catch" and _show_t < 1.0 and not _showing.has("junk"):
		col = Color.from_hsv(fmod(Time.get_ticks_msec() / 400.0, 1.0), 0.7, 1.0)   # the catch's rainbow flash
	_banner_title.add_theme_color_override("font_color", col)
	if _show_t >= total:
		_showing = {}
		_banner.visible = false


func _place_banner() -> void:
	_banner.reset_size()
	_banner.position = Vector2(0, _banner_bottom - _banner.size.y)


func _start(b: Dictionary) -> void:
	_showing = b
	_show_t = 0.0
	_banner_title.text = String(b["title"])
	_banner_sub.text = String(b["sub"])
	_banner.visible = true
	_banner.modulate.a = 0.0
	_place_banner.call_deferred()
	banner_log.append({"kind": b["kind"], "title": b["title"], "sub": b["sub"]})


## Rule 11: the catch banner for one landing.
func _catch_banner(r: CatchResult) -> Dictionary:
	var tags := ""
	if _frame_events.has(&"new"):
		tags += "  NEW!"
	if _frame_events.has(&"pb"):
		tags += "  PB!"
	if r.is_trophy:
		tags += "  TROPHY!"
	var b := {"kind": &"catch", "rarity": &"junk" if r.is_junk else r.rarity}
	var set_name := "junk" if r.is_junk else String(r.rarity)
	var quip := HudText.pick_quip(_quips, set_name, _prev_quip, _s.rng(&"audio").randf() if _s.rng(&"audio") != null else 0.0)
	if not quip.is_empty():
		_prev_quip = String(quip["id"])
	var lines: PackedStringArray = []
	if r.is_junk:
		b["junk"] = true
		b["title"] = "%s   JUNK" % _fish.display_name(r.entry)
	else:
		var ri := FishDB.RARITIES.find(r.rarity)
		var word := "LOST LEGEND" if r.is_lost_legend else String(r.rarity).to_upper()
		var pips := "" if r.is_lost_legend else "●".repeat(clampi(ri + 1, 1, 5))
		b["title"] = "%s%s" % [_fish.display_name(r.entry), tags]
		lines.append("%s   %s %s" % [HudText.weight_text(r.weight_lb), word, pips])
	if not quip.is_empty():
		lines.append(String(quip["text"]))
	if r.is_lost_legend:
		lines.append("Photographed and released")
	elif not _stringer_line.is_empty():
		lines.append(_stringer_line)
	for look in _frame_looks:
		lines.append("New look: " + look)
	b["sub"] = "\n".join(lines)
	return b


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
