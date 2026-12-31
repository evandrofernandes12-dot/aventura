shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Barreira da Rainha: fumaça escura que sobe, rasgada por fios de luz violeta.
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;
uniform vec2 tam = vec2(20.0, 7.0);
void fragment() {
	vec2 p = UV * tam;
	float a = texture(ruido, p * vec2(0.055, 0.03) + vec2(TIME * 0.012, TIME * 0.05)).r;
	float b = texture(ruido, p * vec2(0.11, 0.05) + vec2(-TIME * 0.02 + a * 0.35, TIME * 0.085)).r;
	float fumo = smoothstep(0.25, 0.75, a * 0.55 + b * 0.55);
	float fio = pow(clamp(1.0 - abs(a - b) * 7.0, 0.0, 1.0), 5.0);
	float pe = smoothstep(0.55, 1.0, UV.y);
	float borda = smoothstep(0.0, 0.45, UV.y) * smoothstep(0.0, 0.06, UV.x) * smoothstep(0.0, 0.06, 1.0 - UV.x);
	ALBEDO = mix(vec3(0.012, 0.006, 0.03), vec3(0.1, 0.03, 0.2), fumo) + vec3(0.75, 0.28, 1.7) * fio * (0.55 + pe) + vec3(0.3, 0.08, 0.6) * pe * pe * 0.6;
	ALPHA = clamp(borda * (0.5 + 0.45 * fumo + fio), 0.0, 0.94);
}
