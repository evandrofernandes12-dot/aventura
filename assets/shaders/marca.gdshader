shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled;
// Pegadas e sombra de contato, desenhadas por fórmula. INSTANCE_CUSTOM: x = tipo (0 sombra, 1 bota, 2 pata), y = força, z = lado.
uniform vec3 cor : source_color = vec3(0.1, 0.08, 0.12);
uniform vec3 brilho : source_color = vec3(1.0);
uniform float relevo = 0.4;
varying vec3 dado;

void vertex() {
	dado = INSTANCE_CUSTOM.xyz;
}

float elipse(vec2 p, vec2 c, vec2 r) {
	return length((p - c) / r);
}

float bota(vec2 p) {
	float d = min(elipse(p, vec2(0.05, -0.36), vec2(0.36, 0.5)), elipse(p, vec2(-0.02, 0.52), vec2(0.27, 0.32)));
	return smoothstep(1.0, 0.72, d);
}

float pata(vec2 p) {
	float d = elipse(p, vec2(0.0, 0.25), vec2(0.45, 0.5));
	for (int i = -1; i < 2; i++) {
		vec2 q = p - vec2(float(i) * 0.42, -0.42 + abs(float(i)) * 0.14);
		d = min(d, length(q / vec2(0.19, 0.4)));
	}
	return smoothstep(1.0, 0.75, d);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	if (dado.x < 0.5) {
		float a = 1.0 - smoothstep(0.1, 1.0, length(p));
		ALBEDO = vec3(0.03, 0.02, 0.07);
		ALPHA = a * a * dado.y;
	} else {
		p.x *= dado.z;
		vec2 luz = vec2(0.09, 0.09);
		float m = dado.x < 1.5 ? bota(p) : pata(p);
		float n = dado.x < 1.5 ? bota(p - luz) : pata(p - luz);
		float borda = clamp(n - m, 0.0, 1.0) * relevo; // beirada que pega sol
		ALBEDO = mix(cor, brilho, borda / max(borda + m, 0.001));
		ALPHA = max(m * 0.9, borda) * dado.y;
	}
}
