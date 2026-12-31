shader_type spatial;
// Corpo por baixo das penas e do pelo, com relevo de fios. Posição de repouso em UV e UV2.x; o alfa da cor é a sombra.
uniform sampler2D fios : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 borda = vec3(0.0);
varying vec3 onde;
varying float lado;

void vertex() {
	onde = vec3(UV, UV2.x) * 9.0;
	lado = abs(UV2.y);
}

void fragment() {
	float t = mix(texture(fios, onde.xy).r, texture(fios, onde.yz).r, smoothstep(0.35, 0.75, lado));
	ALBEDO = pow(COLOR.rgb, vec3(1.25)) * (0.5 + t) * 2.3 * COLOR.a;
	AO = COLOR.a;
	ROUGHNESS = 0.85;
	SPECULAR = 0.25;
	EMISSION = ALBEDO * 0.22 + borda * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0) * COLOR.a * 0.5;
}
