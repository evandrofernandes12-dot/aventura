// Traje dos heróis: igual ao material padrão, mas a barra do casaco (cor do vértice) tem peso e balança.
shader_type spatial;
uniform sampler2D tinta : source_color, filter_linear_mipmap;
uniform sampler2D luz : source_color, filter_linear_mipmap;
uniform sampler2D relevo : hint_normal, filter_linear_mipmap;
uniform sampler2D metal : filter_linear_mipmap;
uniform vec3 barra = vec3(0.0);
uniform vec3 eixo = vec3(0.0); // quadril
uniform float vento = 0.3;
uniform float brasa = 1.1;
void vertex() {
	float k = COLOR.r;
	vec3 r = vec3(VERTEX.x - eixo.x, 0.0, VERTEX.z - eixo.z);
	float a = atan(r.x, r.z);
	r = normalize(r + vec3(0.0001));
	vec3 d = barra + r * (sin(TIME * (2.0 + 5.0 * vento) + a * 3.0 - k * 4.0) * (0.01 + 0.03 * vento));
	d -= r * min(0.0, dot(d, r)) * 0.8;
	d *= k * k;
	VERTEX += d + vec3(0.0, dot(d, d) * 0.7, 0.0);
}
void fragment() {
	vec3 m = texture(metal, UV).rgb;
	ALBEDO = texture(tinta, UV).rgb * 0.75; // = 0.88 em sRGB
	ROUGHNESS = m.g; METALLIC = m.b;
	NORMAL_MAP = texture(relevo, UV).rgb;
	EMISSION = texture(luz, UV).rgb * brasa;
}
