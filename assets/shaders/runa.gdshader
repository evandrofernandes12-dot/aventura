shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D desenho : filter_linear_mipmap;
uniform vec3 cor : source_color = vec3(0.2, 1.0, 0.6);
uniform float gira = 0.25;
uniform float forca = 1.0;
void fragment() {
	float a = TIME * gira; vec2 p = UV - 0.5; p = vec2(p.x * cos(a) - p.y * sin(a), p.x * sin(a) + p.y * cos(a)) + 0.5;
	float v = texture(desenho, p).r * step(length(UV - 0.5), 0.497); ALBEDO = mix(cor, vec3(1.0), smoothstep(0.75, 1.0, v) * 0.55) * v; ALPHA = forca * v;
}
