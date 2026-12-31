shader_type spatial;
// Olho de réptil. feitico = 1: vermelho e aceso, com veias; 0: âmbar esverdeado, natural.
uniform float feitico = 1.0;
uniform float aceso = 1.0;
uniform float brilho = 1.0;
uniform float redondo = 0.0; // 1 = pupila redonda
uniform vec3 rumo = vec3(1.0, 0.06, -0.34);
uniform vec3 centro = vec3(0.335, 4.665, -2.6);
varying vec3 d;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { d = vec3(abs(UV.x), UV.y, UV2.x) - centro; }
void fragment() {
	vec3 e1 = normalize(rumo);
	vec3 e2 = normalize(cross(vec3(0.0, 1.0, 0.0), e1));
	vec3 q = normalize(d);
	vec2 o = vec2(dot(q, e2), dot(q, cross(e1, e2)));
	float r = length(o) / 0.6;
	float a = atan(o.y, o.x);
	float fibra = n(vec2(a * 14.0, r * 3.0)) * 0.6 + n(vec2(a * 37.0, r * 5.0)) * 0.4;
	float tremor = 0.012 * sin(TIME * 0.9) ;
	float larg = mix(0.13, 0.075, feitico) + tremor;
	float pup = smoothstep(larg, larg + 0.05, abs(o.x) + o.y * o.y * 0.26);
	pup = mix(pup, smoothstep(0.17, 0.23, length(o)), redondo);
	vec3 calma = mix(vec3(0.62, 0.42, 0.09), vec3(0.2, 0.2, 0.05), smoothstep(0.25, 0.9, r)) * (0.35 + fibra);
	vec3 raiva = mix(vec3(0.95, 0.09, 0.02), vec3(0.3, 0.004, 0.004), smoothstep(0.2, 0.95, r)) * (0.3 + 1.1 * fibra);
	vec3 iris = mix(calma, raiva, feitico) * pup;
	float veia = smoothstep(0.08, 0.0, abs(n(o * 11.0) - 0.5)) * feitico;
	vec3 branco = mix(vec3(0.16, 0.11, 0.06), vec3(0.17, 0.02, 0.015), feitico) + vec3(0.25, 0.0, 0.0) * veia;
	float fora = smoothstep(0.88, 1.0, r);
	vec3 c = mix(iris * (1.0 - 0.8 * smoothstep(0.74, 0.92, r)), branco, fora);
	ALBEDO = c * mix(2.6, 1.0, feitico);
	EMISSION = c * mix(0.4, 1.5, feitico) * (1.0 - 0.7 * fora) * brilho * mix(0.35, 1.0, clamp(aceso, 0.0, 2.2));
	ROUGHNESS = 0.04;
	SPECULAR = 0.7;
}
