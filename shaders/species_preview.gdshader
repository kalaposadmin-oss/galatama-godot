shader_type spatial;
render_mode cull_disabled;
uniform sampler2D skin : source_color, filter_linear_mipmap, repeat_disable;
uniform float phase = 0.0;
uniform float amplitude = 0.0;
uniform float jaw_open = 0.0;
uniform float snout = 0.72;

void vertex() {
	float t = clamp((snout - VERTEX.x) / 1.62, 0.0, 1.0);
	float wave = sin(phase - t * 5.7);
	float bend = amplitude * 1.55 * t * t;
	VERTEX.z += bend * wave + UV2.x * sin(phase * 1.3 + VERTEX.x * 6.0) * amplitude * 0.22;
	VERTEX.x += bend * 0.12 * wave * wave;
	VERTEX.y -= jaw_open * (1.0 - smoothstep(0.0, 0.13, t)) * (1.0 - smoothstep(-0.05, 0.01, VERTEX.y));
	float slope = -1.55 * amplitude * (2.0*t*wave - 5.7*t*t*cos(phase-t*5.7))/1.62;
	NORMAL = normalize(vec3(NORMAL.x - slope*NORMAL.z, NORMAL.yz));
}
void fragment() {
	vec4 sample_skin = texture(skin,UV);
	if (COLOR.a > 0.5 && sample_skin.a < 0.36) { discard; }
	vec3 pigment = COLOR.a > 0.5 ? sample_skin.rgb : COLOR.rgb;
	ALBEDO = pigment * 0.62;
	EMISSION = pigment * 0.34;
	ROUGHNESS = 0.62;
	SPECULAR = 0.16;
}
