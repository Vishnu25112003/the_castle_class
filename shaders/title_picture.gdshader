shader_type canvas_item;
// The title picture: soft edges, slow fog, and two small warm lights that breathe.

uniform float moving = 1.0;

float glow(vec2 uv, vec2 middle, vec2 size) {
	vec2 away = (uv - middle) / size;
	return exp(-dot(away, away));
}

void fragment() {
	vec4 picture = texture(TEXTURE, UV);
	float time = TIME * moving;
	float torch = glow(UV, vec2(0.33, 0.86), vec2(0.1, 0.1)) * (0.07 * sin(time * 2.3) + 0.04 * sin(time * 5.9));
	float door = glow(UV, vec2(0.897, 0.815), vec2(0.1, 0.05)) * 0.3 * sin(time * 0.9);
	picture.rgb *= 1.0 + torch + door;
	float fog = sin(UV.x * 7.0 - time * 0.16 + 1.7 * sin(UV.y * 5.0 + time * 0.09)) * sin(UV.x * 3.1 + time * 0.07 + UV.y * 4.0);
	picture.rgb += vec3(0.25, 0.42, 0.5) * 0.035 * moving * max(fog, 0.0) * smoothstep(0.35, 0.75, UV.y) * smoothstep(1.0, 0.8, UV.y);
	vec2 from_edge = min(UV, 1.0 - UV);
	picture.a *= smoothstep(0.0, 0.08, from_edge.x);
	COLOR = picture;
}
