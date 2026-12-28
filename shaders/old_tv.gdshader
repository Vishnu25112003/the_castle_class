shader_type canvas_item;
// The headache: an old TV with no signal. At first almost nothing is seen, and
// each memory is a little clearer.

uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D picture : source_color, repeat_disable, filter_linear;
uniform bool has_picture = false;
uniform float amount : hint_range(0.0, 1.0) = 0.0;
uniform float clarity : hint_range(0.0, 1.0) = 0.0;
// Less flashing: no shaking, softer dots, and they change slowly.
uniform bool gentle = false;
uniform float seconds = 0.0;

float dots(vec2 place) {
	return fract(sin(dot(place, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	float speed = gentle ? 3.0 : 24.0;
	float beat = floor(seconds * speed);
	vec2 cell = floor(FRAGCOORD.xy / 3.0);
	vec2 place = SCREEN_UV;
	if (!gentle) {
		float row = dots(vec2(floor(UV.y * 60.0), beat));
		place.x += (row - 0.5) * 0.05 * amount * (1.0 - clarity * 0.7);
		place.y += (dots(vec2(beat, 3.0)) - 0.5) * 0.02 * amount;
	}
	vec3 base = texture(screen, place).rgb;
	if (has_picture) {
		base = mix(base, texture(picture, UV + place - SCREEN_UV).rgb, amount);
	}
	float grey = dots(cell + vec2(beat * 7.0, beat * 13.0));
	if (gentle) {
		grey = mix(0.32, grey, 0.35);
	}
	float strength = amount * mix(0.95, 0.12, clarity) * (gentle ? 0.7 : 1.0);
	vec3 result = mix(base, vec3(grey * 0.62), strength);
	result *= 1.0 - 0.18 * amount * step(0.5, fract(FRAGCOORD.y / 6.0));
	COLOR = vec4(result, 1.0);
}
