shader_type spatial;
render_mode specular_disabled, cull_back;
// Folhas e capim: a cor vem de cada cópia; o vento balança a ponta.
uniform sampler2D foto : source_color, filter_linear_mipmap;
uniform float vento = 0.12;
uniform float forca = 1.7;

void vertex() {
	vec3 m = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float a = sin(TIME * 1.7 + m.x * 0.35 + m.z * 0.28) + 0.4 * sin(TIME * 4.1 + m.x + m.z * 1.3);
	VERTEX.x += a * vento * max(VERTEX.y, 0.0);
}

void fragment() {
	vec4 t = texture(foto, UV);
	ALBEDO = COLOR.rgb * (0.12 + dot(t.rgb, vec3(0.3, 0.6, 0.1)) * forca);
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.4;
	ROUGHNESS = 1.0;
}
