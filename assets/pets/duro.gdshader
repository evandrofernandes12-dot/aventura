shader_type spatial;
// Bico, garras, patas e olhos. O alfa da cor diz a aspereza.
uniform float aceso = 0.0; // olho em brasa da fênix
void fragment() {
	vec3 c = pow(COLOR.rgb, vec3(1.35));
	ALBEDO = c * 1.5;
	ROUGHNESS = COLOR.a;
	SPECULAR = 0.6;
	EMISSION = c * step(COLOR.a, 0.08) * (0.25 + aceso);
}
