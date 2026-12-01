// Falling rain, animated entirely on the GPU.
// Each drop is a small quad that turns to face the camera sideways: a square for
// light-rain dots, a long thin one for heavy-rain streaks. Its vertices hold the
// drop's home position in a 200 m square and its start height; the shader makes
// it fall at `speed`, wraps it back to the top at the ground, and keeps the square
// centred on `origin` (the player), as Rain.ts respawns drops around the player.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

uniform vec3 origin;
uniform float area = 200.0;
uniform float top = 80.0;
uniform float speed = 45.0;
uniform float drop_length = 1.8;
uniform float drop_width = 0.035;
uniform float opacity = 0.0;
uniform vec3 color : source_color = vec3(0.667, 0.8, 1.0);

void vertex() {
	// VERTEX.xz: home position in [-area/2, area/2]; VERTEX.y: start height.
	// UV.x: 0 at the drop's top, 1 at its bottom; UV.y: -1 or 1, its two sides.
	vec2 rel = (fract((VERTEX.xz - origin.xz) / area + 0.5) - 0.5) * area;
	float y = top - mod(VERTEX.y + TIME * speed, top) - UV.x * drop_length;
	vec3 world = vec3(origin.x + rel.x, y, origin.z + rel.y);
	vec3 camera_right = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	world += camera_right * UV.y * drop_width * 0.5;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(world, 1.0)).xyz;
}

void fragment() {
	ALBEDO = color;
	ALPHA = opacity;
}
