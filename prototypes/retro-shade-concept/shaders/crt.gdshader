// PROTOTYPE - NOT FOR PRODUCTION
// Question: Can Godot 4.7 Forward+ build the Retro Rendering frame and hold the 3:1 shade gap?
// Date: 2026-11-30
// CRT filter (rule 12, Formula 8): one scanline per internal row, darkened in linear light, UI included.
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform int out_h = 800;
uniform int internal_h = 270;
uniform float crt_mean_dark = 0.08;
uniform float crt_line_max = 0.4;

vec3 dec(vec3 e) { return mix(e / 12.92, pow((e + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), e)); }
vec3 enc(vec3 l) { return mix(l * 12.92, 1.055 * pow(max(l, vec3(0.0)), vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), l)); }

void fragment() {
	vec3 e = texture(screen_tex, SCREEN_UV).rgb;
	int y = int(floor(UV.y * float(out_h)));
	float scale = float(out_h) / float(internal_h);
	bool line_row = scale <= 1.0 || ((y + 1) * internal_h) / out_h != (y * internal_h) / out_h;
	if (line_row) {
		float line_dark = min(crt_line_max, crt_mean_dark * max(scale, 1.0));
		e = enc((1.0 - line_dark) * dec(e));
	}
	COLOR = vec4(e, 1.0);
}
