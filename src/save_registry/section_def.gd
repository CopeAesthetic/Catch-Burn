class_name SectionDef
extends RefCounted
## One save section (ADR-0008 D2). Callables are bound methods of the owning module.

enum Scope { WORLD, PLAYER }

var name: StringName
var scope: Scope = Scope.PLAYER
var version: int = 1
var to_plain: Callable          # (player: int) -> Dictionary   (WORLD: player ignored)
var from_plain: Callable        # (player: int, data: Dictionary) -> Error
var new_game: Callable          # (player: int) -> void
var budget_bytes: int = 2048
