class_name SessionConfig
extends RefCounted
## Build-time configuration for Session. Tests pass fixed seeds (ADR-0002 D5).

var stream_seeds: Dictionary[StringName, int] = {}
var defer_commands: bool = false
