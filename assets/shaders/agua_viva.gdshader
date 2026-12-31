shader_type spatial;
render_mode cull_disabled, depth_draw_never, blend_mix, shadows_disabled, specular_schlick_ggx;
// Água-viva: o sino pulsa, os fios balançam e tudo acende antes do choque.
uniform float carga = 0.0;
uniform float semente = 0.0;
uniform vec3 cor : source_color = vec3(0.35, 0.2, 0.55);
varying float fio;
varying vec3 l;
void vertex() {
	float p = sin(TIME * 2.1 + semente);
	fio = COLOR.r;
	l = VERTEX;
	if (fio < 0.5) VERTEX.xz *= 1.0 + 0.13 * p * smoothstep(0.75, -0.1, VERTEX.y);
	else {
		VERTEX.xz *= 1.0 + 0.13 * p;
		float d = -VERTEX.y;
		VERTEX.x += sin(TIME * 1.4 + semente + d * 2.4 + COLOR.g * 6.0) * 0.13 * d;
		VERTEX.z += cos(TIME * 1.1 + semente + d * 2.0 + COLOR.g * 9.0) * 0.13 * d;
	}
}
void fragment() {
	float r = 1.0 - abs(dot(NORMAL, VIEW));
	float raia = fio < 0.5 ? 0.6 + 0.4 * sin(atan(l.z, l.x) * 16.0) : 1.0;
	vec3 viva = mix(cor, vec3(0.6, 0.9, 1.0), carga);
	ALBEDO = cor * 0.4;
	EMISSION = viva * (0.1 + 0.75 * pow(r, 2.0) * raia + carga * 1.6 * (0.6 + 0.4 * sin(TIME * 60.0 + l.y * 20.0)));
	ALPHA = fio < 0.5 ? clamp(0.16 + 0.6 * r * raia + carga * 0.3, 0.0, 0.95) : 0.45 + 0.4 * carga;
}
