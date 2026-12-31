shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, blend_mix;
// Chuva (1), nevasca (2) areia no vento (3) ou sujeirinha boiando no mar (4): cada cópia passa em volta da câmera e volta, tudo na placa de vídeo.
uniform float tipo = 1.0;
void vertex() {
	vec3 o = INSTANCE_CUSTOM.xyz * vec3(26.0, 14.0, 26.0);
	vec3 anda = vec3(2.5, -17.0, 0.0);
	vec2 tam = vec2(0.011, 0.55);
	if (tipo > 3.5) { anda = vec3(0.22, -0.16, 0.12); tam = vec2(0.02, 0.02) * (0.5 + 1.3 * INSTANCE_CUSTOM.w); }
	else if (tipo > 2.5) { anda = vec3(12.0, -0.5, 3.5); tam = vec2(0.02, 0.3); }
	else if (tipo > 1.5) { anda = vec3(5.0, -3.2, 1.6); tam = vec2(0.045, 0.07) * (0.6 + INSTANCE_CUSTOM.w); }
	o += TIME * anda * (1.0 + 0.3 * INSTANCE_CUSTOM.w);
	if (tipo > 1.5) o += vec3(0.0, 0.5, 0.35) * sin(TIME * 1.6 + INSTANCE_CUSTOM.w * 40.0);
	vec3 c = CAMERA_POSITION_WORLD;
	o = mod(o - c + vec3(13.0, 7.0, 13.0), vec3(26.0, 14.0, 26.0)) + c - vec3(13.0, 7.0, 13.0);
	vec3 dir = normalize(anda);
	vec3 lado = normalize(cross(dir, o - c));
	VERTEX = o + lado * VERTEX.x * tam.x + dir * VERTEX.y * tam.y;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(VERTEX, 1.0);
}
void fragment() {
	float m = 1.0 - abs(UV.y * 2.0 - 1.0);
	if (tipo > 3.5 || tipo > 1.5 && tipo < 2.5) m = smoothstep(1.0, 0.3, length(UV * 2.0 - 1.0));
	vec3 cor = vec3(0.62, 0.7, 0.78);
	float a = 0.2;
	if (tipo > 3.5) { cor = vec3(0.45, 0.68, 0.66); a = 0.5; }
	else if (tipo > 2.5) { cor = vec3(0.72, 0.48, 0.28); a = 0.22; }
	else if (tipo > 1.5) { cor = vec3(0.8, 0.86, 0.94); a = 0.75; }
	ALBEDO = cor;
	ALPHA = a * m;
}
