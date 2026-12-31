// Buraco de portal: escuro e fundo por dentro, borda de brasa que gira.
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform vec3 cor : source_color = vec3(0.2, 1.0, 0.6);
uniform vec3 cor2 : source_color = vec3(1.0, 0.6, 0.15);
float acaso(vec2 p) { return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5); }
float nuvem(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(acaso(i), acaso(i + vec2(1, 0)), f.x), mix(acaso(i + vec2(0, 1)), acaso(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec2 p = (UV - 0.5) * 2.0; float r = length(p); float a = atan(p.y, p.x);
	float borda = 0.86 + 0.07 * nuvem(vec2(a * 5.0 + TIME * 3.0, TIME * 2.0)) - 0.05 * nuvem(vec2(a * 11.0 - TIME * 5.0, 3.0));
	if (r > borda) discard;
	float g = a + 2.4 / (r + 0.25) - TIME * 1.6; // redemoinho
	float n = nuvem(vec2(g * 2.0, r * 6.0 + TIME * 1.5)) * nuvem(vec2(g * 4.0 + 7.0, r * 11.0));
	vec3 c = cor * n * r * r * 0.5 + vec3(0.004, 0.008, 0.01);
	vec2 e = floor(p * 26.0 / (0.5 + r)); c += cor * step(0.985, acaso(e)) * 0.5 * r;
	float f = smoothstep(borda - 0.17, borda, r);
	c += mix(cor, cor2, nuvem(vec2(a * 4.0 - TIME * 4.0, 1.0))) * f * f * 1.7;
	ALBEDO = c;
}
