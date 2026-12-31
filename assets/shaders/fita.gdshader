// Fio de energia: miolo claro, beirada que some, pulsos que correm.
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
void fragment() {
	float m = 1.0 - abs(UV.y - 0.5) * 2.0;
	float v = pow(m, 2.0) * (0.75 + 0.35 * sin(UV.x * 24.0 - TIME * 22.0));
	ALBEDO = mix(COLOR.rgb, vec3(1.0, 0.85, 0.6), pow(m, 6.0) * 0.6) * max(v, 0.0) * COLOR.a; ALPHA = clamp(v * COLOR.a, 0.0, 1.0);
}
