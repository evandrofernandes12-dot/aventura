shader_type spatial;
// Pele de bicho: escamas por cima da cor pintada. A posição de repouso vem em UV/UV2, então a escama não escorrega quando ele se mexe.
uniform sampler2D escama : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float tamanho = 0.9;
uniform float relevo = 1.0;
uniform float fino = -1.9; // daqui para a frente (rosto) a escama é menor
uniform float molhado = 0.55;
uniform vec3 tinta : source_color = vec3(1.0);
uniform float feitico = 0.0; // veias do feitiço saindo da coleira
uniform vec4 fonte = vec4(0.0, 3.45, -1.95, 0.95); // onde nascem e até onde vão
uniform float tubo = 0.0; // braço que se dobra: a escama segue a volta do braço, não o lado para onde ele aponta
uniform vec3 borda = vec3(0.0); // contorno de luz do céu, para o bicho não sumir no escuro
varying vec3 r;
varying vec3 nm;
varying float ao;
void vertex() { r = vec3(UV, UV2.x); ao = UV2.y; nm = NORMAL; }
float hh(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
float nn(vec3 p) { vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hh(i), hh(i + vec3(1, 0, 0)), f.x), mix(hh(i + vec3(0, 1, 0)), hh(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(hh(i + vec3(0, 0, 1)), hh(i + vec3(1, 0, 1)), f.x), mix(hh(i + vec3(0, 1, 1)), hh(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
void fragment() {
	vec3 n = normalize(nm);
	vec3 w = pow(abs(tubo > 0.5 ? normalize(vec3(r.xy, 0.001)) : n), vec3(4.0)); w /= w.x + w.y + w.z;
	float e = tamanho * (r.z < fino ? 1.5 : 1.0);
	vec3 a = texture(escama, r.zy * e).rgb, b = texture(escama, r.xz * e).rgb, c = texture(escama, r.xy * e).rgb;
	vec3 a2 = texture(escama, r.zy * e * 0.27).rgb, b2 = texture(escama, r.xz * e * 0.27).rgb, c2 = texture(escama, r.xy * e * 0.27).rgb;
	vec3 o = vec3(0.0, a.g - 0.5, a.r - 0.5) * w.x + vec3(b.r - 0.5, 0.0, b.g - 0.5) * w.y + vec3(c.rg - 0.5, 0.0) * w.z;
	o += 0.7 * (vec3(0.0, a2.g - 0.5, a2.r - 0.5) * w.x + vec3(b2.r - 0.5, 0.0, b2.g - 0.5) * w.y + vec3(c2.rg - 0.5, 0.0) * w.z);
	float h = a.b * w.x + b.b * w.y + c.b * w.z;
	NORMAL = normalize(mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX) * normalize(n + (tubo > 0.5 ? vec3(o.z, o.x, o.y) * 0.8 : o) * relevo * 1.5));
	ALBEDO = COLOR.rgb * tinta * 2.2 * mix(0.4, 1.15, h) * mix(0.25, 1.0, ao);
	AO = ao;
	ROUGHNESS = mix(0.8, 0.38, molhado * h);
	SPECULAR = 0.45;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.6);
	EMISSION = borda * rim * ao * (0.5 + 0.5 * n.y);
	if (feitico > 0.01) {
		float perto = 1.0 - smoothstep(0.15, 1.0, distance(r, fonte.xyz) / fonte.w);
		if (perto > 0.0) {
			float g = nn(r * 5.5 + nn(r * 14.0) * 0.5);
			float v = smoothstep(0.045 * perto + 0.004, 0.0, abs(g - 0.5)) * perto;
			float roxo = smoothstep(0.2, 0.0, abs(g - 0.5)) * perto;
			ALBEDO = mix(ALBEDO, vec3(0.05, 0.008, 0.06), roxo * 0.75 * feitico);
			EMISSION += vec3(0.62, 0.07, 0.8) * v * feitico * (0.55 + 0.35 * sin(TIME * 3.2 - distance(r, fonte.xyz) * 7.0));
		}
	}
}
