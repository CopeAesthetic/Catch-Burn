// CRT filter (retro-rendering.md rule 12, Formula 8): one scanline per internal row, darkened in
// linear light, drawn over everything including the UI.
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform float internal_h = 270.0;
uniform float crt_mean_dark = 0.08;
uniform float crt_line_max = 0.4;

vec3 dec(vec3 e) { return mix(e / 12.92, pow((e + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), e)); }
vec3 enc(vec3 l) { return mix(l * 12.92, 1.055 * pow(max(l, vec3(0.0)), vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), l)); }

void fragment() {
	vec3 e = texture(screen_tex, SCREEN_UV).rgb;
	float out_h = 1.0 / SCREEN_PIXEL_SIZE.y;
	float y = floor(SCREEN_UV.y * out_h);
	float scale = out_h / internal_h;
	bool line_row = scale <= 1.0 || floor((y + 1.0) * internal_h / out_h) != floor(y * internal_h / out_h);
	if (line_row) {
		float line_dark = min(crt_line_max, crt_mean_dark * max(scale, 1.0));
		e = enc((1.0 - line_dark) * dec(e));
	}
	COLOR = vec4(e, 1.0);
}
