shader_type spatial;
// Ferro velho e molhado da coleira. sumiu = 1 esconde a peça (a coleira quebrou).
uniform float sumiu = 0.0;
uniform float polido = 0.0; // 1 = aço limpo das máquinas
uniform vec3 borda = vec3(0.0); // contorno de luz do céu, para o bicho não sumir no escuro
varying vec3 r;
float h(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
void vertex() { r = vec3(UV, UV2.x); VERTEX *= 1.0 - sumiu; }
void fragment() {
	float g = h(floor(r * 260.0));
	ALBEDO = COLOR.rgb * (2.6 + 0.8 * g);
	float ferrugem = clamp((COLOR.r - COLOR.b * 1.4) * 14.0, 0.0, 1.0);
	METALLIC = mix(0.6, 0.05, ferrugem);
	ROUGHNESS = mix(0.36, 0.8, ferrugem) + 0.08 * g;
	SPECULAR = 0.6;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
	EMISSION = borda * rim * (0.35 + 0.65 * polido);
	METALLIC = mix(METALLIC, 0.75, polido);
	ROUGHNESS = mix(ROUGHNESS, 0.3, polido);
}
