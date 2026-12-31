// Onda de som: a crista é o desenho de um som, com barras finas que vibram. UV.x = ângulo, UV.y = altura (parede) ou 1..2 (rastro no chão).
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
void fragment() {
	float a = UV.x; float v; vec3 c = COLOR.rgb;
	if (UV.y <= 1.0) {
		float som = 0.66 + 0.2 * sin(a * 7.0 - TIME * 17.0) + 0.12 * sin(a * 17.0 + TIME * 29.0);
		float h = UV.y / som; // parede de ar: camadas que tremem, beirada viva
		float camada = 0.5 + 0.5 * sin(h * 21.0 - TIME * 40.0 + sin(a * 9.0) * 1.5);
		v = step(h, 1.0) * (0.24 + 0.5 * camada * h) + smoothstep(0.1, 0.0, abs(h - 1.0)) * 0.95 + smoothstep(0.12, 0.0, UV.y) * 1.5;
		c = mix(c, vec3(1.0), smoothstep(0.06, 0.0, UV.y) * 0.6);
	} else {
		float q = UV.y - 1.0;
		v = pow(1.0 - q, 2.0) * 0.55 * (0.55 + 0.45 * sin(q * 26.0));
	}
	ALBEDO = c * v * COLOR.a; ALPHA = clamp(v * COLOR.a, 0.0, 1.0);
}
