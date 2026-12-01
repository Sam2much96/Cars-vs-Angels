// Animated water surface for the city's harbour and rivers.
// The web version planned three.js' Water shader (src/Level/water.ts); this is a
// lighter equivalent that runs on the Compatibility renderer: two scrolling wave
// layers perturb the normal, with a fresnel-tinted colour.
shader_type spatial;
render_mode cull_disabled;

uniform vec3 deep_color : source_color = vec3(0.0, 0.12, 0.06);
uniform vec3 shallow_color : source_color = vec3(0.10, 0.32, 0.38);
uniform float wave_scale = 0.08;
uniform float wave_speed = 0.6;
uniform float wave_strength = 0.35;

float waves(vec2 p, float t) {
	return sin(p.x * 1.0 + t) * 0.5 + sin(p.y * 1.3 - t * 0.8) * 0.5
		+ sin((p.x + p.y) * 0.7 + t * 1.3) * 0.25;
}

void fragment() {
	vec3 world = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec2 p = world.xz * wave_scale;
	float t = TIME * wave_speed;
	float e = 0.05;
	float h = waves(p, t);
	vec3 n_world = normalize(vec3(
		(h - waves(p + vec2(e, 0.0), t)) / e * wave_strength,
		1.0,
		(h - waves(p + vec2(0.0, e), t)) / e * wave_strength));
	NORMAL = normalize((VIEW_MATRIX * vec4(n_world, 0.0)).xyz);
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = mix(deep_color, shallow_color, fresnel);
	ROUGHNESS = 0.08;
	METALLIC = 0.0;
	SPECULAR = 0.6;
}
