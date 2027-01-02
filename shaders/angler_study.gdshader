shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D atlas : source_color, filter_linear_mipmap, repeat_disable;
varying vec3 wn;
varying vec3 wp;

void vertex() {
	wn = MODEL_NORMAL_MATRIX * NORMAL;
	wp = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}

void fragment() {
	vec3 n = normalize(wn);
	vec3 v = normalize(INV_VIEW_MATRIX[3].xyz - wp);
	vec3 l = normalize(vec3(-0.48, 0.79, 0.69));
	float mode = COLOR.a;
	vec3 base = COLOR.rgb;
	float shine = .018;
	if (mode > .9) {
		vec3 face = mix(texture(atlas,UV).rgb,texture(atlas,UV2).rgb,COLOR.r);
		base = face * vec3(1.03, .97, .91) * COLOR.g;
		shine = .012;
	} else if (mode > .5) {
		shine = .55;
	} else if (mode > .2) {
		float weave = texture(atlas,vec2(.012,.515)+UV*vec2(.475,.466)).g;
		base *= .57 + .95*weave;
		shine = .008;
	}
	float key = clamp(dot(n,l)*.62+.42,0.,1.);
	float rim = pow(1.-clamp(dot(n,v),0.,1.),3.);
	float gloss = pow(max(dot(n,normalize(v+l)),0.), mix(26.,72.,step(.2,shine)));
	vec3 light = vec3(.58,.66,.71) + vec3(.54,.46,.36)*key + .13*n.y;
	vec3 col = base*light + vec3(1.,.93,.76)*shine*gloss;
	col += (vec3(.052,.072,.092)+shine*.48)*rim*(.7+.3*n.y);
	ALBEDO = col * smoothstep(-.11,.06,wp.y);
}
