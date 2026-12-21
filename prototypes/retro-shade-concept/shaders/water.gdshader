// PROTOTYPE - NOT FOR PRODUCTION
// Question: Can Godot 4.7 Forward+ build the Retro Rendering frame and hold the 3:1 shade gap?
// Date: 2026-11-30
// Water and shade: flat colour lit by the key's water light only (rule 5). Never snapped.
shader_type spatial;
render_mode unshaded, cull_disabled, specular_disabled;

uniform vec4 water : source_color = vec4(1.0);
uniform vec3 water_light = vec3(1.0);

void fragment() {
	ALBEDO = water.rgb * water_light;
}
