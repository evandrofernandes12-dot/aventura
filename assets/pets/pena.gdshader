shader_type spatial;
render_mode cull_disabled;
// Desenha cada pena no seu cartão: haste, barbas, falhas e barras. UV.x = largura, UV.y = da raiz à ponta.
// UV2.x = semente; UV2.y = 0 a 9 barras; 10 = tufo de pelo; 20 = orelha; 30 = asa de couro (UV = lugar). Alfa da cor = sombra.
uniform float brasa = 0.0; // fênix: as pontas ardem
uniform vec3 borda = vec3(0.0); // luz do céu no contorno
varying float semente;
varying float tipo;

void vertex() {
	semente = UV2.x;
	tipo = UV2.y;
}

float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }

void fragment() {
	vec3 c = pow(COLOR.rgb, vec3(1.2)) * 2.3;
	float x = UV.x * 2.0 - 1.0;
	float u = UV.y;
	float a = 1.0;
	float aspero = 0.72;
	float s = semente * 91.7;
	vec3 luz = vec3(0.0);
	if (tipo > 25.0) { // couro: veias finas, pregas e luz que atravessa
		vec2 q = UV * 5.0 + n(UV * 9.0) * 0.9;
		float v = smoothstep(0.045, 0.0, abs(n(q) - 0.5)) + 0.6 * smoothstep(0.05, 0.0, abs(n(q * 2.3 + 7.0) - 0.5));
		float fio = n(vec2(UV.x * 60.0 + UV.y * 25.0, UV.y * 7.0));
		c *= 0.75 + 0.5 * fio;
		c = mix(c, vec3(0.045, 0.012, 0.010), v * 0.45);
		luz = vec3(0.040, 0.014, 0.009) * (0.5 + 0.6 * fio) * COLOR.a * (1.0 - v * 0.6);
		aspero = 0.5;
	} else if (tipo > 15.0) { // orelha
		float v = smoothstep(0.05, 0.0, abs(n(vec2(x * 3.0 + s, u * 4.0)) - 0.5));
		c *= (0.7 + 0.5 * n(vec2(x * 22.0, u * 6.0))) * mix(0.45, 1.0, abs(x));
		c = mix(c, vec3(0.05, 0.012, 0.01), v * 0.5);
		luz = vec3(0.035, 0.010, 0.007) * u;
	} else if (tipo > 9.5) { // tufo: fios soltos que afinam
		float k = UV.x * 8.0 + sin(u * 2.5 + s) * 0.7 * u;
		float id = floor(k);
		float meio = abs(fract(k) - 0.5) * 2.0;
		float fim = 0.45 + 0.55 * h(vec2(id, s));
		a = step(meio, (1.0 - u / fim) * 1.15) * step(u, fim);
		c *= 0.65 + 0.7 * h(vec2(id + 3.0, s));
		aspero = 0.6;
	} else {
		float meia = min(1.0, 0.35 + u * 4.0) * sqrt(clamp(1.0 - pow(u, 5.0), 0.0, 1.0)); // contorno da pena
		float barba = u * 46.0 - abs(x) * 9.0;
		float longe = clamp(1.0 - fwidth(barba) * 0.9, 0.0, 1.0); // de longe as barbas viram cor lisa
		float falha = step(0.86, h(vec2(floor(barba / 5.0), s + sign(x)))) * step(0.35, abs(x)) * step(0.3, u);
		float dente = (h(vec2(floor(barba), s)) - 0.5) * 0.14 * longe;
		a = step(abs(x), meia + dente) * (1.0 - falha * step(fract(barba / 5.0), 0.35 * abs(x)));
		c *= 1.0 + (0.30 * sin(barba * 6.2832)) * longe;
		if (tipo > 0.5) {
			float b = sin((u + n(vec2(x * 2.0 + s, u * 5.0)) * 0.09) * tipo * 6.2832 - abs(x) * 0.8);
			c *= mix(0.72, mix(1.25, 0.38, smoothstep(-0.05, 0.35, b)), clamp(1.4 - fwidth(u) * tipo * 2.0, 0.0, 1.0)); // de longe, cor média
		}
		c *= 0.86 + 0.34 * n(vec2(x * 3.0 + s, u * 6.0)); // cor nunca é igual
		c *= mix(1.0, 0.55, smoothstep(0.75, 1.0, abs(x) / max(meia, 0.01)) * 0.6);
		float haste = smoothstep(0.075, 0.03, abs(x)) * (1.0 - u * 0.7) * clamp(1.3 - fwidth(x) * 6.0, 0.0, 1.0);
		c = mix(c, c * 1.9 + 0.012, haste);
		aspero = 0.58;
		if (brasa > 0.0) {
			float f = n(vec2(x * 4.5 + s, u * 3.5 - TIME * 0.9)) * 0.6 + n(vec2(x * 13.0 - s, u * 8.0 - TIME * 1.8)) * 0.4;
			float k = smoothstep(0.35, 1.0, u + (f - 0.5) * 0.75) * smoothstep(0.30, 0.68, f);
			float beira = smoothstep(0.45, 0.95, abs(x) / max(meia, 0.01)) * smoothstep(0.2, 0.8, u);
			k = clamp(k + beira * 0.45 * f, 0.0, 1.0);
			k *= mix(1.0, 0.30, step(0.1, tipo)); // penas miúdas quase não ardem
			luz = mix(vec3(0.50, 0.05, 0.0), vec3(1.0, 0.40, 0.07), k) * k * k * 1.5 * brasa;
		}
	}
	ALPHA = a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ALBEDO = c * mix(0.35, 1.0, COLOR.a);
	AO = COLOR.a;
	ROUGHNESS = aspero;
	SPECULAR = 0.35;
	luz += c * 0.22 * COLOR.a; // luz que as penas espalham entre si
	EMISSION = luz + borda * pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 3.0) * COLOR.a * 0.45;
}
