class_name EventHub
extends Node
## Event Hub (Foundation, built second). Typed announcements only: no state, no logic (ADR-0003).
## Emitters call announce_<name>(), which only emits. Listeners connect in setup() with default flags.
## Pre-alpha additions beyond ADR-0003's table: focus_changed (Interaction prompt, ADR-0011 Proposed),
## stash_changed and message_posted (HUD message line). Each is owed an ADR-0003 table edit.

signal phase_changed(phase: StringName)
signal day_started(day_number: int)
signal warning_raised(player: int, which: StringName)
signal overnight_started(reason: StringName)
signal woke_in_bed(player: int, reason: StringName)
signal load_started(kind: StringName)
signal load_finished(kind: StringName, ok: bool)
signal transition_finished(player: int, kind: StringName, ok: bool)
signal area_ready(area_id: StringName)
signal player_state_changed(player: int, state: StringName)
signal capsized(player: int)
signal focus_changed(player: int, verb: String, label: String)
signal catch_kept(player: int, caught: CatchResult)
signal catch_let_go(player: int, caught: CatchResult, reason: StringName)
signal stash_changed(player: int)
signal entry_logged(player: int, entry: StringName, weight_lb: float, is_trophy: bool)
signal personal_best_set(player: int, entry: StringName, weight_lb: float, is_trophy: bool, previous_best_lb: float)
signal trophy_landed(player: int, entry: StringName, weight_lb: float)
signal rarity_completed(player: int, pond: StringName, rarity: StringName)
signal pond_completed(player: int, pond: StringName)
signal strain_unlocked(player: int, strain: StringName)
signal cash_changed(player: int, cash: int, delta: int, reason: StringName)
signal fish_sold(player: int, entry: StringName)
signal item_received(player: int, item: StringName)
signal smoked(player: int, strain: StringName, chill_gain: float, mg_taken: int)
signal smoke_refused(player: int, reason: StringName)
signal kind_chosen(player: int, strain: StringName, form: StringName)
signal yak_locked(player: int)
signal yak_ended(player: int)
signal sobered(player: int)
signal bonus_raised(player: int)
signal bonus_lapsed(player: int, reason: StringName)
signal munchies_started(player: int)
signal munchies_maxed(player: int)
signal munchies_cleared(player: int)
signal ate(player: int, food: StringName, munchies_before: float, munchies_after: float)
signal eat_refused(player: int, reason: StringName)
signal cast_refused(player: int, reason: StringName)
signal charge_cancelled(player: int)
signal line_landed(player: int, point: Vector3)
signal line_reeled_in(player: int)
signal line_lost(player: int, reason: StringName)
signal line_tangled(player: int)
signal tangle_freed(player: int)
signal line_shade_checked(player: int, in_shade: bool)
signal fish_bit(player: int)
signal fish_hooked(player: int, result: CatchResult)
signal catch_cancelled(player: int)
signal catch_finished(player: int, outcome: StringName)
signal needle_stopped(player: int, result: StringName, pulls: int, pulls_needed: int)
signal fish_escaped(player: int)
signal fish_landed(player: int, result: CatchResult)
signal message_posted(player: int, text: String)
signal input_context_changed(context: StringName)
signal active_device_changed(family: StringName)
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

func announce_area_ready(area_id: StringName) -> void:
	area_ready.emit(area_id)

func announce_player_state_changed(player: int, state: StringName) -> void:
	player_state_changed.emit(player, state)

func announce_capsized(player: int) -> void:
	capsized.emit(player)

func announce_focus_changed(player: int, verb: String, label: String) -> void:
	focus_changed.emit(player, verb, label)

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
