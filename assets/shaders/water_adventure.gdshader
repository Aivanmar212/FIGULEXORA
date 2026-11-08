shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform vec4 shallow_color : source_color = vec4(0.18, 0.58, 0.78, 0.72);
uniform vec4 deep_color : source_color = vec4(0.08, 0.34, 0.58, 0.82);
uniform float speed : hint_range(0.0, 1.0) = 0.035;
uniform float wave_scale : hint_range(0.1, 20.0) = 6.0;

void fragment() {
	float t = TIME * speed;
	vec2 uv = UV * wave_scale;
	float wave = sin(uv.x + t * 3.0) * 0.5 + sin(uv.y * 1.3 - t * 2.2) * 0.5;
	float wave2 = sin((uv.x + uv.y) * 0.7 + t * 1.7) * 0.5 + 0.5;
	vec3 col = mix(shallow_color.rgb, deep_color.rgb, clamp(wave2 * 0.6 + 0.2, 0.0, 1.0));
	ALBEDO = col;
	ROUGHNESS = 0.08;
	METALLIC = 0.05;
	SPECULAR = 0.75;
	ALPHA = mix(shallow_color.a, deep_color.a, wave2 * 0.4 + 0.3);
	EMISSION = col * 0.04;
}