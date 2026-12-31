shader_type spatial;
// Cristal do feitiço: escuro nas bordas, aceso por dentro, pulsando como um coração.
uniform float sumiu = 0.0;
uniform vec3 fundo : source_color = vec3(0.33, 0.11, 0.4);
uniform vec3 luz = vec3(0.42, 0.03, 0.62);
uniform vec3 veia = vec3(1.0, 0.32, 0.95);
varying vec3 r;
float h(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
float n(vec3 p) { vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h(i), h(i + vec3(1, 0, 0)), f.x), mix(h(i + vec3(0, 1, 0)), h(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(h(i + vec3(0, 0, 1)), h(i + vec3(1, 0, 1)), f.x), mix(h(i + vec3(0, 1, 1)), h(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
void vertex() { r = vec3(UV, UV2.x); VERTEX *= 1.0 - sumiu; }
void fragment() {
	float f = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 dentro = r * 26.0 - VIEW * 1.6;
	float k = n(dentro + vec3(0.0, TIME * 0.6, 0.0));
	float veio = smoothstep(0.12, 0.0, abs(k - 0.5));
	float bate = 0.7 + 0.3 * pow(0.5 + 0.5 * sin(TIME * 3.2), 3.0);
	ALBEDO = fundo;
	EMISSION = (luz * k * f * 1.5 + veia * veio * f * 0.9 + luz * 0.75 * pow(1.0 - f, 3.0)) * bate;
	ROUGHNESS = 0.05;
	SPECULAR = 0.9;
}
