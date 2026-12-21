class_name RetroTint
extends RefCounted
## The tint route for Interaction (ADR-0001 rule 18). Tints target and every GeometryInstance3D
## below it; skips the group "retro_no_tint" (the water).


static func set_tint(target: Node, colour: Color, w: float) -> void:
	if target == null:
		return
	if target is GeometryInstance3D and not target.is_in_group(&"retro_no_tint"):
		var gi := target as GeometryInstance3D
		gi.set_instance_shader_parameter(&"tint_colour", colour)
		gi.set_instance_shader_parameter(&"tint_w", clampf(w, 0.0, 1.0))
	for c in target.get_children():
		set_tint(c, colour, w)


## CPU mirror of the shader's mix, in linear light.
static func mix_linear(lit: Color, tint: Color, w: float) -> Color:
	var a := lit.srgb_to_linear()
	var b := tint.srgb_to_linear()
	return a.lerp(b, clampf(w, 0.0, 1.0)).linear_to_srgb()
