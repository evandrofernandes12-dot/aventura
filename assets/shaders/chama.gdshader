shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec3 fora : source_color = vec3(0.8, 0.06, 0.01);
uniform vec3 meio : source_color = vec3(1.0, 0.42, 0.02);
uniform vec3 miolo : source_color = vec3(1.0, 0.85, 0.3);
uniform float semente = 0.0;
uniform float forca = 1.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() {
	vec3 c = MODEL_MATRIX[3].xyz; vec3 up = normalize(MODEL_MATRIX[1].xyz); vec3 v = normalize(CAMERA_POSITION_WORLD - c); vec3 r = normalize(cross(up, v));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(r * length(MODEL_MATRIX[0].xyz), 0), vec4(MODEL_MATRIX[1].xyz, 0), vec4(cross(r, up), 0), MODEL_MATRIX[3]);
}
void fragment() {
	float y = 1.0 - UV.y; vec2 p = vec2((UV.x - 0.5) * 2.0, y); float t = TIME * 1.6 + semente * 7.3;
	float w = n(vec2(p.x * 2.6 + semente, y * 3.2 - t)) * 0.65 + n(vec2(p.x * 6.0 - semente, y * 7.0 - t * 1.7)) * 0.35;
	float x = p.x + (w - 0.5) * 1.1 * y; float larg = 0.78 * sqrt(clamp(y * 5.0, 0.0, 1.0)) * pow(1.0 - y, 0.75);
	float d = larg - abs(x) - (w - 0.35) * 0.55 * y;
	ALBEDO = mix(mix(fora, meio, smoothstep(0.03, 0.2, d)), miolo, smoothstep(0.24, 0.6, d)) * 0.95; ALPHA = smoothstep(0.0, 0.06, d) * forca;
}
