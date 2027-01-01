shader_type spatial;
render_mode world_vertex_coords;
uniform sampler2D atlas : source_color, filter_linear_mipmap;
varying vec3 pos;
void vertex(){pos=VERTEX;}
void fragment(){
	vec2 uv=abs(fract(pos.xz/5.6)*2.0-1.0);
	vec3 c=texture(atlas,.51+uv*.475).rgb;
	float shade=1.0-.32*smoothstep(9.55,10.1,abs(pos.z));
	vec2 q=vec2(mod(pos.x+1.175,2.35)-1.175,abs(pos.z)-10.36);
	float ao=1.0-.42*(1.0-smoothstep(.14,.68,length(q*vec2(1.0,.82))));
	ALBEDO=c*shade*ao*COLOR.rgb;
	ROUGHNESS=.98;
}
