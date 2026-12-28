shader_type canvas_item;
// The corners of the picture are black. The middle, where Aran is, never changes.

uniform float strength : hint_range(0.0, 1.0) = 0.8;

void fragment() {
	vec2 away = (UV - vec2(0.5, 0.54)) * vec2(1.0, 0.92);
	COLOR = vec4(0.0, 0.0, 0.0, strength * smoothstep(0.36, 0.78, length(away)));
}
