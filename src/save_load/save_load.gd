class_name SaveLoad
extends Node
## Save/Load (Repack) on disk (save-load.md, ADR-0012). Wraps the in-memory [SaveRegistry]
## (ADR-0008): owns the slots, the files, the worker thread, the save moments, the quit queue and
## play time. The only code that touches user://saves/.
##
## File: one head line "CNBSAVE <envelope> <sha256-hex> <body_bytes>\n" then canonical JSON of
## {"header": {...}, "save": registry.snapshot()}. Write = .tmp, read back, verify, then rotate
## (.bak deleted, .save -> .bak, .tmp -> .save), renames only onto names that do not exist.

enum State { NO_SAVE, LOADING, IN_PLAY, SAVING }
enum SlotState { EMPTY, OK, BACKUP_ONLY, DAMAGED, NEWER }

const MAGIC := "CNBSAVE"
const ENVELOPE := 1
const REGISTRY_FORMAT := 1

## Raised on the main thread when a write ends ([param ok] false on any failure).
signal save_finished(ok: bool)

var state: State = State.NO_SAVE
var current_slot: int = 0
var play_time_s: float = 0.0
## The folder that holds the profile folders; tests set it before boot so no real save is touched.
static var default_root: String = "user://saves"
var root_dir: String = default_root
var profile: String = "offline"

var _session: Session
var _events: EventHub
var _registry: SaveRegistry
var _day: DayNightSleep
var _k: Dictionary = {}
var _exit_game: Callable
var _thread: Thread
var _job_done: Array[Callable] = []
var _job_kind: StringName = &""
var _quit_queued: bool = false
var _quit_started_ms: int = 0
## Save/Load rule 15: a guest's game writes nothing while in someone's session.
var guest: bool = false
var _area_id: Callable = func() -> String: return "lil_puffin_pond"


static func knob_schema() -> KnobSchema:
	return KnobSchema.new().knob("guest_record_cap", 3, 64).knob("quit_wait_cap_s", 5, 30) \
		.knob("play_dt_cap_s", 0.25, 5.0).knob("save_slot_count", 3, 3)


func setup(session: Session, events: EventHub, registry: SaveRegistry, day: DayNightSleep,
		knobs: Dictionary, exit_game: Callable) -> void:
	_session = session
	_events = events
	_registry = registry
	_day = day
	_k = knobs
	_exit_game = exit_game
	if _events != null:
		_events.transition_finished.connect(_on_transition_finished)


## Where the current area id comes from (Scene Flow), for the slot summary.
func set_area_source(source: Callable) -> void:
	_area_id = source


func slot_count() -> int:
	return int(_k.get("save_slot_count", 3))


func profile_dir() -> String:
	return "%s/%s" % [root_dir, profile]


func slot_path(slot: int, ext: String) -> String:
	return "%s/slot_%d.%s" % [profile_dir(), slot, ext]


# --- play time (Formula 2) -----------------------------------------------------------------

## Called with the REAL frame delta. Adds capped time while in play and not paused.
func tick(delta: float) -> void:
	if state == State.IN_PLAY or state == State.SAVING:
		if _session == null or not _session.has_stop(&"settings"):
			play_time_s += minf(delta, float(_k.get("play_dt_cap_s", 1.0)))
	_poll_job()
	if _quit_queued and state != State.SAVING:
		var cap_ms := int(float(_k.get("quit_wait_cap_s", 10)) * 1000.0)
		if Time.get_ticks_msec() - _quit_started_ms > cap_ms:
			_quit_queued = false
			_exit_game.call()


# --- slot summaries (the menu's lists) -------------------------------------------------------

## One entry per slot: {slot, state: SlotState, summary: Dictionary (may be empty)}.
func list_slots() -> Array[Dictionary]:
	_clear_stale_tmps()
	var out: Array[Dictionary] = []
	for n in range(1, slot_count() + 1):
		out.append(slot_info(n))
	return out


func slot_info(n: int) -> Dictionary:
	var main := _check_file(slot_path(n, "save"))
	var bak := _check_file(slot_path(n, "bak"))
	if main["status"] == &"missing" and bak["status"] == &"missing":
		return {"slot": n, "state": SlotState.EMPTY, "summary": {}}
	if main["status"] == &"newer" or (main["status"] != &"ok" and bak["status"] == &"newer"):
		return {"slot": n, "state": SlotState.NEWER, "summary": {}}
	if main["status"] == &"ok":
		return {"slot": n, "state": SlotState.OK, "summary": main["body"]["header"]["summary"]}
	if bak["status"] == &"ok":
		return {"slot": n, "state": SlotState.BACKUP_ONLY, "summary": bak["body"]["header"]["summary"]}
	return {"slot": n, "state": SlotState.DAMAGED, "summary": {}}


func any_slot_used() -> bool:
	for info in list_slots():
		if info["state"] != SlotState.EMPTY:
			return true
	return false


## Reads and checks one file. {status: ok|missing|damaged|newer, body: Dictionary}.
func _check_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"status": &"missing", "body": {}}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {"status": &"damaged", "body": {}}
	var bytes := f.get_buffer(f.get_length())
	f.close()
	return parse_file_bytes(bytes)


## Pure check of a save file's bytes (head, length, SHA-256, JSON, versions).
static func parse_file_bytes(bytes: PackedByteArray) -> Dictionary:
	var nl := bytes.find(10)
	if nl < 0:
		return {"status": &"damaged", "body": {}}
	var head := bytes.slice(0, nl).get_string_from_utf8().split(" ")
	if head.size() != 4 or head[0] != MAGIC:
		return {"status": &"damaged", "body": {}}
	if int(head[1]) > ENVELOPE:
		return {"status": &"newer", "body": {}}
	var body := bytes.slice(nl + 1)
	if body.size() != int(head[3]):
		return {"status": &"damaged", "body": {}}
	if sha256_hex(body) != head[2]:
		return {"status": &"damaged", "body": {}}
	var json := JSON.new()
	if json.parse(body.get_string_from_utf8()) != OK or not (json.data is Dictionary):
		return {"status": &"damaged", "body": {}}
	var d: Dictionary = json.data
	if not d.has("header") or not d.has("save"):
		return {"status": &"damaged", "body": {}}
	if int((d["save"] as Dictionary).get("format", 1)) > REGISTRY_FORMAT:
		return {"status": &"newer", "body": {}}
	return {"status": &"ok", "body": d}


static func sha256_hex(bytes: PackedByteArray) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(bytes)
	return ctx.finish().hex_encode()


## The whole file for [param body]: head line + canonical JSON.
static func build_file_bytes(body: Dictionary) -> PackedByteArray:
	var text := JSON.stringify(body, "", true, true)
	var b := text.to_utf8_buffer()
	var head := "%s %d %s %d\n" % [MAGIC, ENVELOPE, sha256_hex(b), b.size()]
	var out := head.to_utf8_buffer()
	out.append_array(b)
	return out


func _clear_stale_tmps() -> void:
	for n in range(1, slot_count() + 1):
		var p := slot_path(n, "tmp")
		if FileAccess.file_exists(p) and state != State.SAVING:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


# --- new game, load ---------------------------------------------------------------------------

## Start's (a): every section at its new-game values, in memory. Play time 0.
func new_game(slot: int) -> void:
	_registry.new_game()
	current_slot = slot
	play_time_s = 0.0
	state = State.IN_PLAY


## Repack: reads the slot and restores it. Falls back to the backup. Returns
## {ok, used_backup, reason}.
func load_slot(slot: int) -> Dictionary:
	state = State.LOADING
	var tried: Array = [["save", false], ["bak", true]]
	for t: Array in tried:
		var r := _check_file(slot_path(slot, t[0]))
		if r["status"] == &"newer":
			state = State.NO_SAVE
			return {"ok": false, "used_backup": false, "reason": "That save is from a newer version of the game."}
		if r["status"] != &"ok":
			continue
		var save: Dictionary = r["body"]["save"]
		if _registry.restore(save) != OK:
			continue
		current_slot = slot
		play_time_s = float(r["body"]["header"]["summary"].get("play_time_s", 0.0))
		state = State.IN_PLAY
		if t[1]:
			var day_n := int(r["body"]["header"]["summary"].get("day_number", 1))
			_events.announce_message_posted(_session.local_player(), "Loaded the backup from Day %d." % day_n)
			_promote_backup(slot)
		return {"ok": true, "used_backup": t[1], "reason": ""}
	_registry.new_game()
	state = State.NO_SAVE
	return {"ok": false, "used_backup": false, "reason": "That save is damaged and can't be loaded."}


## Back to No Save Loaded (a failed Start, back to the menu).
func discard() -> void:
	state = State.NO_SAVE
	current_slot = 0
	play_time_s = 0.0


## Deletes a slot: backup first, then the save. Returns true when the slot is empty after.
func delete_slot(slot: int) -> bool:
	var bak := ProjectSettings.globalize_path(slot_path(slot, "bak"))
	var sav := ProjectSettings.globalize_path(slot_path(slot, "save"))
	if FileAccess.file_exists(slot_path(slot, "bak")) and DirAccess.remove_absolute(bak) != OK:
		return false
	if FileAccess.file_exists(slot_path(slot, "save")) and DirAccess.remove_absolute(sav) != OK:
		return false
	return true


# --- writes (the save moments) -------------------------------------------------------------------

## Start's first save: New Sesh rotation (old .save and .bak are replaced, not kept).
func save_first(on_done: Callable = Callable()) -> void:
	_write(&"first", on_done)


## The wake-up save (the overnight's Hold).
func save_wake_up(on_done: Callable = Callable()) -> void:
	_write(&"wake", on_done)


## Turn & Burn: save, then [param on_done](ok).
func turn_and_burn(on_done: Callable = Callable()) -> void:
	_write(&"turn_and_burn", on_done)


func is_saving() -> bool:
	return state == State.SAVING


func _write(kind: StringName, on_done: Callable) -> void:
	if on_done.is_valid():
		_job_done.append(on_done)
	if state == State.SAVING:
		return    # joins the running job (AC-26)
	if guest or state != State.IN_PLAY or current_slot <= 0:
		_finish_job(false)
		return
	state = State.SAVING
	_job_kind = kind
	var body := {"header": _header(), "save": _registry.snapshot().duplicate(true)}
	body["save"]["format"] = REGISTRY_FORMAT
	var job := {
		"kind": String(kind), "dir": ProjectSettings.globalize_path(profile_dir()),
		"tmp": ProjectSettings.globalize_path(slot_path(current_slot, "tmp")),
		"save": ProjectSettings.globalize_path(slot_path(current_slot, "save")),
		"bak": ProjectSettings.globalize_path(slot_path(current_slot, "bak")),
		"body": body,
	}
	_thread = Thread.new()
	if _thread.start(SaveLoad._run_write_job.bind(job)) != OK:
		_thread = null
		_finish_job(SaveLoad._run_write_job(job))


func _header() -> Dictionary:
	return {
		"game_version": str(ProjectSettings.get_setting("application/config/version", "0.1")),
		"summary": {
			"day_number": _day.day_number if _day != null else 1,
			"area_id": _area_id.call(),
			"pond_id": _area_id.call(),
			"play_time_s": play_time_s,
			"saved_unix": int(Time.get_unix_time_from_system()),
		},
	}


## Runs on the worker: touches no Object the game uses. Returns ok.
static func _run_write_job(job: Dictionary) -> bool:
	DirAccess.make_dir_recursive_absolute(job["dir"])
	var bytes := build_file_bytes(job["body"])
	var f := FileAccess.open(job["tmp"], FileAccess.WRITE)
	if f == null:
		return false
	var stored := f.store_buffer(bytes)
	f.flush()
	f.close()
	if not stored:
		DirAccess.remove_absolute(job["tmp"])
		return false
	# Read back and verify.
	var r := FileAccess.open(job["tmp"], FileAccess.READ)
	if r == null:
		return false
	var back := r.get_buffer(r.get_length())
	r.close()
	if parse_file_bytes(back)["status"] != &"ok":
		DirAccess.remove_absolute(job["tmp"])
		return false
	# Rotate.
	if FileAccess.file_exists(job["bak"]):
		DirAccess.remove_absolute(job["bak"])
	if FileAccess.file_exists(job["save"]):
		if job["kind"] == "first":
			DirAccess.remove_absolute(job["save"])
		elif DirAccess.rename_absolute(job["save"], job["bak"]) != OK:
			return false
	return DirAccess.rename_absolute(job["tmp"], job["save"]) == OK


func _poll_job() -> void:
	if _thread == null or _thread.is_alive():
		return
	var ok: bool = _thread.wait_to_finish()
	_thread = null
	_finish_job(ok)


func _finish_job(ok: bool) -> void:
	if state == State.SAVING:
		state = State.IN_PLAY
	if not ok and _events != null and _session != null and _job_kind != &"":
		_events.announce_message_posted(_session.local_player(), "Couldn't save.")
	_job_kind = &""
	var done := _job_done.duplicate()
	_job_done.clear()
	for c: Callable in done:
		c.call(ok)
	save_finished.emit(ok)
	if _quit_queued:
		_quit_queued = false
		_exit_game.call()


## Blocks until any running write ends (teardown, tests).
func wait_for_write() -> void:
	if _thread != null:
		var ok: bool = _thread.wait_to_finish()
		_thread = null
		_finish_job(ok)


func _promote_backup(slot: int) -> void:
	var src := slot_path(slot, "bak")
	var f := FileAccess.open(src, FileAccess.READ)
	if f == null:
		return
	var bytes := f.get_buffer(f.get_length())
	f.close()
	var tmp := slot_path(slot, "tmp")
	var w := FileAccess.open(tmp, FileAccess.WRITE)
	if w == null:
		return
	w.store_buffer(bytes)
	w.close()
	var g_save := ProjectSettings.globalize_path(slot_path(slot, "save"))
	if FileAccess.file_exists(slot_path(slot, "save")):
		DirAccess.remove_absolute(g_save)
	DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), g_save)


# --- the quit queue (ADR-0012 point 8) -------------------------------------------------------

## Called by Main on a window close or Quit. Saves first when a game is in play.
func on_quit_requested() -> void:
	if _quit_queued:
		return
	match state:
		State.NO_SAVE, State.LOADING:
			_exit_game.call()
		State.SAVING:
			_quit_queued = true
			_quit_started_ms = Time.get_ticks_msec()
		State.IN_PLAY:
			_quit_queued = true
			_quit_started_ms = Time.get_ticks_msec()
			_write(&"quit", Callable())


func _on_transition_finished(_player: int, _kind: StringName, _ok: bool) -> void:
	pass


func teardown() -> void:
	wait_for_write()
