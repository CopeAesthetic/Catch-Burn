class_name InteriorZone
extends Node3D
## A volume of an area lit by its own fixed light profile (Retro Rendering rule 13, ADR-0010 point 3).

## The most local lights one profile may hold (Retro Rendering rule 3, max_local_lights).
const MAX_LIGHTS := 4

## The profile's key in data/tuning/retro_rendering.json, interior_profiles.
@export var profile_id: StringName
## The volume, in this node's space.
@export var boxes: Array[AABB] = []
## The room's glows. Only [RetroFrame] shows or hides them: lit while the player's view is inside.
@export var lights: Array[OmniLight3D] = []
