shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
// Cardume: cada peixe roda em volta do meio, com o rabo batendo. Tudo na placa de vídeo.
uniform float raio = 5.0;
void vertex() {
	vec4 s = INSTANCE_CUSTOM;
	float t = TIME * (0.35 + 0.12 * s.w) + s.x * 1.5;
	float r = raio * (0.65 + 0.5 * s.y);
	vec3 p = vec3(cos(t) * r, (s.z - 0.5) * 3.0 + sin(t * 1.7 + s.y * 6.0) * 0.5, sin(t) * r * 0.7);
	vec3 f = normalize(vec3(-sin(t), 0.15 * cos(t * 1.7 + s.y * 6.0), cos(t) * 0.7));
	vec3 l = normalize(cross(vec3(0.0, 1.0, 0.0), f));
	float rabo = sin(TIME * 11.0 + s.x * 40.0) * 0.12 * smoothstep(0.0, -0.3, VERTEX.z);
	VERTEX = p + l * (VERTEX.x + rabo) + cross(f, l) * VERTEX.y + f * VERTEX.z;
	NORMAL = normalize(l * NORMAL.x + cross(f, l) * NORMAL.y + f * NORMAL.z);
}
void fragment() { ALBEDO = vec3(0.16, 0.2, 0.22); METALLIC = 0.5; ROUGHNESS = 0.3; }
