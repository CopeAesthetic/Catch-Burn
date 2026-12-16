class_name TransitionRequest
extends RefCounted
## One transition (ADR-0007 D6). The owner places the player in on_hold, then calls release().

var kind: StringName
var player: int
var target_area: StringName = &""
var entry: StringName = &""
var on_hold: Callable            # (player: int) -> void
var on_ended: Callable           # (player: int, outcome: StringName) -> void
