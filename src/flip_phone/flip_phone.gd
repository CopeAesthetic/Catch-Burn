class_name FlipPhone
extends Node
## Flip Phone & FishMail (Presentation; design/gdd/flip-phone-fishmail.md). The in-play menu: a 2008
## clamshell opened with `phone` anywhere, world still running. Home (clock, cash, unread, box icon),
## Speed Dial (six contacts, each the front end of the system that owns its rules), Texts (an
## in-memory inbox per player that buzzes and peeks), the Menu page, and the FishMail desk skin at
## the shack Computer. The phone decides nothing: shared-state changes are GameCommands (rule 5).

## Speed Dial in the brief's order (rule 7).
const CONTACTS: Array[Dictionary] = [
	{"id": &"guy", "name": "The Guy"}, {"id": &"jimmy", "name": "Jimmy"}, {"id": &"joe", "name": "Joe"},
	{"id": &"jane", "name": "Jane"}, {"id": &"unc", "name": "Unc"}, {"id": &"jordan", "name": "Jordan (Homie)"},
]
## Vertical Slice voicemail lines (rule 14), until a system registers the contact's page.
const VOICEMAIL := {
	&"joe": "\"Joe's Charters. I'm up in the air. Leave it at the beep.\"",
	&"jane": "\"Yo Puff Delivery, this is Jane. Shop's not open yet, babe.\"",
	&"jordan": "\"Yo it's Jordan. Can't come fish right now. Hit me later.\"",
}
const LCD_BG := Color("#DCE8EE")
const LCD_INK := Color("#1B2A33")
const PHONE_SILVER := Color("#A9B0B5")

var _picture_bought: Callable = func(_pond: StringName) -> bool: return true
var _legends: LostLegends
var _s: Session
var _ev: EventHub
var _in: SettingsInput
var _day: DayNightSleep
var _eco: Economy
var _inv: InventoryStorage
var _dd: DeliveriesDropBox
var _strains: StrainsUnlockChain
var _cat: StrainCatalogue
var _fish: FishDB
var _log: FishingLogUnc
var _shade: ShadeSweetSpots
var _k: Dictionary
var _tips: Array = []
var _menu: MenuScreen
var _peek: PanelContainer
var _peek_label: Label
var _pages: Dictionary = {}          # contact id -> Callable(player) -> {title, body, options}
var _turn_and_burn: Callable
var _open_settings: Callable
var _hud_shown: Callable              # () -> bool

var _player: int = 0
var _skin: StringName = &"phone"
var _stack: Array = []                # [page, arg] pairs; the last is shown
var _msg: String = ""
var _sel: Dictionary = {}
var _steps: int = 1
var _conc := false   # The Guy's order form: concentrate when true
var _inbox: Dictionary = {}           # player -> Array of texts
var _next_text_id: int = 0
var _peeks: Array = []                # [{sender, words}] (Formula 3)
var _peek_t: float = 0.0
var _junk: Dictionary = {}            # player -> {count, nudged_day} (Formula 2)


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("guy_nudge_junk_count", 1, 10).knob("peek_hold_s", 1.5, 6.0).knob("peek_slide_s", 0.1, 0.5) \
		.knob("peek_queue_max", 2, 5).knob("inbox_cap", 10, 100).knob("order_max_steps", 1, 100).knob("request_timeout_s", 2.0, 15.0)


func setup(session: Session, events: EventHub, input: SettingsInput, frame: RetroFrame, day: DayNightSleep, eco: Economy,
		inv: InventoryStorage, deliveries: DeliveriesDropBox, strains: StrainsUnlockChain, catalogue: StrainCatalogue,
		fish: FishDB, log: FishingLogUnc, shade: ShadeSweetSpots, interaction: Interaction, help_tips: Array, knobs: Dictionary) -> void:
	_s = session; _ev = events; _in = input; _day = day; _eco = eco; _inv = inv; _dd = deliveries; _strains = strains
	_cat = catalogue; _fish = fish; _log = log; _shade = shade; _k = knobs; _tips = help_tips
	var layer := CanvasLayer.new()
	layer.layer = UILayers.SCREENS
	add_child(layer)
	_menu = MenuScreen.new()
	layer.add_child(_menu)
	_menu.build(input, 0.8, 420.0)
	_menu.closed.connect(_back)
	_menu.max_rows = 9
	frame.grid_changed.connect(func(g: RetroGrid) -> void: _menu.area = Rect2(g.used_rect))
	_menu.area = Rect2(frame.get_grid().used_rect)
	_build_peek(layer)
	interaction.register_owner(&"computer", func(_p: int, _id: StringName) -> Dictionary: return {"usable": true, "verb": "Check ", "label": "FishMail"},
		func(p: int, _id: StringName) -> void: open(p, &"fishmail"))
	events.overnight_started.connect(func(_r: StringName) -> void: force_close())
	events.load_started.connect(func(_k2: StringName) -> void: force_close())
	events.blacked_out.connect(func(_p: int) -> void: force_close())
	events.message_posted.connect(_on_message)
	events.stash_changed.connect(func(_p: int) -> void: _redraw_soon())
	events.cash_changed.connect(func(_p: int, _c: int, _d: int, _r: StringName) -> void: _redraw_soon())
	events.rarity_completed.connect(_on_rarity_completed)
	events.pond_completed.connect(func(p: int, pond: StringName) -> void:
		send_text(p, &"unc", "Every fish in %s. Your grandpa would've cried." % _fish.pond_name(pond)))
	events.area_completed.connect(func(p: int, area: StringName) -> void:
		var words := "The whole %s, logged. Now go see Joe." % String(area).replace("_", " ").capitalize()
		if _legends != null:
			# Rule 21 / Lost Legends rule 11: one text, the "they're awake" riddles riding on it.
			var lines: PackedStringArray = [words, "And kid... they're awake."]
			for id: String in _legends.legend_riddle_ids(area):
				lines.append(_legends.riddle_text(id))
			words = "\n".join(lines)
		send_text(p, &"unc", words))
	events.story_unlocked.connect(func(p: int, _story: StringName) -> void: send_text(p, &"unc", "Got a story for ya."))
	events.title_raised.connect(func(p: int, _step: int) -> void: send_text(p, &"unc", "Folks are talkin' about you, kid."))
	events.strain_unlocked.connect(func(p: int, strain: StringName) -> void:
		send_text(p, &"guy", "Yo. Got that %s now. Hit me up." % _cat.display_name(strain), &"guy"))
	events.fish_landed.connect(_on_fish_landed)
	events.woke_in_bed.connect(_on_woke)
	events.day_started.connect(func(_d: int) -> void:
		for p: int in _junk:
			_junk[p]["count"] = 0)


## Systems built later give a contact its live page (Joe: Travel; Jane: Shop; Jordan: Multiplayer).
func register_contact_page(contact: StringName, builder: Callable) -> void:
	_pages[contact] = builder


## Main gives the Menu page its Turn & Burn and Settings, and the HUD's shown state for peeks.
func set_menu_actions(turn_and_burn: Callable, open_settings: Callable, hud_shown: Callable) -> void:
	_turn_and_burn = turn_and_burn
	_open_settings = open_settings
	_hud_shown = hud_shown


## Lost Legends (rule 11): riddles on the area text, and the key strain for Ask Unc.
## Ask Unc's request (Fishing Log rule 11): true when [param pond]'s next pond's picture is
## bought, or the pond has no next pond.
func set_picture_bought(query: Callable) -> void:
	_picture_bought = query


func set_legends(legends: LostLegends) -> void:
	_legends = legends


func is_open() -> bool:
	return not _stack.is_empty()


## Redraws the current page (a registered contact page's state changed).
func refresh() -> void:
	_redraw_soon()


## Opens the one-line Confirm modal (rule 4: focus on Confirm) over the current page.
func confirm(text: String, yes: Callable, default_yes: bool = true) -> void:
	_go(&"confirm", {"text": text, "yes": yes, "default_yes": default_yes})


## Shows one line on the current page's message line (a refusal).
func say(text: String) -> void:
	_msg = text
	_redraw_soon()


# --- Formulas (pure) --------------------------------------------------------------------

## Formula 1: "4:40 PM" from in-game hours.
static func clock_text(time_of_day: float) -> String:
	var m := int(floor(time_of_day * 60.0 + 1e-4))
	var h24 := m / 60
	var mm := m % 60
	var h12 := ((h24 + 11) % 12) + 1
	return "%d:%02d %s" % [h12, mm, "AM" if (h24 % 24) < 12 else "PM"]


## Formula 1's day line.
static func day_text(day_number: int) -> String:
	return "Day 9,999+" if day_number > 9999 else "Day %d" % day_number


## Formula 4: adds [param text] to [param inbox], removing the oldest read text (else the oldest) when full.
static func push_capped(inbox: Array, text: Dictionary, cap: int) -> void:
	if inbox.size() >= cap:
		var drop := 0
		for i in inbox.size():
			if bool(inbox[i]["read"]):
				drop = i
				break
		inbox.remove_at(drop)
	inbox.append(text)


## Formula 2 as one step: a qualifying junk landing. Returns {count, nudged_day, nudge}.
static func junk_step(count: int, nudged_day: int, day_number: int, threshold: int) -> Dictionary:
	if nudged_day == day_number:
		return {"count": count, "nudged_day": nudged_day, "nudge": false}
	count += 1
	if count >= threshold:
		return {"count": 0, "nudged_day": day_number, "nudge": true}
	return {"count": count, "nudged_day": nudged_day, "nudge": false}


# --- Opening, closing, navigation (rules 1-4) -------------------------------------------

## Opens the phone for [param p]: &"phone" lands on Home, &"fishmail" on the inbox, &"menu" on Menu.
func open(p: int, how: StringName) -> void:
	_player = p
	_skin = &"fishmail" if how == &"fishmail" else &"phone"
	_style()
	_stack = [[&"texts" if how == &"fishmail" else (&"menu" if how == &"menu" else &"home"), null]]
	_msg = ""
	_sel.clear()
	_peeks.clear()
	_peek.visible = false
	_in.set_context(&"phone")
	_menu.reset_index()
	_sound("phone_open")
	_redraw()


func close() -> void:
	if _stack.is_empty():
		return
	_stack.clear()
	_menu.visible = false
	_sound("phone_close")
	if _in.context == &"phone":
		_in.set_context(&"gameplay")


## A forced exit (rule 2): closes at once, sends nothing.
func force_close() -> void:
	if _stack.is_empty():
		return
	_stack.clear()
	_menu.visible = false
	if _in.context == &"phone":
		_in.set_context(&"gameplay")


func _go(page: StringName, arg: Variant = null) -> void:
	_stack.append([page, arg])
	_msg = ""
	_sel.clear()
	_menu.reset_index()
	_redraw()


func _back() -> void:
	if _stack.size() <= 1:
		close()
		return
	_stack.pop_back()
	_msg = ""
	_sel.clear()
	_menu.reset_index()
	_redraw()


func tick(delta: float) -> void:
	if not _stack.is_empty():
		_menu.poll()
		if _in.pressed(&"phone") and not _stack.is_empty():
			close()
	elif _in.context == &"gameplay" and _in.pressed(&"phone"):
		open(_s.local_player(), &"phone")
	_tick_peek(delta)


func _style() -> void:
	if _skin == &"fishmail":
		_menu.anchor = &"center"
		_menu.flat_rows = true
		_menu.set_style(Color("#eef1f5"), Color("#3a5a9a"), Color("#1a3a7a"), Color("#222a33"), Color("#1a56c8"), 2)
	else:
		_menu.anchor = &"bottom_right"
		_menu.flat_rows = true
		_menu.set_style(LCD_BG, PHONE_SILVER, LCD_INK, LCD_INK, Color("#0b4f9c"), 14)


func _redraw_soon() -> void:
	if not _stack.is_empty():
		_redraw.call_deferred()


func _on_message(p: int, text: String) -> void:
	if not _stack.is_empty() and p == _player:
		_msg = text
		_redraw_soon()


func _sound(id: String) -> void:
	if MenuScreen.sound_hook.is_valid():
		MenuScreen.sound_hook.call(id)


func _status_line() -> String:
	var p := _player
	var unread := unread_count(p)
	var box := "   [Box]" if _dd.has_pending(p) else ""
	return "%s   %s   %s   ✉ %d%s" % [clock_text(_day.time_of_day), day_text(_day.day_number), Economy.format_cents(_eco.cash(p)), unread, box]


func _show(title: String, body: String, opts: Array, focus: int = -1) -> void:
	var text := _status_line()
	if not body.is_empty():
		text += "\n" + body
	if not _msg.is_empty():
		text += "\n» " + _msg
	if _skin == &"fishmail":
		title = "FishMail  ·  " + title
	_menu.show_menu(title, text, opts)
	if focus >= 0:
		_menu.set_index(focus)
		_menu.show_menu(title, text, opts)


func _redraw() -> void:
	if _stack.is_empty():
		return
	var top: Array = _stack.back()
	var page: StringName = top[0]
	match page:
		&"home":
			_draw_home()
		&"speed_dial":
			_draw_speed_dial()
		&"contact":
			_draw_contact(top[1])
		&"guy_order":
			_draw_guy_order(top[1])
		&"texts":
			_draw_texts()
		&"thread":
			_draw_thread(top[1])
		&"menu":
			_draw_menu()
		&"weather":
			_draw_weather()
		&"confirm":
			_draw_confirm(top[1])
		&"story":
			_show("Unc's story", String(top[1]), [{"label": "Back", "action": _back}])


func _back_opt() -> Dictionary:
	return {"label": "Back", "action": _back}


# --- Home, Speed Dial, Menu (rules 6-7, 15-17) -------------------------------------------

func _draw_home() -> void:
	_show("Home", "", [
		{"label": "Speed Dial", "action": _go.bind(&"speed_dial")},
		{"label": "Texts (%d)" % unread_count(_player), "action": _go.bind(&"texts")},
		{"label": "Menu", "action": _go.bind(&"menu")},
		{"label": "Close", "action": close},
	])


func _draw_speed_dial() -> void:
	var opts: Array = []
	for i in CONTACTS.size():
		var c: Dictionary = CONTACTS[i]
		var badge := unread_from(_player, c["id"])
		opts.append({"label": "%d  %s%s" % [i + 1, c["name"], "  ✉%d" % badge if badge > 0 else ""], "action": _dial.bind(c["id"])})
	opts.append(_back_opt())
	_show("Speed Dial", "", opts)


func _dial(contact: StringName) -> void:
	_sound("phone_ring")
	_mark_read(_player, contact)
	_go(&"contact", contact)


func _draw_menu() -> void:
	var opts: Array = []
	if _turn_and_burn.is_valid():
		opts.append({"label": "Turn & Burn", "action": _go.bind(&"confirm", {"text": "Save and quit to the main menu?", "yes": _do_turn_and_burn, "default_yes": false})})
	if _open_settings.is_valid():
		opts.append({"label": "Tackle-box (Settings)", "action": func() -> void:
			force_close()
			_open_settings.call()})
	opts.append({"label": "Weather Report", "action": _go.bind(&"weather")})
	opts.append(_back_opt())
	_show("Menu", "", opts, 1 if opts.size() > 2 else -1)


func _do_turn_and_burn() -> void:
	force_close()
	_turn_and_burn.call()


func _draw_weather() -> void:
	var lines: PackedStringArray = []
	for a: StringName in _in.rebindable_actions():
		var b2 := _in.binding_text(a, 1)
		lines.append("%s: %s%s" % [String(a).replace("_", " ").capitalize(), _in.binding_text(a, 0), (" / " + b2) if not b2.is_empty() and b2 != "—" else ""])
	lines.append("")
	for t: Variant in _tips:
		lines.append("• " + String(t))
	_show("Weather Report", "\n".join(lines), [_back_opt()])


func _draw_confirm(c: Dictionary) -> void:
	var yes: Callable = c["yes"]
	var opts := [{"label": "Confirm", "action": func() -> void:
		_stack.pop_back()
		yes.call()
		_redraw()}, {"label": "Not yet", "action": _back}]
	_show("Confirm", String(c["text"]), opts, 0 if bool(c.get("default_yes", true)) else 1)


# --- Contacts (rules 8-14) ---------------------------------------------------------------

func _draw_contact(contact: StringName) -> void:
	var newest := _newest_text(_player, contact)
	match contact:
		&"guy":
			_draw_guy(newest)
			return
		&"jimmy":
			_draw_jimmy(newest)
			return
		&"unc":
			_draw_unc(newest)
			return
	if _pages.has(contact):
		var page: Dictionary = (_pages[contact] as Callable).call(_player)
		var opts: Array = page.get("options", [])
		opts.append(_back_opt())
		_show(String(page.get("title", _contact_name(contact))), _with_newest(newest, String(page.get("body", ""))), opts)
		return
	_show(_contact_name(contact), "[voicemail]\n" + String(VOICEMAIL.get(contact, "...")), [_back_opt()])


func _with_newest(newest: String, body: String) -> String:
	return ("✉ " + newest + "\n" + body) if not newest.is_empty() else body


func _contact_name(contact: StringName) -> String:
	for c: Dictionary in CONTACTS:
		if c["id"] == contact:
			return c["name"]
	return String(contact)


## The Guy (rule 8): the catalogue, current pond first; order and cancel.
func _draw_guy(newest: String) -> void:
	var p := _player
	var here := _shade.pond_id()
	var step := _eco.order_step_mg()
	var opts: Array = []
	var focus := -1
	var ponds: Array[StringName] = [here]
	for pond: StringName in _fish.pond_ids():
		if pond != here and _strains.highest_unlocked_tier(p, pond) > 0:
			ponds.append(pond)
	for pond: StringName in ponds:
		var top := _strains.highest_unlocked_tier(p, pond)
		for t in range(1, 4):
			var s := _cat.of_pond(pond, t)
			if s == &"":
				continue
			if _strains.can_buy(p, s):
				if focus < 0:
					focus = opts.size()
				opts.append({"label": "%s · %s — %s / %s g" % [_cat.display_name(s), StrainCatalogue.TIER_NAMES[t], Economy.format_cents(_eco.strain_price(s, step)), PackPlan.grams_text(step)],
					"action": _open_order.bind(s)})
			elif pond == here and t == top + 1:
				var rar := FishDB.RARITIES[t - 1]
				var ids := _fish.entries_of(pond, t - 1)
				var logged := _log.logged_set(p, pond)
				var n := ids.filter(func(id: StringName) -> bool: return logged.has(id)).size()
				opts.append({"label": "??? — log every %s here (%d/%d)" % [String(rar).capitalize(), n, ids.size()], "action": func() -> void: pass, "enabled": false})
	var orders := _dd.orders_for(p)
	for i in orders.size():
		var o: Dictionary = orders[i]
		if not o.has("strain"):
			continue
		var txt := "%s g %s" % [PackPlan.grams_text(int(o["mg"])), _cat.display_name(StringName(String(o["strain"])))]
		opts.append({"label": "On its way tonight: %s  [Cancel]" % txt, "action": _go.bind(&"confirm", {"text": "Cancel %s for a full refund?" % txt,
			"yes": func() -> void: _s.request(GameCommand.make(&"cancel_order", p, {"index": i}))})})
	opts.append(_back_opt())
	_show("The Guy", _with_newest(newest, "Cash %s" % Economy.format_cents(_eco.cash(p))), opts, focus)


func _open_order(strain: StringName) -> void:
	_steps = 1
	_conc = false
	_go(&"guy_order", strain)


func _draw_guy_order(base: StringName) -> void:
	var strain := StrainCatalogue.kind_id(base, &"concentrate" if _conc else &"flower")
	var step := _eco.order_step_mg()
	var mg := _steps * step
	var price := _eco.strain_price(strain, mg)
	var flip := func() -> void:
		_conc = not _conc
		_redraw()
	var max_steps := int(_k["order_max_steps"])
	var change := func(d: int) -> void:
		_steps = clampi(_steps + d, 1, max_steps)
		_redraw()
	var opts := [
		{"label": "Amount:  ◀ %s g ▶   %s" % [PackPlan.grams_text(mg), Economy.format_cents(price)], "action": change.bind(1),
			"left": change.bind(-1), "right": change.bind(1)},
		{"label": "Form:  ◀ %s ▶" % ("Concentrate" if _conc else "Flower"), "action": flip, "left": flip, "right": flip},
		{"label": "Order (%s)" % ("concentrate" if _conc else "flower"), "enabled": _eco.can_afford(_player, price), "action": _go.bind(&"confirm", {
			"text": "Order %s g %s for %s? It comes tonight." % [PackPlan.grams_text(mg), _cat.display_name(strain), Economy.format_cents(price)],
			"yes": func() -> void: _s.request(GameCommand.make(&"order_strain", _player, {"strain": String(strain), "mg": mg}))})},
		_back_opt(),
	]
	_show("The Guy · %s" % _cat.display_name(base), "Left/Right: amount or form", opts)


## Jimmy (rule 9): Quick Sell a selection; Appraise one fresh fish.
func _draw_jimmy(newest: String) -> void:
	var p := _player
	var st := _inv.stringer(p)
	var opts: Array = []
	var total := 0
	for i in st.size():
		var e: Dictionary = st[i]
		var c: Dictionary = e["catch"]
		var q := _eco.quick_price(p, c)
		if _sel.has(i):
			total += q
		var name := ("Junk: " if bool(c.get("is_junk", false)) else "") + _fish.display_name(StringName(String(c["entry"])))
		var line := "%s%s %s%s · %s" % ["[x] " if _sel.has(i) else "[ ] ", name, "%.2f lb" % float(c.get("weight_lb", 0.0)) if not bool(c.get("is_junk", false)) else "",
			"" if bool(e["fresh"]) else " · spoiled", Economy.format_cents(q)]
		if bool(e["fresh"]) and bool(c.get("appraised", false)):
			line += " · Drop Box: %s" % Economy.format_cents(_eco.full_price(p, c))
		var o := {"label": line, "action": _toggle.bind(i)}
		if Economy.can_appraise(e):
			var fee := _eco.appraise_fee(int(c.get("rarity_index", 0)))
			o["alt"] = _go.bind(&"confirm", {"text": "Appraise %s for %s?" % [name, Economy.format_cents(fee)],
				"yes": func() -> void: _s.request(GameCommand.make(&"appraise", p, {"index": i}))})
			o["alt_label"] = "Appraise %s" % Economy.format_cents(fee)
		opts.append(o)
	var focus := -1
	if not st.is_empty():
		focus = opts.size()
		opts.append({"label": "Select all", "action": func() -> void:
			if _sel.size() == st.size():
				_sel.clear()
			else:
				for i2 in st.size():
					_sel[i2] = true
			_redraw()})
		var idx := _sel.keys()
		opts.append({"label": "Quick Sell (%d): %s" % [_sel.size(), Economy.format_cents(total)], "enabled": not _sel.is_empty(),
			"action": _go.bind(&"confirm", {"text": "Quick Sell %d for %s now?" % [_sel.size(), Economy.format_cents(total)],
				"yes": func() -> void:
					_sel.clear()
					_s.request(GameCommand.make(&"quick_sell", p, {"indices": idx}))})})
	opts.append(_back_opt())
	var body := "Cash %s\nIn the box tonight: %d   ·   The Drop Box pays full price overnight." % [Economy.format_cents(_eco.cash(p)), _dd.boxed_for(p).size()]
	if st.is_empty():
		body += "\nNothing on the stringer."
	_show("Jimmy", _with_newest(newest, body), opts, focus)


func _toggle(i: int) -> void:
	if _sel.has(i):
		_sel.erase(i)
	else:
		_sel[i] = true
	_redraw()


## Unc (rule 10): the log for the reachable ponds and Ask Unc.
func _draw_unc(newest: String) -> void:
	var p := _player
	var pond := _shade.pond_id()
	var lines: PackedStringArray = [_fish.pond_name(pond)]
	var logged_total := 0
	var area_done := _log.has_reached(p, "area:" + _fish.area_of_pond(pond))
	for ri in 6:
		for id: StringName in _fish.entries_of(pond, ri):
			var row := _log.row(p, id)
			if ri == 5 and row.is_empty() and not area_done:
				continue   # Fishing Log rule 12: the Lost Legend row appears once its area is complete
			var rname := String(FishDB.RARITIES[ri]).replace("_", " ").capitalize()
			if row.is_empty():
				lines.append("  %-11s ???" % rname)
			else:
				logged_total += 1
				lines.append("  %-11s %s x%d · best %.2f lb" % [rname, _fish.display_name(id), int(row["count"]), float(row["best_lb"])])
	lines.insert(1, "  Logged %d/%d here" % [logged_total, _fish.pond_entries(pond).size()])
	lines.insert(0, "Unc calls you: %s   ·   %d/%d logged" % [_log.title_name(p), _log.logged_count(p), _log.total_entries()])
	var opts := [{"label": "Ask Unc", "action": _ask_unc}]
	for st: Dictionary in _log.stories(p):
		opts.append({"label": "Story: " + String(st["title"]), "action": func() -> void:
			_msg = "Unc: \"%s\"" % String(st["text"])
			_redraw()})
	opts.append(_back_opt())
	_show("Unc", _with_newest(newest, "\n".join(lines)), opts, 0)


func _ask_unc() -> void:
	var p := _player
	var pond := _shade.pond_id()
	var route := _legends.legend_route(p, pond) if _legends != null else &""
	var line: String
	if route != &"" and _s.rng(&"audio").randf() < 0.7:
		# Lost Legends rule 11's legend_route tip (about 70% when it fits).
		line = "%s's awake out there. Smoke %s right here and it'll bite." % [_fish.display_name(_fish.entries_of(pond, 5)[0]), _cat.display_name(route)]
	else:
		# Fishing Log Formula 3: a fitting tip most of the time, else a quote; never the same twice.
		var req := {"pond": pond, "tier": _strains.highest_unlocked_tier(p, pond),
			"picture_bought": bool(_picture_bought.call(pond)), "night": _day.is_night()}
		line = String(_log.ask_unc(p, req, _s.rng(&"audio"))["text"])
	_msg = "Unc: \"%s\"" % line
	_redraw()


# --- Texts (rules 18-21; Formulas 2-4) ---------------------------------------------------

## Sends a text from [param sender] to [param p]: unread, buzzes, and peeks if the phone is closed.
func send_text(p: int, sender: StringName, words: String, link: StringName = &"") -> void:
	if not _inbox.has(p):
		_inbox[p] = []
	_next_text_id += 1
	push_capped(_inbox[p], {"id": _next_text_id, "sender": sender, "text": words, "day": _day.day_number,
		"time": _day.time_of_day, "read": false, "link": link}, int(_k["inbox_cap"]))
	if p != _s.local_player():
		return
	_sound("text_buzz")
	if _stack.is_empty():
		_queue_peek(_contact_name(sender), words)
	else:
		_redraw_soon()


func texts(p: int) -> Array:
	return _inbox.get(p, [])


func unread_count(p: int) -> int:
	return texts(p).filter(func(t: Dictionary) -> bool: return not bool(t["read"])).size()


func unread_from(p: int, contact: StringName) -> int:
	return texts(p).filter(func(t: Dictionary) -> bool: return not bool(t["read"]) and t["sender"] == contact).size()


func _mark_read(p: int, contact: StringName) -> void:
	for t: Dictionary in texts(p):
		if t["sender"] == contact:
			t["read"] = true


func _newest_text(p: int, contact: StringName) -> String:
	var arr := texts(p)
	for i in range(arr.size() - 1, -1, -1):
		if arr[i]["sender"] == contact:
			return String(arr[i]["text"])
	return ""


func _draw_texts() -> void:
	var p := _player
	var latest := {}
	var order: Array = []
	var arr := texts(p)
	for i in range(arr.size() - 1, -1, -1):
		var s: StringName = arr[i]["sender"]
		if not latest.has(s):
			latest[s] = arr[i]
			order.append(s)
	var opts: Array = []
	for s2: StringName in order:
		var n := unread_from(p, s2)
		var t: Dictionary = latest[s2]
		opts.append({"label": "%s%s: %s" % [_contact_name(s2), " (%d)" % n if n > 0 else "", _short(String(t["text"]), 30)], "action": _open_thread.bind(s2)})
	if _skin == &"fishmail":
		for c: Dictionary in CONTACTS:
			opts.append({"label": "→ %s" % c["name"], "action": _dial.bind(c["id"])})
		opts.append({"label": "Menu", "action": _go.bind(&"menu")})
	if opts.is_empty():
		_show("Texts", "No texts.", [_back_opt()])
		return
	opts.append({"label": "Close" if _skin == &"fishmail" else "Back", "action": _back})
	_show("Inbox" if _skin == &"fishmail" else "Texts", "", opts, 0)


func _open_thread(sender: StringName) -> void:
	_mark_read(_player, sender)
	_go(&"thread", sender)


func _draw_thread(sender: StringName) -> void:
	var lines: PackedStringArray = []
	var link := &""
	for t: Dictionary in texts(_player):
		if t["sender"] == sender:
			lines.append("%s %s: %s" % [day_text(int(t["day"])), clock_text(float(t["time"])), t["text"]])
			if t["link"] != &"":
				link = t["link"]
	var opts: Array = []
	if link != &"":
		opts.append({"label": "Open %s" % _contact_name(link), "action": _dial.bind(link)})
	opts.append(_back_opt())
	_show(_contact_name(sender), "\n".join(lines), opts)


static func _short(s: String, n: int) -> String:
	return s if s.length() <= n else s.substr(0, n - 1) + "…"


func _on_rarity_completed(p: int, pond: StringName, rarity: StringName) -> void:
	send_text(p, &"unc", "That's every %s in %s. Proud of you, kid." % [String(rarity).replace("_", " ").capitalize(), _fish.pond_name(pond)])


## Formula 2: the junk nudge.
func _on_fish_landed(p: int, r: CatchResult) -> void:
	if not r.is_junk:
		return
	var pond := _shade.pond_id()
	if _strains.highest_unlocked_tier(p, pond) == 0:
		return
	if not _junk.has(p):
		_junk[p] = {"count": 0, "nudged_day": 0}
	var j: Dictionary = _junk[p]
	var step := junk_step(int(j["count"]), int(j["nudged_day"]), _day.day_number, int(_k["guy_nudge_junk_count"]))
	j["count"] = step["count"]
	j["nudged_day"] = step["nudged_day"]
	if not bool(step["nudge"]):
		return
	var has_local := false
	for s: StringName in _inv.cooler_strains(p):
		if _cat.pond(s) == pond:
			has_local = true
	if has_local:
		send_text(p, &"guy", "Bro. Go smoke somethin'.")
	else:
		send_text(p, &"guy", "All that junk? Hit me up, I got you.", &"guy")


## The wake texts (rule 21): Jimmy's payout and The Guy's arrivals.
func _on_woke(p: int, reason: StringName) -> void:
	if reason != &"overnight":
		return
	var pend := _dd.pending_for(p)
	var total := int(pend["payout"]["total"])
	if total > 0:
		send_text(p, &"jimmy", "Box paid %s last night. Come get it." % Economy.format_cents(total))
	var strains := false
	var items := false
	for a: Dictionary in pend["arrivals"]:
		if a.has("strain"):
			strains = true
		else:
			items = true
	if strains:
		send_text(p, &"guy", "Your stuff's in the box.")
	if items:
		send_text(p, &"jane", "Your stuff's in the box, babe.")


# --- The peek (rule 19; Formula 3) -------------------------------------------------------

func _build_peek(layer: CanvasLayer) -> void:
	_peek = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = LCD_BG
	sb.border_color = PHONE_SILVER
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(8)
	_peek.add_theme_stylebox_override("panel", sb)
	_peek.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_peek_label = Label.new()
	_peek_label.add_theme_color_override("font_color", LCD_INK)
	_peek_label.add_theme_font_size_override("font_size", 16)
	_peek.add_child(_peek_label)
	_peek.visible = false
	layer.add_child(_peek)


func _queue_peek(sender: String, words: String) -> void:
	var cap := int(_k["peek_queue_max"])
	if _peeks.size() >= cap:
		var last: Dictionary = _peeks.back()
		last["more"] = int(last.get("more", 0)) + 1
		last["sender"] = "+%d more texts" % int(last["more"])
		last["words"] = ""
		return
	_peeks.append({"sender": sender, "words": _short(words, 18)})


func _tick_peek(delta: float) -> void:
	var shown: bool = _hud_shown.call() if _hud_shown.is_valid() else true
	if _peeks.is_empty() or not shown or not _stack.is_empty() or _in.context != &"gameplay":
		_peek.visible = false
		return
	var dt := _s.game_dt(delta, _player)
	if not _peek.visible:
		var head: Dictionary = _peeks[0]
		_peek_label.text = "✉ %s\n%s" % [head["sender"], head["words"]]
		_peek.visible = true
		_peek.reset_size()
		var area := _menu.area
		var f := clampf(_peek.get_viewport_rect().size.y / 720.0, 0.75, 3.0)
		_peek.scale = Vector2(f, f)
		_peek.position = Vector2(area.end.x - _peek.size.x * f - 16.0 * f, area.position.y + 150.0 * f)
		_peek_t = float(_k["peek_hold_s"]) + 2.0 * float(_k["peek_slide_s"])
	_peek_t -= dt
	if _peek_t <= 0.0:
		_peeks.pop_front()
		_peek.visible = false
