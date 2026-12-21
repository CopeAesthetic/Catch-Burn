// PROTOTYPE - NOT FOR PRODUCTION
// Question: Can Godot 4.7 Forward+ build the Retro Rendering frame and hold the 3:1 shade gap?
// Date: 2026-11-30
// Water with shade drawn inside it (ADR-0001 Decision 5): flat colour lit by the key's water light
// only (rule 5), never snapped. Each fragment's world XZ is tested against up to 128 wedge quads
// (convex point-in-quad, inclusive edges); inside any quad = Shade Water. Two points per vec4:
// quad i = wedges[2i] (p0.xy, p1.xy) and wedges[2i+1] (p2.xy, p3.xy), in water-plane metres (x, z).
shader_type spatial;
render_mode unshaded, cull_disabled, specular_disabled;

uniform vec4 lit_water : source_color = vec4(1.0);
uniform vec4 shade_water : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform vec3 water_light = vec3(1.0);
uniform int wedge_count = 0;
uniform vec4 wedges[256];

varying vec2 wxz;

void vertex() {
	wxz = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

float edge(vec2 a, vec2 b, vec2 p) {
	vec2 e = b - a;
	vec2 q = p - a;
	return e.x * q.y - e.y * q.x;
}

bool in_quad(vec2 p, vec2 a, vec2 b, vec2 c, vec2 d) {
	float s0 = edge(a, b, p);
	float s1 = edge(b, c, p);
	float s2 = edge(c, d, p);
	float s3 = edge(d, a, p);
	return (s0 >= 0.0 && s1 >= 0.0 && s2 >= 0.0 && s3 >= 0.0) || (s0 <= 0.0 && s1 <= 0.0 && s2 <= 0.0 && s3 <= 0.0);
}

void fragment() {
	bool shade = false;
	int n = min(wedge_count, 128);
	for (int i = 0; i < n; i++) {
		vec4 ab = wedges[2 * i];
		vec4 cd = wedges[2 * i + 1];
		if (in_quad(wxz, ab.xy, ab.zw, cd.xy, cd.zw)) {
			shade = true;
			break;
		}
	}
	ALBEDO = (shade ? shade_water.rgb : lit_water.rgb) * water_light;
}
