shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D bank : source_color, filter_linear_mipmap,repeat_disable;
void fragment(){
	vec2 p=UV*vec2(36.,18.4);
	float t=TIME;
	float a=sin(p.y*10.1+sin(p.x*2.3+t)+t*1.6);
	float b=sin(p.y*21.6-p.x*2.3+sin(p.x*4.7-t)*1.4-t*1.1);
	float c=sin(p.y*39.8+p.x*4.2+sin(p.y*5.1+t)+t*2.2);
	float r=.46*a+.32*b+.22*c;
	float d=min(UV.y,1.-UV.y);
	float fres=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	vec2 sample_uv=vec2(.07+.86*UV.x+.006*b,.88-d*1.3+r*.044);
	vec3 reflection=texture(bank,sample_uv).rgb;
	vec3 body=mix(vec3(.029,.087,.073),vec3(.073,.158,.114),.5+.5*r);
	vec3 sky=vec3(.31,.42,.47);
	ALBEDO=mix(body,mix(reflection,sky,.2+.14*r),.17+.58*fres)
		+vec3(.17,.16,.125)*smoothstep(.76,.99,r)*fres;
	ALBEDO*=.62+.38*smoothstep(.0,.07,d);
}
