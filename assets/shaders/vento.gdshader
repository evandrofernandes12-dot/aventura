shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p, float w) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); float a = mod(i.x, w); float b = mod(i.x + 1.0, w); return mix(mix(h(vec2(a, i.y)), h(vec2(b, i.y)), f.x), mix(h(vec2(a, i.y + 1.0)), h(vec2(b, i.y + 1.0)), f.x), f.y); }
void fragment() {
	float x = UV.x + UV.y * 1.0 - TIME * 0.6; float a = n(vec2(x * 5.0, UV.y * 22.0), 5.0) * 0.6 + n(vec2(x * 9.0, UV.y * 47.0), 9.0) * 0.4;
	ALBEDO = mix(vec3(0.3, 0.27, 0.62), vec3(0.9, 0.93, 1.0), smoothstep(0.45, 0.8, a));
	ALPHA = smoothstep(0.38, 0.68, a) * 0.8 * smoothstep(0.0, 0.15, UV.y) * smoothstep(1.0, 0.8, UV.y);
}
