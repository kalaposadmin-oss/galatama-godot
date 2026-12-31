shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D shore : source_color, filter_linear_mipmap;
void fragment() {
	ALBEDO = texture(shore, vec2(UV.x, UV.y*0.94)).rgb;
}
