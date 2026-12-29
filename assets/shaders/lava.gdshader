shader_type spatial;
render_mode unshaded, fog_disabled;
// Lava: crostas escuras que andam devagar, com brilho por baixo.
varying vec3 mundo;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = mundo.xz * 0.55 + vec2(TIME * 0.22, 0.0);
	float a = n(p + n(p * 1.7 - TIME * 0.1) * 1.4) * 0.65 + n(p * 2.9) * 0.35;
	vec3 c = mix(vec3(1.7, 0.75, 0.12), vec3(1.15, 0.2, 0.03), smoothstep(0.25, 0.5, a));
	ALBEDO = mix(c, vec3(0.16, 0.04, 0.05), smoothstep(0.52, 0.68, a));
}
