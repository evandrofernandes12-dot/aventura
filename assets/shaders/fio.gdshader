// Cabelo: a raiz fica presa e a ponta atrasa, balança e pega vento.
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D tinta : source_color, filter_linear_mipmap;
uniform vec3 pivo = vec3(0.0, 1.6, 0.0); // meio da cabeça
uniform vec3 cima = vec3(0.0, 1.0, 0.0);
uniform vec3 meio = vec3(0.0); // quanto o comprimento atrasou
uniform vec3 ponta = vec3(0.0);
uniform float solto = 1.0;
uniform float vento = 0.3;
uniform float clarao = 0.0;
void vertex() {
	vec3 q = VERTEX - pivo;
	float desce = clamp((0.05 - dot(q, cima)) / 0.36, 0.0, 1.0); // 0 no alto da cabeça, 1 nas pontas
	float fora = clamp((length(q) - 0.115) / 0.08, 0.0, 1.0);
	float k = desce * desce * solto + fora * 0.1;
	vec3 d = mix(meio, ponta, desce);
	float a = atan(q.x, q.z);
	d += vec3(sin(TIME * 2.1 + a * 4.0 - desce * 3.0), 0.35 * sin(TIME * 3.1 + a * 7.0), cos(TIME * 1.7 + a * 5.0 - desce * 3.0)) * (0.008 + 0.022 * vento);
	vec3 r = q - cima * dot(q, cima); // não entra no pescoço
	r = normalize(r + vec3(0.0001));
	float dentro = min(0.0, dot(d, r));
	d -= r * dentro * 0.75;
	vec3 m = d * k;
	VERTEX += m + cima * min(0.12, dot(m, m) * 1.6);
}
void fragment() {
	vec4 c = texture(tinta, UV);
	ALBEDO = mix(c.rgb, vec3(1.0), clarao);
	EMISSION = vec3(clarao * 0.8);
	ROUGHNESS = 0.5; SPECULAR = 0.45; RIM = 0.25; RIM_TINT = 0.6;
	ALPHA = c.a; ALPHA_SCISSOR_THRESHOLD = 0.42;
}
