shader_type spatial;
render_mode specular_disabled, cull_back;
// Folhas e capim: a cor vem de cada cópia; o vento balança a ponta.
uniform sampler2D foto : source_color, filter_linear_mipmap;
uniform float vento = 0.12;
uniform float forca = 1.7;
uniform vec3 clima = vec3(0.5, 0.46, 0.4);
uniform float neve = 0.0; // galhos carregados de neve
uniform float amassa = 0.0; // só o capim: deita para fora de quem passa
global uniform vec3 quem_passa;

void vertex() {
	vec3 m = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float a = sin(TIME * 1.7 + m.x * 0.35 + m.z * 0.28) + 0.4 * sin(TIME * 4.1 + m.x + m.z * 1.3);
	VERTEX.x += a * vento * max(VERTEX.y, 0.0);
	if (amassa > 0.0) {
		vec3 pe = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
		vec2 d = pe.xz - quem_passa.xz;
		float k = (1.0 - smoothstep(0.25, 1.25, length(d))) * (1.0 - smoothstep(0.6, 1.4, abs(quem_passa.y - pe.y))) * amassa;
		vec3 fora = vec3(d / max(length(d), 0.05), 0.0).xzy;
		fora = transpose(mat3(MODEL_MATRIX)) * fora / dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz);
		float alto = max(VERTEX.y, 0.0);
		VERTEX += fora * k * alto * 0.75;
		VERTEX.y -= alto * k * 0.6;
	}
}

void fragment() {
	vec4 t = texture(foto, UV);
	vec3 cc = mix(vec3(dot(COLOR.rgb, vec3(0.3, 0.6, 0.1))), COLOR.rgb, 0.5);
	ALBEDO = cc * clima * (0.12 + dot(t.rgb, vec3(0.3, 0.6, 0.1)) * forca);
	ALBEDO = mix(ALBEDO, vec3(0.62, 0.68, 0.76), neve * smoothstep(0.62, 0.25, UV.y + 0.35 * t.g));
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.4;
	ROUGHNESS = 1.0;
}
