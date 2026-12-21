class_name EventHub
extends Node
## Event Hub (Foundation, built second by Main). Typed, past-tense announcements only: no game
## state, no logic, no queue (ADR-0003). Each signal has an announce_<name> wrapper with the same
## typed parameters that only emits; emitters call the wrapper, never emit. The wrappers are the
## type boundary: signal parameter types are not checked at emit on 4.7.2 (story EH-001).
## Listeners connect in setup(), in build order, with default flags.
## The signals and their order mirror ADR-0003 Key Interfaces; a new signal is an ADR edit first.


## Nothing to set up at MVP; kept so Main builds every module the same way (ADR-0002 Decision 1,
## story EH-006).
func setup() -> void:
	pass


# --- Day, Night & Sleep ---
## Owner: Day, Night & Sleep. &"dawn", &"day", &"dusk", &"night"
signal phase_changed(phase: StringName)
## Owner: Day, Night & Sleep. overnight step 4
signal day_started(day_number: int)
## Owner: Day, Night & Sleep. &"getting_late", &"last_call"
signal warning_raised(player: int, which: StringName)
## Owner: Day, Night & Sleep. &"bed", &"midnight"; before the transition
signal overnight_started(reason: StringName)
## Owner: Day, Night & Sleep. &"overnight", &"blackout"; after place
signal woke_in_bed(player: int, reason: StringName)

# --- Scene Flow & Loading ---
## Owner: Scene Flow & Loading.
signal load_started(kind: StringName)
## Owner: Scene Flow & Loading.
signal load_finished(kind: StringName, ok: bool)
## Owner: Scene Flow & Loading.
signal transition_finished(player: int, kind: StringName, ok: bool)
## Owner: Scene Flow & Loading. &"cutscene", &"fade_out", &"hold", &"reveal", &"idle"; raised by Scene Flow as each phase starts, a forced cancel's fade included; Audio's cover audio (added by ADR-0014 point 8)
signal transition_phase_changed(player: int, kind: StringName, phase: StringName)
## Owner: Scene Flow & Loading. after bind, add_child and the area check; before placement (added by ADR-0007)
signal area_ready(area_id: StringName)

# --- Player Controller ---
## Owner: Player Controller. &"on_foot", &"kayak", &"boarding", &"disembarking", &"capsized", &"in_bed"
signal player_state_changed(player: int, state: StringName)
## Owner: Player Controller.
signal capsized(player: int)

# --- Interaction ---
## Owner: Interaction. the prompt's verb and target label, &"" verb when nothing is in focus; listener: HUD (added 2026-12-16, story EH-003: pre-alpha signal, owner decision)
signal focus_changed(player: int, verb: String, label: String)
## Owner: Interaction. Raised after focus_changed when the prompt turns Refused (dimmed, with the owner's text, or "" for the verb) or back; listener: HUD (added 2026-12-21, Interaction rule 5 / AC-25)
signal prompt_refused(player: int, refused: bool, text: String)
## Owner: Interaction. A press on a dimmed prompt (rule 11); listener: Audio (added 2026-12-21)
signal use_refused(player: int)

# --- Inventory & Storage ---
## Owner: Inventory & Storage.
signal catch_kept(player: int, caught: CatchResult)
## Owner: Inventory & Storage. &"stringer_full", &"bumped"
signal catch_let_go(player: int, caught: CatchResult, reason: StringName)
## Owner: Inventory & Storage. the stringer, cooler or stash contents changed; listeners re-read Inventory (added 2026-12-16, story EH-003: pre-alpha signal, owner decision)
signal stash_changed(player: int)

# --- Fishing Log & Unc ---
## Owner: Fishing Log & Unc.
signal entry_logged(player: int, entry: StringName, weight_lb: float, is_trophy: bool)
## Owner: Fishing Log & Unc.
signal personal_best_set(player: int, entry: StringName, weight_lb: float, is_trophy: bool, previous_best_lb: float)
## Owner: Fishing Log & Unc.
signal trophy_landed(player: int, entry: StringName, weight_lb: float)
## Owner: Fishing Log & Unc.
signal rarity_completed(player: int, pond: StringName, rarity: StringName)
## Owner: Fishing Log & Unc.
signal pond_completed(player: int, pond: StringName)
## Owner: Fishing Log & Unc.
signal area_completed(player: int, area: StringName)
## Pond & Area Travel rule 14: the party's current pond changed (a trip or the overnight).
signal pond_changed(old_pond: StringName, new_pond: StringName)
## Cosmetics rule 14: a reward key earned for the first time by this machine's player.
signal cosmetic_earned(player: int, key: StringName)
## Lost Legends rules 4 and 7: the "Lost Legend due" flag went up, or lapsed with a reason.
signal lost_legend_raised(player: int, pond: StringName)
signal lost_legend_lapsed(player: int, reason: StringName)
## Pond & Area Travel rule 6: a picture or a ticket was bought.
signal pond_bought(player: int, pond: StringName)
signal area_bought(player: int, area: StringName)
## Owner: Fishing Log & Unc.
signal log_completed(player: int, total: int)
## Owner: Fishing Log & Unc.
signal title_raised(player: int, step: int)
## Owner: Fishing Log & Unc.
signal story_unlocked(player: int, story: StringName)

# --- Strains & Unlock Chain ---
## Owner: Strains & Unlock Chain.
signal strain_unlocked(player: int, strain: StringName)

# --- Economy (cents are int) ---
## Owner: Economy.
signal cash_changed(player: int, cash: int, delta: int, reason: StringName)
## Owner: Economy.
signal fish_sold(player: int, entry: StringName)

# --- Deliveries & Drop Box ---
## Owner: Deliveries & Drop Box.
signal item_received(player: int, item: StringName)

# --- Chill Meter & Smoking ---
## Owner: Chill Meter & Smoking.
signal smoked(player: int, strain: StringName, chill_gain: float, mg_taken: int)
## Owner: Chill Meter & Smoking. &"yak_locked", &"no_weed", &"no_item", &"munchies"
signal smoke_refused(player: int, reason: StringName)
## Owner: Chill Meter & Smoking.
signal kind_chosen(player: int, strain: StringName, form: StringName)
## Owner: Chill Meter & Smoking.
signal yak_locked(player: int)
## Owner: Chill Meter & Smoking.
signal yak_ended(player: int)
## Owner: Chill Meter & Smoking. before bonus_lapsed(&"sober")
signal sobered(player: int)
## Owner: Chill Meter & Smoking.
signal bonus_raised(player: int)
## Owner: Chill Meter & Smoking.
signal bonus_withheld(player: int)
## Owner: Chill Meter & Smoking. &"tier", &"sober", &"left_pond"
signal bonus_lapsed(player: int, reason: StringName)

# --- Hunger, Munchies & Drunk ---
## Owner: Hunger, Munchies & Drunk.
signal munchies_started(player: int)
## Owner: Hunger, Munchies & Drunk.
signal munchies_maxed(player: int)
## Owner: Hunger, Munchies & Drunk.
signal munchies_cleared(player: int)
## Owner: Hunger, Munchies & Drunk.
signal ate(player: int, food: StringName, munchies_before: float, munchies_after: float)
## Owner: Hunger, Munchies & Drunk. &"no_food", &"stuffed"
signal eat_refused(player: int, reason: StringName)
## Owner: Hunger, Munchies & Drunk.
signal drank(player: int, drunk: float)
## Owner: Hunger, Munchies & Drunk.
signal blacked_out(player: int)

# --- Casting & Tangle ---
## Owner: Casting & Tangle. Casting's closed list
signal cast_refused(player: int, reason: StringName)
## Owner: Casting & Tangle.
signal charge_cancelled(player: int)
## Owner: Casting & Tangle.
signal line_landed(player: int, point: Vector3)
## Owner: Casting & Tangle.
signal line_reeled_in(player: int)
## Owner: Casting & Tangle. &"left_kayak" and Casting's other reasons
signal line_lost(player: int, reason: StringName)
## Owner: Casting & Tangle.
signal line_tangled(player: int)
## Owner: Casting & Tangle.
signal tangle_freed(player: int)

# --- Bite Timing ---
## Owner: Bite Timing.
signal line_shade_checked(player: int, in_shade: bool)
## Owner: Bite Timing. FISH ON
signal fish_bit(player: int)
## Owner: Bite Timing. listener: Reel-in Needle
signal fish_hooked(player: int, result: CatchResult)
## Owner: Bite Timing. listener: Reel-in Needle
signal catch_cancelled(player: int)
## Owner: Bite Timing. &"landed", &"lost", &"hook_missed", &"line_lost"
signal catch_finished(player: int, outcome: StringName)

# --- Reel-in Needle (emits fish_landed before calling Bite Timing's catch_resolved) ---
## Owner: Reel-in Needle.
signal needle_stopped(player: int, result: StringName, pulls: int, pulls_needed: int)
## Owner: Reel-in Needle.
signal fish_escaped(player: int)
## Owner: Reel-in Needle. Raised before Reel-in Needle calls Bite Timing's catch_resolved.
signal fish_landed(player: int, result: CatchResult)

# --- Any module: the HUD message line ---
## Owner: Any module: the HUD message line. one line of player-facing text; free English for now, localization owed (added 2026-12-16, story EH-003: pre-alpha signal, owner decision)
signal message_posted(player: int, text: String)

# --- Settings & Input (ADR-0005). Machine-local: no player parameter (ADR-0005 point 10), never replicated (ADR-0015 skips them) ---
## Owner: Settings & Input. ADR-0005 point 4's seven contexts
signal input_context_changed(context: StringName)
## Owner: Settings & Input. &"keyboard_mouse", &"gamepad"
signal active_device_changed(family: StringName)
## Owner: Settings & Input. a Settings value was applied; listeners re-read SettingsInput.value(setting)
signal setting_changed(setting: StringName)


func announce_phase_changed(phase: StringName) -> void:
	phase_changed.emit(phase)

func announce_day_started(day_number: int) -> void:
	day_started.emit(day_number)

func announce_warning_raised(player: int, which: StringName) -> void:
	warning_raised.emit(player, which)

func announce_overnight_started(reason: StringName) -> void:
	overnight_started.emit(reason)

func announce_woke_in_bed(player: int, reason: StringName) -> void:
	woke_in_bed.emit(player, reason)

func announce_load_started(kind: StringName) -> void:
	load_started.emit(kind)

func announce_load_finished(kind: StringName, ok: bool) -> void:
	load_finished.emit(kind, ok)

func announce_transition_finished(player: int, kind: StringName, ok: bool) -> void:
	transition_finished.emit(player, kind, ok)

func announce_transition_phase_changed(player: int, kind: StringName, phase: StringName) -> void:
	transition_phase_changed.emit(player, kind, phase)

func announce_area_ready(area_id: StringName) -> void:
	area_ready.emit(area_id)

func announce_player_state_changed(player: int, state: StringName) -> void:
	player_state_changed.emit(player, state)

func announce_capsized(player: int) -> void:
	capsized.emit(player)

func announce_focus_changed(player: int, verb: String, label: String) -> void:
	focus_changed.emit(player, verb, label)

func announce_prompt_refused(player: int, refused: bool, text: String) -> void:
	prompt_refused.emit(player, refused, text)

func announce_use_refused(player: int) -> void:
	use_refused.emit(player)

func announce_catch_kept(player: int, caught: CatchResult) -> void:
	catch_kept.emit(player, caught)

func announce_catch_let_go(player: int, caught: CatchResult, reason: StringName) -> void:
	catch_let_go.emit(player, caught, reason)

func announce_stash_changed(player: int) -> void:
	stash_changed.emit(player)

func announce_entry_logged(player: int, entry: StringName, weight_lb: float, is_trophy: bool) -> void:
	entry_logged.emit(player, entry, weight_lb, is_trophy)

func announce_personal_best_set(player: int, entry: StringName, weight_lb: float, is_trophy: bool, previous_best_lb: float) -> void:
	personal_best_set.emit(player, entry, weight_lb, is_trophy, previous_best_lb)

func announce_trophy_landed(player: int, entry: StringName, weight_lb: float) -> void:
	trophy_landed.emit(player, entry, weight_lb)

func announce_rarity_completed(player: int, pond: StringName, rarity: StringName) -> void:
	rarity_completed.emit(player, pond, rarity)

func announce_pond_completed(player: int, pond: StringName) -> void:
	pond_completed.emit(player, pond)

func announce_area_completed(player: int, area: StringName) -> void:
	area_completed.emit(player, area)

func announce_pond_changed(old_pond: StringName, new_pond: StringName) -> void:
	pond_changed.emit(old_pond, new_pond)

func announce_cosmetic_earned(player: int, key: StringName) -> void:
	cosmetic_earned.emit(player, key)


func announce_lost_legend_raised(player: int, pond: StringName) -> void:
	lost_legend_raised.emit(player, pond)

func announce_lost_legend_lapsed(player: int, reason: StringName) -> void:
	lost_legend_lapsed.emit(player, reason)

func announce_pond_bought(player: int, pond: StringName) -> void:
	pond_bought.emit(player, pond)

func announce_area_bought(player: int, area: StringName) -> void:
	area_bought.emit(player, area)

func announce_log_completed(player: int, total: int) -> void:
	log_completed.emit(player, total)

func announce_title_raised(player: int, step: int) -> void:
	title_raised.emit(player, step)

func announce_story_unlocked(player: int, story: StringName) -> void:
	story_unlocked.emit(player, story)

func announce_strain_unlocked(player: int, strain: StringName) -> void:
	strain_unlocked.emit(player, strain)

func announce_cash_changed(player: int, cash: int, delta: int, reason: StringName) -> void:
	cash_changed.emit(player, cash, delta, reason)

func announce_fish_sold(player: int, entry: StringName) -> void:
	fish_sold.emit(player, entry)

func announce_item_received(player: int, item: StringName) -> void:
	item_received.emit(player, item)

func announce_smoked(player: int, strain: StringName, chill_gain: float, mg_taken: int) -> void:
	smoked.emit(player, strain, chill_gain, mg_taken)

func announce_smoke_refused(player: int, reason: StringName) -> void:
	smoke_refused.emit(player, reason)

func announce_kind_chosen(player: int, strain: StringName, form: StringName) -> void:
	kind_chosen.emit(player, strain, form)

func announce_yak_locked(player: int) -> void:
	yak_locked.emit(player)

func announce_yak_ended(player: int) -> void:
	yak_ended.emit(player)

func announce_sobered(player: int) -> void:
	sobered.emit(player)

func announce_bonus_raised(player: int) -> void:
	bonus_raised.emit(player)

func announce_bonus_withheld(player: int) -> void:
	bonus_withheld.emit(player)

func announce_bonus_lapsed(player: int, reason: StringName) -> void:
	bonus_lapsed.emit(player, reason)

func announce_munchies_started(player: int) -> void:
	munchies_started.emit(player)

func announce_munchies_maxed(player: int) -> void:
	munchies_maxed.emit(player)

func announce_munchies_cleared(player: int) -> void:
	munchies_cleared.emit(player)

func announce_ate(player: int, food: StringName, munchies_before: float, munchies_after: float) -> void:
	ate.emit(player, food, munchies_before, munchies_after)

func announce_eat_refused(player: int, reason: StringName) -> void:
	eat_refused.emit(player, reason)

func announce_drank(player: int, drunk: float) -> void:
	drank.emit(player, drunk)

func announce_blacked_out(player: int) -> void:
	blacked_out.emit(player)

func announce_cast_refused(player: int, reason: StringName) -> void:
	cast_refused.emit(player, reason)

func announce_charge_cancelled(player: int) -> void:
	charge_cancelled.emit(player)

func announce_line_landed(player: int, point: Vector3) -> void:
	line_landed.emit(player, point)

func announce_line_reeled_in(player: int) -> void:
	line_reeled_in.emit(player)

func announce_line_lost(player: int, reason: StringName) -> void:
	line_lost.emit(player, reason)

func announce_line_tangled(player: int) -> void:
	line_tangled.emit(player)

func announce_tangle_freed(player: int) -> void:
	tangle_freed.emit(player)

func announce_line_shade_checked(player: int, in_shade: bool) -> void:
	line_shade_checked.emit(player, in_shade)

func announce_fish_bit(player: int) -> void:
	fish_bit.emit(player)

func announce_fish_hooked(player: int, result: CatchResult) -> void:
	fish_hooked.emit(player, result)

func announce_catch_cancelled(player: int) -> void:
	catch_cancelled.emit(player)

func announce_catch_finished(player: int, outcome: StringName) -> void:
	catch_finished.emit(player, outcome)

func announce_needle_stopped(player: int, result: StringName, pulls: int, pulls_needed: int) -> void:
	needle_stopped.emit(player, result, pulls, pulls_needed)

func announce_fish_escaped(player: int) -> void:
	fish_escaped.emit(player)

func announce_fish_landed(player: int, result: CatchResult) -> void:
	fish_landed.emit(player, result)

func announce_message_posted(player: int, text: String) -> void:
	message_posted.emit(player, text)

func announce_input_context_changed(context: StringName) -> void:
	input_context_changed.emit(context)

func announce_active_device_changed(family: StringName) -> void:
	active_device_changed.emit(family)

func announce_setting_changed(setting: StringName) -> void:
	setting_changed.emit(setting)
