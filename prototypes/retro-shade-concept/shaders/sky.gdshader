// PROTOTYPE - NOT FOR PRODUCTION
// Question: Can Godot 4.7 Forward+ build the Retro Rendering frame and hold the 3:1 shade gap?
// Date: 2026-11-30
shader_type sky;

uniform vec3 horizon : source_color = vec3(0.7);
uniform vec3 zenith : source_color = vec3(0.6);

void sky() {
	float t = clamp(EYEDIR.y, 0.0, 1.0);
	COLOR = mix(horizon, zenith, sqrt(t));
}
