// Fireflies Shader (Drifting Blinking Lights) for Godot 4 — 2D CanvasItem version
//
// Soft glowing fireflies that wander and blink over a CanvasItem texture.
// Put this material on the Sprite2D/TextureRect that should carry the effect;
// the glow is masked by the texture alpha so transparent areas stay empty.

shader_type canvas_item;
render_mode unshaded;

group_uniforms motion;
// How far each firefly wanders inside its cell.
uniform float drift_radius : hint_range(0.0, 4.0) = 0.8;
uniform float drift_speed : hint_range(0.0, 3.0) = 0.6;

group_uniforms blink;
uniform float blink_speed : hint_range(0.0, 6.0) = 1.4;
// 0 = a slow steady breath, 1 = short sharp flashes.
uniform float blink_sharpness : hint_range(0.0, 1.0) = 0.6;
// Lowest brightness between blinks.
uniform float min_glow : hint_range(0.0, 1.0) = 0.0;

group_uniforms look;
uniform vec4 color : source_color = vec4(0.75, 1.0, 0.25, 1.0);
uniform vec4 color_core : source_color = vec4(1.0, 1.0, 0.8, 1.0);
// Size of the glow, in relative pixels.
uniform float size : hint_range(0.01, 1.0) = 0.22;
uniform float intensity : hint_range(0.0, 8.0) = 3.0;

const vec2 GRID = vec2(16.0, 9.0);

float ff_hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	vec4 modulate = COLOR;

	vec2 tex_size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 cell_size = tex_size / GRID;
	vec2 grid_uv = UV * GRID;
	vec2 cell = floor(grid_uv);
	vec2 local_uv = fract(grid_uv);

	float a = ff_hash(cell);
	float b = ff_hash(cell + vec2(17.3, 5.7));
	float c = ff_hash(cell + vec2(41.9, 3.1));

	float t = TIME * drift_speed;
	vec2 drift = vec2(
		sin(t * (0.6 + a) + c * 30.0) + 0.5 * sin(t * 1.7 + b * 20.0),
		0.6 * sin(t * (0.5 + b) + a * 25.0)
	);
	vec2 center = vec2(0.25 + 0.5 * a, 0.25 + 0.5 * b);
	vec2 firefly_pos = center + drift * drift_radius * 0.035;

	float radius = max(size, 0.01) * 12.0;
	vec2 delta_px = (local_uv - firefly_pos) * cell_size;
	float r = length(delta_px) / radius;

	float glow = exp(-r * r * 5.0);
	float core = exp(-r * r * 40.0);

	float s = 0.5 + 0.5 * sin(TIME * blink_speed * (0.6 + a * 0.8) * 6.2832 * 0.5 + c * 60.0);
	s = mix(s, pow(s, 6.0), blink_sharpness);
	float blink = mix(min_glow, 1.0, s);

	float mask = smoothstep(1.0, 0.7, r) * base.a;
	vec3 firefly = (color.rgb * glow + color_core.rgb * core) * intensity * blink * mask;

	COLOR = vec4(base.rgb + firefly, base.a) * modulate;
}
