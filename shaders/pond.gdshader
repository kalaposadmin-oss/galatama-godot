shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D shore : source_color, filter_linear_mipmap;
uniform vec3 viewer_world;
uniform vec3 splash_center = vec3(0,0,-8);
uniform float splash_age = 12.0;
uniform vec3 float_center = vec3(0,0,-8);
uniform float float_ripple = 0.0;
uniform float t_sim = 0.0;
uniform vec3 fish_center = vec3(0,-2,-8);
uniform vec2 wake_dir = vec2(0,-1);
uniform float wake_strength = 0.0;
uniform vec2 current_xz = vec2(0,0);
varying vec3 world_p;
void vertex() {
	world_p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 p = world_p.xz;
	vec2 wave_p = p - current_xz*t_sim;
	float tt = t_sim;
	float a = 5.1*wave_p.x+3.3*wave_p.y+tt*1.75;
	float b = 8.4*wave_p.y-2.7*wave_p.x-tt*2.35;
	float c = 18.1*wave_p.y+11.7*wave_p.x+tt*3.4;
	float d = 33.0*wave_p.y-9.7*wave_p.x-tt*4.1;
	vec2 wave = vec2(0.017*cos(a)-0.016*cos(b)+0.008*sin(c)+0.005*cos(d),
		0.027*cos(a)+0.022*cos(b)+0.008*cos(c)+0.005*sin(d));
	float r = distance(p, splash_center.xz);
	float ring0 = sin(24.0*(r-splash_age*0.92))*exp(-9.0*pow(r-splash_age*0.92,2.0))*exp(-splash_age*0.95);
	float r2 = distance(p,float_center.xz);
	float ring1 = sin(32.0*r2-tt*8.0)*exp(-r2*3.6)*float_ripple;
	wave += normalize(p-splash_center.xz+vec2(0.0001))*ring0*0.08;
	wave += normalize(p-float_center.xz+vec2(0.0001))*ring1*0.045;
	vec2 q = p - fish_center.xz;
	vec2 wd = normalize(wake_dir+vec2(0.00001));
	float along = dot(q,wd);
	float across = abs(dot(q,vec2(-wd.y,wd.x)));
	float wake = exp(-4.0*pow(across - abs(along)*0.40,2.0))*exp(-1.8*abs(along))*wake_strength*(1.0-smoothstep(0.15,0.7,along));
	float wake_wave = sin(24.0*length(q)-tt*16.0)*wake;
	wave += normalize(q+vec2(0.0001))*wake_wave*.06;
	vec3 N = normalize(vec3(wave.x,1.0,wave.y));
	vec3 V = normalize(viewer_world-world_p);
	vec3 R = reflect(-V,N);
	float zdist = (-23.0-world_p.z)/min(R.z,-0.03);
	vec3 rp = world_p+R*max(zdist,0.0);
	vec2 uv = vec2(0.5+rp.x/58.0,0.94-rp.y/19.9);
	vec3 reflection = texture(shore, clamp(uv,vec2(0.003),vec2(0.997))).rgb;
	float fresnel = 0.28 + 0.65*pow(1.0-clamp(dot(N,V),0.0,1.0),3.0);
	float shade = exp(-.055*pow(p.x+5.8,2.0)-.018*pow(p.y+9.0,2.0));
	vec3 base = mix(vec3(0.12,0.225,0.175), vec3(0.075,.15,.115),shade*.8);
	float shimmer = pow(max(dot(reflect(-normalize(vec3(-0.46,0.79,-0.4)),N),V),0.0),100.0);
	float small = 0.024*sin(a*2.1+b*0.5)+0.015*cos(c+b);
	vec3 col = mix(base+small,reflection*vec3(0.74,0.83,0.79),fresnel);
	col += vec3(0.98,0.91,0.67)*shimmer*0.32;
	col += vec3(0.6,0.73,0.57)*max(ring0,0.0)*0.10;
	col += vec3(0.47,0.59,0.48)*max(ring1,0.0)*0.10;
	col += vec3(.64,.78,.73)*max(0.0,wake_wave)*.14;
	ALBEDO = col;
	// More see-through when looking down at a shallow fish, reflective at grazing angles.
	float glimpse = exp(-dot(q,q)*2.8)*clamp(1.0+fish_center.y*1.8,0.0,1.0)*wake_strength;
	ALPHA = clamp(.64 + fresnel*.35 - glimpse*.24,.55,.96);
}
