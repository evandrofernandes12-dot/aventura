shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
// Mar de nuvens embaixo das ilhas: duas camadas de ruído andando devagar, some no horizonte.
uniform vec3 clara : source_color = vec3(0.19, 0.23, 0.29);
uniform vec3 escura : source_color = vec3(0.035, 0.045, 0.07);
uniform vec3 longe : source_color = vec3(0.2, 0.25, 0.32);
varying vec2 p;
float h(vec2 q) { return fract(sin(dot(q, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 q) { vec2 i = floor(q), f = fract(q); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }

void vertex() {
	p = VERTEX.xz;
}

void fragment() {
	vec2 q = p * 0.035 + vec2(TIME * 0.02, 0.0);
	float k = n(q) * 0.55 + n(q * 2.1 + TIME * 0.015) * 0.3 + n(q * 4.7) * 0.15;
	vec3 c = mix(escura, clara, smoothstep(0.3, 0.72, k));
	ALBEDO = mix(c, longe, smoothstep(120.0, 330.0, length(p)));
}
