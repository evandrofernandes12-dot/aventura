shader_type spatial;
render_mode cull_disabled, specular_disabled;
// Alga gigante: balança devagar com a correnteza; a ponta vai mais longe que a raiz.
uniform vec3 raiz : source_color = vec3(0.07, 0.1, 0.05);
uniform vec3 ponta : source_color = vec3(0.3, 0.33, 0.13);
uniform float forca = 1.0;
varying float alto;
varying float veia;
void vertex() {
	vec3 o = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	alto = VERTEX.y;
	veia = UV.x;
	float t = TIME * 0.75 + o.x * 0.23 + o.z * 0.19;
	float k = pow(max(VERTEX.y, 0.0), 1.6) * forca;
	VERTEX.x += (sin(t + VERTEX.y * 3.2) * 0.12 + sin(t * 0.37) * 0.1) * k;
	VERTEX.z += cos(t * 0.8 + VERTEX.y * 2.6) * 0.09 * k;
}
void fragment() {
	vec3 c = mix(raiz, ponta, smoothstep(0.1, 1.0, alto)) * COLOR.rgb;
	c *= 0.65 + 0.5 * smoothstep(0.0, 0.25, abs(veia - 0.5));
	float perto = length(VERTEX); // some quando encosta na câmera
	if (perto < 3.2 && fract(sin(dot(floor(FRAGCOORD.xy), vec2(12.98, 78.23))) * 43758.5) > smoothstep(1.0, 3.2, perto)) discard;
	ALBEDO = c;
	BACKLIGHT = c;
	EMISSION = c * vec3(0.25, 0.5, 0.5);
	ROUGHNESS = 0.7;
}
