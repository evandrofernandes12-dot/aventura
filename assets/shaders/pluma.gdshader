shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Pena de brasa: escura como carvão, com fios finos e fogo correndo por dentro.
uniform float acesa = 1.0;
varying vec3 p;
void vertex() { p = VERTEX; }
float h(vec3 q) { return fract(sin(dot(q, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
float n(vec3 q) { vec3 i = floor(q), f = fract(q); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h(i), h(i + vec3(1, 0, 0)), f.x), mix(h(i + vec3(0, 1, 0)), h(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(h(i + vec3(0, 0, 1)), h(i + vec3(1, 0, 1)), f.x), mix(h(i + vec3(0, 1, 1)), h(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
void fragment() {
	vec3 q = p * vec3(1.0, 1.0, 0.4);
	float fogo = n(q * 5.0 + vec3(0.0, -TIME * 1.3, TIME * 0.4)) * 0.6 + n(q * 13.0 + vec3(0.0, -TIME * 2.6, 0.0)) * 0.4;
	float fio = 0.86 + 0.14 * sin((abs(p.x) * 0.8 + p.y) * 120.0 + n(p * 30.0) * 4.0);
	float k = smoothstep(0.25, 0.7, fogo);
	vec3 brasa = COLOR.rgb * COLOR.rgb * 0.42;
	ALBEDO = mix(brasa, COLOR.rgb * 1.15, k * acesa) * fio;
}
