// Retro land material (ADR-0001 D4): per-vertex lighting, screen-grid vertex snap, flat albedo,
// instance tint for Interaction (tint_colour / tint_w must not be renamed).
shader_type spatial;
render_mode vertex_lighting, specular_disabled, cull_back;

uniform vec4 albedo : source_color = vec4(0.7, 0.7, 0.7, 1.0);
uniform vec2 internal_size = vec2(480.0, 270.0);
uniform float snap_step_px = 1.0;
uniform bool wobble = true;
instance uniform vec4 tint_colour : source_color = vec4(1.0);
instance uniform float tint_w = 0.0;

void vertex() {
	if (wobble) {
		vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
		vec2 grid = internal_size * 0.5 / max(snap_step_px, 0.5);
		vec2 ndc = clip.xy / clip.w;
		ndc = round(ndc * grid) / grid;
		clip.xy = ndc * clip.w;
		POSITION = clip;
	}
}

void fragment() {
	ALBEDO = mix(albedo.rgb, tint_colour.rgb, clamp(tint_w, 0.0, 1.0));
}
