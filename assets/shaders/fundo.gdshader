shader_type spatial;
// Pedra, areia e madeira do fundo do mar: a luz da superfície dança por cima e some conforme desce.
uniform sampler2D foto : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D areia : source_color, repeat_enable, filter_linear_mipmap;
uniform float escala = 0.3;
uniform vec3 tom = vec3(1.0);
uniform float chao = 0.0; // 1 = relevo: a cor da malha diz quanto há de areia (r) e de calçada (g)
uniform float brilha = 0.0; // coral que acende no escuro
varying vec3 m;
varying vec3 mn;
void vertex() { m = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; mn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
float rede(vec2 p) { // teia de luz da água
	float a = 0.0;
	vec2 q = p;
	for (int i = 0; i < 3; i++) { q += vec2(sin(q.y * 1.7 + TIME * 0.7), cos(q.x * 1.5 - TIME * 0.6)) * 0.55; a += abs(sin(q.x + q.y * 0.4) * cos(q.y - q.x * 0.3)); q *= 1.6; }
	return pow(clamp(1.0 - a * 0.55, 0.0, 1.0), 3.0);
}
void fragment() {
	vec3 w = pow(abs(mn), vec3(4.0)); w /= w.x + w.y + w.z;
	vec3 r = texture(foto, m.zy * escala).rgb * w.x + texture(foto, m.xz * escala).rgb * w.y + texture(foto, m.xy * escala).rgb * w.z;
	vec3 cor = r * tom * 2.0;
	if (chao > 0.5) {
		float g = texture(areia, m.xz * 0.14).g;
		vec3 s = vec3(0.23, 0.25, 0.245) * (0.72 + 0.5 * g);
		s *= 0.8 + 0.25 * sin(m.z * 2.6 + sin(m.x * 0.5) * 2.0 + texture(areia, m.xz * 0.02).r * 9.0); // ondinhas na areia
		cor = mix(cor, s, smoothstep(0.35, 0.65, COLOR.r + (r.g - 0.35) * 0.5));
		cor = mix(cor, cor * vec3(0.5, 0.6, 0.56), smoothstep(0.45, 0.75, texture(areia, m.xz * 0.011 + 0.3).g) * 0.6);
	} else {
		cor *= COLOR.rgb * 1.9;
	}
	ALBEDO = cor;
	ROUGHNESS = 0.85;
	SPECULAR = 0.22;
	EMISSION = cor * vec3(0.6, 1.15, 1.35) * rede(m.xz * 0.42 + m.y * 0.13) * clamp(mn.y, 0.0, 1.0) * smoothstep(9.0, 30.0, m.y) * 3.4 + cor * brilha * COLOR.r;
}
