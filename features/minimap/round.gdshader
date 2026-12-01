// Shows the map texture as a circle with a light rim and a dark outer ring
// (the web version's border-radius: 50%, border and box-shadow).
shader_type canvas_item;

uniform vec4 rim_color : source_color = vec4(1.0, 1.0, 1.0, 0.25);
uniform vec4 outer_color : source_color = vec4(0.0, 0.0, 0.0, 0.6);

void fragment() {
	float r = distance(UV, vec2(0.5)) * 2.0;
	vec4 map = texture(TEXTURE, UV);
	if (r > 1.0) {
		discard;
	} else if (r > 0.95) {
		COLOR = outer_color;
	} else if (r > 0.92) {
		COLOR = rim_color;
	} else {
		COLOR = vec4(map.rgb, 1.0);
	}
}
