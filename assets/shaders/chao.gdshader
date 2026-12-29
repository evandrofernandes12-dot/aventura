shader_type spatial;
render_mode specular_disabled;
// Chão: a cor de cada ponto da malha diz quanto há de terra (r), areia (g), rocha (b) e calçada (a). O resto é grama.
uniform sampler2D grama : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D terra : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D areia : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D rocha : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D calcada : source_color, repeat_enable, filter_linear_mipmap;
uniform vec3 tom1 = vec3(0.85, 1.25, 0.55);
uniform vec3 tom_rocha = vec3(0.95, 0.85, 1.12);
uniform vec3 tom_calcada = vec3(1.15, 1.02, 0.95);
uniform vec3 tom2 = vec3(1.55, 1.65, 0.62);
varying vec3 mundo;

void vertex() {
	mundo = VERTEX;
}

void fragment() {
	vec2 p = mundo.xz;
	vec3 g = texture(grama, p * 0.22).rgb;
	float mancha = texture(grama, p * 0.013).g;
	g *= mix(tom1, tom2, smoothstep(0.25, 0.6, mancha));
	vec3 t = texture(terra, p * 0.2).rgb * vec3(1.45, 1.12, 0.85);
	vec3 a = texture(areia, p * 0.16).rgb * vec3(1.15, 1.02, 0.85);
	vec3 r = texture(rocha, vec2(p.x + p.y, mundo.y * 1.3 + p.y * 0.4) * 0.1).rgb * tom_rocha;
	vec3 c = texture(calcada, p * 0.24).rgb * tom_calcada;
	float borda = (g.g - 0.3) * 0.7; // a borda entre os pisos segue o desenho da grama
	vec3 cor = mix(g, t, smoothstep(0.35, 0.65, COLOR.r - borda));
	cor = mix(cor, a, smoothstep(0.3, 0.7, COLOR.g));
	cor = mix(cor, r, smoothstep(0.3, 0.7, COLOR.b - borda));
	cor = mix(cor, c, smoothstep(0.4, 0.6, COLOR.a));
	ALBEDO = cor;
	ROUGHNESS = 1.0;
}
