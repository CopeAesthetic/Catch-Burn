// PROTOTYPE - NOT FOR PRODUCTION
// Question: Can Godot 4.7 Forward+ build the Retro Rendering frame and hold the 3:1 shade gap?
// Date: 2026-11-30
// YAK blur, horizontal pass, at internal resolution, in linear light (Formula 6).
shader_type canvas_item;

uniform sampler2D world_lin : filter_linear;
uniform vec2 internal_size = vec2(480.0, 270.0);
uniform float blur_px = 0.0;
uniform int blur_taps = 8;

vec3 dec(vec3 e) { return mix(e / 12.92, pow((e + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), e)); }
vec3 enc(vec3 l) { return mix(l * 12.92, 1.055 * pow(max(l, vec3(0.0)), vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), l)); }

void fragment() {
	vec2 centre = (floor(UV * internal_size) + 0.5) / internal_size;
	if (blur_px <= 0.0) {
		COLOR = vec4(texture(world_lin, centre).rgb, 1.0);
	} else {
		int half_t = blur_taps / 2;
		float sig = blur_px / 2.0;
		vec3 acc = vec3(0.0);
		float wsum = 0.0;
		for (int i = 0; i < half_t; i++) {
			float o = (float(i) + 0.5) * blur_px / float(half_t);
			float wgt = exp(-o * o / (2.0 * sig * sig));
			acc += (dec(texture(world_lin, centre + vec2(o, 0.0) / internal_size).rgb) + dec(texture(world_lin, centre - vec2(o, 0.0) / internal_size).rgb)) * wgt;
			wsum += 2.0 * wgt;
		}
		COLOR = vec4(enc(acc / wsum), 1.0);
	}
}
