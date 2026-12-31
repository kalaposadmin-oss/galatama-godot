shader_type spatial;
render_mode cull_disabled;
uniform sampler2D skin : source_color, filter_linear_mipmap;
uniform float swim_time = 0.0;
uniform float swim_strength = 1.0;
void vertex() {
	float u=clamp(VERTEX.z/0.48,0.0,1.0);
	VERTEX.x+=sin(swim_time*10.0 - u*5.5)*u*u*0.062*swim_strength;
}
void fragment() {
	ALBEDO=texture(skin,UV).rgb;
	ROUGHNESS=0.63;
	SPECULAR=0.44;
}
