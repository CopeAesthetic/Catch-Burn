class_name CollisionLayers
extends RefCounted
## Named physics layers, mirroring project.godot layer_names/3d_physics (ADR-0006 D5). Bit values.

const SOLID: int = 1 << 0
const CAST_BLOCKING: int = 1 << 1
const INTERACTABLE: int = 1 << 2
const FOOT_BODY: int = 1 << 3
const KAYAK: int = 1 << 4
