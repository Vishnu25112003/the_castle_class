shader_type spatial;
render_mode cull_disabled;
// A loose end of Aran's scarf. It hangs from its top, flies back when he runs, and never hangs quite still.

uniform sampler2D picture : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D bumps : hint_normal, repeat_enable, filter_linear_mipmap;
uniform float wind = 0.0;
uniform float late = 0.0;

void vertex() {
	float down = max(-VERTEX.y, 0.0);
	float wave = sin(TIME * mix(1.4, 9.0, wind) - down * 8.0 + late);
	float back = 0.55 * wind * down * down + (0.03 + 0.09 * wind) * wave * down;
	VERTEX.x -= back;
	VERTEX.y += 0.6 * wind * wind * down * down * down;
	VERTEX.z += 0.05 * down * sin(TIME * mix(0.9, 5.0, wind) - down * 5.0 + late * 2.0);
}

void fragment() {
	vec3 red = texture(picture, UV).rgb * COLOR.rgb;
	ALBEDO = red;
	ROUGHNESS = 0.95;
	NORMAL_MAP = texture(bumps, UV).rgb;
	EMISSION = red * 0.14;
}
