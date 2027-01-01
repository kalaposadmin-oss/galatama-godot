shader_type spatial;
render_mode cull_disabled;
uniform float phase = 0.0;
uniform float amplitude = 0.0;
uniform float scale_pattern = 1.0;
uniform float jaw_open = 0.0;

void vertex() {
	// Local +X is nose. Bend increases towards tail, keeping head nearly stable.
	float tail = clamp((0.26 - VERTEX.x) / 1.15, 0.0, 1.0);
	float wave = sin(phase - tail * 4.4);
	VERTEX.z += amplitude * tail * tail * wave;
	// A slight flex at the free edge of fins, anchored at their roots.
	if (UV.y < 0.0 && UV.x < 0.0) {
		float fin_flex = -UV.x;
		VERTEX.z += sin(phase * 1.4 + VERTEX.x * 7.0) * amplitude * 0.20 * fin_flex;
	}
	// Subtle lower-jaw deformation during the lunge (not a rigged open mouth).
	float snout = smoothstep(0.36, 0.65, VERTEX.x);
	VERTEX.y -= jaw_open * snout * (1.0 - smoothstep(-0.065, -0.025, VERTEX.y));
	float slope = amplitude * (-2.0 * tail * wave + 4.4 * tail * tail * cos(phase - tail * 4.4)) / 1.15;
	NORMAL = normalize(vec3(NORMAL.x - slope * NORMAL.z, NORMAL.y, NORMAL.z));
}
void fragment() {
	vec3 skin = COLOR.rgb;
	// Staggered overlapping scale highlights on body UVs only.
	if (UV.y >= 0.0 && scale_pattern > 0.0) {
		vec2 p = UV * vec2(31.0, 19.0);
		p.x += mod(floor(p.y), 2.0) * 0.5;
		vec2 q = fract(p) - vec2(0.5, 0.25);
		float edge = 1.0 - smoothstep(0.42, 0.52, length(q * vec2(0.9, 0.80)));
		float mask = smoothstep(0.12, 0.26, UV.x) * (1.0 - smoothstep(0.80, 0.96, UV.x));
		skin *= 1.0 + scale_pattern * mask * (edge - 0.5) * 0.19;
	}
	ALBEDO = skin;
	ROUGHNESS = UV.y >= 0.0 ? 0.34 : 0.48;
	SPECULAR = 0.48;
}
