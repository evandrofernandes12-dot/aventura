shader_type sky;
// Fim de tarde: ouro no horizonte, roxo no alto, nuvens escuras abrindo em volta da Fenda.
uniform vec3 alto : source_color = vec3(0.16, 0.13, 0.42);
uniform vec3 baixo : source_color = vec3(1.0, 0.62, 0.42);
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float fb(vec2 p) { return n(p) * 0.5 + n(p * 2.03) * 0.25 + n(p * 4.1) * 0.13 + n(p * 8.3) * 0.07; }

void sky() {
	float y = max(EYEDIR.y, 0.0);
	vec3 c = mix(baixo, alto, pow(y, 0.5));
	vec2 q = EYEDIR.xz / (EYEDIR.y + 0.16) * 1.3;
	float k = smoothstep(0.42, 0.8, fb(q + vec2(3.1, 1.7))) * smoothstep(-0.02, 0.22, EYEDIR.y);
	c = mix(c, mix(baixo * 0.55, alto * 0.5, 0.5) + baixo * 0.45 * pow(1.0 - y, 4.0), k * 0.8);
	float f = max(dot(EYEDIR, normalize(vec3(-0.24, 0.3, -1.0))), 0.0); // clarão violeta em volta da Fenda
	c += vec3(0.32, 0.12, 0.6) * pow(f, 14.0) * 0.8;
	COLOR = EYEDIR.y < 0.0 ? baixo : c;
}
