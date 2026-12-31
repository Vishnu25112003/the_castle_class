shader_type canvas_item;
// The edges of a picture fade away, so it has no hard border on a black screen.

void fragment() {
	vec2 from_edge = min(UV, 1.0 - UV);
	COLOR.a *= smoothstep(0.0, 0.08, from_edge.x) * smoothstep(0.0, 0.04, from_edge.y);
}
