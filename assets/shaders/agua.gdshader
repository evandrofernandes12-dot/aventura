shader_type spatial;
render_mode specular_schlick_ggx;
varying vec3 mundo;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = mundo.xz * 0.55;
	float a = n(p + vec2(TIME * 0.5, TIME * 0.2)), b = n(p * 1.7 - vec2(TIME * 0.35, -TIME * 0.4));
	float linha = smoothstep(0.1, 0.0, abs(a - b));
	vec3 raso = vec3(0.05, 0.42, 0.52), fundo = vec3(0.02, 0.14, 0.32);
	ALBEDO = mix(raso, fundo, smoothstep(-35.0, -75.0, mundo.x)) + linha * vec3(0.35, 0.5, 0.55);
	ALPHA = 0.86;
	ROUGHNESS = 0.18;
	SPECULAR = 0.6;
}
