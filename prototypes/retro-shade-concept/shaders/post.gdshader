// PROTOTYPE - NOT FOR PRODUCTION
// Question: Can Godot 4.7 Forward+ build the Retro Rendering frame and hold the 3:1 shade gap?
// Date: 2026-11-30
// World post pass at internal resolution (rule 1 step 2): YAK blur vertical pass, Brightness,
// vibrance, 5-bit Bayer dither. Rendered into a W_int x 270 viewport, then upscaled nearest.
shader_type canvas_item;

uniform sampler2D world_tex : filter_nearest;
uniform sampler2D blur_lin : filter_linear;
uniform vec2 internal_size = vec2(480.0, 270.0);
uniform float brightness = 1.0;
uniform float vibrance = 0.0;
uniform float blur_px = 0.0;
uniform int blur_taps = 8;
uniform float dither_amp = 1.0;
uniform bool dither_on = true;

vec3 dec(vec3 e) { return mix(e / 12.92, pow((e + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), e)); }
vec3 enc(vec3 l) { return mix(l * 12.92, 1.055 * pow(max(l, vec3(0.0)), vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), l)); }
float lum(vec3 c) { return dot(c, vec3(0.2126, 0.7152, 0.0722)); }

const float B4[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);

void fragment() {
	ivec2 isz = ivec2(internal_size);
	ivec2 ip = clamp(ivec2(floor(UV * internal_size)), ivec2(0), isz - 1);
	vec3 c;
	if (blur_px > 0.0) {
		vec2 centre = (vec2(ip) + 0.5) / internal_size;
		int half_t = blur_taps / 2;
		float sig = blur_px / 2.0;
		vec3 acc = vec3(0.0);
		float wsum = 0.0;
		for (int i = 0; i < half_t; i++) {
			float o = (float(i) + 0.5) * blur_px / float(half_t);
			float wgt = exp(-o * o / (2.0 * sig * sig));
			acc += (dec(texture(blur_lin, centre + vec2(0.0, o) / internal_size).rgb) + dec(texture(blur_lin, centre - vec2(0.0, o) / internal_size).rgb)) * wgt;
			wsum += 2.0 * wgt;
		}
		c = acc / wsum;
	} else {
		c = dec(texelFetch(world_tex, ip, 0).rgb);
	}
	// Brightness (Formula 8), linear, before vibrance
	c = min(vec3(1.0), brightness * c);
	// Vibrance (Formula 6), luminance-preserving with the gamut limit
	float y = lum(c);
	vec3 d = c - y;
	float s = 1.0 + vibrance;
	for (int k = 0; k < 3; k++) {
		if (d[k] > 1e-6) s = min(s, (1.0 - y) / d[k]);
		else if (d[k] < -1e-6) s = min(s, y / -d[k]);
	}
	c = y + d * max(s, 1.0);
	vec3 e = enc(c);
	if (dither_on) {
		float b = B4[(ip.y % 4) * 4 + (ip.x % 4)];
		e = clamp(floor(e * 31.0 + 0.5 + ((b + 0.5) / 16.0 - 0.5) * dither_amp) / 31.0, 0.0, 1.0);
	}
	COLOR = vec4(e, 1.0);
}
