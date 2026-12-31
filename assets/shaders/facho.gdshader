shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Fio de luz que desce da superfície.
uniform float semente = 0.0;
void fragment() {
	float x = abs(UV.x * 2.0 - 1.0);
	float a = pow(1.0 - x, 1.8) * smoothstep(1.0, 0.25, UV.y) * smoothstep(0.0, 0.1, UV.y);
	ALBEDO = vec3(0.2, 0.62, 0.62) * a * (0.42 + 0.14 * sin(TIME * 0.6 + semente * 5.0)) * (0.8 + 0.2 * sin(UV.x * 21.0 + TIME * 0.4 + semente));
}
