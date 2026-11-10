shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform vec4 shallow_color : source_color = vec4(0.22, 0.66, 0.84, 0.74);
uniform vec4 deep_color : source_color = vec4(0.06, 0.30, 0.56, 0.86);
uniform vec4 foam_color : source_color = vec4(0.86, 0.95, 1.0, 0.55);
uniform float speed : hint_range(0.0, 1.0) = 0.045;
uniform float wave_scale : hint_range(0.1, 20.0) = 7.5;

void fragment() {
	float t = TIME * speed;
	vec2 uv = UV * wave_scale;
	float wave = sin(uv.x + t * 3.2) * 0.5 + sin(uv.y * 1.4 - t * 2.4) * 0.5;
	float wave2 = sin((uv.x + uv.y) * 0.8 + t * 1.9) * 0.5 + 0.5;
	float wave3 = sin((uv.x - uv.y) * 1.1 + t * 2.6) * 0.5 + 0.5;
	float depth = clamp(wave2 * 0.55 + wave3 * 0.25 + 0.2, 0.0, 1.0);
	vec3 col = mix(shallow_color.rgb, deep_color.rgb, depth);
	// Subtle foam highlights on wave crests.
	float foam = smoothstep(0.72, 0.92, wave3);
	col = mix(col, foam_color.rgb, foam * 0.35);
	ALBEDO = col;
	ROUGHNESS = 0.10;
	METALLIC = 0.06;
	SPECULAR = 0.82;
	ALPHA = mix(shallow_color.a, deep_color.a, depth * 0.5 + 0.25);
	EMISSION = col * 0.05;
}