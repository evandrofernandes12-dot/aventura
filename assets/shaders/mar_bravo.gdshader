shader_type spatial;
render_mode specular_schlick_ggx;
// Mar de tempestade: ondas de verdade na malha, crista clara e espuma.
varying vec3 mundo;
varying float crista;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float onda(vec2 p) {
	float a = sin(dot(p, vec2(0.16, 0.07)) + TIME * 1.1), b = sin(dot(p, vec2(-0.09, 0.21)) + TIME * 1.5);
	return a * 0.42 + b * 0.3 + sin(dot(p, vec2(0.37, 0.29)) - TIME * 2.0) * 0.12;
}

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	crista = onda(mundo.xz);
	VERTEX.y += crista;
	float e = 0.6;
	NORMAL = normalize(vec3(crista - onda(mundo.xz + vec2(e, 0)), e, crista - onda(mundo.xz + vec2(0, e))));
}

void fragment() {
	vec2 p = mundo.xz;
	float a = n(p * 0.9 + vec2(TIME * 0.6, TIME * 0.25)), b = n(p * 1.9 - vec2(TIME * 0.4, -TIME * 0.5));
	float linha = smoothstep(0.09, 0.0, abs(a - b)) * smoothstep(-0.2, 0.6, crista);
	float espuma = smoothstep(0.5, 0.85, crista + a * 0.35 - 0.1) * b;
	ALBEDO = mix(vec3(0.008, 0.02, 0.026), vec3(0.03, 0.075, 0.08), smoothstep(-0.7, 0.8, crista)) + (linha * 0.12 + espuma * 0.4) * vec3(0.8, 0.95, 1.0);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4((a - 0.5) * 0.35, 0.0, (b - 0.5) * 0.35, 0.0)).xyz);
	ROUGHNESS = 0.22;
	SPECULAR = 0.55;
}
