shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec3 cor : source_color = vec3(1.0);
uniform float forca = 0.6;
void vertex() { MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(INV_VIEW_MATRIX[0].xyz * length(MODEL_MATRIX[0].xyz), 0), vec4(INV_VIEW_MATRIX[1].xyz * length(MODEL_MATRIX[1].xyz), 0), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); }
void fragment() { float d = length(UV - 0.5) * 2.0; ALBEDO = cor; ALPHA = pow(clamp(1.0 - d, 0.0, 1.0), 2.2) * forca; }
