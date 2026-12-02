// PROTOTYPE - NOT FOR PRODUCTION
// Question: Can Godot 4.7 Forward+ build the Retro Rendering frame and hold the 3:1 shade gap?
// Date: 2026-11-30
// Land: per-vertex light (rule 3), per-object tint (rule 18), vertex snap + affine UV (rule 8, Formula 7).
shader_type spatial;
render_mode vertex_lighting, specular_disabled, cull_back;

uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D tex : source_color, filter_nearest_mipmap, repeat_enable;
uniform bool wobble = true;
uniform vec2 internal_size = vec2(480.0, 270.0);
uniform float snap_step = 1.5;
instance uniform vec4 tint_colour : source_color = vec4(1.0);
instance uniform float tint_w = 0.0;

varying vec3 uvw;

void vertex() {
	vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	float w = 1.0;
	if (wobble && clip.w > 0.0) {
		vec2 ndc = clip.xy / clip.w;
		vec2 px = (ndc + 1.0) * 0.5 * internal_size;
		px = round(px / snap_step) * snap_step;
		clip.xy = (2.0 * px / internal_size - 1.0) * clip.w;
		w = clip.w; // affine: UV x w trick
	}
	POSITION = clip;
	uvw = vec3(UV * w, w);
}

void fragment() {
	vec2 uv = uvw.xy / uvw.z;
	vec3 a = albedo.rgb * texture(tex, uv).rgb;
	// lit + (tint - lit) * w  ==  lit * (1 - w) + tint * w ; fog is applied after by the engine
	ALBEDO = a * (1.0 - tint_w);
	EMISSION = tint_colour.rgb * tint_w;
}
