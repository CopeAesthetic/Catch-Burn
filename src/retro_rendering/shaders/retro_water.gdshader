// Retro water (ADR-0001 D5): unshaded, never snapped or tinted. Shade is drawn only by the
// in-shade test against the wedge list (4 points per wedge, water-plane x/z metres).
shader_type spatial;
render_mode unshaded, cull_disabled, specular_disabled;

uniform vec4 lit_water : source_color = vec4(0.37, 0.6, 0.75, 1.0);
uniform vec4 shade_water : source_color = vec4(0.13, 0.27, 0.35, 1.0);
uniform float water_light = 1.0;
uniform vec2 wedges[512];
uniform int wedge_count = 0;
uniform float time_s = 0.0;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float cross2(vec2 a, vec2 b) {
	return a.x * b.y - a.y * b.x;
}

bool in_quad(vec2 p, vec2 a, vec2 b, vec2 c, vec2 d) {
	float s0 = cross2(b - a, p - a);
	float s1 = cross2(c - b, p - b);
	float s2 = cross2(d - c, p - c);
	float s3 = cross2(a - d, p - d);
	bool neg = s0 < 0.0 || s1 < 0.0 || s2 < 0.0 || s3 < 0.0;
	bool pos = s0 > 0.0 || s1 > 0.0 || s2 > 0.0 || s3 > 0.0;
	return !(neg && pos);
}

void fragment() {
	vec2 p = world_pos.xz;
	bool shaded = false;
	for (int i = 0; i < wedge_count; i++) {
		int k = i * 4;
		if (in_quad(p, wedges[k], wedges[k + 1], wedges[k + 2], wedges[k + 3])) {
			shaded = true;
			break;
		}
	}
	vec3 c = shaded ? shade_water.rgb : lit_water.rgb;
	float ripple = sin(p.x * 0.9 + time_s * 1.3) * sin(p.y * 0.7 - time_s * 0.9);
	c *= 1.0 + 0.05 * step(0.6, ripple);
	ALBEDO = c * water_light;
}
