// Post pass at internal resolution (ADR-0001 D6): blur -> Brightness -> vibrance -> sRGB encode -> dither.
// The viewport texture arrives sRGB-encoded, so colour math decodes to linear first.
shader_type canvas_item;

uniform float brightness = 1.0;
uniform float vibrance = 1.0;
uniform float blur_px = 0.0;
uniform float dither_amp = 1.0;

vec3 to_linear(vec3 c) { return pow(max(c, vec3(0.0)), vec3(2.2)); }
vec3 to_srgb(vec3 c) { return pow(max(c, vec3(0.0)), vec3(1.0 / 2.2)); }

float bayer4(vec2 p) {
	int x = int(mod(p.x, 4.0));
	int y = int(mod(p.y, 4.0));
	int i = x + y * 4;
	float m[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	return m[i] / 16.0 - 0.5;
}

void fragment() {
	vec3 c;
	if (blur_px > 0.01) {
		vec3 acc = vec3(0.0);
		float wsum = 0.0;
		for (int i = -4; i <= 4; i++) {
			float w = exp(-float(i * i) / 8.0);
			acc += to_linear(texture(TEXTURE, UV + vec2(float(i) * blur_px * 0.5 * TEXTURE_PIXEL_SIZE.x, 0.0)).rgb) * w;
			wsum += w;
		}
		c = acc / wsum;
	} else {
		c = to_linear(texture(TEXTURE, UV).rgb);
	}
	c *= brightness;
	float luma = dot(c, vec3(0.2126, 0.7152, 0.0722));
	c = max(mix(vec3(luma), c, vibrance), vec3(0.0));
	vec3 s = to_srgb(c);
	float levels = 31.0;
	s = floor(s * levels + 0.5 + bayer4(FRAGCOORD.xy) * dither_amp) / levels;
	COLOR = vec4(clamp(s, 0.0, 1.0), 1.0);
}
