shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

// FIGULEXORA — Phase 5.0.1 tropical water.
// Depth is driven by a baked shoreline-distance map (metres from the real
// coastline), not by animated UV noise, so the colour ramp and the surf band
// stay anchored to the actual island silhouettes on every frame.
// Texture-free apart from that single R8 map; gl_compatibility safe.

uniform sampler2D shore_map : filter_linear, repeat_disable;
uniform vec2 map_origin = vec2(-43.0, -38.0);
uniform vec2 map_size = vec2(90.0, 80.0);
uniform float shore_max_dist = 16.0;

// Shallow turquoise -> tropical blue -> deep navy.
uniform vec4 shallow_color : source_color = vec4(0.26, 0.83, 0.79, 1.0);
uniform vec4 mid_color : source_color = vec4(0.05, 0.50, 0.78, 1.0);
uniform vec4 deep_color : source_color = vec4(0.02, 0.16, 0.40, 1.0);
uniform vec4 foam_color : source_color = vec4(0.94, 0.99, 1.0, 1.0);

uniform float surf_strength : hint_range(0.0, 2.0) = 1.0;
uniform float wave_speed : hint_range(0.0, 1.0) = 0.18;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = (world_pos.xz - map_origin) / map_size;
	float shore_dist = texture(shore_map, uv).r * shore_max_dist;

	// --- depth ramp -------------------------------------------------------
	float t_mid = smoothstep(0.0, 2.4, shore_dist);
	float t_deep = smoothstep(1.8, 8.5, shore_dist);
	vec3 col = mix(shallow_color.rgb, mid_color.rgb, t_mid);
	col = mix(col, deep_color.rgb, t_deep);

	// Low-frequency surface modulation: colour variation only, never depth.
	float ripple = sin(world_pos.x * 1.35 + TIME * wave_speed * 2.2)
		* sin(world_pos.z * 1.15 - TIME * wave_speed * 1.7);
	col *= 1.0 + ripple * 0.045;

	// --- shoreline surf ---------------------------------------------------
	// A soft band hugging the coast, broken up along its length and faded out
	// at the exact land edge so it never reads as a painted white outline.
	float band = (1.0 - smoothstep(0.10, 1.05, shore_dist)) * smoothstep(0.0, 0.22, shore_dist);
	float wobble = 0.42 + 0.30 * sin(world_pos.x * 2.3 + TIME * 0.55)
		* sin(world_pos.z * 1.9 + TIME * 0.41);
	float surf = pow(clamp(band, 0.0, 1.0), 1.4) * wobble * surf_strength;
	col = mix(col, foam_color.rgb, clamp(surf, 0.0, 0.42));

	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	col = mix(col, foam_color.rgb, fres * 0.045);

	ALBEDO = col;
	ROUGHNESS = 0.14;
	METALLIC = 0.03;
	SPECULAR = 0.72;
	ALPHA = clamp(mix(0.90, 0.97, t_deep) + surf * 0.05, 0.0, 1.0);
	EMISSION = col * 0.05;
}
