shader_type spatial;
// Pelo e penas dos pets: cor do vértice vezes a textura de fios, projetada pela posição de repouso (UV e UV2).
uniform sampler2D fios : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float escala = 4.5;
uniform float forca = 0.24;
varying vec3 onde;
varying float lado;

void vertex() {
	onde = vec3(UV, UV2.x) * escala;
	lado = abs(UV2.y);
}

void fragment() {
	float a = texture(fios, onde.yz).r;
	float b = texture(fios, onde.xy).r;
	float t = mix(b, a, smoothstep(0.35, 0.75, lado));
	vec3 c = COLOR.rgb;
	if (!OUTPUT_IS_SRGB) {
		c = pow(c, vec3(2.2));
	}
	ALBEDO = c * (1.0 + (t - 0.5) * 2.0 * forca);
	ROUGHNESS = 0.88;
	SPECULAR = 0.2;
	RIM = 0.12;
	RIM_TINT = 0.8;
}
