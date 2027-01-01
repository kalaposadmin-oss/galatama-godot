shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float motion = 1.0;
void fragment() {
	vec2 p = UV * vec2(36.0,18.4);
	float t = TIME * motion;
	float a = sin(p.x*1.6+p.y*3.4+t*0.7);
	float b = sin(p.x*4.1-p.y*1.7-t*0.52);
	float c = sin(p.y*7.0+p.x*0.41+t*0.9);
	float v = 0.5+0.5*(a*0.49+b*0.31+c*0.2);
	vec3 deep = vec3(0.21,0.35,0.30);
	vec3 light = vec3(0.43,0.53,0.43);
	float edge = 1.0-smoothstep(0.0,0.075,min(UV.y,1.0-UV.y));
	ALBEDO = mix(deep,light,v*0.48)+vec3(0.045)*edge;
}
