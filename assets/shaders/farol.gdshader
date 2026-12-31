shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Facho do farol: forte na lâmpada e some no temporal.
varying float lado;

void vertex() {
	lado = abs(normalize((MODELVIEW_NORMAL_MATRIX * NORMAL)).z);
}

void fragment() {
	float k = 1.0 - UV.y * 2.0; // a lateral do cilindro usa a metade de cima do UV
	ALBEDO = vec3(1.0, 0.78, 0.48) * pow(clamp(k, 0.0, 1.0), 1.7) * 0.34 * smoothstep(0.0, 0.7, lado);
}
